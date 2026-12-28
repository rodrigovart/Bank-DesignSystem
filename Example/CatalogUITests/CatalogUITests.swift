import XCTest

final class CatalogUITests: UITestCase {
    private let pages = ["Cores", "Ícones", "Botões", "Conteúdo", "Erros"]

    func testEveryPageInLightAndDark() {
        capturePages(suffix: "claro")
        app.switches["Modo escuro"].switches.firstMatch.tap()
        capturePages(suffix: "escuro")
    }

    func testEveryPalette() {
        for palette in ["Azul", "Roxo", "Laranja"] {
            let picker = app.buttons["Paleta"].firstMatch
            XCTAssertTrue(picker.waitForExistence(timeout: 10))
            picker.tap()
            app.buttons[palette].tap()
            openPage("Botões")
            capture("botoes-\(palette)")
            app.navigationBars.buttons.firstMatch.tap()
        }
    }

    func testEveryPageWithTheLargestText() {
        app.terminate()
        app.launchArguments += ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
        app.launch()
        capturePages(suffix: "letra-maxima")
    }

    func testButtons() {
        openPage("Botões")
        for button in ["Continuar", "Destaque", "Comum"] {
            app.buttons[button].tap()
        }
        XCTAssertTrue(app.staticTexts["Toques: 3"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Desativado"].isEnabled)
    }

    func testRetry() {
        openPage("Erros")
        app.buttons["Tentar novamente"].tap()
        XCTAssertTrue(app.staticTexts["Tentativas: 1"].waitForExistence(timeout: 5))
    }

    private func capturePages(suffix: String) {
        for page in pages {
            openPage(page)
            capture("\(page)-\(suffix)")
            app.navigationBars.buttons.firstMatch.tap()
        }
    }
}
