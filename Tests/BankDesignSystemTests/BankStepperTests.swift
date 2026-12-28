import XCTest
@testable import BankDesignSystem

@MainActor
final class BankStepperTests: XCTestCase {
    func testStaysInsideTheRange() {
        XCTAssertEqual(BankStepper.value(12, movedBy: 6, in: 6...48), 18)
        XCTAssertEqual(BankStepper.value(48, movedBy: 6, in: 6...48), 48)
        XCTAssertEqual(BankStepper.value(6, movedBy: -6, in: 6...48), 6)
        XCTAssertEqual(BankStepper.value(46, movedBy: 6, in: 6...48), 48)
    }
}
