import CoreNFC
import felectronic_dnie_jmulticard
import XCTest
@testable import felectronic_dnie_ios

final class NFCErrorTests: XCTestCase {
    private func thrown(_ exception: NSException) -> NFCError {
        var error: NSError?
        _ = DNIeExceptionCatcher.`try`({ exception.raise() }, error: &error)
        return error.map { NFCError(cardError: $0) } ?? .unknown("nothing thrown")
    }

    func testAWrongPinKeepsTheAttemptsLeft() {
        let error = thrown(javaException("EsGobJmulticardCardBadPinException", 2))
        XCTAssertEqual(error, .badPin(retries: 2))
        XCTAssertEqual(error.dartMessage, "DNIe wrong PIN. Retries remaining: 2")
    }

    func testALockedPinIsNotAnUnknownError() {
        XCTAssertEqual(thrown(javaException("EsGobJmulticardCardAuthenticationModeLockedException")), .pinLocked)
    }

    func testAnExceptionWithNoMeaningIsALostConnection() {
        let exception = NSException(name: .genericException, reason: "any")
        XCTAssertEqual(thrown(exception), .connectionLost)
    }

    func testEveryWayCoreNfcEndsASessionIsReported() {
        let expected: [(NFCReaderError.Code, NFCError)] = [
            (.readerSessionInvalidationErrorUserCanceled, .cancelled),
            (.readerSessionInvalidationErrorSessionTimeout, .readTimeOut),
            (.readerSessionInvalidationErrorSessionTerminatedUnexpectedly, .connectionLost),
            (.readerSessionInvalidationErrorSystemIsBusy, .connectionLost),
            (.readerErrorSecurityViolation, .notAvailable),
        ]
        for (code, error) in expected {
            XCTAssertEqual(NFCError(sessionError: NFCReaderError(code)), error)
        }
    }
}
