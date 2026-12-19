import CoreNFC

/// Finds a DNIe with Core NFC. State is confined to `queue`.
final class NfcCardReader: NSObject, CardReader {
    private let queue = DispatchQueue(label: "es.gob.electronic_dnie.session")
    private var session: NFCTagReaderSession?
    private var onCard: ((NFCISO7816Tag) -> Void)?
    private var onEnd: ((NFCError) -> Void)?

    func begin(
        timeout: TimeInterval,
        onCard: @escaping (NFCISO7816Tag) -> Void,
        onEnd: @escaping (NFCError) -> Void
    ) {
        queue.async { [self] in
            guard NFCTagReaderSession.readingAvailable,
                  let session = NFCTagReaderSession(
                      pollingOption: .iso14443,
                      delegate: self,
                      queue: queue
                  )
            else {
                onEnd(.notAvailable)
                return
            }
            self.onCard = onCard
            self.onEnd = onEnd
            self.session = session
            session.alertMessage = "Acerca el DNIe a la parte superior del iPhone."
            session.begin()
            queue.asyncAfter(deadline: .now() + timeout) { [weak self] in
                guard self?.onCard != nil else { return }
                self?.finish(.readTimeOut)
            }
        }
    }

    func end(error: NFCError?) {
        queue.async { [self] in close(error) }
    }

    private func finish(_ error: NFCError) {
        onEnd?(error)
        close(error)
    }

    private func close(_ error: NFCError?) {
        onCard = nil
        onEnd = nil
        if let error {
            session?.invalidate(errorMessage: error.sheetMessage)
        } else {
            session?.invalidate()
        }
        session = nil
    }
}

extension NfcCardReader: NFCTagReaderSessionDelegate {
    func tagReaderSessionDidBecomeActive(_: NFCTagReaderSession) {}

    func tagReaderSession(_: NFCTagReaderSession, didInvalidateWithError error: Error) {
        onEnd?(NFCError(sessionError: error))
        close(nil)
    }

    func tagReaderSession(_ session: NFCTagReaderSession, didDetect tags: [NFCTag]) {
        guard let onCard else { return }
        guard let tag = tags.first, case let .iso7816(card) = tag else {
            finish(.notDnie)
            return
        }
        self.onCard = nil
        session.alertMessage = "DNIe encontrado, no lo muevas."
        session.connect(to: tag) { [self] error in
            queue.async { [self] in
                guard error == nil else {
                    finish(.connectionLost)
                    return
                }
                onCard(card)
            }
        }
    }
}
