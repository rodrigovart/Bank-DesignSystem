import XCTest
@testable import BankDesignSystem

@MainActor
final class BankProgressBarTests: XCTestCase {
    func testFractionStaysBetweenEmptyAndFull() {
        XCTAssertEqual(BankProgressBar("Limite", fraction: -0.5).fraction, 0)
        XCTAssertEqual(BankProgressBar("Limite", fraction: 1.2).fraction, 1)
        XCTAssertEqual(BankProgressBar("Limite", fraction: .infinity).fraction, 1)
        XCTAssertEqual(BankProgressBar("Limite", fraction: .nan).fraction, 0)
    }

    func testVoiceOverReadsThePercentage() {
        XCTAssertEqual(BankProgressBar("Limite", fraction: 0.426).spokenValue, "43%")
    }
}
