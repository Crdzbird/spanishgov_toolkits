import Foundation
import Security

/// The serial number as every platform writes it: lowercase hex, with no sign
/// padding and no leading zeros.
///
/// It is how a certificate is looked up, so it has to match
/// `CertificateSerial.canonical` in Dart and Kotlin.
enum CertificateSerial {
    private static let separators: Set<Character> = [" ", "\t", ":", "_", "-"]

    /// `serial` in canonical form: `"0"` for zero, `""` for nothing.
    static func canonical(_ serial: String) -> String {
        var hex = serial.lowercased().filter { !separators.contains($0) }
        if hex.hasPrefix("0x") { hex.removeFirst(2) }
        guard !hex.isEmpty else { return "" }
        let significant = hex.drop { $0 == "0" }
        return significant.isEmpty ? "0" : String(significant)
    }

    /// The canonical serial number of `certificate`.
    static func of(_ certificate: SecCertificate) -> String {
        let bytes = SecCertificateCopySerialNumberData(certificate, nil) as Data? ?? Data()
        return canonical(bytes.map { String(format: "%02x", $0) }.joined())
    }
}
