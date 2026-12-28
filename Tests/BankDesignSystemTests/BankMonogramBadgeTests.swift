import SwiftUI
import XCTest
@testable import BankDesignSystem

@MainActor
final class BankMonogramBadgeTests: XCTestCase {
    /// A cor de fundo vem de fora: as letras precisam ser legíveis sobre qualquer uma.
    func testLettersAreReadableOnAnyColor() {
        let levels = stride(from: 0.0, through: 1.0, by: 0.1)
        for red in levels {
            for green in levels {
                for blue in levels {
                    let background = Color(red: red, green: green, blue: blue).resolve(in: EnvironmentValues())
                    let ink = BankMonogramBadge.ink(on: background).resolve(in: EnvironmentValues())
                    let ratio = contrast(luminance(ink), luminance(background))
                    XCTAssertGreaterThanOrEqual(ratio, 4.5, "\(background)")
                }
            }
        }
    }

    func testLettersFollowTheBackground() {
        XCTAssertEqual(BankMonogramBadge.ink(on: Color.black.resolve(in: EnvironmentValues())), .white)
        XCTAssertEqual(BankMonogramBadge.ink(on: Color.white.resolve(in: EnvironmentValues())), .black)
    }

    /// Os dois ficam em listas lado a lado.
    func testHasTheSameSizeAsTheIconBadge() throws {
        for size in [DynamicTypeSize.large, .accessibility5] {
            let monogram = try renderedSize(BankMonogramBadge("Nu", color: .purple), size)
            XCTAssertEqual(monogram, try renderedSize(BankIconBadge(.tag), size), "\(size)")
        }
    }

    func testLongTextDoesNotStretchTheCircle() throws {
        XCTAssertEqual(
            try renderedSize(BankMonogramBadge("Banco comprido", color: .purple), .large),
            try renderedSize(BankMonogramBadge("Nu", color: .purple), .large)
        )
    }

    private func renderedSize(_ view: some View, _ size: DynamicTypeSize) throws -> CGSize {
        try XCTUnwrap(ImageRenderer(content: view.environment(\.dynamicTypeSize, size)).uiImage).size
    }

    private func contrast(_ first: Float, _ second: Float) -> Float {
        (max(first, second) + 0.05) / (min(first, second) + 0.05)
    }

    private func luminance(_ color: Color.Resolved) -> Float {
        0.2126 * color.linearRed + 0.7152 * color.linearGreen + 0.0722 * color.linearBlue
    }
}
