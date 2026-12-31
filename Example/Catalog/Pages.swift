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
    // O nome mais longo precisa caber em uma linha, também com letra grande.
    @ScaledMetric(relativeTo: .caption) private var cellWidth = 100

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: cellWidth), alignment: .top)], spacing: Spacing.large) {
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
    @State private var isHidden = false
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
            BankVisibilityToggle(isHidden: $isHidden)
            Button { taps += 1 } label: { BankTappableIcon("Ajustes", icon: .settings) }
        }
        BankQuickActionGrid {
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
            value: isHidden ? BankHiddenAmount.text : "R$ 1.234,56",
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
    @State private var code = ""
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
        BankCodeField("Código", code: $code, length: 12)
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
            BankListRow("Banco Azul", subtitle: "Atualizado hoje", badge: .monogram("Az", .blue), value: "R$ 860,10")
            BankListRow(
                "Reconecte o banco", subtitle: "Sem dados novos", subtitleColor: .danger,
                badge: .alert(.offline), showsDisclosure: true
            )
            BankListRow("Sem selo", subtitle: "12 jan", badge: nil, value: "R$ 38,40").insetCard()
            BankDivider()
            BankDetailRow(label: "Total", value: "R$ 1.234,56", isTotal: true)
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
        ForEach([BankBrand.nubank, .c6, .bradesco, nil], id: \.self) { brand in
            VStack(alignment: .leading, spacing: Spacing.small) {
                BankListRow(brand?.rawValue.capitalized ?? "Outro banco", subtitle: "Atualizado hoje", badge: brand.map { .brand($0, initials: "Br") } ?? .icon(.bank))
                BankListRow("Cartão final 1234", subtitle: "Vence em 31 de janeiro", badge: nil, value: "R$ 850,65")
                BankProgressBar("Limite usado", fraction: 0.4)
                BankDetailRow(label: "Limite usado", value: "R$ 3.240,00")
            }
            .brandCard(brand)
        }
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 60))], spacing: Spacing.medium) {
            ForEach(BankBrand.allCases, id: \.self) { BankBrandBadge($0, initials: String($0.rawValue.prefix(2)).capitalized) }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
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
        BankScreenHeader("Banco conectado", message: "Os lançamentos dos últimos meses estão chegando.", badge: .icon(.check))
        BankCodeCard("ABCD2345EFGH", note: "Vale por 9:58 e só uma vez")
        BankIconNote("O app só lê os seus dados. Neste modo, não dá para fazer Pix.", icon: .locked)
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
                items.map { BankBarChartItem($0.id, icon: .tag, amount: 0, value: BankHiddenAmount.text) }
            )
        }
        BankCard("Progresso") {
            BankProgressBar("Limite usado", fraction: 0.4)
            BankProgressBar("Orçamento estourado", fraction: 1, color: .danger)
        }
    }
}

struct DonutPage: View {
    private let items = [
        BankDonutChartItem("Aluguel", icon: .housing, amount: 1800, value: "R$ 1.800,00"),
        BankDonutChartItem("Mercado", icon: .groceries, amount: 600, value: "R$ 600,00"),
        BankDonutChartItem("Restaurante", icon: .food, amount: 240, value: "R$ 240,00"),
        BankDonutChartItem("Transporte", icon: .transport, amount: 180, value: "R$ 180,00"),
        BankDonutChartItem("Saúde", icon: .health, amount: 120, value: "R$ 120,00"),
        BankDonutChartItem("Outras", icon: .other, amount: 60, value: "R$ 60,00")
    ]

    var body: some View {
        BankCard("Para onde foi") {
            BankDonutChart("Gastos", total: "R$ 3.000,00", items: items)
        }
        BankCard("Sem ícones") {
            BankDonutChart("Total", total: "R$ 900,00", items: [
                BankDonutChartItem("Renda fixa", amount: 600, value: "R$ 600,00"),
                BankDonutChartItem("Ações", amount: 300, value: "R$ 300,00")
            ])
        }
        BankCard("Com os valores ocultos") {
            BankDonutChart(
                "Gastos",
                total: BankHiddenAmount.text,
                items: [BankDonutChartItem("Lazer", icon: .entertainment, amount: 1, value: BankHiddenAmount.text)]
            )
        }
    }
}

struct ColumnsPage: View {
    @State private var month = 11
    @State private var category = BankIcon.groceries

    private let names = [
        "Fevereiro", "Março", "Abril", "Maio", "Junho", "Julho",
        "Agosto", "Setembro", "Outubro", "Novembro", "Dezembro", "Janeiro"
    ]
    private let expenses = [5100, 4900, 5500, 4700, 5300, 6200, 5000, 4950, 5600, 6100, 8000, 3500]
    private let categories: [(BankIcon, String)] = [
        (.groceries, "Mercado"), (.food, "Restaurante"), (.transport, "Transporte"), (.entertainment, "Lazer")
    ]

