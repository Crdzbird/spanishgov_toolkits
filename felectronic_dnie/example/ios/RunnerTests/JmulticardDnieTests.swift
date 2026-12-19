import felectronic_dnie_jmulticard
import XCTest
@testable import felectronic_dnie_ios

/// Talks to a card that answers from a script, as far as one can without the
/// keys of a real DNIe.
final class JmulticardDnieTests: XCTestCase {
    private static let ok = Data([0x90, 0x00])
    private var commands: [String] = []

    private func open(answers: [Data]) -> NFCError? {
        var answers = answers
        var error: NSError?
        _ = DNIeExceptionCatcher.`try`({
            _ = JmulticardDnie.open(withCan: "123456", pin: "password1") { command in
                self.commands.append(command.map { String(format: "%02X", $0) }.joined())
                return answers.isEmpty ? nil : answers.removeFirst()
            }
        }, error: &error)
        return error.map { NFCError(cardError: $0) }
    }

    func testACardThatIsGoneIsALostConnection() {
        XCTAssertEqual(open(answers: []), .connectionLost)
        XCTAssertEqual(commands, ["0022C1A412800A04007F0007020204020283010284010D"])
    }

    /// The third command carries a key made with the whole crypto stack, the
    /// Java runtime included.
    func testOpensTheChannelWithTheCan() {
        XCTAssertNotNil(open(answers: [Self.ok, Self.ok, Self.ok]))
        XCTAssertEqual(commands.count, 3)
        XCTAssertEqual(commands[1], "10860000027C00")
        XCTAssertTrue(commands[2].hasPrefix("10860000457C43814104"))
    }

    func testNamesTheTwoCertificates() {
        XCTAssertEqual(JmulticardDnie.authenticationAlias, "CertAutenticacion")
        XCTAssertEqual(JmulticardDnie.signatureAlias, "CertFirmaDigital")
    }
}
