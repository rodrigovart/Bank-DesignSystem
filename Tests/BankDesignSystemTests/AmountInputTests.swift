import XCTest
@testable import BankDesignSystem

final class AmountInputTests: XCTestCase {
    func testDigitsAreReadAsCents() {
        XCTAssertEqual(AmountInput.amount(from: "123456"), Decimal(string: "1234.56"))
    }

    func testThousandsSeparatorDoesNotChangeTheAmount() {
        XCTAssertEqual(AmountInput.amount(from: "1.234,56"), Decimal(string: "1234.56"))
        XCTAssertEqual(AmountInput.amount(from: "R$ 1.234,56"), Decimal(string: "1234.56"))
    }

    func testEmptyOrNonNumericTextIsZero() {
        XCTAssertEqual(AmountInput.amount(from: ""), 0)
        XCTAssertEqual(AmountInput.amount(from: "abc"), 0)
    }

    func testIgnoresDigitsBeyondTheMaximum() {
        XCTAssertEqual(AmountInput.amount(from: "9999999999999"), Decimal(string: "999999999.99"))
    }

    func testTypingAndDeletingMoveCents() {
        var text = ""
        for digit in ["1", "2", "3", "4", "5", "6"] {
            text = AmountInput.text(for: AmountInput.amount(editing: text, with: digit, replacesAll: false))
        }
        XCTAssertEqual(AmountInput.amount(from: text), Decimal(string: "1234.56"))
        XCTAssertEqual(AmountInput.amount(editing: text, with: "", replacesAll: false), Decimal(string: "123.45"))
    }

    func testReplacingAllDiscardsThePreviousAmount() {
        XCTAssertEqual(AmountInput.amount(editing: "R$ 9,99", with: "1.234,56", replacesAll: true), Decimal(string: "1234.56"))
        XCTAssertEqual(AmountInput.amount(editing: "R$ 9,99", with: "", replacesAll: true), 0)
    }

    func testTextRoundTripsAndIsEmptyForZero() {
        XCTAssertEqual(AmountInput.text(for: 0), "")
        let text = AmountInput.text(for: 1234.56)
        XCTAssertEqual(AmountInput.amount(from: text), Decimal(string: "1234.56"))
    }
}
