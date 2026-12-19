import Foundation

/// Something that finds a card held to the phone.
protocol CardReader: AnyObject {
    associatedtype Card

    /// Looks for a card for `timeout` seconds. `onEnd` may follow `onCard`,
    /// if the card is lost, and may be called more than once.
    func begin(
        timeout: TimeInterval,
        onCard: @escaping (Card) -> Void,
        onEnd: @escaping (NFCError) -> Void
    )

    /// Closes the session, showing `error` to the holder if there is one.
    func end(error: NFCError?)
}
