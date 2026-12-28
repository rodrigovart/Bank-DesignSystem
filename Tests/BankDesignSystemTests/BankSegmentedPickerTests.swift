import SwiftUI
import XCTest
@testable import BankDesignSystem

@MainActor
final class BankSegmentedPickerTests: XCTestCase {
    func testShortNamesStaySideBySide() {
        XCTAssertLessThan(height(["Todas", "Entradas", "Saídas"], .large), 60)
    }

    /// Lado a lado, o nome mais longo seria cortado.
    func testOptionsStackWhenTheLongestNameDoesNotFit() {
        XCTAssertGreaterThan(height(["Todas", "Transferências", "Pix"], .xxxLarge), 130)
        XCTAssertGreaterThan(height(["Todas", "Entradas", "Saídas"], .accessibility5), 130)
    }

    private func height(_ names: [String], _ size: DynamicTypeSize) -> CGFloat {
        let picker = BankSegmentedPicker("Tipo", selection: .constant(names[0]), options: names.map { BankPickerOption($0, $0) })
            .environment(\.dynamicTypeSize, size)
        return UIHostingController(rootView: picker).sizeThatFits(in: CGSize(width: 320, height: 1000)).height
    }
}
