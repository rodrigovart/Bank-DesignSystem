import SwiftUI
import XCTest
@testable import BankDesignSystem

@MainActor
final class BankIconTests: XCTestCase {
    /// Se a biblioteca não achar a fonte ou o símbolo, o desenho sai vazio ou igual ao de outro ícone.
    func testEveryIconHasItsOwnDrawing() throws {
        var drawings: [Data: BankIcon] = [:]
        for icon in BankIcon.allCases {
            let data = try XCTUnwrap(ImageRenderer(content: BankIconView(icon, size: 40)).uiImage?.pngData(), "\(icon)")
            if let other = drawings.updateValue(icon, forKey: data) {
                XCTFail("\(icon) e \(other) têm o mesmo desenho")
            }
        }
    }

    func testIconGrowsWithTheText() throws {
        func width(_ size: DynamicTypeSize) throws -> CGFloat {
            let icon = BankIconView(.home, size: 20).environment(\.dynamicTypeSize, size)
            return try XCTUnwrap(ImageRenderer(content: icon).uiImage).size.width
        }
        XCTAssertEqual(try width(.large), 20, accuracy: 0.5)
        XCTAssertGreaterThan(try width(.accessibility5), 40)
    }
}
