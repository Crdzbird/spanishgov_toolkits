package es.gob.electronic_certificates

import android.app.Activity
import android.content.Intent
import android.provider.Settings
import android.security.KeyChain
import kotlin.coroutines.Continuation
import kotlin.coroutines.resume
import kotlin.coroutines.suspendCoroutine

/** The system screens that choose, install and remove certificates. */
class CredentialScreens {

    private var installing: Continuation<Boolean>? = null

    /** Asks the user for a certificate. `null` if they choose none. */
    suspend fun choose(activity: Activity): String? = suspendCoroutine { caller ->
        KeyChain.choosePrivateKeyAlias(activity, { caller.resume(it) }, null, null, null, -1, null)
    }

    /**
     * Opens the system installer for [file], suggesting [name].
     *
     * The installer asks for the file's password itself: Android has no way to
     * hand it over. Answers whether the user finished.
     */
    suspend fun install(activity: Activity, file: ByteArray, name: String?): Boolean {
        val intent = KeyChain.createInstallIntent().putExtra(KeyChain.EXTRA_PKCS12, file)
        if (name != null) intent.putExtra(KeyChain.EXTRA_NAME, name)
        finishInstall(false)
        return suspendCoroutine { caller ->
            installing = caller
            activity.startActivityForResult(intent, INSTALL_REQUEST)
        }
    }

    /** Takes the installer's answer. `false` if it is for someone else. */
    fun onActivityResult(requestCode: Int, resultCode: Int): Boolean {
        if (requestCode != INSTALL_REQUEST) return false
        finishInstall(resultCode == Activity.RESULT_OK)
        return true
    }

    /** Ends an installation in progress as unfinished. */
    fun abandon() = finishInstall(false)

    /** Opens the list of user certificates, the only place to remove one. */
    fun openSettings(activity: Activity) {
        listOf("com.android.settings.USER_CREDENTIALS", Settings.ACTION_SECURITY_SETTINGS)
            .any { runCatching { activity.startActivity(Intent(it)) }.isSuccess }
    }

    private fun finishInstall(installed: Boolean) {
        val caller = installing
        installing = null
        caller?.resume(installed)
    }

    private companion object {
        const val INSTALL_REQUEST = 0x0FE1
    }
}
