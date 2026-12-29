import BankDesignSystem
import SwiftUI

struct ColorsPage: View {
    private let colors: [(name: String, color: Color)] = [
        ("brandPrimary", .brandPrimary), ("onBrandPrimary", .onBrandPrimary),
        ("appBackground", .appBackground), ("surface", .surface), ("textSecondary", .textSecondary),
        ("income", .income), ("danger", .danger),
        ("cardGradientStart", .cardGradientStart), ("cardGradientEnd", .cardGradientEnd),
        ("virtualCardStart", .virtualCardStart), ("virtualCardEnd", .virtualCardEnd)
    ]

    var body: some View {
        ForEach(colors, id: \.name) { item in
            HStack(spacing: Spacing.medium) {
                RoundedRectangle(cornerRadius: Radius.control)
                    .fill(item.color)
                    // Sem a borda, a cor igual ao fundo some.
                    .strokeBorder(Color.textSecondary)
                    .frame(width: 44, height: 44)
                    .accessibilityHidden(true)
                Text(item.name)
            }
            .surfaceCard()
        }
    }
}

struct IconsPage: View {
    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), alignment: .top)], spacing: Spacing.large) {
            ForEach(BankIcon.allCases, id: \.self) { icon in
                VStack(spacing: Spacing.small) {
                    BankIconView(icon, size: 32)
                        .foregroundStyle(Color.brandPrimary)
                    Text(String(describing: icon))
                        .font(.caption)
                }
            }
        }
        .surfaceCard()
    }
}

struct TextsPage: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.medium) {
            BankText("R$ 1.234,56", .amount)
            BankText("Título da tela", .title)
            BankText("Nome da seção", .heading)
            BankText("Texto comum")
            BankText("Nome de um item", .label)
            BankText("− R$ 80,00", .value)
            BankText("Texto de apoio", .detail)
            BankText("Nota no fim do bloco", .caption)
            BankText("Nome de um atalho", .note)
            BankText("+ R$ 5.000,00", .value, color: .income)
        }
        .surfaceCard()
        VStack(alignment: .leading, spacing: Spacing.medium) {
            BankHighlightedValue(label: "Total", value: "R$ 1.234,56")
            BankHighlightedValue(label: "Com cor", value: "R$ 1.234.567.890,12")
                .foregroundStyle(Color.brandPrimary)
        }
        .surfaceCard()
        BankParagraph("Um parágrafo tem mais de uma frase. Ele ocupa a largura toda e quebra em quantas linhas precisar.")
        BankParagraph("Este é um parágrafo de apoio, com a cor de texto secundário.")
            .foregroundStyle(Color.textSecondary)
    }
}

struct ButtonsPage: View {
    @State private var taps = 0

    var body: some View {
        Text("Toques: \(taps)")
        Button("Continuar") { taps += 1 }
            .buttonStyle(.primary)
        Button("Enviando") { taps += 1 }
            .buttonStyle(.primary)
            .buttonLoading(true)
        Button("Desativado") { taps += 1 }
            .buttonStyle(.primary)
            .disabled(true)
        Button { taps += 1 } label: { Label("Compartilhar", icon: .share) }
            .buttonStyle(.secondary)
        Button("Compartilhando") { taps += 1 }
            .buttonStyle(.secondary)
            .buttonLoading(true)
        Button("Secundário desativado") { taps += 1 }
            .buttonStyle(.secondary)
            .disabled(true)
        Button("Apagar tudo", role: .destructive) { taps += 1 }
            .buttonStyle(.primary)
        Button("Apagar alguns", role: .destructive) { taps += 1 }
            .buttonStyle(.secondary)
        Button(role: .destructive) { taps += 1 } label: { Label("Apagar um", icon: .delete) }
            .buttonStyle(.text)
        HStack {
            Button("Ver todas") { taps += 1 }
                .buttonStyle(.text)
            Button("Texto desativado") { taps += 1 }
                .buttonStyle(.text)
                .disabled(true)
            Spacer()
            Button { taps += 1 } label: { BankTappableIcon("Ajustes", icon: .settings) }
        }
        HStack(alignment: .top) {
            BankQuickAction(title: "Destaque", icon: .transfer, isProminent: true) { taps += 1 }
            BankQuickAction(title: "Comum", icon: .card) { taps += 1 }
        }
    }
}

struct CardsPage: View {
    @State private var taps = 0
    @State private var isHidden = false

    var body: some View {
        BankBalanceCard(
            "Saldo de exemplo",
            value: isHidden ? "R$ ••••" : "R$ 1.234,56",
            spokenValue: isHidden ? "Valor oculto" : nil,
            note: "Apoio embaixo do valor",
            isHidden: $isHidden
        )
        BankPaymentCard(brand: "Bank", kind: "Físico", lastDigits: "1234", holderName: "Ana Souza")
        BankPaymentCard(
            brand: "Bank", kind: "Virtual", lastDigits: "5678", holderName: "Ana Souza",
            gradient: .neutral, isBlocked: true
        )
        BankCard("Com título") {
            BankDetailRow(label: "Nome", value: "Valor")
        }
        BankCard("Com ação", action: BankCardAction("Ver todas") { taps += 1 }) {
            BankText("Toques: \(taps)")
        }
        VStack(alignment: .leading, spacing: Spacing.small) {
            BankText("Em destaque", .title)
            BankText("Texto de apoio em branco", .detail, color: .white)
        }
        .gradientCard()
        BankText("Neutro", .title).gradientCard(.neutral)
    }
}

