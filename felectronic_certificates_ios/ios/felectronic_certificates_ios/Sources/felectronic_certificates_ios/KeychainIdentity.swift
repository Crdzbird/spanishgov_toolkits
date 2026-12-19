import Foundation
import Security

/// A certificate with its private key, as the Keychain holds them.
struct KeychainIdentity {
    let reference: SecIdentity
    let certificate: SecCertificate
    let label: String?

    init?(_ reference: SecIdentity, label: String? = nil) {
        var certificate: SecCertificate?
        guard SecIdentityCopyCertificate(reference, &certificate) == errSecSuccess,
              let certificate
        else { return nil }
        self.reference = reference
        self.certificate = certificate
        self.label = label
    }

    var serialNumber: String { CertificateSerial.of(certificate) }

    var encoded: Data { SecCertificateCopyData(certificate) as Data }

    var privateKey: SecKey? {
        var key: SecKey?
        SecIdentityCopyPrivateKey(reference, &key)
        return key
    }

    /// The certificate chain, leaf first, or empty if none can be built.
    ///
    /// iOS only fills in the intermediates by evaluating trust, which is slow
    /// and may use the network, so ask for it once and not for a lookup. The
    /// verdict is ignored: an expired certificate still has a chain.
    func copyChain() -> [Data] {
        var trust: SecTrust?
        let policy = SecPolicyCreateBasicX509()
        guard SecTrustCreateWithCertificates(certificate, policy, &trust) == errSecSuccess,
              let trust
        else { return [] }
        _ = SecTrustEvaluateWithError(trust, nil)
        return Self.certificates(in: trust).map { SecCertificateCopyData($0) as Data }
    }

    /// Signs `data` with the private key.
    func sign(_ data: Data, _ algorithm: SecKeyAlgorithm) throws -> Data {
        guard let privateKey else {
            throw CertificateFailure.signingFailed(reason: "The private key is not available")
        }
        var error: Unmanaged<CFError>?
        guard let signature = SecKeyCreateSignature(
            privateKey, algorithm, data as CFData, &error
        ) else {
            let reason = error?.takeRetainedValue().localizedDescription
            throw CertificateFailure.signingFailed(reason: reason ?? "Signing failed")
        }
        return signature as Data
    }

    private static func certificates(in trust: SecTrust) -> [SecCertificate] {
        guard #available(iOS 15.0, *) else {
            return (0 ..< SecTrustGetCertificateCount(trust)).compactMap {
                SecTrustGetCertificateAtIndex(trust, $0)
            }
        }
        return SecTrustCopyCertificateChain(trust) as? [SecCertificate] ?? []
    }
}
