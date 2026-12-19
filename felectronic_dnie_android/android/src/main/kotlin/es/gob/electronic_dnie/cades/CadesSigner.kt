package es.gob.electronic_dnie.cades

import es.gob.electronic_dnie.model.DniSignerResponse
import org.bouncycastle.util.encoders.Base64
import java.io.ByteArrayOutputStream
import java.io.IOException
import java.security.KeyStore.PrivateKeyEntry
import java.security.Signature
import java.util.Properties

/**
 * Signs as CAdES through the three-phase protocol.
 *
 * The service is sent the data and the certificate chain and answers with a
 * session, which holds the bytes to sign in a `PRE` parameter. The card signs
 * them, the signature goes back in a `PK1` parameter next to it, and the
 * service builds the CAdES envelope. The private key never leaves the card.
 *
 * `felectronic_triphase` is the same protocol in Dart. This one stays native so
 * that the card is only held once.
 */
class CadesSigner(private val post: suspend (String) -> String = SigningService()::post) {

    /** Signs [data] with [key]: SHA-512 with RSA. */
    suspend fun sign(data: ByteArray, key: PrivateKeyEntry): DniSignerResponse {
        val chain = key.certificateChain.joinToString(",") { it.encoded.toUrlSafe() }
        val request = "cop=sign&format=cades&algo=$ALGORITHM" +
            "&cert=$chain&doc=${data.toUrlSafe()}&params=${extraParameters()}"

        val session = post("op=pre&$request").also(::requireSuccess).fromBase64().decodeToString()
        val signed = session.withSignatureOf { payload ->
            Signature.getInstance(ALGORITHM).run {
                initSign(key.privateKey)
                update(payload)
                sign()
            }
        }
        val answer = post("op=post&$request&session=${signed.toByteArray().toUrlSafe()}").trim()
        val cades = answer.substringAfter(SUCCESS, "").fromBase64()
        if (cades.isEmpty()) throw IOException("The signing service refused: ${answer.take(200)}")
        return DniSignerResponse(
            signedData = cades,
            base64signedData = Base64.toBase64String(cades),
            base64certificate = Base64.toBase64String(key.certificate.encoded)
        )
    }

    /** The service reports its own failures as `ERR-`, with a success status. */
    private fun requireSuccess(answer: String) {
        if (answer.trimStart().startsWith("ERR-")) {
            throw IOException("The signing service refused: ${answer.take(200)}")
        }
    }

    /** Adds the signature right after `PRE`, and leaves the rest untouched. */
    private fun String.withSignatureOf(sign: (ByteArray) -> ByteArray): String {
        val pre = PRE.find(this) ?: throw IOException("The signing service sent nothing to sign")
        val signature = Base64.toBase64String(sign(pre.groupValues[1].fromBase64()))
        val end = pre.range.last + 1
        return "${substring(0, end)}\n<param n=\"PK1\">$signature</param>\n${substring(end)}"
    }

    /** `mode=implicit`, which includes the data in the signature. */
    private fun extraParameters(): String {
        val text = ByteArrayOutputStream()
        Properties().apply { setProperty("mode", "implicit") }.store(text, "")
        return Base64.toBase64String(text.toByteArray())
    }

    private fun ByteArray.toUrlSafe() =
        Base64.toBase64String(this).replace('+', '-').replace('/', '_')

    private fun String.fromBase64(): ByteArray =
        Base64.decode(filterNot { it.isWhitespace() }.replace('-', '+').replace('_', '/'))

    private companion object {
        const val ALGORITHM = "SHA512withRSA"
        const val SUCCESS = "OK NEWID="
        val PRE = Regex("<param n=\"PRE\">(.*?)</param>", RegexOption.DOT_MATCHES_ALL)
    }
}
