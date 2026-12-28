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

    /// Empilhado, um nome que não cabe em uma linha quebra em duas, em vez de ser cortado.
    func testStackedNameWrapsInsteadOfBeingCut() {
        let short = height(["A", "B"], .accessibility5, width: 150)
        XCTAssertGreaterThan(height(["Entradas e saídas", "B"], .accessibility5, width: 150), short + 40)
    }

    private func height(_ names: [String], _ size: DynamicTypeSize, width: CGFloat = 320) -> CGFloat {
        let picker = BankSegmentedPicker("Tipo", selection: .constant(names[0]), options: names.map { BankPickerOption($0, $0) })
            .environment(\.dynamicTypeSize, size)
        return UIHostingController(rootView: picker).sizeThatFits(in: CGSize(width: width, height: 1000)).height
    }
}
