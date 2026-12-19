import Flutter
import Foundation
import Security

/// Answers the Pigeon API with the identities in the Keychain.
///
/// None of these run on the main thread: the Keychain blocks, and building a
/// certificate chain can use the network.
public final class FelectronicCertificatesPlugin: NSObject, FlutterPlugin, FelectronicCertificatesHostApi {
    private static let defaultSerialKey = "felectronic_certificates_default_serial"
    private let keychain = Keychain()

    private var defaultSerial: String? {
        get { UserDefaults.standard.string(forKey: Self.defaultSerialKey) }
        set { UserDefaults.standard.set(newValue, forKey: Self.defaultSerialKey) }
    }

    public static func register(with registrar: FlutterPluginRegistrar) {
        FelectronicCertificatesHostApiSetup.setUp(
            binaryMessenger: registrar.messenger(),
            api: FelectronicCertificatesPlugin()
        )
    }

    func getAllCertificates() async throws -> [DeviceCertificateMessage?] {
        keychain.identities().map(\.message)
    }

    func getDefaultCertificate() async throws -> DeviceCertificateMessage? {
        guard let defaultSerial else { return nil }
        return try? keychain.identity(serialNumber: defaultSerial).message
    }

    /// iOS has no certificate picker, so this takes the first one. The Dart
    /// side offers `showCertificatePicker` to let the user choose.
    func selectDefaultCertificate() async throws -> DeviceCertificateMessage? {
        guard let first = keychain.identities().first else { return nil }
        defaultSerial = first.serialNumber
        return first.message
    }

    func setDefaultCertificateBySerialNumber(serialNumber: String) async throws {
        try reporting { defaultSerial = try keychain.identity(serialNumber: serialNumber).serialNumber }
    }

    func clearDefaultCertificate() async throws {
        defaultSerial = nil
    }

    func signWithDefaultCertificate(
        data: FlutterStandardTypedData,
        algorithm: CertSignAlgorithmMessage
    ) async throws -> FlutterStandardTypedData {
        try await signWithCertificate(
            serialNumber: reporting(requireDefault),
            data: data,
            algorithm: algorithm
        )
    }

    func signWithCertificate(
        serialNumber: String,
        data: FlutterStandardTypedData,
        algorithm: CertSignAlgorithmMessage
    ) async throws -> FlutterStandardTypedData {
        try reporting {
            let identity = try keychain.identity(serialNumber: serialNumber)
            return try FlutterStandardTypedData(
                bytes: identity.sign(data.data, algorithm.secKeyAlgorithm)
            )
        }
    }

    func importCertificate(
        pkcs12Data: FlutterStandardTypedData,
        password: String?,
        alias: String?
    ) async throws {
        try reporting {
            try keychain.importPKCS12(pkcs12Data.data, password: password, label: alias)
        }
    }

    func deleteDefaultCertificate() async throws {
        try await deleteCertificateBySerialNumber(serialNumber: reporting(requireDefault))
    }

    func deleteCertificateBySerialNumber(serialNumber: String) async throws {
        try reporting { try keychain.delete(keychain.identity(serialNumber: serialNumber)) }
        guard let defaultSerial,
              CertificateSerial.canonical(defaultSerial) == CertificateSerial.canonical(serialNumber)
        else { return }
        self.defaultSerial = nil
    }

    private func requireDefault() throws -> String {
        guard let defaultSerial else { throw CertificateFailure.noDefault }
        return defaultSerial
    }

    /// Gives a `CertificateFailure` the code Dart knows it by.
    private func reporting<Value>(_ action: () throws -> Value) throws -> Value {
        do {
            return try action()
        } catch let failure as CertificateFailure {
            throw PigeonError(code: failure.code, message: failure.message, details: nil)
        }
    }
}

private extension KeychainIdentity {
    /// Only what the Keychain alone knows. Dart decodes the rest from `encoded`.
    var message: DeviceCertificateMessage {
        let chain = copyChain()
        return DeviceCertificateMessage(
            serialNumber: serialNumber,
            alias: label,
            encoded: FlutterStandardTypedData(bytes: encoded),
            chain: chain.isEmpty ? nil : chain.map { FlutterStandardTypedData(bytes: $0) }
        )
    }
}
