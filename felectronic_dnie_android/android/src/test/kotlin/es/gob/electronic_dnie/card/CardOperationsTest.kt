package es.gob.electronic_dnie.card

import es.gob.electronic_dnie.utils.DSCancelledException
import es.gob.electronic_dnie.utils.DSNfcUnavailableException
import es.gob.electronic_dnie.utils.DSTimeoutException
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.delay
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.advanceTimeBy
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

@OptIn(ExperimentalCoroutinesApi::class)
class CardOperationsTest {

    private val results = mutableListOf<Result<String>>()
    private val reader = FakeCardReader()

    private fun TestScope.operations() =
        CardOperations(backgroundScope, StandardTestDispatcher(testScheduler))

    private fun CardOperations.read(
        from: FakeCardReader = reader,
        work: suspend (String) -> String = { "read $it" }
    ) = run(from, 5, { results += it }, work)

    @Test
    fun `answers with what the work read, and stops the reader`() = runTest {
        operations().read()
        reader.present("dnie")
        runCurrent()

        assertEquals(listOf(Result.success("read dnie")), results)
        assertEquals(listOf("start", "stop"), reader.log)
    }

    @Test
    fun `times out waiting for a card, once`() = runTest {
        operations().read()
        advanceTimeBy(5_001)
        reader.present("too late")
        runCurrent()

        assertTrue(results.single().exceptionOrNull() is DSTimeoutException)
    }

    @Test
    fun `the timeout does not cut off a slow card`() = runTest {
        operations().read { delay(60_000); "slow" }
        reader.present("dnie")
        advanceTimeBy(60_001)

        assertEquals(listOf(Result.success("slow")), results)
    }

    @Test
    fun `cancelling answers at once while the card is still busy`() = runTest {
        val operations = operations()
        operations.read { CompletableDeferred<String>().await() }
        reader.present("dnie")
        runCurrent()
        operations.cancel()
        runCurrent()

        assertTrue(results.single().exceptionOrNull() is DSCancelledException)
        assertEquals("stop", reader.log.last())
    }

    @Test
    fun `a new operation ends the last one before it starts reading`() = runTest {
        val operations = operations()
        val log = mutableListOf<String>()
        operations.run<String, String>(reader, 5, { log += "first done" }) { it }
        val second = FakeCardReader()
        operations.read(second)
        runCurrent()

        assertEquals(listOf("first done"), log)
        assertEquals(listOf("start", "stop"), reader.log)
        assertEquals(listOf("start"), second.log)
        second.present("dnie")
        runCurrent()
        assertEquals(listOf(Result.success("read dnie")), results)
    }

    @Test
    fun `a reader that cannot start fails once and is stopped`() = runTest {
        val off = FakeCardReader(DSNfcUnavailableException())
        operations().read(off)
        advanceTimeBy(60_000)

        assertTrue(results.single().exceptionOrNull() is DSNfcUnavailableException)
        assertEquals(listOf("start", "stop"), off.log)
    }

    @Test
    fun `a second card report is ignored`() = runTest {
        operations().read()
        reader.present("dnie")
        reader.present("again")
        runCurrent()

        assertEquals(listOf(Result.success("read dnie")), results)
    }
}
