import SwiftUI
import XCTest
@testable import BankDesignSystem

@MainActor
final class BankTextTests: XCTestCase {
    /// Sobre um cartão colorido, o texto de apoio precisa poder ser branco.
    func testColorWinsOverTheRoleAndTheSurroundings() throws {
        let expected = try png(Text("Agência").font(.subheadline).foregroundStyle(.white))
        XCTAssertEqual(try png(BankText("Agência", .detail, color: .white)), expected)
        XCTAssertEqual(try png(BankText("Agência", .detail, color: .white).foregroundStyle(.red)), expected)
        XCTAssertNotEqual(try png(BankText("Agência", .detail)), expected)
    }

    func testRolesWithoutAColorUseTheSurroundings() throws {
        for role in [TextRole.amount, .title, .heading, .body, .label, .value, .note] {
            let inherited = try png(BankText("Bank", role).foregroundStyle(.red))
            XCTAssertEqual(inherited, try png(BankText("Bank", role, color: .red)), "\(role)")
        }
    }

    /// Estes papéis nasceram de fontes que já estavam nas telas: a aparência delas não pode mudar.
    func testNewRolesKeepTheFontsAlreadyOnScreen() throws {
        let fonts: [(role: TextRole, font: Font)] = [
            (.label, .subheadline.weight(.medium)),
            (.value, .subheadline.weight(.semibold).monospacedDigit()),
            (.note, .caption.weight(.medium).monospacedDigit())
        ]
        for item in fonts {
            let expected = try png(Text("R$ 1.111,00").font(item.font))
            XCTAssertEqual(try png(BankText("R$ 1.111,00", item.role)), expected, "\(item.role)")
        }
    }

    func testSecondaryColorFollowsThePalette() throws {
        let text = BankText("Agência", .detail)
        XCTAssertNotEqual(try png(text.themePalette(.green)), try png(text.themePalette(.orange)))
    }

    /// Um nome com asteriscos ou colchetes não pode virar formatação ou link.
    func testMarkdownIsShownAsWritten() throws {
        let text = "**Ana** [site](https://exemplo.com)"
        XCTAssertEqual(try png(BankText(text)), try png(Text(verbatim: text).font(.body)))
    }

    func testAmountAndValueShrinkInsteadOfBreakingTheLine() throws {
        for (role, width) in [(TextRole.amount, CGFloat(200)), (.value, 80)] {
            let short = try size(BankText("R$ 1", role), width: width)
            let long = try size(BankText("R$ 1.234.567,89", role), width: width)
            XCTAssertLessThanOrEqual(long.height, short.height, "\(role)")
            XCTAssertLessThanOrEqual(long.width, width, "\(role)")
        }
    }

    /// Um valor cortado, como "R$ 1.234.5…", engana. Na tela mais estreita, de 320 pt, um card deixa 256 pt.
    func testAmountIsNotCutWithTheLargestText() throws {
        let amount = BankText("R$ 1.234.567.890,12", .amount).environment(\.dynamicTypeSize, .accessibility5)
        let fullWidth = try XCTUnwrap(ImageRenderer(content: amount.fixedSize()).uiImage).size.width
        XCTAssertLessThanOrEqual(fullWidth * TextRole.minimumAmountScale, 256, "Largura inteira: \(fullWidth)")
    }

    func testParagraphIsNeverCut() throws {
        let text = String(repeating: "Uma frase comprida. ", count: 10)
        XCTAssertGreaterThan(try size(BankParagraph(text), width: 200, height: 40).height, 40)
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