    var body: some View {
        BankPickerButton("Mês", value: names[month], icon: .calendar) { month = 0 }
        BankColumnChart(
            "Entradas e gastos por mês",
            items: names.enumerated().map { index, name in
                let income = index == 10 ? 11_100 : 7400
                return BankColumnChartItem(
                    index, label: String(name.prefix(1)), name: name, amounts: [Decimal(income), Decimal(expenses[index])],
                    value: "Entradas R$ \(income), gastos R$ \(expenses[index])"
                )
            },
            series: ["Entradas", "Gastos"],
            average: BankColumnChartAverage("Média gasta R$ 5.404", amount: 5404),
            selection: $month
        )
        .surfaceCard()
        BankText("Mês escolhido: \(names[month])")
        BankChipPicker("Categoria", selection: $category, options: categories.map { BankPickerOption($0.0, $0.1) }) {
            .icon($0)
        }
        BankColumnChart(
            "Gastos por mês",
            items: names.suffix(6).enumerated().map { index, name in
                BankColumnChartItem(
                    index + 6, label: String(name.prefix(3)), name: "\(name), só gastos",
                    amounts: [Decimal(expenses[index + 6])], value: "R$ \(expenses[index + 6])"
                )
            },
            series: ["Gastos"],
            selection: $month
        )
        .surfaceCard()
    }
}

struct SummariesPage: View {
    @State private var flow = "Entradas"

    var body: some View {
        BankBalanceCard("Saldo do mês", value: "R$ 3.854,40") {
            BankDivider().padding(.vertical, Spacing.small)
            BankAdaptiveRow {
                BankFlowTotal("Entradas", value: "R$ 7.400,00", direction: .incoming)
                BankFlowTotal("Gastos", value: "R$ 3.545,60", direction: .outgoing)
            }
        }
        BankBalanceCard("Livre para gastar", value: "R$ 1.285,70", note: "Cerca de R$ 98,90 por dia") {
            BankProgressBar("Orçamento usado", fraction: 0.68)
            BankDetailRow(label: "Gastou", value: "R$ 3.545,60")
        }
        BankAdaptiveRow {
            BankChoiceCard(isSelected: flow == "Entradas") { flow = "Entradas" } content: {
                BankFlowTotal("Entradas", value: "R$ 7.400,00", direction: .incoming)
            }
            BankChoiceCard(isSelected: flow == "Gastos") { flow = "Gastos" } content: {
                BankFlowTotal("Gastos", value: "R$ 3.545,60", direction: .outgoing)
            }
        }
        BankText("Mostrando: \(flow)")
        BankCard("Compras", note: "9 compras") { BankDetailRow(label: "Total", value: "R$ 850,65") }
    }
}

struct BudgetPage: View {
    @State private var isPaid = false
    @State private var answer = "nenhuma"

    var body: some View {
        VStack(spacing: 0) {
            BankBudgetRow(
                "Roupa", badge: .icon(.clothing), value: "R$ 133,30", fraction: 1,
                limit: "de R$ 120,00", status: "R$ 13,30 acima", isOver: true
            )
            BankBudgetRow(
                "Assinaturas", badge: .icon(.subscriptions), value: "R$ 44,90", fraction: 0.5,
                limit: "de R$ 90,00", status: "restam R$ 45,10", note: "R$ 23,90 ainda a pagar"
            )
            BankBudgetRow(
                "Oculto", badge: .icon(.hidden), value: BankHiddenAmount.text, fraction: 0.5,
                limit: "de \(BankHiddenAmount.text)"
            )
        }
        .surfaceCard()
        HStack(spacing: Spacing.small) {
            BankListRow("Internet", subtitle: "Vence em 3 dias", icon: .utilities, value: "R$ 99,90")
            BankCheckButton("Internet paga", isOn: $isPaid)
        }
        .surfaceCard()
        BankQuestionCard(
            "Armazenamento é conta fixa?",
            message: "R$ 9,90 por volta do dia 23, há 3 meses",
            badge: .icon(.recurring),
            confirm: BankCardAction("Adicionar") { answer = "adicionar" },
            decline: BankCardAction("Não é") { answer = "não é" }
        )
        BankText("Resposta: \(answer)")
    }
}

struct ChoicesPage: View {
    @State private var bank = "Azul"
    @State private var bill = "Aberta"
    @State private var day: Int? = 24
    @State private var closing = 24

    private let banks: [(name: String, letters: String, color: Color)] = [
        ("Azul", "Az", .blue), ("Preto", "Pr", .black)
    ]

    var body: some View {
        BankAdaptiveRow {
            ForEach(banks, id: \.name) { item in
                BankChoiceCard(isSelected: bank == item.name) { bank = item.name } content: {
                    BankListRow(item.name, badge: .monogram(item.letters, item.color))
                }
            }
        }
        BankChipPicker("Conta", selection: $bank, options: banks.map { BankPickerOption($0.name, "Banco \($0.name)") }) { name in
            banks.first { $0.name == name }.map { .color($0.color) }
        }
        BankSegmentedPicker("Fatura", selection: $bill, options: [
            BankPickerOption("Paga", "Paga", note: "1º jan"),
            BankPickerOption("Aberta", "Aberta", note: "1º fev"),
            BankPickerOption("Próxima", "Próxima", note: "1º mar")
        ])
        BankStepper("Banco Azul, dia \(closing)", badge: .monogram("Az", .blue), value: $closing, in: 1...31).surfaceCard()
        BankCard("Que dia a fatura fecha?") {
            BankDayPicker("Dia do fechamento", selection: $day)
            BankText("Dia escolhido: \(day ?? 0)")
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
    @State private var undone = 0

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
        Button("Mostrar com botão") {
            notice = BankNotice(.success, "Categoria trocada", actionTitle: "Desfazer") { undone += 1 }
        }
        .buttonStyle(.secondary)
        BankText("Desfeitas: \(undone)")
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
