import CoreNFC
import Flutter
#if SWIFT_PACKAGE
    import felectronic_dnie_jmulticard
#endif

/// The operations on a DNIe already held to the phone. All of them block.
final class DnieCard {
    private static let applicationData = "E1F35E11"
    private let tag: NFCISO7816Tag

    init(_ tag: NFCISO7816Tag) {
        self.tag = tag
    }

    /// Signs `data` on the phone: raw PKCS#1 v1.5, SHA-512 with RSA.
    func sign(_ data: Data, _ credentials: CardCredentials) throws -> DnieSignedDataMessage {
        try open(credentials) { dnie in
            guard let certificate = Self.certificate(of: dnie, credentials),
                  let signature = dnie.sign(
                      data,
                      algorithm: "SHA512withRSA",
                      alias: credentials.certificateAlias
                  )
            else { return nil }
            return DnieSignedDataMessage(
                signedData: FlutterStandardTypedData(bytes: signature),
                signedDataBase64: signature.base64EncodedString(),
                certificate: certificate
            )
        }
    }

    /// Reads the certificate, with no signature in the answer.
    func readCertificate(_ credentials: CardCredentials) throws -> DnieSignedDataMessage {
        try open(credentials) { dnie in
            Self.certificate(of: dnie, credentials).map {
                DnieSignedDataMessage(
                    signedData: FlutterStandardTypedData(bytes: Data()),
                    signedDataBase64: "",
                    certificate: $0
                )
            }
        }
    }

    /// Presents the PIN to the card. A wrong one uses up an attempt.
    ///
    /// Reading a certificate over NFC needs the CAN alone, so only opening
    /// the secure channel, as signing does, makes the card check the PIN.
    func verifyPin(_ credentials: CardCredentials) throws {
        try open(credentials) { $0.openSecureChannel() }
    }

    /// Says whether this is a DNIe, which needs neither CAN nor PIN.
    func probe() -> DnieCardProbeMessage {
        let atrHex = (tag.historicalBytes ?? tag.applicationData ?? Data()).hex
        return DnieCardProbeMessage(
            isValidDnie: atrHex.contains(Self.applicationData),
            atrHex: atrHex,
            tagId: tag.identifier.hex
        )
    }

    /// Opens the card and runs `body`, whose `nil` means it has no such
    /// certificate.
    private func open<Value>(
        _ credentials: CardCredentials,
        _ body: (JmulticardDnie) -> Value?
    ) throws -> Value {
        var value: Value?
        var error: NSError?
        _ = DNIeExceptionCatcher.`try`({ [tag] in
            value = JmulticardDnie.open(
                withCan: credentials.can,
                pin: credentials.pin,
                transceiver: { tag.transceive($0) }
            ).flatMap(body)
        }, error: &error)
        if let error { throw NFCError(cardError: error) }
        guard let value else { throw NFCError.underAge }
        return value
    }

    /// The certificate as standard Base64 DER.
    private static func certificate(
        of dnie: JmulticardDnie,
        _ credentials: CardCredentials
    ) -> String? {
        dnie.certificate(withAlias: credentials.certificateAlias)?.base64EncodedString()
    }
}

private extension Data {
    var hex: String { map { String(format: "%02X", $0) }.joined() }
}
