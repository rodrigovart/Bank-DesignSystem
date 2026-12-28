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
        // Com letra grande, a lista passa da tela, e o que está fora dela ainda não existe.
        for _ in 0..<5 where !(link.exists && link.isHittable) {
            // Devagar, para a lista não seguir rolando: o toque só a faria parar.
            app.swipeUp(velocity: .slow)
        }
        link.tap()
        XCTAssertTrue(app.navigationBars[page].waitForExistence(timeout: 5), "A página \(page) não abriu")
    }

    func capture(_ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
