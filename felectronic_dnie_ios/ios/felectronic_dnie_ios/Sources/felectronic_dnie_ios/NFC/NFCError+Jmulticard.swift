import Foundation
#if SWIFT_PACKAGE
    import felectronic_dnie_jmulticard
#endif

extension NFCError {
    /// What jmulticard threw, as `DNIeExceptionCatcher` reports it.
    ///
    /// jmulticard wraps the exception that matters in others, so the whole
    /// chain is searched, outermost first.
    init(cardError error: NSError) {
        let causes = error.userInfo[DNIeExceptionCausesKey] as? [String] ?? [error.domain]
        self = causes.lazy.compactMap { Self.named($0, in: error) }.first ?? .connectionLost
    }

    private static func named(_ exception: String, in error: NSError) -> NFCError? {
        switch exception {
        case "EsGobJmulticardCardBadPinException":
            return .badPin(retries: error.userInfo[DNIeExceptionRetriesKey] as? Int ?? -1)
        case "EsGobJmulticardCardIcaoInvalidCanOrMrzException":
            return .wrongCan
        case "EsGobJmulticardCardAuthenticationModeLockedException":
            return .pinLocked
        case "EsGobJmulticardCardDnieBurnedDnieCardException":
            return .burnedCard
        case "EsGobJmulticardCardInvalidCardException":
            return .notDnie
        default:
            return nil
        }
    }
}
