import XCTest
@testable import BankDesignSystem

@MainActor
final class BankBarChartTests: XCTestCase {
    /// A maior barra pode estar em qualquer posição: quem usa o gráfico não precisa ordenar.
    func testScaleFitsTheLargestBarInAnyOrder() {
        XCTAssertEqual(BankBarChart.upperBound(of: [item("A", 10), item("B", 40), item("C", 20)]), 60)
    }

    func testBarNeverHasNegativeWidth() {
        XCTAssertEqual(BankBarChart.fraction(-10, of: 40), 0)
        XCTAssertEqual(BankBarChart.fraction(10, of: 40), 0.25)
    }

    func testScaleHasAnEndWithoutValues() {
        XCTAssertEqual(BankBarChart.upperBound(of: []), 1)
        XCTAssertEqual(BankBarChart.upperBound(of: [item("A", 0)]), 1)
    }

    private func item(_ name: String, _ amount: Decimal) -> BankBarChartItem {
        BankBarChartItem(name, icon: .tag, amount: amount, value: "")
    }
}
