package es.gob.electronic_dnie.jmulticard

import android.nfc.Tag
import android.nfc.tech.IsoDep
import es.gob.electronic_dnie.utils.DSNotDNIeException
import es.gob.jmulticard.apdu.ResponseApdu
import es.gob.jmulticard.connection.AbstractApduConnectionIso7816
import es.gob.jmulticard.connection.ApduConnection
import es.gob.jmulticard.connection.ApduConnectionException
import es.gob.jmulticard.connection.ApduConnectionProtocol

private const val ISODEP_TIMEOUT = 3000

/** An ISO-DEP connection to the card in [tag], as jmulticard expects it. */
class AndroidNfcConnection(tag: Tag) : AbstractApduConnectionIso7816() {
    private val isoDep: IsoDep = IsoDep.get(tag) ?: throw DSNotDNIeException()

    init {
        open()
    }

    /** Sends [apdu]. Nothing is logged: commands carry the PIN and keys. */
    @Throws(ApduConnectionException::class)
    public override fun internalTransmit(apdu: ByteArray): ResponseApdu =
        ResponseApdu(reporting("Error tratando de transmitir la APDU") { isoDep.transceive(apdu) })

    /** Connects, and sets the timeout, which closing the tag resets. */
    @Throws(ApduConnectionException::class)
    override fun open() = reporting("Error intentando abrir la comunicacion NFC") {
        if (!isoDep.isConnected) isoDep.connect()
        isoDep.timeout = ISODEP_TIMEOUT
    }

    @Throws(ApduConnectionException::class)
    override fun close() = reporting("Error cerrando la conexion con la tarjeta") {
        isoDep.close()
    }

    @Throws(ApduConnectionException::class)
    override fun reset(): ByteArray = isoDep.historicalBytes
        ?: isoDep.hiLayerResponse
        ?: throw ApduConnectionException("La tarjeta no ha enviado su identificacion")

    override fun getTerminals(onlyWithCardPresent: Boolean): LongArray = longArrayOf(0)

    override fun getTerminalInfo(terminal: Int): String = "Interfaz ISO-DEP NFC de Android"

    override fun setTerminal(t: Int) = Unit

    override fun isOpen(): Boolean = isoDep.isConnected

    override fun setProtocol(p: ApduConnectionProtocol) = Unit

    override fun getSubConnection(): ApduConnection? = null

    override fun getMaxApduSize(): Int = 0xff

    private fun <T> reporting(message: String, action: () -> T): T = try {
        action()
    } catch (error: Exception) {
        throw ApduConnectionException(message, error)
    }
}
