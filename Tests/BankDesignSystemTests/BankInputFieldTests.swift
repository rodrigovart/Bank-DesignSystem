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

    /// Os dois campos aparecem juntos em um formulário.
    func testTheCodeFieldHasTheSameHeight() {
        for size in DynamicTypeSize.allCases {
            for code in ["", "ABCD2345EFGH"] {
                let field = BankCodeField("Código", code: .constant(code), length: 12).environment(\.dynamicTypeSize, size)
                let height = UIHostingController(rootView: field).sizeThatFits(in: CGSize(width: 320, height: 1000)).height
                XCTAssertEqual(height, self.height(code, size), accuracy: 2, "\(size)")
            }
        }
    }

    private func height(_ text: String, _ size: DynamicTypeSize) -> CGFloat {
        let field = BankInputField("Nome", text: .constant(text)).environment(\.dynamicTypeSize, size)
        return UIHostingController(rootView: field).sizeThatFits(in: CGSize(width: 320, height: 1000)).height
    }
}
