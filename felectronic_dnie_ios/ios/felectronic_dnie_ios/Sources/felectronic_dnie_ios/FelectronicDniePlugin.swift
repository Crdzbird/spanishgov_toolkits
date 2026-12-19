import CoreNFC
import Flutter

/// Answers the Pigeon API. The card work itself is in `DnieCard`.
public final class FelectronicDniePlugin: NSObject, FlutterPlugin, FelectronicDnieHostApi {
    private let operations = CardOperations()

    public static func register(with registrar: FlutterPluginRegistrar) {
        FelectronicDnieHostApiSetup.setUp(
            binaryMessenger: registrar.messenger(),
            api: FelectronicDniePlugin()
        )
    }

    @MainActor
    func sign(
        data: FlutterStandardTypedData,
        can: String,
        pin: String,
        timeout: Int64,
        certificateType: String
    ) async throws -> DnieSignedDataMessage {
        let credentials = CardCredentials(can: can, pin: pin, certificateType: certificateType)
        return try await onCard(timeout) { try $0.sign(data.data, credentials) }
    }

    /// CAdES through the three-phase protocol is Android only. `sign` gives
    /// the raw PKCS#1 signature here.
    func signCades(
        data _: FlutterStandardTypedData,
        can _: String,
        pin _: String,
        timeout _: Int64,
        certificateType _: String
    ) async throws -> DnieSignedDataMessage {
        throw PigeonError(
            code: "DSUnsupportedException",
            message: "signCades is only available on Android. Use sign for a raw PKCS#1 signature.",
            details: nil
        )
    }

    @MainActor
    func readCertificate(
        can: String,
        pin: String,
        timeout: Int64,
        certificateType: String
    ) async throws -> DnieSignedDataMessage {
        let credentials = CardCredentials(can: can, pin: pin, certificateType: certificateType)
        return try await onCard(timeout) { try $0.readCertificate(credentials) }
    }

    @MainActor
    func verifyPin(
        can: String,
        pin: String,
        timeout: Int64,
        certificateType: String
    ) async throws {
        let credentials = CardCredentials(can: can, pin: pin, certificateType: certificateType)
        try await onCard(timeout) { try $0.verifyPin(credentials) }
    }

    @MainActor
    func probeCard(timeout: Int64) async throws -> DnieCardProbeMessage {
        try await onCard(timeout) { $0.probe() }
    }

    @MainActor
    func stopSign() async throws {
        operations.cancel()
    }

    func checkNfcAvailability() async throws -> DnieNfcStatusMessage {
        let isAvailable = NFCTagReaderSession.readingAvailable
        return DnieNfcStatusMessage(isAvailable: isAvailable, isEnabled: isAvailable)
    }

    /// Waits for a card and runs `work` on it.
    @MainActor
    private func onCard<Value>(
        _ timeout: Int64,
        work: @escaping (DnieCard) throws -> Value
    ) async throws -> Value {
        try await withCheckedThrowingContinuation { caller in
            operations.run(
                on: NfcCardReader(),
                timeout: TimeInterval(timeout),
                completion: { result in
                    caller.resume(with: result.mapError {
                        PigeonError(code: $0.dartCode, message: $0.dartMessage, details: nil)
                    })
                },
                work: { try work(DnieCard($0)) }
            )
        }
    }
}
