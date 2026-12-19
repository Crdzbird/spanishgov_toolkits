package es.gob.electronic_dnie

import android.app.Activity
import android.nfc.NfcAdapter
import android.nfc.Tag
import es.gob.electronic_dnie.card.CardCredentials
import es.gob.electronic_dnie.card.CardOperations
import es.gob.electronic_dnie.card.DnieCard
import es.gob.electronic_dnie.card.NfcCardReader
import es.gob.electronic_dnie.model.DniSignerResponse
import es.gob.electronic_dnie.utils.dartCode
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import java.lang.ref.WeakReference

/** Answers the Pigeon API. The card work itself is in [DnieCard]. */
class ElectronicDniePlugin : FlutterPlugin, FelectronicDnieHostApi, ActivityAware {

    private var activity: WeakReference<Activity> = WeakReference(null)
    private val operations = CardOperations()

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        FelectronicDnieHostApi.setUp(binding.binaryMessenger, this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        operations.cancel()
        FelectronicDnieHostApi.setUp(binding.binaryMessenger, null)
    }

    override fun sign(
        data: ByteArray,
        can: String,
        pin: String,
        timeout: Long,
        certificateType: String,
        callback: (Result<DnieSignedDataMessage>) -> Unit,
    ) = onCard(timeout, callback) {
        it.sign(data, CardCredentials(can, pin, certificateType)).toMessage()
    }

    override fun signCades(
        data: ByteArray,
        can: String,
        pin: String,
        timeout: Long,
        certificateType: String,
        callback: (Result<DnieSignedDataMessage>) -> Unit,
    ) = onCard(timeout, callback) {
        it.signCades(data, CardCredentials(can, pin, certificateType)).toMessage()
    }

    override fun readCertificate(
        can: String,
        pin: String,
        timeout: Long,
        certificateType: String,
        callback: (Result<DnieSignedDataMessage>) -> Unit,
    ) = onCard(timeout, callback) {
        it.readCertificate(CardCredentials(can, pin, certificateType)).toMessage()
    }

    override fun verifyPin(
        can: String,
        pin: String,
        timeout: Long,
        certificateType: String,
        callback: (Result<Unit>) -> Unit,
    ) = onCard(timeout, callback) {
        it.verifyPin(CardCredentials(can, pin, certificateType))
    }

    override fun probeCard(
        timeout: Long,
        callback: (Result<DnieCardProbeMessage>) -> Unit,
    ) = onCard(timeout, callback) { it.probe() }

    override fun stopSign(callback: (Result<Unit>) -> Unit) {
        operations.cancel()
        callback(Result.success(Unit))
    }

    override fun checkNfcAvailability(
        callback: (Result<DnieNfcStatusMessage>) -> Unit,
    ) {
        val adapter = activity.get()?.let { NfcAdapter.getDefaultAdapter(it) }
        callback(
            Result.success(
                DnieNfcStatusMessage(
                    isAvailable = adapter != null,
                    isEnabled = adapter?.isEnabled ?: false,
                ),
            ),
        )
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = WeakReference(binding.activity)
    }

    override fun onDetachedFromActivity() {
        operations.cancel()
        activity.clear()
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) =
        onAttachedToActivity(binding)

    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()

    /** Waits for a card, runs [work] on it and answers [callback] once. */
    private fun <R> onCard(
        timeout: Long,
        callback: (Result<R>) -> Unit,
        work: suspend (DnieCard) -> R,
    ) {
        val current = activity.get()
        if (current == null) {
            val message = "Cannot call method when not attached to activity"
            callback(Result.failure(FlutterError("NO_ACTIVITY", message)))
            return
        }
        operations.run<Tag, R>(
            reader = NfcCardReader(current),
            timeoutSeconds = timeout,
            onResult = { callback(it.withDartErrors()) },
            work = { tag -> work(DnieCard(tag)) },
        )
    }

    private fun <R> Result<R>.withDartErrors(): Result<R> = fold(
        onSuccess = { this },
        onFailure = { Result.failure(FlutterError(it.dartCode, it.localizedMessage)) },
    )

    private fun DniSignerResponse.toMessage() = DnieSignedDataMessage(
        signedData = signedData,
        signedDataBase64 = base64signedData,
        certificate = base64certificate,
    )
}
