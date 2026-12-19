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
import kotlin.coroutines.suspendCoroutine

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

    override suspend fun sign(
        data: ByteArray,
        can: String,
        pin: String,
        timeout: Long,
        certificateType: String,
    ) = onCard(timeout) {
        it.sign(data, CardCredentials(can, pin, certificateType)).toMessage()
    }

    override suspend fun signCades(
        data: ByteArray,
        can: String,
        pin: String,
        timeout: Long,
        certificateType: String,
    ) = onCard(timeout) {
        it.signCades(data, CardCredentials(can, pin, certificateType)).toMessage()
    }

    override suspend fun readCertificate(
        can: String,
        pin: String,
        timeout: Long,
        certificateType: String,
    ) = onCard(timeout) {
        it.readCertificate(CardCredentials(can, pin, certificateType)).toMessage()
    }

    override suspend fun verifyPin(
        can: String,
        pin: String,
        timeout: Long,
        certificateType: String,
    ) = onCard(timeout) { it.verifyPin(CardCredentials(can, pin, certificateType)) }

    override suspend fun probeCard(timeout: Long) = onCard(timeout) { it.probe() }

    override suspend fun stopSign() = operations.cancel()

    override suspend fun checkNfcAvailability(): DnieNfcStatusMessage {
        val adapter = activity.get()?.let { NfcAdapter.getDefaultAdapter(it) }
        return DnieNfcStatusMessage(
            isAvailable = adapter != null,
            isEnabled = adapter?.isEnabled ?: false,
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

    /** Waits for a card and runs [work] on it. */
    private suspend fun <R> onCard(timeout: Long, work: suspend (DnieCard) -> R): R {
        val current = activity.get() ?: throw FlutterError(
            "NO_ACTIVITY",
            "Cannot call method when not attached to activity",
        )
        return suspendCoroutine { caller ->
            operations.run<Tag, R>(
                reader = NfcCardReader(current),
                timeoutSeconds = timeout,
                onResult = { caller.resumeWith(it.withDartErrors()) },
                work = { tag -> work(DnieCard(tag)) },
            )
        }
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
