package es.gob.electronic_certificates

import org.junit.Assert.assertEquals
import org.junit.Assert.assertThrows
import org.junit.Test
import java.security.KeyStore
import java.security.Signature
import java.security.cert.X509Certificate

class Pkcs12Test {

    private val file = requireNotNull(javaClass.getResourceAsStream("/certificate.p12")).readBytes()

    @Test
    fun `the right password is accepted`() = Pkcs12.requirePassword(file, "test")

    @Test
    fun `a wrong password is reported as one`() {
        val error = assertThrows(FlutterError::class.java) {
            Pkcs12.requirePassword(file, "wrong")
        }
        assertEquals("IncorrectPassword", error.code)
    }

    @Test
    fun `a file that is not PKCS12 is left to the installer`() =
        Pkcs12.requirePassword(byteArrayOf(1, 2, 3), "test")

    @Test
    fun `the serial number is the one Dart reads`() {
        val store = KeyStore.getInstance("PKCS12")
        store.load(file.inputStream(), "test".toCharArray())
        val certificate = store.getCertificate(store.aliases().nextElement()) as X509Certificate

        assertEquals("abc12", CertificateSerial.of(certificate))
    }

    @Test
    fun `every algorithm has a name the platform knows`() {
        CertSignAlgorithmMessage.entries.forEach { Signature.getInstance(it.jcaName) }
    }
}
