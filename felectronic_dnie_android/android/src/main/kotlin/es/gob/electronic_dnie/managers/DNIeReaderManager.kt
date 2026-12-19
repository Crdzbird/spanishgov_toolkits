package es.gob.electronic_dnie.managers

import android.nfc.Tag
import es.gob.electronic_dnie.card.CardCredentials
import es.gob.electronic_dnie.jmulticard.AndroidNfcConnection
import es.gob.electronic_dnie.jmulticard.DnieCallbackHandler
import es.gob.electronic_dnie.utils.DNIeSignerException
import es.gob.electronic_dnie.utils.DSDNIeConnectionException
import es.gob.electronic_dnie.utils.DSDNIeProviderException
import es.gob.electronic_dnie.utils.DSExpiredCertificateException
import es.gob.electronic_dnie.utils.DSUnderageDocumentException
import es.gob.electronic_dnie.utils.toFNMTException
import es.gob.jmulticard.BcCryptoHelper
import es.gob.jmulticard.card.dnie.Dnie
import es.gob.jmulticard.card.dnie.DnieFactory
import es.gob.jmulticard.connection.ApduConnection
import es.gob.jmulticard.jse.provider.DnieProvider
import java.security.KeyStore
import java.security.KeyStore.PrivateKeyEntry
import java.security.Provider
import java.security.Security
import java.security.cert.CertificateException
import java.security.cert.X509Certificate

private const val KEYSTORE_TYPE_DNI = "DNI"

/** Opens a DNIe through jmulticard. Every failure is a [DNIeSignerException]. */
class DNIeReaderManager(
    private val openCard: (ApduConnection, CardCredentials) -> Dnie = ::openDnie
) {

    /** Reads the certificate and the key reference the credentials select. */
    fun readKeyEntry(tag: Tag, credentials: CardCredentials): PrivateKeyEntry {
        val provider = failingWith(DSDNIeProviderException()) { registerProvider(tag) }
        val keyEntry = failingWith(DSDNIeConnectionException()) {
            KeyStore.Builder.newInstance(
                KEYSTORE_TYPE_DNI,
                provider,
                KeyStore.CallbackHandlerProtection(
                    DnieCallbackHandler(credentials.can, credentials.pin)
                )
            ).keyStore.getEntry(credentials.signType.type, null) as PrivateKeyEntry?
        } ?: throw DSUnderageDocumentException()
        try {
            (keyEntry.certificate as X509Certificate).checkValidity()
        } catch (_: CertificateException) {
            throw DSExpiredCertificateException()
        }
        return keyEntry
    }

    /** Presents the PIN to the card in [tag]. */
    fun verifyPin(tag: Tag, credentials: CardCredentials) =
        verifyPin(
            failingWith(DSDNIeConnectionException()) { AndroidNfcConnection(tag) },
            credentials
        )

    /**
     * Presents the PIN over [connection].
     *
     * Reading a certificate over NFC needs the CAN alone, so only opening the
     * secure channel, as signing does, makes the card check the PIN.
     */
    fun verifyPin(connection: ApduConnection, credentials: CardCredentials) =
        failingWith(DSDNIeConnectionException()) {
            openCard(connection, credentials).openSecureChannelIfNotAlreadyOpened()
        }

    private fun registerProvider(tag: Tag): Provider {
        val provider = DnieProvider(AndroidNfcConnection(tag))
        if (Security.getProvider(provider.name) == null) Security.insertProviderAt(provider, 1)
        return provider
    }

    private fun <T> failingWith(fallback: DNIeSignerException, action: () -> T): T = try {
        action()
    } catch (error: Throwable) {
        throw error as? DNIeSignerException ?: error.toFNMTException(fallback)
    }
}

private fun openDnie(connection: ApduConnection, credentials: CardCredentials): Dnie =
    DnieFactory.getDnie(
        connection,
        null,
        BcCryptoHelper(),
        DnieCallbackHandler(credentials.can, credentials.pin)
    )
