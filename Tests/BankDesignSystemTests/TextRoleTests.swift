import SwiftUI
import XCTest
@testable import BankDesignSystem

@MainActor
final class TextRoleTests: XCTestCase {
    func testAmountShrinksInsteadOfBreakingTheLine() throws {
        let short = try size(Text("R$ 1").textRole(.amount), width: 200)
        let long = try size(Text("R$ 1.234.567,89").textRole(.amount), width: 200)
        XCTAssertLessThanOrEqual(long.height, short.height)
        XCTAssertLessThanOrEqual(long.width, 200)
    }

    func testParagraphIsNeverCut() throws {
        let text = String(repeating: "Uma frase comprida. ", count: 10)
        XCTAssertGreaterThan(try size(Paragraph(text), width: 200, height: 40).height, 40)
    }

    /// Sobre um cartão colorido, o texto de apoio precisa poder ser branco.
    func testColorSetBeforeTheRoleWins() throws {
        let white = try png(Text("Agência").foregroundStyle(.white).textRole(.detail))
        XCTAssertEqual(white, try png(Text("Agência").font(.subheadline).foregroundStyle(.white)))
        XCTAssertNotEqual(white, try png(Text("Agência").textRole(.detail)))
    }

    private func size(_ view: some View, width: CGFloat, height: CGFloat? = nil) throws -> CGSize {
        let renderer = ImageRenderer(content: view)
        renderer.proposedSize = ProposedViewSize(width: width, height: height)
        return try XCTUnwrap(renderer.uiImage).size
    }

    private func png(_ view: some View) throws -> Data {
        try XCTUnwrap(ImageRenderer(content: view).uiImage?.pngData())
    }
}
