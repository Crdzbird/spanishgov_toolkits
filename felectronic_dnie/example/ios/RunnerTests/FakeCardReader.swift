import Foundation
@testable import felectronic_dnie_ios

/// A reader whose card appears when the test calls `present`.
final class FakeCardReader: CardReader {
    private(set) var log: [String] = []
    private(set) var timeout: TimeInterval = 0
    private var onCard: ((String) -> Void)?
    private var onEnd: ((NFCError) -> Void)?

    func begin(
        timeout: TimeInterval,
        onCard: @escaping (String) -> Void,
        onEnd: @escaping (NFCError) -> Void
    ) {
        log.append("begin")
        self.timeout = timeout
        self.onCard = onCard
        self.onEnd = onEnd
    }

    func end(error: NFCError?) {
        log.append("end \(error?.dartCode ?? "ok")")
    }

    func present(_ card: String) { onCard?(card) }
    func lose(_ error: NFCError) { onEnd?(error) }
}
