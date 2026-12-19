package es.gob.electronic_dnie.cades

import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.async
import kotlinx.coroutines.cancelAndJoin
import kotlinx.coroutines.delay
import kotlinx.coroutines.runBlocking
import okhttp3.mockwebserver.MockResponse
import okhttp3.mockwebserver.MockWebServer
import okhttp3.mockwebserver.SocketPolicy
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.IOException
import kotlin.system.measureTimeMillis

class SigningServiceTest {

    private val server = MockWebServer()
    private val service = SigningService(server.url("/service").toString())

    @After
    fun shutdown() = server.shutdown()

    @Test
    fun `posts plain text and answers the body`() {
        server.enqueue(MockResponse().setBody("answer"))

        assertEquals("answer", runBlocking { service.post("op=pre&doc=ñ") })
        val request = server.takeRequest()
        assertEquals("POST /service HTTP/1.1", request.requestLine)
        assertEquals("text/plain", request.getHeader("Content-Type"))
        assertEquals("op=pre&doc=ñ", request.body.readUtf8())
    }

    @Test
    fun `an HTTP failure is a failure`() {
        server.enqueue(MockResponse().setResponseCode(503).setBody("down"))

        val error = runCatching { runBlocking { service.post("x") } }.exceptionOrNull()
        assertTrue(error is IOException)
    }

    @Test
    fun `cancelling does not wait for the server`() {
        server.enqueue(MockResponse().setSocketPolicy(SocketPolicy.NO_RESPONSE))
        val elapsed = measureTimeMillis {
            runBlocking {
                val posting = async(Dispatchers.IO) { service.post("x") }
                delay(300)
                posting.cancelAndJoin()
            }
        }
        assertTrue("took $elapsed ms", elapsed < 5_000)
    }
}
