package es.gob.electronic_certificates

import android.content.Context
import android.content.SharedPreferences

/**
 * The KeyChain aliases the user has let this app use, and the default one.
 *
 * Android offers no way to ask for them, so the app has to remember.
 */
class CertificateAliases(context: Context) {

    private val preferences: SharedPreferences =
        context.getSharedPreferences("felectronic_certificates", Context.MODE_PRIVATE)

    /** Every alias the user has chosen. */
    val known: Set<String>
        get() = preferences.getStringSet(KNOWN, null).orEmpty()

    /** The alias to sign with, remembered as [known] too when set. */
    var default: String?
        get() = preferences.getString(DEFAULT, null)
        set(alias) {
            val editor = preferences.edit().putString(DEFAULT, alias)
            if (alias != null) editor.putStringSet(KNOWN, known + alias)
            editor.apply()
        }

    /** Forgets [alias], and that it is the default if it is. */
    fun forget(alias: String) {
        if (default == alias) default = null
        preferences.edit().putStringSet(KNOWN, known - alias).apply()
    }

    private companion object {
        const val DEFAULT = "default_alias"
        const val KNOWN = "known_aliases"
    }
}
