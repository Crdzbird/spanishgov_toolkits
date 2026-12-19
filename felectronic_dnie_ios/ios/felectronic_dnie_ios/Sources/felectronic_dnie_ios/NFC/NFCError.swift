/// Why an operation on the DNIe failed.
enum NFCError: Error, Equatable {
    case notAvailable
    case cancelled
    case readTimeOut
    case connectionLost
    case notDnie
    case badPin(retries: Int)
    case wrongCan
    case pinLocked
    case burnedCard
    case underAge
    case unknown(String)

    /// The code Dart maps to a `DnieError`, shared with Android.
    var dartCode: String {
        switch self {
        case .notAvailable: return "DSNfcUnavailableException"
        case .cancelled: return "DSCancelledException"
        case .readTimeOut: return "DSTimeoutException"
        case .connectionLost: return "DSDNIeConnectionException"
        case .notDnie: return "DSNotDNIeException"
        case .badPin: return "DSDNIeWrongPINException"
        case .wrongCan: return "DSDNIeWrongCANException"
        case .pinLocked: return "DSDNIeLockedPINException"
        case .burnedCard: return "DSDNIeDamagedException"
        case .underAge: return "DSUnderageDocumentException"
        case .unknown: return "DSUnknownException"
        }
    }

    /// The message sent to Dart, which reads the attempts left out of it.
    var dartMessage: String {
        switch self {
        case .notAvailable:
            return "NFC is not available. Check the device and the app's NFC entitlement."
        case .cancelled: return "The NFC operation was cancelled."
        case .readTimeOut: return "No DNIe was detected in time."
        case .connectionLost: return "The connection to the DNIe was lost."
        case .notDnie: return "The card is not a DNIe."
        case let .badPin(retries): return "DNIe wrong PIN. Retries remaining: \(retries)"
        case .wrongCan: return "DNIe wrong CAN."
        case .pinLocked: return "DNIe locked. Too many wrong PIN tries."
        case .burnedCard: return "The DNIe is damaged."
        case .underAge: return "The DNIe has no such certificate, as for underage holders."
        case let .unknown(reason): return reason
        }
    }

    /// What the NFC sheet tells the holder, in Spanish.
    var sheetMessage: String {
        switch self {
        case .badPin: return "El PIN no es correcto."
        case .wrongCan: return "El CAN no es correcto."
        case .pinLocked: return "El PIN del DNIe está bloqueado."
        case .notDnie: return "La tarjeta no es un DNIe."
        case .readTimeOut: return "No se ha detectado ningún DNIe."
        default: return "No se ha podido leer el DNIe."
        }
    }
}
