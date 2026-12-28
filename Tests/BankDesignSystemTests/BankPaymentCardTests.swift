import XCTest
@testable import BankDesignSystem

@MainActor
final class BankPaymentCardTests: XCTestCase {
    func testNeverKeepsMoreThanTheLastFourDigits() {
        XCTAssertEqual(card(digits: "5555444433331234").lastDigits, "1234")
        XCTAssertFalse(card(digits: "5555444433331234").spokenText.contains("3333"))
    }

    func testVoiceOverSaysThatTheCardIsBlocked() {
        XCTAssertEqual(card(digits: "1234").spokenText, "Cartão Físico, final 1234")
        XCTAssertEqual(card(digits: "1234", isBlocked: true).spokenText, "Cartão Físico, final 1234, bloqueado")
    }

    private func card(digits: String, isBlocked: Bool = false) -> BankPaymentCard {
        BankPaymentCard(brand: "Bank", kind: "Físico", lastDigits: digits, holderName: "Ana Souza", isBlocked: isBlocked)
    }
}
