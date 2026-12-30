import SwiftUI
import XCTest
@testable import BankDesignSystem

@MainActor
final class BankBarChartTests: XCTestCase {
    /// A maior barra pode estar em qualquer posição: quem usa o gráfico não precisa ordenar.
    func testScaleFitsTheLargestBarInAnyOrder() {
        XCTAssertEqual(BankBarChart.upperBound(of: [item("A", 10), item("B", 40), item("C", 20)]), 40)
    }

    func testBarNeverHasNegativeWidth() {
        XCTAssertEqual(BankBarChart.fraction(-10, of: 40), 0)
        XCTAssertEqual(BankBarChart.fraction(10, of: 40), 0.25)
    }

    func testScaleHasAnEndWithoutValues() {
        XCTAssertEqual(BankBarChart.upperBound(of: []), 1)
        XCTAssertEqual(BankBarChart.upperBound(of: [item("A", 0)]), 1)
    }

    /// Um nome comprido reservava a largura toda, e o valor saía do card.
    func testNothingIsDrawnOutsideTheChart() throws {
        let items = [
            BankBarChartItem("Conta de um banco com nome bem comprido", icon: .bank, amount: 9_000, value: "R$ 9.000,00"),
            BankBarChartItem("Mercado", icon: .groceries, amount: 12_345, value: "R$ 12.345,67")
        ]
        for size in DynamicTypeSize.allCases {
            let width: CGFloat = 280
            let margin = 100
            let view = BankBarChart(items).frame(width: width).padding(.horizontal, CGFloat(margin)).environment(\.dynamicTypeSize, size)
            let image = try XCTUnwrap(ImageRenderer(content: view).cgImage)
            XCTAssertEqual(image.width, Int(width) + 2 * margin)
            XCTAssertTrue(try isBlank(image, columns: 0..<margin), "À esquerda, em \(size)")
            XCTAssertTrue(try isBlank(image, columns: (image.width - margin)..<image.width), "À direita, em \(size)")
        }
    }

    private func isBlank(_ image: CGImage, columns: Range<Int>) throws -> Bool {
        var pixels = [UInt8](repeating: 0, count: image.width * image.height * 4)
        let context = try XCTUnwrap(CGContext(
            data: &pixels, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: image.width * 4,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        return (0..<image.height).allSatisfy { row in
            columns.allSatisfy { pixels[(row * image.width + $0) * 4 + 3] == 0 }
        }
    }

    private func item(_ name: String, _ amount: Decimal) -> BankBarChartItem {
        BankBarChartItem(name, icon: .tag, amount: amount, value: "")
    }
}
