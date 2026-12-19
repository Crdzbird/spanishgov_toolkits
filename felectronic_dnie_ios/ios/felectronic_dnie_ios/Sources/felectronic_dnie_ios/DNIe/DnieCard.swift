import CoreNFC
import Flutter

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
                  let key = DNIeSwiftBridge.privateKey(
                      fromDnie: dnie,
                      alias: credentials.certificateAlias
                  ),
                  let signature = dnie.sign(
                      with: IOSByteArray(nsData: data),
                      with: "SHA512withRSA",
                      with: key
                  )?.toNSData()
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
        try open(credentials) { $0.openSecureChannelIfNotAlreadyOpened() }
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
        _ body: (EsGobJmulticardCardDnieDnie) -> Value?
    ) throws -> Value {
        var value: Value?
        var error: NSError?
        let connection = CustomApduConnection { [tag] in tag.transceive($0) }
        _ = DNIeExceptionCatcher.`try`({
            let dnie: EsGobJmulticardCardDnieDnie? = EsGobJmulticardCardDnieDnieFactory.getDnieNfc(
                with: connection,
                with: EsGobJmulticardCryptoBcCryptoHelper(),
                with: CustomDnieCallbackHandler(nsString: credentials.can, with: credentials.pin)
            )
            value = dnie.flatMap(body)
        }, error: &error)
        if let error { throw NFCError(cardError: error) }
        guard let value else { throw NFCError.underAge }
        return value
    }

    /// The certificate as standard Base64 DER.
    private static func certificate(
        of dnie: EsGobJmulticardCardDnieDnie,
        _ credentials: CardCredentials
    ) -> String? {
        let certificate = DNIeSwiftBridge.certificate(
            fromDnie: dnie,
            alias: credentials.certificateAlias
        ) as? JavaSecurityCertCertificate
        return certificate?.getEncoded()?.toNSData()?.base64EncodedString()
    }
}

private extension Data {
    var hex: String { map { String(format: "%02X", $0) }.joined() }
}
