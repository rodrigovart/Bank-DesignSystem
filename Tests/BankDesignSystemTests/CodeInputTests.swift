import XCTest
@testable import BankDesignSystem

final class CodeInputTests: XCTestCase {
    private let input = CodeInput(length: 12, groupSize: 4)

    func testTheDashesComeByThemselves() {
        XCTAssertEqual(type("abcd2345efgh"), "ABCD-2345-EFGH")
        XCTAssertEqual(type("abcd"), "ABCD", "Sem traço sobrando no fim")
    }

    func testPastingAcceptsWhatPeopleCopy() {
        for text in ["ABCD-2345-EFGH", "abcd 2345 efgh", " abcd2345efgh\n", "ABCD-2345-EFGH-EXTRA"] {
            XCTAssertEqual(input.edit("", in: 0..<0, with: text).code, "ABCD2345EFGH", text)
        }
        XCTAssertEqual(input.edit("ABCD-2", in: 0..<6, with: "wxyz").code, "WXYZ", "Colar por cima troca tudo")
    }

    func testAccentsAndEmojiStayOut() {
        XCTAssertEqual(input.code(from: "aé1😀-_."), "A1")
    }

    func testAFullCodeIgnoresTheRest() {
        XCTAssertEqual(input.edit("ABCD-2345-EFGH", in: 14..<14, with: "Z").code, "ABCD2345EFGH")
    }

    func testDeletingADashTakesTheLetterBefore() {
        let edit = input.edit("ABCD-2345", in: 4..<5, with: "")
        XCTAssertEqual(edit.code, "ABC2345")
        XCTAssertEqual(edit.caret, 3)
    }

    func testCorrectingInTheMiddleKeepsTheCursorThere() {
        let deletion = input.edit("ABCD-2345", in: 1..<2, with: "")
        XCTAssertEqual(deletion.code, "ACD2345")
        XCTAssertEqual(deletion.caret, 1)
        let insertion = input.edit("ACD2-345", in: 1..<1, with: "b")
        XCTAssertEqual(insertion.code, "ABCD2345")
        XCTAssertEqual(insertion.caret, 2)
    }

    func testAnImpossibleSizeDoesNotCrash() {
        XCTAssertEqual(CodeInput(length: -1, groupSize: 0).edit("", in: 0..<0, with: "ab").code, "")
        XCTAssertEqual(CodeInput(length: 2, groupSize: 0).format("AB"), "A-B")
    }

    @MainActor func testVoiceOverSpellsTheCode() {
        XCTAssertEqual(BankCodeCard("AB2C-9", note: "").spokenCode, "A, B, 2, C, 9")
    }

    /// Como a pessoa digita: uma letra por vez, no fim.
    private func type(_ text: String) -> String {
        text.reduce("") { current, letter in
            input.format(input.edit(current, in: current.count..<current.count, with: String(letter)).code)
        }
    }
}
