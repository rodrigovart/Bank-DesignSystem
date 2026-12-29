import XCTest

/// Base dos testes de interface: abre o catálogo e guarda capturas de tela.
/// O QA publica as capturas no PR.
@MainActor
class UITestCase: XCTestCase {
    private(set) var app: XCUIApplication!

    // Sem `super`: a versão do `XCTestCase` é vazia, e o Xcode do CI recusa a chamada a partir do `MainActor`.
    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(pt-BR)", "-AppleLocale", "pt_BR"]
        app.launch()
    }

    override func tearDown() async throws {
        // Aqui `hasSucceeded` ainda é falso até em teste que passou: só a contagem vale.
        if let testRun, testRun.totalFailureCount > 0 {
            capture("falha")
        }
    }

    func openPage(_ page: String) {
        XCTAssertTrue(app.navigationBars["Catálogo"].waitForExistence(timeout: 10))
        let link = app.buttons[page]
        // Com letra grande, a lista passa da tela.
        scroll(to: link)
        link.tap()
        XCTAssertTrue(app.navigationBars[page].waitForExistence(timeout: 5), "A página \(page) não abriu")
    }

    /// Em uma lista ou grade, o que está longe da tela ainda não existe: esperar por ele não adianta.
    func scroll(to element: XCUIElement) {
        for _ in 0..<8 where !(element.exists && element.isHittable) {
            // Devagar, para a página não seguir rolando: o toque só a faria parar.
            app.swipeUp(velocity: .slow)
        }
        XCTAssertTrue(element.exists, "Não apareceu ao rolar: \(element)")
    }

    func capture(_ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
