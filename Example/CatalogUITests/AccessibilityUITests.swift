import XCTest

/// Auditoria de acessibilidade do sistema em cada página: área de toque, textos cortados e
/// elementos sem descrição. Cada página tem seu teste porque a auditoria muda o tamanho da letra.
final class AccessibilityUITests: UITestCase {
    override func setUp() async throws {
        try await super.setUp()
        // Uma auditoria aponta todos os problemas da página de uma vez.
        continueAfterFailure = true
    }

    func testColors() throws { try audit("Cores") }
    func testIcons() throws { try audit("Ícones") }
    func testTexts() throws { try audit("Textos") }
    func testButtons() throws { try audit("Botões") }
    func testCards() throws { try audit("Cards") }
    func testFields() throws { try audit("Campos") }
    func testControls() throws { try audit("Controles") }
    func testLists() throws { try audit("Listas") }
    func testCharts() throws { try audit("Gráficos") }
    func testContent() throws { try audit("Conteúdo") }
    func testSheets() throws { try audit("Folhas") }
    func testNotices() throws { try audit("Avisos") }
    func testErrors() throws { try audit("Erros") }

    private func audit(_ page: String) throws {
        openPage(page)
        // Contraste fica com o `ColorContrastTests`, que mede a cor exata. Letra grande fica com
        // `testEveryPageWithTheLargestText`: na auditoria, o que sai da tela não pode ser medido.
        try app.performAccessibilityAudit(for: .all.subtracting([.dynamicType, .contrast])) { issue in
            // A mensagem do sistema não diz qual elemento falhou.
            XCTFail("\(issue.compactDescription) em '\(issue.element?.label ?? "elemento desconhecido")'")
            return true
        }
    }
}
