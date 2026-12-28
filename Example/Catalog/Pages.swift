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

struct ButtonsPage: View {
    @State private var taps = 0

    var body: some View {
        Button("Continuar") { taps += 1 }
            .buttonStyle(.primary)
        Button("Desativado") { taps += 1 }
            .buttonStyle(.primary)
            .disabled(true)
        HStack(alignment: .top) {
            QuickAction(title: "Destaque", systemImage: "arrow.left.arrow.right", isProminent: true) { taps += 1 }
            QuickAction(title: "Comum", systemImage: "creditcard") { taps += 1 }
        }
        Text("Toques: \(taps)")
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
    }
}

struct ErrorsPage: View {
    @State private var retries = 0

    var body: some View {
        InlineError(message: "Confira o que você digitou.")
        ErrorStateView(message: "Não foi possível carregar.") { retries += 1 }
        Text("Tentativas: \(retries)")
    }
}
