import SwiftUI
import XCTest
@testable import BankDesignSystem

@MainActor
final class ListRowTests: XCTestCase {
    /// Na tela mais estreita, de 320 pt, um card deixa 256 pt para a linha toda.
    func testValueIsNotCutWithTheLargestText() throws {
        let value = try width(Text("+ R$ 1.234.567,89").font(.subheadline.weight(.semibold)).monospacedDigit())
        let badge = try width(IconBadge(.tag).dynamicTypeSize(...DynamicTypeSize.xxxLarge))
        let available = 256 - badge - Spacing.medium
        XCTAssertLessThanOrEqual(value * TextRole.minimumAmountScale, available, "Valor: \(value), ícone: \(badge)")
    }

    private func width(_ view: some View) throws -> CGFloat {
        let content = view.fixedSize().environment(\.dynamicTypeSize, .accessibility5)
        return try XCTUnwrap(ImageRenderer(content: content).uiImage).size.width
    }
}
