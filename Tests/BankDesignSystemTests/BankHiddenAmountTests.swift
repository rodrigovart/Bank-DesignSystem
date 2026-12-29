import XCTest
@testable import BankDesignSystem

/// Quem oculta um valor só troca o texto. O resto não pode depender de alguém lembrar.
@MainActor
final class BankHiddenAmountTests: XCTestCase {
    private let hidden = BankHiddenAmount.text

    func testDotsAreReadAsAHiddenAmount() {
        XCTAssertEqual(BankHiddenAmount.spoken(hidden), "Valor oculto")
        XCTAssertEqual(BankHiddenAmount.spoken("Limite por mês: \(hidden)"), "Limite por mês: Valor oculto")
        XCTAssertEqual(BankHiddenAmount.spoken("R$ 80,00"), "R$ 80,00")
        XCTAssertEqual(BankBarChartItem("Mercado", icon: .tag, amount: 1, value: hidden).spokenValue, "Valor oculto")
        XCTAssertEqual(BankDonutChartItem("Mercado", amount: 1, value: hidden).spokenValue, "Valor oculto")
    }

    func testChartsStopShowingTheProportion() {
        XCTAssertFalse(BankBarChart([BankBarChartItem("A", icon: .tag, amount: 1, value: hidden)]).showsBars)
        XCTAssertFalse(BankDonutChart("Gastos", total: hidden, items: []).showsSlices)
        XCTAssertFalse(BankDonutChart("Gastos", total: "", items: [BankDonutChartItem("A", amount: 1, value: hidden)]).showsSlices)
        let month = BankColumnChartItem(1, label: "J", name: "Janeiro", amounts: [1], value: "Gastos \(hidden)")
        XCTAssertFalse(BankColumnChart("Meses", items: [month], series: ["Gastos"], selection: .constant(1)).showsColumns)
        XCTAssertNil(BankBudgetRow("A", badge: .icon(.tag), value: hidden, fraction: 0.5, limit: "de R$ 1,00").fraction)
    }

    func testVisibleValuesKeepTheChart() {
        XCTAssertTrue(BankBarChart([BankBarChartItem("A", icon: .tag, amount: 1, value: "R$ 1,00")]).showsBars)
        XCTAssertTrue(BankDonutChart("Gastos", total: "R$ 1,00", items: []).showsSlices)
    }
}
