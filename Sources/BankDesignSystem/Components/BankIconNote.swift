import SwiftUI

/// Frase de apoio com um ícone pequeno, como o que o app pode ou não fazer com os dados.
public struct BankIconNote: View {
    let text: String
    let icon: BankIcon

    public init(_ text: String, icon: BankIcon) {
        self.text = text
        self.icon = icon
    }

    public var body: some View {
        HStack(alignment: .top, spacing: Spacing.small) {
            BankIconView(icon, size: 20, relativeTo: .footnote)
                .foregroundStyle(Color.textSecondary)
            BankText(text, .caption)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    VStack {
        BankIconNote("Lê o saldo e os lançamentos", icon: .check)
        BankIconNote("Não faz Pix nem bloqueia o cartão", icon: .locked)
    }
    .padding()
}
