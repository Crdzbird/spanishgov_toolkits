import Foundation

/// Runs one card operation at a time, and answers each exactly once.
final class CardOperations {
    private static let timeoutBounds = 3.0 ... 30.0

    /// Serial, so a new operation waits until the last one has let go of the
    /// card.
    private let cardQueue = DispatchQueue(label: "es.gob.electronic_dnie.card")
    private var cancelCurrent: (() -> Void)?

    /// Waits up to `timeout` seconds for a card, then runs `work` with it.
    ///
    /// The timeout bounds the wait only. An operation still running fails as
    /// cancelled before this one starts.
    func run<Reader: CardReader, Value>(
        on reader: Reader,
        timeout: TimeInterval,
        completion: @escaping (Result<Value, NFCError>) -> Void,
        work: @escaping (Reader.Card) throws -> Value
    ) {
        cancel()
        let reply = SingleReply(completion)
        cancelCurrent = {
            reply.send(.failure(.cancelled))
            reader.end(error: nil)
        }
        reader.begin(
            timeout: min(max(timeout, Self.timeoutBounds.lowerBound), Self.timeoutBounds.upperBound),
            onCard: { [cardQueue] card in
                cardQueue.async {
                    let result = Self.result { try work(card) }
                    reply.send(result)
                    reader.end(error: result.failure)
                }
            },
            onEnd: { reply.send(.failure($0)) }
        )
    }

    /// Fails the operation in progress as cancelled.
    func cancel() {
        cancelCurrent?()
        cancelCurrent = nil
    }

    private static func result<Value>(of work: () throws -> Value) -> Result<Value, NFCError> {
        Result(catching: work).mapError { $0 as? NFCError ?? .unknown("\($0)") }
    }
}

private extension Result {
    var failure: Failure? {
        guard case let .failure(error) = self else { return nil }
        return error
    }
}
