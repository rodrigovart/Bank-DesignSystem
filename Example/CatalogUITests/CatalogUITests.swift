import XCTest

final class CatalogUITests: UITestCase {
    private let pages = [
        "Cores", "Ícones", "Textos", "Botões", "Cards", "Campos", "Controles", "Listas", "Gráficos", "Rosca", "Colunas",
        "Resumos", "Orçamento", "Escolhas", "Conteúdo", "Folhas", "Avisos", "Erros"
    ]

    func testEveryPageInLightAndDark() {
        capturePages(suffix: "claro")
        // A lista ficou rolada até a última página, e a chave está no alto.
        for _ in 0..<4 where !app.switches["Modo escuro"].isHittable { app.swipeDown() }
        app.switches["Modo escuro"].switches.firstMatch.tap()
        capturePages(suffix: "escuro")
    }

    func testEveryPalette() {
        var current = "Verde"
        for palette in ["Azul", "Roxo", "Laranja"] {
            // O sistema junta o nome do seletor e o valor, como em "Paleta, Verde".
            let picker = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", current)).firstMatch
            XCTAssertTrue(picker.waitForExistence(timeout: 10))
            picker.tap()
            app.buttons[palette].tap()
            current = palette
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
        openPage("Avisos")
        let show = app.buttons["Mostrar com botão"]
        scroll(to: show)
        show.tap()
        let undo = app.buttons["Desfazer"]
        XCTAssertTrue(undo.waitForExistence(timeout: 5))
        // Ao lado da mensagem, os dois quebrariam no meio das palavras.
        XCTAssertGreaterThanOrEqual(undo.frame.minY, app.buttons["Categoria trocada"].frame.maxY - 1)
        capture("aviso-com-botao-letra-maxima")
    }

    /// A lista no lugar das colunas não pode perder a média.
    func testColumnChartKeepsTheAverageWithTheLargestText() {
        app.terminate()
        app.launchArguments += ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
        app.launch()
        openPage("Colunas")
        XCTAssertTrue(app.staticTexts["Média gasta R$ 5.404"].waitForExistence(timeout: 5))
    }

    func testButtons() {
        openPage("Botões")
        for button in ["Continuar", "Compartilhar", "Apagar tudo", "Apagar alguns", "Apagar um", "Ver todas", "Ajustes", "Destaque", "Comum"] {
            // Em telas baixas, a barra cobre o fim da página, e o toque cairia nela.
            for _ in 0..<3 where app.buttons[button].frame.maxY > app.buttons["Ação fixa"].frame.minY { app.swipeUp() }
            app.buttons[button].tap()
        }
        XCTAssertTrue(app.staticTexts["Toques: 9"].waitForExistence(timeout: 5))
        for button in ["Enviando", "Desativado", "Compartilhando", "Secundário desativado", "Texto desativado"] {
            XCTAssertFalse(app.buttons[button].isEnabled, button)
        }
        app.buttons["Ação fixa"].tap()
        XCTAssertTrue(app.buttons["O aviso fica acima da ação fixa"].waitForExistence(timeout: 5))
        capture("aviso-acima-da-acao-fixa")
        for button in ["Enviando", "Compartilhando"] {
            XCTAssertEqual(app.buttons[button].value as? String, "Carregando", button)
        }
    }

    func testCardAction() {
        openPage("Cards")
        app.buttons["Ver todas"].tap()
        XCTAssertTrue(app.staticTexts["Toques: 1"].waitForExistence(timeout: 5))
    }

    /// O que está oculto na tela também está para o VoiceOver.
    func testHidingTheBalanceAlsoHidesItFromVoiceOver() {
        openPage("Cards")
        XCTAssertTrue(app.staticTexts["Saldo de exemplo, R$ 1.234,56"].waitForExistence(timeout: 5))
        app.buttons["Ocultar valores"].tap()
        XCTAssertTrue(app.staticTexts["Saldo de exemplo, Valor oculto"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["Saldo de exemplo, R$ 1.234,56"].exists)
        capture("saldo-oculto")
        app.buttons["Mostrar valores"].tap()
        XCTAssertTrue(app.staticTexts["Saldo de exemplo, R$ 1.234,56"].waitForExistence(timeout: 5))
    }

    func testVoiceOverReadsTheProgressBar() {
        openPage("Gráficos")
        let bar = app.progressIndicators["Limite usado"]
        XCTAssertTrue(bar.waitForExistence(timeout: 5))
        XCTAssertEqual(bar.value as? String, "40%")
    }

    func testVoiceOverSaysThatTheChartValuesAreHidden() {
        openPage("Gráficos")
        let hidden = NSPredicate(format: "label == %@", "Mercado, Valor oculto")
        XCTAssertTrue(app.descendants(matching: .any).matching(hidden).firstMatch.waitForExistence(timeout: 5))
    }

    func testFieldShowsTheErrorUntilItIsFixed() {
        openPage("Campos")
        XCTAssertTrue(app.staticTexts["Confira o e-mail."].waitForExistence(timeout: 5))
        app.textFields["E-mail"].tap()
        app.textFields["E-mail"].typeText("exemplo.com")
        XCTAssertTrue(app.staticTexts["Confira o e-mail."].waitForNonExistence(timeout: 5))

        app.textFields["Nome"].tap()
        app.textFields["Nome"].typeText("Ana")
        XCTAssertTrue(app.staticTexts["Você digitou: Ana"].waitForExistence(timeout: 5))
        capture("campo-com-foco")
    }

    /// O texto desce para dar lugar ao nome, e o que vem abaixo do campo fica parado.
    func testFieldNameRisesWithoutMovingTheScreen() {
        openPage("Campos")
        let field = app.textFields["Nome"]
        let button = app.buttons["Preencher o nome"]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        XCTAssertTrue(button.exists)
        // O teclado pode rolar a tela ao abrir: as medidas começam depois dele.
        field.tap()
        XCTAssertTrue(app.keyboards.firstMatch.waitForExistence(timeout: 5))
        let emptyPosition = field.frame.midY
        let buttonPosition = button.frame.minY

        field.typeText("Ana")
        XCTAssertTrue(app.staticTexts["Você digitou: Ana"].waitForExistence(timeout: 5))
        XCTAssertGreaterThan(field.frame.midY, emptyPosition)
        XCTAssertEqual(button.frame.minY, buttonPosition, accuracy: 1)
    }

    func testCodeFieldPutsTheDashesAndDeletesInTheMiddle() {
        openPage("Campos")
        let field = app.textFields["Código"]
        scroll(to: field)
        field.tap()
        field.typeText("abcd2345")
        XCTAssertEqual(field.value as? String, "ABCD-2345")
        capture("campo-de-codigo")
        // O cursor vai para o começo com um toque: o simulador ignora as setas do teclado.
        field.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0.5)).tap()
        field.typeText("wxyzk")
        XCTAssertEqual(field.value as? String, "WXYZ-KABC-D234", "O que passa do tamanho é ignorado")
        // Tira o K e, atravessando o traço, o Z: o traço não pode prender o cursor.
        field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 2))
        XCTAssertEqual(field.value as? String, "WXYA-BCD2-34")
        field.typeText("p")
        XCTAssertEqual(field.value as? String, "WXYP-ABCD-234")
    }

    func testBankCards() {
        openPage("Listas")
        let bank = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Outro banco'")).firstMatch
        scroll(to: bank)
        app.swipeUp(velocity: .slow)
        capture("cartoes-dos-bancos")
    }

    func testAmountFieldReadsDigitsAsCents() {
        openPage("Controles")
        let field = app.textFields["Valor"]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        field.typeText("123456")
        XCTAssertTrue(app.staticTexts["Centavos digitados: 123456"].waitForExistence(timeout: 5))
        capture("campo-de-valor")
    }

    func testChoosingAnOptionMarksOnlyThatOne() {
        openPage("Controles")
        let income = app.buttons["Entradas"]
        XCTAssertTrue(income.waitForExistence(timeout: 5))
        income.tap()
        XCTAssertTrue(app.staticTexts["Tipo escolhido: Entradas"].waitForExistence(timeout: 5))
        XCTAssertTrue(income.isSelected)
        XCTAssertFalse(app.buttons["Todas"].isSelected)
    }

    /// A última opção começa fora da tela: tocar nela rola a fila, e ela termina inteira à vista.
    func testChipPickerScrollsToTheChosenOption() {
        openPage("Controles")
        let last = app.buttons["Cooperativa Roxa"]
        XCTAssertTrue(last.waitForExistence(timeout: 5))
        last.tap()
        XCTAssertTrue(app.staticTexts["Banco escolhido: Cooperativa Roxa"].waitForExistence(timeout: 5))
        XCTAssertTrue(last.isSelected)
        XCTAssertFalse(app.buttons["Todos"].isSelected)
        XCTAssertLessThanOrEqual(last.frame.maxX, app.frame.maxX)
        capture("filtro-em-chips")
    }

    func testChipPickerOpensShowingTheChosenOption() {
        openPage("Controles")
        let chosen = app.buttons["Junho"]
        XCTAssertTrue(chosen.waitForExistence(timeout: 5))
        XCTAssertTrue(chosen.isSelected)
        XCTAssertLessThanOrEqual(chosen.frame.maxX, app.frame.maxX)
        XCTAssertLessThan(app.buttons["Janeiro"].frame.minX, 0)
    }

    /// A tela só mostra o desenho: o nome precisa chegar ao VoiceOver.
    func testIconPickerReadsNamesAndMarksOnlyTheChosenOne() {
        openPage("Controles")
        // O texto fica logo abaixo da grade: com ele à vista, ela também está.
        scroll(to: app.staticTexts["Ícone escolhido: Presente"])
        let cart = app.buttons["Carrinho"]
        XCTAssertTrue(app.buttons["Presente"].isSelected)
        cart.tap()
        XCTAssertTrue(app.staticTexts["Ícone escolhido: Carrinho"].waitForExistence(timeout: 5))
        XCTAssertTrue(cart.isSelected)
        XCTAssertFalse(app.buttons["Presente"].isSelected)
        capture("grade-de-icones")
    }

    func testIconChipPickerMarksOnlyTheChosenOption() {
        openPage("Controles")
        scroll(to: app.staticTexts["Categoria escolhida: Presentes"])
        let market = app.buttons["Mercado"]
        XCTAssertTrue(app.buttons["Presentes"].isSelected)
        market.tap()
        XCTAssertTrue(app.staticTexts["Categoria escolhida: Mercado"].waitForExistence(timeout: 5))
        XCTAssertTrue(market.isSelected)
        XCTAssertFalse(app.buttons["Presentes"].isSelected)
        capture("categorias-com-nome")
    }

    /// O apoio é lido como dica. No nome, o VoiceOver o repetiria.
    func testToggleNoteIsNotPartOfItsName() {
        openPage("Controles")
        let toggle = app.switches["Chave com apoio"].firstMatch
        XCTAssertTrue(toggle.waitForExistence(timeout: 5))
        let before = toggle.value as? String
        toggle.switches.firstMatch.tap()
        XCTAssertNotEqual(toggle.value as? String, before)
    }

    /// Segurar o botão repete o passo até o limite, e não só o primeiro.
    func testHoldingTheStepperGoesToTheLimit() {
        openPage("Controles")
        let increase = app.buttons["Aumentar"]
        XCTAssertTrue(increase.waitForExistence(timeout: 5))
        increase.press(forDuration: 4)
        XCTAssertTrue(app.staticTexts["48 parcelas"].waitForExistence(timeout: 5))
        XCTAssertFalse(increase.isEnabled)
        XCTAssertTrue(app.buttons["Diminuir"].isEnabled)
    }

    func testBottomSheetOpensAndCloses() {
        openPage("Folhas")
        app.buttons["Abrir recado"].tap()
        let close = app.buttons["Entendi"]
        XCTAssertTrue(close.waitForExistence(timeout: 5))
        capture("folha-recado")
        // A folha tem a altura do conteúdo: com a metade da tela, sobraria um vazio embaixo do botão.
        XCTAssertLessThan(app.frame.maxY - close.frame.maxY, 80)
        close.tap()
        XCTAssertTrue(close.waitForNonExistence(timeout: 5))

        app.buttons["Abrir escolha"].tap()
        let option = app.buttons["Dinheiro"]
        XCTAssertTrue(option.waitForExistence(timeout: 5))
        capture("folha-escolha")
        option.tap()
        XCTAssertTrue(app.staticTexts["Escolha: Dinheiro"].waitForExistence(timeout: 5))
    }

    func testStepKeepsTheActionInSight() {
        openPage("Folhas")
        app.buttons["Abrir etapa"].tap()
        let action = app.buttons["Continuar"]
        XCTAssertTrue(action.waitForExistence(timeout: 5))
        let position = action.frame.maxY
        app.buttons["Avisar"].tap()
        let notice = app.buttons["O aviso fica acima do botão"]
        XCTAssertTrue(notice.waitForExistence(timeout: 5))
        XCTAssertLessThanOrEqual(notice.frame.maxY, action.frame.minY)
        capture("etapa")
        notice.tap()

        app.swipeUp()
        XCTAssertTrue(action.isHittable)
        XCTAssertEqual(action.frame.maxY, position, accuracy: 1)
        action.tap()
        XCTAssertTrue(action.waitForNonExistence(timeout: 5))
    }

    func testSkeletonOnlySaysThatItIsLoading() {
        openPage("Listas")
        let row = NSPredicate(format: "label CONTAINS %@", "Mercado")
        XCTAssertTrue(app.descendants(matching: .any).matching(row).firstMatch.waitForExistence(timeout: 5))
        let fake = NSPredicate(format: "label CONTAINS %@", "de mentira")
        XCTAssertEqual(app.descendants(matching: .any).matching(fake).count, 0)
        let loading = NSPredicate(format: "label == %@", "Carregando")
        XCTAssertEqual(app.descendants(matching: .any).matching(loading).count, 1)
    }

    func testScreenCanFocusTheField() {
        openPage("Campos")
        app.buttons["Preencher o nome"].tap()
        // Sem o foco, `typeText` falha.
        app.textFields["Nome"].typeText("Ana")
        XCTAssertTrue(app.staticTexts["Você digitou: Ana"].waitForExistence(timeout: 5))
    }

    func testTappingThePaddingOpensTheKeyboard() {
        openPage("Campos")
        // O botão fica 16 pt abaixo do campo: 22 pt acima dele é a folga embaixo do texto.
        let button = app.buttons["Preencher o nome"]
        XCTAssertTrue(button.waitForExistence(timeout: 5))
        button.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0)).withOffset(CGVector(dx: 0, dy: -22)).tap()
        app.textFields["Nome"].typeText("Ana")
        XCTAssertTrue(app.staticTexts["Você digitou: Ana"].waitForExistence(timeout: 5))
    }

    func testVoiceOverReadsTheHighlightedValueWithItsName() {
        openPage("Textos")
        let both = NSPredicate(format: "label BEGINSWITH %@ AND label ENDSWITH %@", "Total", "R$ 1.234,56")
        XCTAssertTrue(app.descendants(matching: .any).matching(both).firstMatch.waitForExistence(timeout: 5))
    }

    func testSuccessNoticeGoesAwayAndErrorWaits() {
        openPage("Avisos")
        app.buttons["Mostrar sucesso"].tap()
        let success = app.buttons["Cartão bloqueado"]
        XCTAssertTrue(success.waitForExistence(timeout: 5))
        capture("aviso-sucesso")
        XCTAssertTrue(success.waitForNonExistence(timeout: 10))

        app.buttons["Mostrar erro"].tap()
        let error = app.buttons["Não foi possível bloquear o cartão."]
        XCTAssertTrue(error.waitForExistence(timeout: 5))
        capture("aviso-erro")
        XCTAssertFalse(error.waitForNonExistence(timeout: 6), "O aviso de erro sumiu sozinho")
        error.tap()
        XCTAssertTrue(error.waitForNonExistence(timeout: 5))
    }

    func testNoticeButtonActsOnceAndClosesTheNotice() {
        openPage("Avisos")
        app.buttons["Mostrar com botão"].tap()
        let undo = app.buttons["Desfazer"]
        XCTAssertTrue(undo.waitForExistence(timeout: 5))
        capture("aviso-com-botao")
        undo.tap()
        XCTAssertTrue(app.staticTexts["Desfeitas: 1"].waitForExistence(timeout: 5))
        XCTAssertTrue(undo.waitForNonExistence(timeout: 5))
    }

    /// O toque na fatia mostra a parte dela, e o segundo toque volta ao total.
    func testTappingASliceShowsItsShare() {
        openPage("Rosca")
        let total = app.staticTexts["Gastos, R$ 3.000,00"]
        XCTAssertTrue(total.waitForExistence(timeout: 5))
        // O aluguel começa no alto e ocupa mais de meia volta: o lado direito do anel é dele. O texto fica no centro.
        // A posição é guardada: depois do toque, o texto que serviu de referência não existe mais.
        let point = CGVector(dx: total.frame.midX + 58, dy: total.frame.midY)
        let slice = app.coordinate(withNormalizedOffset: .zero).withOffset(point)
        slice.tap()
        XCTAssertTrue(app.staticTexts["Aluguel, 60%"].waitForExistence(timeout: 5))
        capture("rosca-com-fatia")
        slice.tap()
        XCTAssertTrue(total.waitForExistence(timeout: 5))
    }

    /// Uma fatia pequena é estreita demais para o dedo, e a linha dela não.
    func testTappingTheLegendShowsTheShareOfASmallSlice() {
        openPage("Rosca")
        let row = element("Outras, R$ 60,00, 2%")
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        row.tap()
        XCTAssertTrue(app.staticTexts["Outras, 2%"].waitForExistence(timeout: 5))
        row.tap()
        XCTAssertTrue(app.staticTexts["Gastos, R$ 3.000,00"].waitForExistence(timeout: 5))
    }

    /// A tela só mostra a porcentagem no toque: o VoiceOver a ouve na legenda.
    func testVoiceOverReadsTheShareInTheLegendUnlessHidden() {
        openPage("Rosca")
        XCTAssertTrue(element("Mercado, R$ 600,00, 20%").waitForExistence(timeout: 5))
        XCTAssertTrue(element("Lazer, Valor oculto").exists)
    }

    func testColumnChartSelectsTheTappedMonth() {
        openPage("Colunas")
        let december = app.buttons["Dezembro"]
        XCTAssertTrue(december.waitForExistence(timeout: 5))
        XCTAssertEqual(december.value as? String, "Entradas R$ 11100, gastos R$ 8000")
        december.tap()
        XCTAssertTrue(app.staticTexts["Mês escolhido: Dezembro"].waitForExistence(timeout: 5))
        XCTAssertTrue(december.isSelected)
        XCTAssertFalse(app.buttons["Janeiro"].isSelected)
    }

    func testChoiceCardMarksOnlyTheChosenOne() {
        openPage("Resumos")
        let expenses = app.buttons["Gastos, R$ 3.545,60"]
        XCTAssertTrue(expenses.waitForExistence(timeout: 5))
        expenses.tap()
        XCTAssertTrue(app.staticTexts["Mostrando: Gastos"].waitForExistence(timeout: 5))
        XCTAssertTrue(expenses.isSelected)
        XCTAssertFalse(app.buttons["Entradas, R$ 7.400,00"].isSelected)
    }

    func testBudgetPageChecksAndAnswers() {
        openPage("Orçamento")
        let check = app.buttons["Internet paga"]
        XCTAssertTrue(check.waitForExistence(timeout: 5))
        XCTAssertFalse(check.isSelected)
        check.tap()
        XCTAssertTrue(check.isSelected)
        scroll(to: app.staticTexts["Resposta: nenhuma"])
        app.buttons["Não é"].tap()
        XCTAssertTrue(app.staticTexts["Resposta: não é"].waitForExistence(timeout: 5))
    }

    /// Quem usa o pacote só troca o texto: a leitura vem do componente.
    func testVoiceOverNeverReadsTheDotsOfAHiddenAmount() {
        for page in ["Cards", "Gráficos", "Rosca", "Orçamento"] {
            openPage(page)
            if page == "Cards" { app.buttons["Ocultar valores"].tap() }
            let hidden = NSPredicate(format: "label CONTAINS %@", "Valor oculto")
            XCTAssertTrue(app.descendants(matching: .any).matching(hidden).firstMatch.waitForExistence(timeout: 5), page)
            let dots = NSPredicate(format: "label CONTAINS %@", "R$ ••••")
            XCTAssertEqual(app.descendants(matching: .any).matching(dots).count, 0, page)
            app.navigationBars.buttons.firstMatch.tap()
        }
    }

    func testPickerButtonReadsWhatIsBeingChosen() {
        openPage("Colunas")
        app.buttons["Mês: Janeiro"].tap()
        XCTAssertTrue(app.buttons["Mês: Fevereiro"].waitForExistence(timeout: 5))
    }

    func testDayPickerMarksOnlyTheChosenDay() {
        openPage("Escolhas")
        scroll(to: app.staticTexts["Dia escolhido: 24"])
        app.buttons["Dia 9"].tap()
        XCTAssertTrue(app.staticTexts["Dia escolhido: 9"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Dia 9"].isSelected)
        XCTAssertFalse(app.buttons["Dia 24"].isSelected)
        capture("dia-do-mes")
    }

    func testDoubleTapRetriesOnlyOnce() {
        openPage("Erros")
        let retry = app.buttons["Tentar novamente"]
        retry.doubleTap()
        XCTAssertTrue(app.staticTexts["Tentativas: 1"].waitForExistence(timeout: 5))
        capture("tentando-de-novo")

        // Quando a tentativa termina, dá para tentar outra vez.
        let isEnabled = expectation(for: NSPredicate(format: "isEnabled == true"), evaluatedWith: retry)
        wait(for: [isEnabled], timeout: 10)
        retry.tap()
        XCTAssertTrue(app.staticTexts["Tentativas: 2"].waitForExistence(timeout: 5))
    }

    private func element(_ label: String) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", label)).firstMatch
    }

    private func capturePages(suffix: String) {
        for page in pages {
            openPage(page)
            capture("\(page)-\(suffix)")
            app.navigationBars.buttons.firstMatch.tap()
        }
    }
}
