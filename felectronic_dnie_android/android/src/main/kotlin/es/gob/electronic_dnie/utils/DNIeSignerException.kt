package es.gob.electronic_dnie.utils

import es.gob.jmulticard.card.AuthenticationModeLockedException
import es.gob.jmulticard.card.BadPinException
import es.gob.jmulticard.card.InvalidCardException
import es.gob.jmulticard.card.dnie.BurnedDnieCardException
import es.gob.jmulticard.card.icao.InvalidCanOrMrzException

/**
 * A failure Dart knows by its [wireCode].
 *
 * The codes are spelled out because R8 renames classes in release builds.
 */
open class DNIeSignerException(val wireCode: String, error: String) : Throwable(error)

class DSTimeoutException : DNIeSignerException(
    "DSTimeoutException",
    "DNIe card detection timeout. The expected card wasn't detected within the specified time."
)

class DSCancelledException :
    DNIeSignerException("DSCancelledException", "The NFC operation was cancelled.")

class DSNfcUnavailableException : DNIeSignerException(
    "DSNfcUnavailableException",
    "NFC is not available. Switch NFC on and try again."
)

class DSDNIeProviderException :
    DNIeSignerException("DSDNIeProviderException", "Failed to create DNIe provider.")

class DSUnderageDocumentException : DNIeSignerException(
    "DSUnderageDocumentException",
    "The document belongs to an underage user and it does not have signing capabilities."
)

class DSExpiredCertificateException : DNIeSignerException(
    "DSExpiredCertificateException",
    "The detected document has its certificate expired."
)

class DSDNIeConnectionException :
    DNIeSignerException("DSDNIeConnectionException", "Failed to read DNIe data.")

class DSSigningException : DNIeSignerException("DSSigningException", "Failed to sign data!")

class DSDNIeWrongPINException(val remainingRetries: Int) : DNIeSignerException(
    "DSDNIeWrongPINException",
    "DNIe wrong PIN. Retries remaining: $remainingRetries"
)

class DSDNIeWrongCANException :
    DNIeSignerException("DSDNIeWrongCANException", "DNIe wrong CAN!")

class DSDNIeLockedPINException : DNIeSignerException(
    "DSDNIeLockedPINException",
    "DNIe locked. Too many wrong PIN tries."
)

class DSNotDNIeException :
    DNIeSignerException("DSNotDNIeException", "Detected document is not a DNIe.")

class DSDNIeDamagedException :
    DNIeSignerException("DSDNIeDamagedException", "DNIe burned or damaged.")

/** The code Dart receives for any failure, known to it or not. */
val Throwable.dartCode: String
    get() = (this as? DNIeSignerException)?.wireCode ?: "DSUnknownException"

fun Throwable.toFNMTException(defaultException: Throwable): Throwable =
    parseCause(this, defaultException, Cause.FIRST)

private fun parseCause(throwable: Throwable, defaultException: Throwable, cause: Cause): Throwable {
    return when (throwable) {
        is BadPinException -> DSDNIeWrongPINException(throwable.remainingRetries)
        is InvalidCanOrMrzException -> DSDNIeWrongCANException()
        is BurnedDnieCardException -> DSDNIeDamagedException()
        is InvalidCardException -> DSNotDNIeException()
        is AuthenticationModeLockedException -> DSDNIeLockedPINException()
        else -> when (cause) {
            Cause.FIRST -> throwable.cause?.let { parseCause(it, defaultException, Cause.SECOND) }
                ?: defaultException

            Cause.SECOND -> throwable.cause?.let { parseCause(it, defaultException, Cause.THIRD) }
                ?: defaultException

            Cause.THIRD -> defaultException
        }
    }
}

private enum class Cause() {
    FIRST, SECOND, THIRD
}
