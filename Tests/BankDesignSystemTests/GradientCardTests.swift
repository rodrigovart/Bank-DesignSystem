import SwiftUI
import XCTest
@testable import BankDesignSystem

/// No degradê, o cinza e a cor da marca não se leem.
@MainActor
final class GradientCardTests: XCTestCase {
    func testSecondaryTextIsWhite() throws {
        XCTAssertEqual(try png(BankText("Agência", .detail)), try png(BankText("Agência", .detail, color: .white)))
    }

    func testProgressBarIsWhite() throws {
        let bar = BankProgressBar("Usado", fraction: 0.5)
        XCTAssertEqual(try png(bar), try png(BankProgressBar("Usado", fraction: 0.5, color: .white)))
    }

    func testDetailRowIsWhite() throws {
        let row = BankDetailRow(label: "Gastou", value: "R$ 1,00")
        XCTAssertEqual(try png(row), try png(BankDetailRow(label: "Gastou", value: "R$ 1,00", valueColor: .white)))
    }

    private func png(_ view: some View) throws -> Data {
        try XCTUnwrap(ImageRenderer(content: view.frame(width: 200).gradientCard()).uiImage?.pngData())
    }
}
