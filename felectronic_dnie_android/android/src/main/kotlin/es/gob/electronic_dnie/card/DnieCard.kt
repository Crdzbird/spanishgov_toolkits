package es.gob.electronic_dnie.card

import android.nfc.Tag
import android.nfc.tech.IsoDep
import android.nfc.tech.NfcB
import es.gob.electronic_dnie.DnieCardProbeMessage
import es.gob.electronic_dnie.managers.DNIeReaderManager
import es.gob.electronic_dnie.managers.DataSignerManager
import es.gob.electronic_dnie.model.DniSignerResponse
import es.gob.electronic_dnie.triphase.adesp_signer.TriPhaseSignerManager
import es.gob.electronic_dnie.utils.DSNotDNIeException
import kotlinx.coroutines.flow.first
import org.bouncycastle.util.encoders.Base64

/** The operations on a DNIe already held to the phone. All of them block. */
class DnieCard(private val tag: Tag) {

    private val reader = DNIeReaderManager()

    /** Signs [data] on the phone: raw PKCS#1 v1.5, SHA-512 with RSA. */
    fun sign(data: ByteArray, credentials: CardCredentials): DniSignerResponse =
        DataSignerManager()
            .signDataWithPrivateKey(
                data,
                reader.readKeyEntry(tag, credentials),
                DataSignerManager.DNIE_ALGORITHM
            )
            .getOrThrow()

    /** Signs [data] as CAdES through the remote three-phase service. */
    suspend fun signCades(data: ByteArray, credentials: CardCredentials): DniSignerResponse {
        val keyEntry = reader.readKeyEntry(tag, credentials)
        return TriPhaseSignerManager(isDebug = false)
            .triPhaseSign(data = data, certChain = keyEntry.certificateChain, keyEntry = keyEntry)
            .first()
            .getOrThrow()
    }

    /** Reads the certificate, with no signature in the answer. */
    fun readCertificate(credentials: CardCredentials): DniSignerResponse =
        DniSignerResponse(
            signedData = ByteArray(0),
            base64signedData = "",
            base64certificate = Base64.toBase64String(
                reader.readKeyEntry(tag, credentials).certificate.encoded
            )
        )

    /** Presents the PIN to the card. A wrong one uses up an attempt. */
    fun verifyPin(credentials: CardCredentials) = reader.verifyPin(tag, credentials)

    /** Says whether this is a DNIe, which needs neither CAN nor PIN. */
    fun probe(): DnieCardProbeMessage {
        val isoDep = IsoDep.get(tag) ?: throw DSNotDNIeException()
        val historical = NfcB.get(tag)?.applicationData
            ?: isoDep.historicalBytes
            ?: isoDep.hiLayerResponse
            ?: ByteArray(0)
        val atrHex = historical.toHex()
        return DnieCardProbeMessage(
            isValidDnie = atrHex.contains(DNIE_APPLICATION_DATA),
            atrHex = atrHex,
            tagId = tag.id.toHex()
        )
    }

    private fun ByteArray.toHex() = joinToString("") { "%02X".format(it) }

    private companion object {
        const val DNIE_APPLICATION_DATA = "E1F35E11"
    }
}
