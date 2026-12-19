import XCTest
@testable import felectronic_dnie_ios

final class CardOperationsTests: XCTestCase {
    private let operations = CardOperations()
    private let reader = FakeCardReader()
    private var results: [Result<String, NFCError>] = []

    private func read(
        _ reader: FakeCardReader,
        timeout: TimeInterval = 10,
        work: @escaping (String) throws -> String = { "read \($0)" }
    ) {
        operations.run(
            on: reader,
            timeout: timeout,
            completion: { self.results.append($0) },
            work: work
        )
    }

    /// Lets every queued reply arrive, late ones included.
    private func settle() {
        let settled = expectation(description: "settled")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { settled.fulfill() }
        wait(for: [settled], timeout: 2)
    }

    func testAnswersWithWhatTheWorkRead() {
        read(reader)
        reader.present("dnie")
        settle()
        XCTAssertEqual(results, [.success("read dnie")])
        XCTAssertEqual(reader.log, ["begin", "end ok"])
    }

    func testAFailureOfTheCardReachesTheCaller() {
        read(reader) { _ in throw NFCError.badPin(retries: 2) }
        reader.present("dnie")
        settle()
        XCTAssertEqual(results, [.failure(.badPin(retries: 2))])
        XCTAssertEqual(reader.log.last, "end DSDNIeWrongPINException")
    }

    func testDismissingTheSheetAnswersOnce() {
        read(reader)
        reader.lose(.cancelled)
        reader.lose(.connectionLost)
        settle()
        XCTAssertEqual(results, [.failure(.cancelled)])
    }

    func testCancellingAnswersWhileTheCardIsBusy() {
        let release = DispatchSemaphore(value: 0)
        read(reader) { _ in
            release.wait()
            return "late"
        }
        reader.present("dnie")
        operations.cancel()
        settle()
        XCTAssertEqual(results, [.failure(.cancelled)])
        release.signal()
        settle()
        XCTAssertEqual(results.count, 1)
    }

    func testANewOperationEndsTheLastOne() {
        read(reader)
        let second = FakeCardReader()
        read(second)
        second.present("dnie")
        settle()
        XCTAssertEqual(results, [.failure(.cancelled), .success("read dnie")])
    }

    func testTheTimeoutKeepsToTheSameBoundsAsAndroid() {
        read(reader, timeout: 1)
        XCTAssertEqual(reader.timeout, 3)
        read(reader, timeout: 300)
        XCTAssertEqual(reader.timeout, 30)
    }
}
