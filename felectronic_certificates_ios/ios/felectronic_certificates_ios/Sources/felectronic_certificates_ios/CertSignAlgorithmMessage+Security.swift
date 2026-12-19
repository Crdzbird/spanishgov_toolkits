import Security

extension CertSignAlgorithmMessage {
    /// The Security framework algorithm.
    ///
    /// There is no `default`, so a new algorithm in the Pigeon schema does not
    /// compile until it is given one.
    var secKeyAlgorithm: SecKeyAlgorithm {
        switch self {
        case .sha256rsa: return .rsaSignatureMessagePKCS1v15SHA256
        case .sha384rsa: return .rsaSignatureMessagePKCS1v15SHA384
        case .sha512rsa: return .rsaSignatureMessagePKCS1v15SHA512
        case .sha256ec: return .ecdsaSignatureMessageX962SHA256
        case .sha384ec: return .ecdsaSignatureMessageX962SHA384
        case .sha512ec: return .ecdsaSignatureMessageX962SHA512
        }
    }
}
