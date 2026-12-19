package es.gob.electronic_dnie.card

/** A reader whose card appears when the test calls [present]. */
class FakeCardReader(private val failure: Throwable? = null) : CardReader<String> {

    private var onCard: ((String) -> Unit)? = null
    val log = mutableListOf<String>()

    override fun start(onCard: (String) -> Unit) {
        log += "start"
        failure?.let { throw it }
        this.onCard = onCard
    }

    override fun stop() {
        log += "stop"
        onCard = null
    }

    fun present(card: String) {
        onCard?.invoke(card)
    }
}
