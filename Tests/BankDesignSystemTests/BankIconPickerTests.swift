import SwiftUI
import XCTest
@testable import BankDesignSystem

@MainActor
final class BankIconPickerTests: XCTestCase {
    func testIconsAreLargeEnoughToTouch() {
        XCTAssertGreaterThanOrEqual(height(1, .xSmall), 44)
    }

    /// Em um iPhone pequeno, cabem cinco por linha dentro de um card. Os 22 são só uma amostra com várias linhas.
    func testIconsWrapInsteadOfLeavingTheCard() {
        XCTAssertEqual(height(5, .large), 44, accuracy: 0.5)
        XCTAssertEqual(height(22, .large), 5 * 44 + 4 * Spacing.small, accuracy: 0.5)
    }

    func testIconsGrowWithTheText() {
        XCTAssertGreaterThan(height(1, .accessibility5), height(1, .large))
    }

    private func height(_ count: Int, _ size: DynamicTypeSize) -> CGFloat {
        let picker = BankIconPicker(
            "Ícone",
            selection: .constant(0),
            options: (0..<count).map { BankPickerOption($0, "Desenho \($0)") }
        ) { _ in .gifts }
            .environment(\.dynamicTypeSize, size)
        // iPhone SE: 375 pt, menos a margem da tela e a do card.
        return UIHostingController(rootView: picker).sizeThatFits(in: CGSize(width: 303, height: 2000)).height
    }
}
