import Foundation

/// Answers a completion once, on the main queue, whoever gets there first.
///
/// The card, the NFC sheet, the timeout and `stopSign` can all end an
/// operation. Only the first is heard.
final class SingleReply<Value> {
    private let lock = NSLock()
    private var completion: ((Result<Value, NFCError>) -> Void)?

    init(_ completion: @escaping (Result<Value, NFCError>) -> Void) {
        self.completion = completion
    }

    func send(_ result: Result<Value, NFCError>) {
        lock.lock()
        let pending = completion
        completion = nil
        lock.unlock()
        guard let pending else { return }
        DispatchQueue.main.async { pending(result) }
    }
}
