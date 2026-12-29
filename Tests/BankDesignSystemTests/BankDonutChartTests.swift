import SwiftUI
import XCTest
@testable import BankDesignSystem

@MainActor
final class BankDonutChartTests: XCTestCase {
    func testShareIsPartOfTheTotal() {
        let items = [item("A", 600), item("B", 397), item("C", 3), item("D", 0)]
        XCTAssertEqual(items.map { BankDonutChart.share(of: $0, in: items) }, ["60%", "40%", "menos de 1%", "0%"])
    }

    func testShareWithoutValuesDoesNotDivideByZero() {
        XCTAssertEqual(BankDonutChart.share(of: item("A", 0), in: [item("A", 0)]), "0%")
        XCTAssertNil(BankDonutChart.item(at: 0.5, in: []))
    }

    /// A volta começa no alto e segue o relógio, como as fatias.
    func testTapBecomesAPositionOnTheRing() throws {
        XCTAssertEqual(try XCTUnwrap(BankDonutChart.fraction(at: CGPoint(x: 50, y: 5), in: 100)), 0, accuracy: 0.001)
        XCTAssertEqual(try XCTUnwrap(BankDonutChart.fraction(at: CGPoint(x: 95, y: 50), in: 100)), 0.25, accuracy: 0.001)
        XCTAssertEqual(try XCTUnwrap(BankDonutChart.fraction(at: CGPoint(x: 50, y: 95), in: 100)), 0.5, accuracy: 0.001)
        XCTAssertEqual(try XCTUnwrap(BankDonutChart.fraction(at: CGPoint(x: 5, y: 50), in: 100)), 0.75, accuracy: 0.001)
    }

    func testTapInTheCenterOrOutsideChoosesNothing() {
        XCTAssertNil(BankDonutChart.fraction(at: CGPoint(x: 50, y: 50), in: 100))
        XCTAssertNil(BankDonutChart.fraction(at: CGPoint(x: 1, y: 1), in: 100))
    }

    /// Um item sem valor não tem fatia, então nenhum toque cai nele.
    func testPositionFindsTheSlice() {
        let items = [item("Vazio", 0), item("A", 60), item("B", 40)]
        XCTAssertEqual(BankDonutChart.item(at: 0, in: items)?.id, "A")
        XCTAssertEqual(BankDonutChart.item(at: 0.5, in: items)?.id, "A")
        XCTAssertEqual(BankDonutChart.item(at: 0.7, in: items)?.id, "B")
    }

    func testRemainingItemsShareTheSameColor() {
        XCTAssertEqual(BankDonutChart.color(at: 5), .chartRest)
        XCTAssertEqual(BankDonutChart.color(at: 9), .chartRest)
        XCTAssertNotEqual(BankDonutChart.color(at: 4), .chartRest)
    }

    private func item(_ name: String, _ amount: Decimal) -> BankDonutChartItem {
        BankDonutChartItem(name, amount: amount, value: "")
    }
}
