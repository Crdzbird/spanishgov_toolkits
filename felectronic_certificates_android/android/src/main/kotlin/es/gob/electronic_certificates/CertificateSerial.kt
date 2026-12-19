package es.gob.electronic_certificates

import java.security.cert.X509Certificate

/**
 * The serial number as every platform writes it: lowercase hex, with no sign
 * padding and no leading zeros.
 *
 * It is how a certificate is looked up, so it has to match
 * `CertificateSerial.canonical` in Dart and `canonicalSerial` in Swift.
 */
object CertificateSerial {

    private val separators = setOf(' ', '\t', ':', '_', '-')

    /** [serial] in canonical form: `"0"` for zero, `""` for nothing. */
    fun canonical(serial: String): String {
        val hex = serial.lowercase().filterNot { it in separators }.removePrefix("0x")
        return if (hex.isEmpty()) "" else hex.trimStart('0').ifEmpty { "0" }
    }

    /** The canonical serial number of [certificate]. */
    fun of(certificate: X509Certificate): String = canonical(
        certificate.serialNumber.toByteArray().joinToString("") { "%02x".format(it) }
    )
}
