package es.gob.electronic_dnie

import org.bouncycastle.asn1.x500.X500Name
import org.bouncycastle.cert.jcajce.JcaX509CertificateConverter
import org.bouncycastle.cert.jcajce.JcaX509v3CertificateBuilder
import org.bouncycastle.operator.jcajce.JcaContentSignerBuilder
import java.math.BigInteger
import java.security.KeyPair
import java.security.KeyPairGenerator
import java.security.KeyStore.PrivateKeyEntry
import java.security.cert.X509Certificate
import java.util.Date

/** A made-up key and certificate, shaped like a DNIe's. */
object TestKeys {

    val pair: KeyPair =
        KeyPairGenerator.getInstance("RSA").apply { initialize(2048) }.generateKeyPair()

    val certificate: X509Certificate = run {
        val name = X500Name("CN=TEST, SERIALNUMBER=IDCES-12345678Z")
        JcaX509CertificateConverter().getCertificate(
            JcaX509v3CertificateBuilder(
                name,
                BigInteger.ONE,
                Date(0),
                Date(4_102_444_800_000),
                name,
                pair.public
            ).build(JcaContentSignerBuilder("SHA256withRSA").build(pair.private))
        )
    }

    val entry = PrivateKeyEntry(pair.private, arrayOf(certificate, certificate))
}
