package es.gob.electronic_certificates

import org.junit.Assert.assertEquals
import org.junit.Test

class CertificateSerialTest {

    @Test
    fun `every spelling of a serial is the same one`() {
        listOf("b5a1c3", "00b5a1c3", "B5:A1:C3", "0xB5A1C3", "b5 a1-c3", "0000B5_A1C3").forEach {
            assertEquals("b5a1c3", CertificateSerial.canonical(it))
        }
    }

    @Test
    fun `zero and nothing are told apart`() {
        assertEquals("0", CertificateSerial.canonical("0000"))
        assertEquals("", CertificateSerial.canonical(""))
        assertEquals("", CertificateSerial.canonical("0x"))
    }
}
