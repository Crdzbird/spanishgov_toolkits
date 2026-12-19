package es.gob.electronic_dnie.cades

import kotlinx.coroutines.suspendCancellableCoroutine
import java.io.IOException
import java.net.HttpURLConnection
import java.net.URL

/** The government's three-phase signing service, at [url]. */
class SigningService(private val url: String = DEFAULT_URL) {

    /** Posts [body] and answers what comes back. Cancelling disconnects. */
    suspend fun post(body: String): String = suspendCancellableCoroutine { caller ->
        val connection = URL(url).openConnection() as HttpURLConnection
        caller.invokeOnCancellation { connection.disconnect() }
        caller.resumeWith(runCatching { connection.exchange(body.toByteArray()) })
    }

    private fun HttpURLConnection.exchange(body: ByteArray): String = try {
        connectTimeout = TIMEOUT_MS
        readTimeout = TIMEOUT_MS
        requestMethod = "POST"
        doOutput = true
        setRequestProperty("Content-Type", "text/plain")
        setFixedLengthStreamingMode(body.size)
        outputStream.use { it.write(body) }
        if (responseCode !in 200..299) {
            throw IOException("The signing service answered HTTP $responseCode")
        }
        inputStream.use { it.readBytes() }.decodeToString()
    } finally {
        disconnect()
    }

    private companion object {
        const val DEFAULT_URL = "https://firmamovil-appfactory.redsara.es" +
            "/afirma-server-triphase-signer/SignatureService"
        const val TIMEOUT_MS = 15_000
    }
}