struct FieldsPage: View {
    @State private var name = ""
    @State private var email = "ana@"
    @FocusState private var isNameFocused: Bool

    var body: some View {
        BankInputField("Nome", text: $name)
            .focused($isNameFocused)
        // A tela que usa o campo também pode abrir o teclado, como ao aparecer.
        Button("Preencher o nome") { isNameFocused = true }
            .buttonStyle(.secondary)
        BankText("Você digitou: \(name)")
        BankInputField("E-mail", text: $email, error: email.hasSuffix("@") ? "Confira o e-mail." : nil)
            .keyboardType(.emailAddress)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
    }
}

struct ControlsPage: View {
    @State private var amount: Decimal = 0
    @State private var isOn = false
    @State private var kind = "Todas"
    @State private var installments = 12
    @State private var bank = "Todos"
    @State private var month = "Junho"
    @State private var icon = BankIcon.gifts
    @State private var category = BankIcon.gifts

    private let kinds = ["Todas", "Entradas", "Saídas"]
    private let banks = ["Todos", "Banco Azul", "Banco Verde", "Banco Laranja", "Cooperativa Roxa"]
    private let months = ["Janeiro", "Fevereiro", "Março", "Abril", "Maio", "Junho"]
    private let icons: [(BankIcon, String)] = [
        (.groceries, "Carrinho"), (.food, "Talheres"), (.transport, "Carro"), (.utilities, "Raio"),
        (.gifts, "Presente"), (.pets, "Animal"), (.travel, "Viagem"), (.music, "Música"),
    ]
    private let categories: [(BankIcon, String)] = [
        (.groceries, "Mercado"), (.food, "Restaurante"), (.transport, "Transporte"), (.gifts, "Presentes"),
        (.music, "Um nome comprido, que ocupa a linha toda"),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.small) {
            BankAmountField("Valor", amount: $amount, size: .large)
            BankText("Centavos digitados: \(NSDecimalNumber(decimal: amount * 100).intValue)", .detail)
        }
        .surfaceCard()
        BankSegmentedPicker("Tipo", selection: $kind, options: kinds.map { BankPickerOption($0, $0) })
        BankText("Tipo escolhido: \(kind)")
        BankStepper("\(installments) parcelas", value: $installments, in: 6...48, step: 6).surfaceCard()
        VStack(alignment: .leading, spacing: Spacing.small) {
            BankToggle("Chave simples", isOn: $isOn)
            BankToggle("Chave com apoio", note: "O apoio explica o que a chave faz.", isOn: $isOn)
        }
        .surfaceCard()
        VStack(spacing: 0) {
            ForEach(kinds, id: \.self) { option in
                BankOptionRow("Opção \(option)", icon: .swatch, isSelected: kind == option) { kind = option }
            }
        }
        .surfaceCard()
        BankChipPicker("Banco", selection: $bank, options: banks.map { BankPickerOption($0, $0) })
        BankText("Banco escolhido: \(bank)")
        // Abre com a última marcada: a fila já começa nela.
        BankChipPicker("Mês", selection: $month, options: months.map { BankPickerOption($0, $0) })
        VStack(alignment: .leading, spacing: Spacing.medium) {
            BankIconPicker("Ícone", selection: $icon, options: icons.map { BankPickerOption($0.0, $0.1) }) { $0 }
            BankText("Ícone escolhido: \(icons.first { $0.0 == icon }?.1 ?? "")")
        }
        .surfaceCard()
        VStack(alignment: .leading, spacing: Spacing.medium) {
            BankIconChipPicker("Categoria", selection: $category, options: categories.map { BankPickerOption($0.0, $0.1) }) { $0 }
            BankText("Categoria escolhida: \(categories.first { $0.0 == category }?.1 ?? "")")
        }
        .surfaceCard()
    }
}

struct ListsPage: View {
    var body: some View {
        BankCard("Linhas") {
            BankListRow("Mercado", subtitle: "Compras", icon: .groceries, value: "− R$ 80,00")
            BankListRow("Salário", subtitle: "Entrada", icon: .salary, value: "+ R$ 5.000,00", valueColor: .income)
            BankListRow("Só com título", icon: .tag)
            BankListRow("Um título comprido, que ocupa mais de uma linha", subtitle: "Apoio", icon: .chart, value: "R$ 1,00")
        }
        BankCard("Título de mentira") {
            BankListRow("Texto de mentira", subtitle: "Exemplo", icon: .tag, value: "R$ 00,00")
            BankListRow("Outro texto de mentira", subtitle: "Exemplo", icon: .tag, value: "R$ 00,00")
        }
        .skeleton()
        // Com a maior letra do sistema, os quatro não cabem lado a lado.
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Spacing.medium) { badges }
            VStack(spacing: Spacing.medium) { badges }
        }
        .surfaceCard()
        BankStatusTag("Bloqueado", icon: .locked)
            .frame(maxWidth: .infinity)
            .gradientCard()
    }

    @ViewBuilder
    private var badges: some View {
        BankIconBadge(.bank)
        BankMonogramBadge("Az", color: .blue)
        BankMonogramBadge("Am", color: .yellow)
        BankMonogramBadge("P", color: .black)
    }
}

