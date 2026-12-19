package es.gob.electronic_certificates

import android.app.Activity
import android.content.Context
import android.content.Intent
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.PluginRegistry
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

/** Answers the Pigeon API with the certificates in the system KeyChain. */
class ElectronicCertificatesPlugin :
    FlutterPlugin,
    FelectronicCertificatesHostApi,
    ActivityAware,
    PluginRegistry.ActivityResultListener {

    private lateinit var keyChain: DeviceKeyChain
    private lateinit var aliases: CertificateAliases
    private val screens = CredentialScreens()
    private var activityBinding: ActivityPluginBinding? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        val context: Context = binding.applicationContext
        keyChain = DeviceKeyChain(context)
        aliases = CertificateAliases(context)
        FelectronicCertificatesHostApi.setUp(binding.binaryMessenger, this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        FelectronicCertificatesHostApi.setUp(binding.binaryMessenger, null)
    }

    override suspend fun getAllCertificates(): List<DeviceCertificateMessage?> =
        withContext(Dispatchers.IO) { aliases.known.mapNotNull(keyChain::find) }

    override suspend fun getDefaultCertificate(): DeviceCertificateMessage? =
        withContext(Dispatchers.IO) { aliases.default?.let(keyChain::find) }

    override suspend fun selectDefaultCertificate(): DeviceCertificateMessage? {
        val alias = screens.choose(requireActivity()) ?: return null
        aliases.default = alias
        return getDefaultCertificate()
    }

    override suspend fun setDefaultCertificateBySerialNumber(serialNumber: String) {
        aliases.default = aliasOf(serialNumber)
    }

    override suspend fun clearDefaultCertificate() {
        aliases.default = null
    }

    override suspend fun signWithDefaultCertificate(
        data: ByteArray,
        algorithm: CertSignAlgorithmMessage,
    ): ByteArray = sign(requireDefault(), data, algorithm)

    override suspend fun signWithCertificate(
        serialNumber: String,
        data: ByteArray,
        algorithm: CertSignAlgorithmMessage,
    ): ByteArray = sign(aliasOf(serialNumber), data, algorithm)

    override suspend fun importCertificate(
        pkcs12Data: ByteArray,
        password: String?,
        alias: String?,
    ) {
        val activity = requireActivity()
        if (password != null) {
            withContext(Dispatchers.IO) { Pkcs12.requirePassword(pkcs12Data, password) }
        }
        if (!screens.install(activity, pkcs12Data, alias)) {
            throw FlutterError("AddCertificateCanceled", "The import was cancelled")
        }
    }

    override suspend fun deleteDefaultCertificate() = delete(requireDefault())

    override suspend fun deleteCertificateBySerialNumber(serialNumber: String) =
        delete(aliasOf(serialNumber))

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean =
        screens.onActivityResult(requestCode, resultCode)

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activityBinding = binding
        binding.addActivityResultListener(this)
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) =
        onAttachedToActivity(binding)

    override fun onDetachedFromActivityForConfigChanges() {
        activityBinding?.removeActivityResultListener(this)
        activityBinding = null
    }

    override fun onDetachedFromActivity() {
        onDetachedFromActivityForConfigChanges()
        screens.abandon()
    }

    private suspend fun sign(
        alias: String,
        data: ByteArray,
        algorithm: CertSignAlgorithmMessage,
    ): ByteArray = withContext(Dispatchers.IO) { keyChain.sign(alias, data, algorithm) }

    /** Only the user can remove a certificate, so this sends them there. */
    private fun delete(alias: String) {
        screens.openSettings(requireActivity())
        aliases.forget(alias)
    }

    private suspend fun aliasOf(serialNumber: String): String {
        val wanted = CertificateSerial.canonical(serialNumber)
        return withContext(Dispatchers.IO) {
            aliases.known.firstOrNull { keyChain.find(it)?.serialNumber == wanted }
        } ?: throw FlutterError("CertificateNotFound", "No certificate has that serial number")
    }

    private fun requireDefault(): String = aliases.default
        ?: throw FlutterError("NotSelectedCertificate", "No default certificate is set")

    private fun requireActivity(): Activity = activityBinding?.activity
        ?: throw FlutterError("NO_ACTIVITY", "The plugin is not attached to an activity")
}
