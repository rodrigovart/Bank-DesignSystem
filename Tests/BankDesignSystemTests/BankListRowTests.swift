import SwiftUI
import XCTest
@testable import BankDesignSystem

@MainActor
final class BankListRowTests: XCTestCase {
    /// O valor encolhe sem mudar de proporção. Cortado com "…", ele fica mais curto para a mesma altura.
    /// Na tela mais estreita, de 320 pt, um card deixa 256 pt para a linha.
    func testValueIsNotCutWithTheLargestText() throws {
        let value = "+ R$ 1.234.567,89"
        let row = BankListRow("Salário", icon: .salary, value: value, valueColor: .red).frame(width: 256)
        let whole = Text(value).font(.subheadline.weight(.semibold)).monospacedDigit().foregroundStyle(.red).fixedSize()
        XCTAssertEqual(try redProportion(row), try redProportion(whole), accuracy: 0.5)
    }

    /// Largura dividida pela altura do que está em vermelho.
    private func redProportion(_ view: some View) throws -> Double {
        let renderer = ImageRenderer(content: view.environment(\.dynamicTypeSize, .accessibility5))
        let image = try XCTUnwrap(renderer.cgImage)
        let context = try XCTUnwrap(CGContext(
            data: nil, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: image.width * 4,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        let pixels = try XCTUnwrap(context.data).assumingMemoryBound(to: UInt8.self)
        var columns = Set<Int>()
        var rows = Set<Int>()
        for y in 0..<image.height {
            for x in 0..<image.width {
                let pixel = pixels + (y * image.width + x) * 4
                if pixel[0] > 180, pixel[1] < 90 { columns.insert(x); rows.insert(y) }
            }
        }
        let width = try XCTUnwrap(columns.max()) - XCTUnwrap(columns.min())
        let height = try XCTUnwrap(rows.max()) - XCTUnwrap(rows.min())
        return Double(width) / Double(height)
    }
}
