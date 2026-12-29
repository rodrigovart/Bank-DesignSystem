import SwiftUI
import XCTest
@testable import BankDesignSystem

@MainActor
final class BankIconChipPickerTests: XCTestCase {
    /// iPhone SE: 375 pt, menos a margem da tela e a do card.
    private let width: CGFloat = 303

    func testChipsAreLargeEnoughToTouch() {
        let size = size(["Eu"], .xSmall)
        XCTAssertGreaterThanOrEqual(size.height, 44)
        XCTAssertGreaterThanOrEqual(size.width, 44)
    }

    func testChipsWrapInsteadOfLeavingTheCard() {
        let one = size(["Mercado"], .large)
        let many = size(Array(repeating: "Mercado", count: 10), .large)
        let perRow = floor((width + Spacing.small) / (one.width + Spacing.small))
        let rows = (10 / perRow).rounded(.up)
        XCTAssertGreaterThan(perRow, 1)
        XCTAssertEqual(many.height, rows * one.height + (rows - 1) * Spacing.small, accuracy: 0.5)
        XCTAssertLessThanOrEqual(many.width, width)
    }

    func testALongNameBreaksInsideTheChip() {
        let long = size(["Um nome de categoria com quarenta letras!"], .accessibility5)
        XCTAssertLessThanOrEqual(long.width, width)
        XCTAssertGreaterThan(long.height, size(["Eu"], .accessibility5).height)
    }

    private func size(_ names: [String], _ typeSize: DynamicTypeSize) -> CGSize {
        let picker = BankIconChipPicker(
            "Categoria",
            selection: .constant(0),
            options: names.indices.map { BankPickerOption($0, names[$0]) }
        ) { _ in .gifts }
            .environment(\.dynamicTypeSize, typeSize)
        return UIHostingController(rootView: picker).sizeThatFits(in: CGSize(width: width, height: 5000))
    }
}