struct ContentPage: View {
    var body: some View {
        VStack(spacing: Spacing.medium) {
            BankDetailRow(label: "Nome", value: "Valor")
            BankDetailRow(label: "Com cor", value: "Entrada", valueColor: .income)
            BankDetailRow(label: "Um nome comprido", value: "Um valor comprido, que ocupa mais de uma linha")
        }
        .surfaceCard()
        BankSectionTitle("Título de seção")
        BankDivider()
        BankEmptyState("Nada por aqui", message: "O que você criar vai aparecer nesta tela.")
    }
}

struct ChartsPage: View {
    private let items = [
        BankBarChartItem("Mercado", icon: .groceries, amount: 820, value: "R$ 820,00"),
        BankBarChartItem("Transporte", icon: .transport, amount: 310, value: "R$ 310,00"),
        BankBarChartItem("Lazer", icon: .entertainment, amount: 95, value: "R$ 95,00")
    ]

    var body: some View {
        BankBarChart(items).surfaceCard()
        BankCard("Com os valores ocultos") {
            BankBarChart(
                items.map {
                    BankBarChartItem($0.id, icon: .tag, amount: 0, value: "R$ ••••", spokenValue: "Valor oculto")
                },
                showsBars: false
            )
        }
        BankCard("Progresso") {
            BankProgressBar("Limite usado", fraction: 0.4)
            BankProgressBar("Orçamento estourado", fraction: 1, color: .danger)
        }
    }
}

struct SheetsPage: View {
    @State private var isMessageShown = false
    @State private var isChoiceShown = false
    @State private var isStepShown = false
    @State private var stepNotice: BankNotice?
    @State private var isStepWorking = false
    @State private var choice = "Conta"

    var body: some View {
        Button("Abrir recado") { isMessageShown = true }
            .buttonStyle(.primary)
            .bottomSheet(isPresented: $isMessageShown) {
                BankBottomSheet("Em desenvolvimento", icon: .chart, message: "Esta área chega em uma próxima versão.") {
                    Button("Entendi") { isMessageShown = false }.buttonStyle(.primary)
                }
            }
        Button("Abrir escolha") { isChoiceShown = true }
            .buttonStyle(.secondary)
            .bottomSheet(isPresented: $isChoiceShown) {
                BankBottomSheet("De onde sai?") {
                    ForEach(["Conta", "Cartão", "Dinheiro"], id: \.self) { option in
                        BankOptionRow(option, isSelected: choice == option) {
                            choice = option
                            isChoiceShown = false
                        }
                    }
                }
            }
        BankText("Escolha: \(choice)")
        Button("Abrir etapa") { isStepShown = true }
            .buttonStyle(.secondary)
            .sheet(isPresented: $isStepShown) {
                BankStepLayout(
                    buttonTitle: "Continuar",
                    isWorking: isStepWorking,
                    notice: $stepNotice,
                    action: { isStepShown = false }
                ) {
                    BankText("Qual é o valor?", .title)
                    Button("Avisar") { stepNotice = BankNotice(.failure, "O aviso fica acima do botão") }
                        .buttonStyle(.secondary)
                    BankToggle("Trabalhando", isOn: $isStepWorking)
                    // Mais alto que a tela, para mostrar que o botão não rola junto.
                    ForEach(1..<20) { BankDetailRow(label: "Linha", value: "\($0)") }
                }
            }
        BankCover("Bank")
            .frame(height: 160)
            .clipShape(RoundedRectangle(cornerRadius: Radius.card))
    }
}

struct NoticesPage: View {
    @Binding var notice: BankNotice?

    var body: some View {
        HStack(spacing: Spacing.large) {
            BankLoader()
            BankOutcomeMark(.success)
            BankOutcomeMark(.failure)
        }
        .surfaceCard()
        BankLoadingState()
            .frame(maxWidth: .infinity)
        Button("Mostrar sucesso") { notice = BankNotice(.success, "Cartão bloqueado") }
            .buttonStyle(.primary)
        Button("Mostrar erro") { notice = BankNotice(.failure, "Não foi possível bloquear o cartão.") }
            .buttonStyle(.primary)
    }
}

struct ErrorsPage: View {
    @State private var retries = 0

    var body: some View {
        BankInlineError(message: "Confira o que você digitou.")
        BankErrorState(message: "Não foi possível carregar.") {
            retries += 1
            // Uma espera como a de uma busca de verdade, para o botão mostrar que está tentando.
            try? await Task.sleep(for: .seconds(2))
        }
        Text("Tentativas: \(retries)")
    }
}
