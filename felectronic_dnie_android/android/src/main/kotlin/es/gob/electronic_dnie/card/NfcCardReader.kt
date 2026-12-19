package es.gob.electronic_dnie.card

import android.app.Activity
import android.nfc.NfcAdapter
import android.nfc.Tag
import android.os.Bundle
import es.gob.electronic_dnie.utils.DSNfcUnavailableException

/** Reads cards through the NFC reader mode of [activity]. */
class NfcCardReader(private val activity: Activity) : CardReader<Tag> {

    private val adapter: NfcAdapter? = NfcAdapter.getDefaultAdapter(activity)

    override fun start(onCard: (Tag) -> Unit) {
        if (adapter?.isEnabled != true) throw DSNfcUnavailableException()
        val options = Bundle().apply {
            putInt(NfcAdapter.EXTRA_READER_PRESENCE_CHECK_DELAY, PRESENCE_CHECK_DELAY_MS)
        }
        adapter.enableReaderMode(activity, onCard, READER_FLAGS, options)
    }

    override fun stop() {
        runCatching { adapter?.disableReaderMode(activity) }
    }

    private companion object {
        /**
         * Android asks an idle card whether it is still there every 125 ms by
         * default, which lands in the middle of the phone's own cryptography.
         */
        const val PRESENCE_CHECK_DELAY_MS = 1000
        const val READER_FLAGS = NfcAdapter.FLAG_READER_NFC_A or
            NfcAdapter.FLAG_READER_NFC_B or
            NfcAdapter.FLAG_READER_SKIP_NDEF_CHECK
    }
}
