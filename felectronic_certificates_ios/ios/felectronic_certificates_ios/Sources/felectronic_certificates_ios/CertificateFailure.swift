import Foundation
import Security

/// Why an operation on the Keychain failed.
enum CertificateFailure: Error, Equatable {
    case incorrectPassword
    case alreadyExists
    case notFound
    case noDefault
    case importFailed(OSStatus)
    case storeFailed(OSStatus)
    case deleteFailed(OSStatus)
    case signingFailed(reason: String)

    /// The code Dart maps to a `CertificateError`, shared with Android.
    var code: String {
        switch self {
        case .incorrectPassword: return "IncorrectPassword"
        case .alreadyExists: return "CertificateInKeyChain"
        case .notFound: return "CertificateNotFound"
        case .noDefault: return "NotSelectedCertificate"
        case .signingFailed: return "SigningError"
        case .importFailed, .storeFailed, .deleteFailed: return "UnknownError"
        }
    }

    /// What went wrong, with nothing about the certificate or its password,
    /// since the app may log it.
    var message: String {
        switch self {
        case .incorrectPassword: return "Incorrect PKCS#12 password"
        case .alreadyExists: return "Certificate already present in the Keychain"
        case .notFound: return "Certificate not found in the Keychain"
        case .noDefault: return "No default certificate is set"
        case let .importFailed(status): return "Failed to import PKCS#12 (OSStatus \(status))"
        case let .storeFailed(status): return "Failed to store identity (OSStatus \(status))"
        case let .deleteFailed(status): return "Failed to delete identity (OSStatus \(status))"
        case let .signingFailed(reason): return reason
        }
    }
}
