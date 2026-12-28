import SwiftUI

/// Lista ou tela sem conteúdo. Diz o que falta e, se ajudar, quando algo vai aparecer.
public struct BankEmptyState: View {
    let title: String
    let icon: BankIcon
    let message: String?

    public init(_ title: String, icon: BankIcon = .empty, message: String? = nil) {
        self.title = title
        self.icon = icon
        self.message = message
    }

    public var body: some View {
        ContentUnavailableView {
            Label {
                Text(title)
            } icon: {
                BankIconView(icon, size: 48, relativeTo: .largeTitle)
            }
        } description: {
            // O cinza do sistema tem pouco contraste neste fundo.
            if let message { Text(message).foregroundStyle(Color.textSecondary) }
        }
    }
}

#Preview {
    BankEmptyState("Nenhuma transação", message: "Suas compras vão aparecer aqui.")
}
