import SwiftUI

/// Botão que mostra o valor escolhido e abre a escolha de outro, como o mês de uma tela. Cabe em uma barra de navegação.
public struct BankPickerButton: View {
    let title: String
    let value: String
    let icon: BankIcon
    let spokenValue: String
    let action: () -> Void

    /// - Parameters:
    ///   - title: o que está sendo escolhido, como "Mês". Não aparece na tela, só para o VoiceOver.
    ///   - spokenValue: o que o VoiceOver lê, quando o valor na tela está abreviado, como "Jan 2026".
    public init(_ title: String, value: String, icon: BankIcon, spokenValue: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.value = value
        self.icon = icon
        self.spokenValue = spokenValue ?? value
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.xSmall) {
                BankIconView(icon)
                Text(verbatim: value)
            }
            .padding(.horizontal, Spacing.small)
        }
        .buttonStyle(.text)
        .accessibilityLabel("\(title): \(spokenValue)")
        .accessibilityHint("Toque para trocar")
    }
}

#Preview {
    BankPickerButton("Mês", value: "Jan 2026", icon: .calendar, spokenValue: "janeiro de 2026") {}
}
