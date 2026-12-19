import XCTest
@testable import felectronic_dnie_ios

final class NfcCardReaderTests: XCTestCase {
    /// The simulator has no NFC, so this is the real reader failing.
    func testAPhoneWithoutNfcFailsAtOnce() {
        let answered = expectation(description: "answered")
        CardOperations().run(
            on: NfcCardReader(),
            timeout: 30,
            completion: { (result: Result<String, NFCError>) in
                XCTAssertEqual(result, .failure(.notAvailable))
                answered.fulfill()
            },
            work: { _ in "unreachable" }
        )
        wait(for: [answered], timeout: 2)
    }
}
