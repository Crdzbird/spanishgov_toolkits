package es.gob.electronic_dnie.card

import es.gob.electronic_dnie.utils.DSCancelledException
import es.gob.electronic_dnie.utils.DSTimeoutException
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineDispatcher
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.async
import kotlinx.coroutines.cancelAndJoin
import kotlinx.coroutines.launch
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withTimeoutOrNull

/**
 * Runs one card operation at a time, and answers each exactly once.
 *
 * Call it from one thread: the plugin uses the main thread, where Pigeon
 * delivers calls and expects replies.
 */
class CardOperations(
    private val scope: CoroutineScope =
        CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate),
    private val cardDispatcher: CoroutineDispatcher = Dispatchers.IO
) {

    private var current: Job? = null
    private val card = Mutex()

    /**
     * Waits up to [timeoutSeconds] for a card, then runs [work] with it and
     * gives the outcome to [onResult].
     *
     * The timeout bounds the wait only, so a slow handshake or signature is
     * never cut off. An operation still running fails with
     * [DSCancelledException] before this one starts.
     */
    fun <T, R> run(
        reader: CardReader<T>,
        timeoutSeconds: Long,
        onResult: (Result<R>) -> Unit,
        work: suspend (T) -> R
    ) {
        val previous = current
        current = scope.launch(start = CoroutineStart.UNDISPATCHED) {
            val result = try {
                previous?.cancelAndJoin()
                Result.success(withCard(reader, timeoutSeconds, work))
            } catch (_: CancellationException) {
                Result.failure(DSCancelledException())
            } catch (error: Throwable) {
                Result.failure(error)
            }
            onResult(result)
        }
    }

    /** Fails the operation in progress with [DSCancelledException]. */
    fun cancel() {
        current?.cancel()
    }

    private suspend fun <T, R> withCard(
        reader: CardReader<T>,
        timeoutSeconds: Long,
        work: suspend (T) -> R
    ): R {
        val found = CompletableDeferred<T>()
        try {
            reader.start { found.complete(it) }
            val window = timeoutSeconds.coerceIn(MIN_WAIT_SECONDS, MAX_WAIT_SECONDS) * 1000
            val tag = withTimeoutOrNull(window) { found.await() } ?: throw DSTimeoutException()
            return workOnCard(tag, work)
        } finally {
            reader.stop()
        }
    }

    /**
     * Card commands block their thread, so cancelling stops waiting for them
     * at once. They fail on their own when the reader stops, and [card] keeps
     * the next operation from starting until they have.
     */
    private suspend fun <T, R> workOnCard(tag: T, work: suspend (T) -> R): R {
        val running = scope.async(cardDispatcher) { card.withLock { work(tag) } }
        try {
            return running.await()
        } finally {
            running.cancel()
        }
    }

    private companion object {
        const val MIN_WAIT_SECONDS = 3L
        const val MAX_WAIT_SECONDS = 30L
    }
}
