import Foundation
import Security

/// The identities in the app's Keychain.
struct Keychain {
    /// Every identity the app can use.
    func identities() -> [KeychainIdentity] {
        var result: CFTypeRef?
        let status = SecItemCopyMatching(query([
            kSecClass: kSecClassIdentity,
            kSecMatchLimit: kSecMatchLimitAll,
            kSecReturnRef: true,
            kSecReturnAttributes: true,
        ]), &result)
        guard status == errSecSuccess, let items = result as? [[CFString: Any]] else { return [] }
        return items.compactMap { item in
            guard let reference = item[kSecValueRef] else { return nil }
            // swiftlint:disable:next force_cast
            return KeychainIdentity(reference as! SecIdentity, label: item[kSecAttrLabel] as? String)
        }
    }

    /// The identity with `serialNumber`, in any spelling.
    func identity(serialNumber: String) throws -> KeychainIdentity {
        let wanted = CertificateSerial.canonical(serialNumber)
        guard let found = identities().first(where: { $0.serialNumber == wanted }) else {
            throw CertificateFailure.notFound
        }
        return found
    }

    /// Adds `identity`, unless it is already there.
    func add(_ identity: KeychainIdentity) throws {
        let status = SecItemAdd(query([kSecValueRef: identity.reference]), nil)
        guard status == errSecSuccess || status == errSecDuplicateItem else {
            throw CertificateFailure.storeFailed(status)
        }
    }

    /// Deletes `identity` and its certificate, and nothing else.
    ///
    /// The certificate may go with the identity, so a second delete that finds
    /// nothing is fine.
    func delete(_ identity: KeychainIdentity) throws {
        let status = SecItemDelete(query([
            kSecClass: kSecClassIdentity,
            kSecValueRef: identity.reference,
        ]))
        guard status == errSecSuccess else { throw CertificateFailure.deleteFailed(status) }
        SecItemDelete(query([
            kSecClass: kSecClassCertificate,
            kSecValueRef: identity.certificate,
        ]))
    }

    /// Keeps the private key on this device, and labels the certificate.
    ///
    /// An import stores the key with a class that a backup can carry to another
    /// device. It stays usable after the first unlock, so that the app can sign
    /// in the background. Neither change is worth failing an import for.
    func protect(_ identity: KeychainIdentity, label: String?) {
        if let key = identity.privateKey {
            SecItemUpdate(
                query([kSecClass: kSecClassKey, kSecValueRef: key]),
                [kSecAttrAccessible: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly] as CFDictionary
            )
        }
        guard let label, !label.isEmpty else { return }
        SecItemUpdate(
            query([kSecClass: kSecClassCertificate, kSecValueRef: identity.certificate]),
            [kSecAttrLabel: label] as CFDictionary
        )
    }

    private func query(_ attributes: [CFString: Any]) -> CFDictionary {
        var attributes = attributes
        if let group = Self.accessGroup { attributes[kSecAttrAccessGroup] = group }
        return attributes as CFDictionary
    }

    /// The app's own access group, read once. Simulators have none.
    private static let accessGroup: String? = {
        #if targetEnvironment(simulator)
            return nil
        #else
            let query = [
                kSecClass: kSecClassGenericPassword,
                kSecAttrAccount: "bundleSeedID",
                kSecAttrService: "",
                kSecReturnAttributes: true,
            ] as [CFString: Any] as CFDictionary
            var result: CFTypeRef?
            if SecItemCopyMatching(query, &result) == errSecItemNotFound {
                SecItemAdd(query, &result)
            }
            return (result as? [CFString: Any])?[kSecAttrAccessGroup] as? String
        #endif
    }()
}
