import SwiftUI
import XCTest
@testable import BankDesignSystem

@MainActor
final class BankInputFieldTests: XCTestCase {
    /// Quando a pessoa digita, o nome sobe. Se o campo crescesse, o que vem abaixo pularia na tela.
    func testHeightIsTheSameEmptyAndFilledInEveryTextSize() {
        for size in DynamicTypeSize.allCases {
            XCTAssertEqual(height("", size), height("Ana", size), accuracy: 0.5, "\(size)")
        }
    }

    private func height(_ text: String, _ size: DynamicTypeSize) -> CGFloat {
        let field = BankInputField("Nome", text: .constant(text)).environment(\.dynamicTypeSize, size)
        return UIHostingController(rootView: field).sizeThatFits(in: CGSize(width: 320, height: 1000)).height
    }
}
