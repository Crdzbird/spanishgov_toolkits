import CoreNFC

extension NFCError {
    /// Why Core NFC ended a session.
    init(sessionError error: Error) {
        switch (error as? NFCReaderError)?.code {
        case .readerSessionInvalidationErrorUserCanceled:
            self = .cancelled
        case .readerSessionInvalidationErrorSessionTimeout:
            self = .readTimeOut
        case .readerErrorSecurityViolation, .readerErrorUnsupportedFeature:
            self = .notAvailable
        default:
            self = .connectionLost
        }
    }
}
