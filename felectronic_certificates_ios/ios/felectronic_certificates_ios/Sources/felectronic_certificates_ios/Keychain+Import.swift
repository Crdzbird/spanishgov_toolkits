import Foundation
import Security

extension Keychain {
    /// Imports a PKCS#12 file.
    ///
    /// `SecPKCS12Import` already adds the identity on iOS, so whether it was
    /// there before has to be known beforehand. A `nil` password means the file
    /// has none, which is not the same as an empty one.
    func importPKCS12(_ file: Data, password: String?, label: String?) throws {
        let existing = Set(identities().map(\.serialNumber))
        let imported = try Self.read(file, password: password)
        let serialNumber = imported.serialNumber
        guard !existing.contains(serialNumber) else { throw CertificateFailure.alreadyExists }
        if (try? identity(serialNumber: serialNumber)) == nil { try add(imported) }
        protect(imported, label: label)
        guard (try? identity(serialNumber: serialNumber)) != nil else {
            throw CertificateFailure.storeFailed(errSecItemNotFound)
        }
    }

    private static func read(_ file: Data, password: String?) throws -> KeychainIdentity {
        let options = password.map { [kSecImportExportPassphrase: $0] } ?? [:]
        var items: CFArray?
        let status = SecPKCS12Import(file as CFData, options as CFDictionary, &items)
        guard status != errSecAuthFailed else { throw CertificateFailure.incorrectPassword }
        guard status == errSecSuccess,
              let reference = (items as? [[CFString: Any]])?.first?[kSecImportItemIdentity],
              // swiftlint:disable:next force_cast
              let identity = KeychainIdentity(reference as! SecIdentity)
        else { throw CertificateFailure.importFailed(status) }
        return identity
    }
}
