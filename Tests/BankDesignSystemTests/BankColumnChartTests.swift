import XCTest
@testable import BankDesignSystem

@MainActor
final class BankColumnChartTests: XCTestCase {
    private typealias Chart = BankColumnChart<Int>

    /// A média pode passar de todas as colunas à vista, e a linha dela não pode sair do gráfico.
    func testScaleFitsEveryColumnAndTheAverage() {
        let items = [item(1, [10, 40]), item(2, [20, 5])]
        XCTAssertEqual(Chart.largest(items, average: nil), 40)
        XCTAssertEqual(Chart.largest(items, average: BankColumnChartAverage("Média", amount: 50)), 50)
        XCTAssertEqual(Chart.largest([], average: nil), 0)
    }

    func testHeightIsProportionalAndNeverNegative() {
        XCTAssertEqual(Chart.fraction(10, of: 40), 0.25)
        XCTAssertEqual(Chart.fraction(-10, of: 40), 0)
        XCTAssertEqual(Chart.fraction(10, of: 0), 0)
    }

    private func item(_ id: Int, _ amounts: [Decimal]) -> BankColumnChartItem<Int> {
        BankColumnChartItem(id, label: "", name: "", amounts: amounts, value: "")
    }
}
