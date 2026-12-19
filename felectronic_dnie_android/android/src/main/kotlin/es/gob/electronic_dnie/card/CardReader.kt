package es.gob.electronic_dnie.card

/** Something that reports cards of type [T] held to the phone. */
interface CardReader<T> {

    /** Starts looking for cards. Throws if the phone cannot read any. */
    fun start(onCard: (T) -> Unit)

    /** Stops looking, and drops the connection to a card already found. */
    fun stop()
}
