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

    func sign(
        data: FlutterStandardTypedData,
        can: String,
        pin: String,
        timeout: Int64,
        certificateType: String,
        completion: @escaping (Result<DnieSignedDataMessage, Error>) -> Void
    ) {
        onCard(timeout, completion) {
            try $0.sign(
                data.data,
                CardCredentials(can: can, pin: pin, certificateType: certificateType)
            )
        }
    }

    /// CAdES through the three-phase protocol is Android only. `sign` gives
    /// the raw PKCS#1 signature here.
    func signCades(
        data _: FlutterStandardTypedData,
        can _: String,
        pin _: String,
        timeout _: Int64,
        certificateType _: String,
        completion: @escaping (Result<DnieSignedDataMessage, Error>) -> Void
    ) {
        completion(.failure(PigeonError(
            code: "DSUnsupportedException",
            message: "signCades is only available on Android. Use sign for a raw PKCS#1 signature.",
            details: nil
        )))
    }

    func readCertificate(
        can: String,
        pin: String,
        timeout: Int64,
        certificateType: String,
        completion: @escaping (Result<DnieSignedDataMessage, Error>) -> Void
    ) {
        onCard(timeout, completion) {
            try $0.readCertificate(
                CardCredentials(can: can, pin: pin, certificateType: certificateType)
            )
        }
    }

    func verifyPin(
        can: String,
        pin: String,
        timeout: Int64,
        certificateType: String,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        onCard(timeout, completion) {
            try $0.verifyPin(
                CardCredentials(can: can, pin: pin, certificateType: certificateType)
            )
        }
    }

    func probeCard(
        timeout: Int64,
        completion: @escaping (Result<DnieCardProbeMessage, Error>) -> Void
    ) {
        onCard(timeout, completion) { $0.probe() }
    }

    func stopSign(completion: @escaping (Result<Void, Error>) -> Void) {
        operations.cancel()
        completion(.success(()))
    }

    func checkNfcAvailability(
        completion: @escaping (Result<DnieNfcStatusMessage, Error>) -> Void
    ) {
        let isAvailable = NFCTagReaderSession.readingAvailable
        completion(.success(
            DnieNfcStatusMessage(isAvailable: isAvailable, isEnabled: isAvailable)
        ))
    }

    /// Waits for a card, runs `work` on it and answers `completion` once.
    private func onCard<Value>(
        _ timeout: Int64,
        _ completion: @escaping (Result<Value, Error>) -> Void,
        work: @escaping (DnieCard) throws -> Value
    ) {
        operations.run(
            on: NfcCardReader(),
            timeout: TimeInterval(timeout),
            completion: { result in
                completion(result.mapError {
                    PigeonError(code: $0.dartCode, message: $0.dartMessage, details: nil)
                })
            },
            work: { try work(DnieCard($0)) }
        )
    }
}
