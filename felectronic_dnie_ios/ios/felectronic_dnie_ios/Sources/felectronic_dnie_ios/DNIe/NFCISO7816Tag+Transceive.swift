import CoreNFC

extension NFCISO7816Tag {
    private static var replyTimeout: DispatchTimeInterval { .seconds(5) }

    /// Sends the exact bytes of `command` and blocks for the answer, status
    /// word included, or `nil` if the card is gone.
    func transceive(_ command: Data) -> Data? {
        guard let apdu = NFCISO7816APDU(data: command) else { return nil }
        let answer = TagAnswer()
        sendCommand(apdu: apdu) { result in
            answer.complete(try? result.get())
        }
        return answer.wait(Self.replyTimeout)
    }
}

/// One command's answer. Each command has its own, so a late one cannot be
/// taken for the next.
private final class TagAnswer {
    private let arrived = DispatchSemaphore(value: 0)
    private var bytes: Data?

    func complete(_ response: NFCISO7816ResponseAPDU?) {
        bytes = response.map { ($0.payload ?? Data()) + [$0.statusWord1, $0.statusWord2] }
        arrived.signal()
    }

    func wait(_ timeout: DispatchTimeInterval) -> Data? {
        arrived.wait(timeout: .now() + timeout) == .success ? bytes : nil
    }
}
