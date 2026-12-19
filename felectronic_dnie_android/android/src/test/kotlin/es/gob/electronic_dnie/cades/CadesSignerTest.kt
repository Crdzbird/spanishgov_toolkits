package es.gob.electronic_dnie.cades

import es.gob.electronic_dnie.TestKeys
import kotlinx.coroutines.test.runTest
import org.bouncycastle.util.encoders.Base64
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.IOException
import java.security.Signature

class CadesSignerTest {

    private val requests = mutableListOf<Map<String, String>>()
    private val data = byteArrayOf(-5, -1, -65, 1)
    private val payload = byteArrayOf(1, 2, 3, -5, -1)

    /** The session, with the payload over two lines, as Base64 often is. */
    private val session = "<xml>\n<firma Id=\"1\"><param n=\"NEED_PRE\">true</param>" +
        "<param n=\"PRE\">AQID\n+/8=</param></firma></xml>"

    private suspend fun sign(vararg answers: String) = CadesSigner { body ->
        requests += body.split('&').associate { it.substringBefore('=') to it.substringAfter('=') }
        answers[requests.size - 1]
    }.sign(data, TestKeys.entry)

    private fun String.encoded() = Base64.toBase64String(toByteArray()).urlSafe()

    private fun String.urlSafe() = replace('+', '-').replace('/', '_')

    private fun String.decoded() = Base64.decode(replace('-', '+').replace('_', '/'))

    @Test
    fun `answers the envelope the service builds`() = runTest {
        val signed = sign(session.encoded(), "OK NEWID=-_8H\n")

        assertArrayEquals(byteArrayOf(-5, -1, 7), signed.signedData)
        assertEquals("+/8H", signed.base64signedData)
        assertArrayEquals(
            TestKeys.certificate.encoded,
            Base64.decode(signed.base64certificate)
        )
    }

    @Test
    fun `sends what the service expects`() = runTest {
        sign(session.encoded(), "OK NEWID=AQID")
        val certificate = Base64.toBase64String(TestKeys.certificate.encoded).urlSafe()
        val (pre, post) = requests

        assertEquals("pre", pre["op"])
        assertEquals("post", post["op"])
        for (request in requests) {
            assertEquals("sign", request["cop"])
            assertEquals("cades", request["format"])
            assertEquals("SHA512withRSA", request["algo"])
            assertEquals("-_-_AQ==", request["doc"])
            assertEquals("$certificate,$certificate", request["cert"])
            val parameters = Base64.decode(request["params"]).decodeToString().lines()
            assertEquals(listOf("mode=implicit", ""), parameters.filterNot { it.startsWith("#") })
        }
    }

    @Test
    fun `the signature of the payload goes next to it`() = runTest {
        sign(session.encoded(), "OK NEWID=AQID")
        val sent = requests[1].getValue("session").decoded().decodeToString()
        val signature = sent.substringAfter("</param>\n<param n=\"PK1\">").substringBefore("<")

        val verifier = Signature.getInstance("SHA512withRSA")
        verifier.initVerify(TestKeys.pair.public)
        verifier.update(payload)
        assertTrue(verifier.verify(Base64.decode(signature)))
        assertEquals(session, sent.replace("\n<param n=\"PK1\">$signature</param>\n", ""))
    }

    @Test
    fun `what is not a signature is a failure`() = runTest {
        val failures = listOf(
            listOf("ERR-06: bad"),
            listOf("<xml/>".encoded()),
            listOf(session.encoded(), "KO"),
            listOf(session.encoded(), "OK"),
            listOf(session.encoded(), "OK NEWID=")
        )
        for (answers in failures) {
            requests.clear()
            val error = runCatching { sign(*answers.toTypedArray()) }.exceptionOrNull()
            assertTrue("$answers gave $error", error is IOException)
        }
    }
}
