import SwiftUI
import XCTest
@testable import BankDesignSystem

@MainActor
final class OutcomeMarkTests: XCTestCase {
    /// O comprovante do Pix vira imagem sem aparecer na tela. A marca não pode sair no meio da animação.
    func testImageOfTheMarkHasTheFinalSize() throws {
        for outcome in [Outcome.success, .failure] {
            let mark = try png(OutcomeMark(outcome))
            let still = try png(IconView(outcome.icon, size: 64, relativeTo: .largeTitle).foregroundStyle(outcome.color))
            XCTAssertEqual(mark, still, "\(outcome)")
        }
    }

    func testEqualNoticesAreDifferentNotices() {
        XCTAssertNotEqual(Notice(.success, "Cartão bloqueado"), Notice(.success, "Cartão bloqueado"))
    }

    func testLongNoticeStaysLonger() {
        XCTAssertEqual(Notice(.success, "Cartão bloqueado").readingTime, .seconds(4))
        XCTAssertEqual(Notice(.success, String(repeating: "a", count: 90)).readingTime, .seconds(9))
    }

    private func png(_ view: some View) throws -> Data {
        try XCTUnwrap(ImageRenderer(content: view).uiImage?.pngData())
    }
}
