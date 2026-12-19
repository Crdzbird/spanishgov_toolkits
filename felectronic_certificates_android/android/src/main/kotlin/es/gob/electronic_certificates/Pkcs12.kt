package es.gob.electronic_certificates

import java.io.IOException
import java.security.KeyStore

/** Checks on a PKCS#12 file before the system is asked to install it. */
object Pkcs12 {

    /**
     * Fails if [password] does not open [file].
     *
     * Only a wrong password is reported. Anything else is left to the system
     * installer, which tells the user what is wrong with the file.
     */
    fun requirePassword(file: ByteArray, password: String) {
        try {
            KeyStore.getInstance("PKCS12").load(file.inputStream(), password.toCharArray())
        } catch (error: IOException) {
            if (error.message.orEmpty().contains("password", ignoreCase = true)) {
                throw FlutterError("IncorrectPassword", "The password does not open the file")
            }
        }
    }
}
