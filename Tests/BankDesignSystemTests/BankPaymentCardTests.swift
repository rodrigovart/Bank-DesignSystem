import SwiftUI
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

    func testKeepsTheProportionUntilTheTextNeedsMoreRoom() {
        XCTAssertEqual(height(.large), 300 / 1.586, accuracy: 1)
        XCTAssertGreaterThan(height(.accessibility5), 250)
    }

    private func height(_ size: DynamicTypeSize) -> CGFloat {
        let view = card(digits: "1234", isBlocked: true).environment(\.dynamicTypeSize, size)
        return UIHostingController(rootView: view).sizeThatFits(in: CGSize(width: 300, height: 1000)).height
    }

    private func card(digits: String, isBlocked: Bool = false) -> BankPaymentCard {
        BankPaymentCard(brand: "Bank", kind: "Físico", lastDigits: digits, holderName: "Ana Souza", isBlocked: isBlocked)
    }
}
