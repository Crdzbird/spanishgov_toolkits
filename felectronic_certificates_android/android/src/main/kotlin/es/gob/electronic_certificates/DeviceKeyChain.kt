package es.gob.electronic_certificates

import android.content.Context
import android.security.KeyChain
import java.security.Signature
import java.security.cert.X509Certificate

/** Reads and signs with the certificates in the system KeyChain. Blocks. */
class DeviceKeyChain(private val context: Context) {

    /** The certificate under [alias], or `null` if it is gone or not ours. */
    fun find(alias: String): DeviceCertificateMessage? {
        val chain = runCatching { KeyChain.getCertificateChain(context, alias) }.getOrNull()
        val certificate = chain?.firstOrNull() as? X509Certificate ?: return null
        return DeviceCertificateMessage(
            serialNumber = CertificateSerial.of(certificate),
            alias = alias,
            encoded = certificate.encoded,
            chain = chain.map { it.encoded },
        )
    }

    /** Signs [data] with the private key under [alias]. */
    fun sign(
        alias: String,
        data: ByteArray,
        algorithm: CertSignAlgorithmMessage,
    ): ByteArray = try {
        val key = KeyChain.getPrivateKey(context, alias)
            ?: throw FlutterError("CertificateNotFound", "The private key is not available")
        Signature.getInstance(algorithm.jcaName).run {
            initSign(key)
            update(data)
            sign()
        }
    } catch (error: FlutterError) {
        throw error
    } catch (error: Exception) {
        throw FlutterError("SigningError", error.localizedMessage ?: "Signing failed")
    }
}

/**
 * The JCA name of a signature algorithm.
 *
 * There is no `else`, so a new algorithm in the Pigeon schema does not compile
 * until it is given one.
 */
internal val CertSignAlgorithmMessage.jcaName: String
    get() = when (this) {
        CertSignAlgorithmMessage.SHA256RSA -> "SHA256withRSA"
        CertSignAlgorithmMessage.SHA384RSA -> "SHA384withRSA"
        CertSignAlgorithmMessage.SHA512RSA -> "SHA512withRSA"
        CertSignAlgorithmMessage.SHA256EC -> "SHA256withECDSA"
        CertSignAlgorithmMessage.SHA384EC -> "SHA384withECDSA"
        CertSignAlgorithmMessage.SHA512EC -> "SHA512withECDSA"
    }
