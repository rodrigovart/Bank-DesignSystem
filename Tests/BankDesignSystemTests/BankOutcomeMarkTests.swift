import SwiftUI
import XCTest
@testable import BankDesignSystem

@MainActor
final class BankOutcomeMarkTests: XCTestCase {
    /// O comprovante do Pix vira imagem sem aparecer na tela. A marca não pode sair no meio da animação.
    func testImageOfTheMarkHasTheFinalSize() throws {
        for outcome in [BankOutcome.success, .failure] {
            let mark = try png(BankOutcomeMark(outcome))
            let still = try png(BankIconView(outcome.icon, size: 64, relativeTo: .largeTitle).foregroundStyle(outcome.color))
            XCTAssertEqual(mark, still, "\(outcome)")
        }
    }

    func testEqualNoticesAreDifferentNotices() {
        XCTAssertNotEqual(BankNotice(.success, "Cartão bloqueado"), BankNotice(.success, "Cartão bloqueado"))
    }

    func testLongNoticeStaysLonger() {
        XCTAssertEqual(BankNotice(.success, "Cartão bloqueado").readingTime, .seconds(4))
        XCTAssertEqual(BankNotice(.success, String(repeating: "a", count: 90)).readingTime, .seconds(9))
    }

    private func png(_ view: some View) throws -> Data {
        try XCTUnwrap(ImageRenderer(content: view).uiImage?.pngData())
    }
}
