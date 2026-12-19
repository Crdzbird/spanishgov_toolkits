#if SWIFT_PACKAGE
    import felectronic_dnie_jmulticard
#endif

/// What opens a DNIe, and which of its two certificates to use.
struct CardCredentials {
    let can: String
    let pin: String
    let certificateAlias: String

    init(can: String, pin: String, certificateType: String) {
        self.can = can
        self.pin = pin
        certificateAlias = certificateType == "AUTH"
            ? JmulticardDnie.authenticationAlias
            : JmulticardDnie.signatureAlias
    }
}
