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
                    IconView(icon, size: 32)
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
            Text("R$ 1.234,56").textRole(.amount)
            Text("Título da tela").textRole(.title)
            Text("Nome da seção").textRole(.heading)
            Text("Texto comum").textRole(.body)
            Text("Texto de apoio").textRole(.detail)
            Text("Nota no fim do bloco").textRole(.caption)
        }
        .surfaceCard()
        VStack(alignment: .leading, spacing: Spacing.medium) {
            HighlightedValue(label: "Total", value: "R$ 1.234,56")
            HighlightedValue(label: "Com cor", value: "R$ 1.234.567.890,12")
                .foregroundStyle(Color.brandPrimary)
        }
        .surfaceCard()
        Paragraph("Um parágrafo tem mais de uma frase. Ele ocupa a largura toda e quebra em quantas linhas precisar.")
        Paragraph("Este é um parágrafo de apoio, com a cor de texto secundário.")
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
        HStack {
            Button("Ver todas") { taps += 1 }
                .buttonStyle(.text)
            Button("Texto desativado") { taps += 1 }
                .buttonStyle(.text)
                .disabled(true)
            Spacer()
            Button { taps += 1 } label: { TappableIcon("Ajustes", icon: .settings) }
        }
        HStack(alignment: .top) {
            QuickAction(title: "Destaque", icon: .transfer, isProminent: true) { taps += 1 }
            QuickAction(title: "Comum", icon: .card) { taps += 1 }
        }
    }
}

struct CardsPage: View {
    @State private var taps = 0

    var body: some View {
        Card("Com título") {
            DetailRow(label: "Nome", value: "Valor")
        }
        Card("Com ação", action: CardAction("Ver todas") { taps += 1 }) {
            Text("Toques: \(taps)").textRole(.body)
        }
        VStack(alignment: .leading, spacing: Spacing.small) {
            Text("Em destaque").textRole(.title)
            Text("Texto de apoio em branco").foregroundStyle(.white).textRole(.detail)
        }
        .gradientCard()
        Text("Neutro").textRole(.title).gradientCard(.neutral)
    }
}

struct FieldsPage: View {
    @State private var name = ""
    @State private var email = "ana@"
    @FocusState private var isNameFocused: Bool

    var body: some View {
        InputField("Nome", text: $name)
            .focused($isNameFocused)
        // A tela que usa o campo também pode abrir o teclado, como ao aparecer.
        Button("Preencher o nome") { isNameFocused = true }
            .buttonStyle(.secondary)
        Text("Você digitou: \(name)").textRole(.body)
        InputField("E-mail", text: $email, error: email.hasSuffix("@") ? "Confira o e-mail." : nil)
            .keyboardType(.emailAddress)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
    }
}

struct ListsPage: View {
    var body: some View {
        Card("Linhas") {
            ListRow("Mercado", subtitle: "Compras", icon: .groceries, value: "− R$ 80,00")
            ListRow("Salário", subtitle: "Entrada", icon: .salary, value: "+ R$ 5.000,00", valueColor: .income)
            ListRow("Só com título", icon: .tag)
            ListRow("Um título comprido, que ocupa mais de uma linha", subtitle: "Apoio", icon: .chart, value: "R$ 1,00")
        }
        Card("Título de mentira") {
            ListRow("Texto de mentira", subtitle: "Exemplo", icon: .tag, value: "R$ 00,00")
            ListRow("Outro texto de mentira", subtitle: "Exemplo", icon: .tag, value: "R$ 00,00")
        }
        .skeleton()
        StatusTag("Bloqueado", icon: .locked)
            .frame(maxWidth: .infinity)
            .gradientCard()
    }
}

struct ContentPage: View {
    var body: some View {
        VStack(spacing: Spacing.medium) {
            DetailRow(label: "Nome", value: "Valor")
            DetailRow(label: "Com cor", value: "Entrada", valueColor: .income)
            DetailRow(label: "Um nome comprido", value: "Um valor comprido, que ocupa mais de uma linha")
        }
        .surfaceCard()
        Text("Título de seção").sectionCaption()
        EmptyStateView("Nada por aqui", message: "O que você criar vai aparecer nesta tela.")
    }
}

struct NoticesPage: View {
    @Binding var notice: Notice?

    // TEMPORÁRIO: variantes da investigação do `testNotices`. Sai antes da revisão.
    private let variant = UserDefaults.standard.string(forKey: "variant") ?? "controle"

    var body: some View {
        HStack(spacing: Spacing.large) {
            switch variant {
            case "sem-loader": Color.clear.frame(width: 24, height: 24)
            case "loader-escondido": Loader().accessibilityHidden(true)
            default: Loader()
            }
            if variant == "sem-marcas" {
                Color.clear.frame(width: 64, height: 64)
            } else {
                OutcomeMark(.success)
                OutcomeMark(.failure)
            }
        }
        .surfaceCard()
        if variant == "sem-loader" {
            VStack(spacing: Spacing.medium) {
                Color.clear.frame(width: 40, height: 40)
                Text("Carregando").font(.subheadline).foregroundStyle(Color.textSecondary)
            }
            .frame(maxWidth: .infinity)
        } else {
            LoadingStateView()
                .frame(maxWidth: .infinity)
        }
        Button("Mostrar sucesso") { notice = Notice(.success, "Cartão bloqueado") }
            .buttonStyle(.primary)
        Button("Mostrar erro") { notice = Notice(.failure, "Não foi possível bloquear o cartão.") }
            .buttonStyle(.primary)
    }
}

struct ErrorsPage: View {
    @State private var retries = 0

    var body: some View {
        InlineError(message: "Confira o que você digitou.")
        ErrorStateView(message: "Não foi possível carregar.") {
            retries += 1
            // Uma espera como a de uma busca de verdade, para o botão mostrar que está tentando.
            try? await Task.sleep(for: .seconds(2))
        }
        Text("Tentativas: \(retries)")
    }
}
