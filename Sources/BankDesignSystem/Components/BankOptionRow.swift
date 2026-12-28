import SwiftUI

/// Uma opção de uma lista em que só uma fica marcada, como a aparência do app.
public struct BankOptionRow: View {
    let title: String
    let icon: BankIcon?
    let isSelected: Bool
    let select: () -> Void

    public init(_ title: String, icon: BankIcon? = nil, isSelected: Bool, select: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.isSelected = isSelected
        self.select = select
    }

    public var body: some View {
        Button(action: select) {
            HStack(spacing: Spacing.medium) {
                if let icon { BankIconView(icon).foregroundStyle(Color.brandPrimary) }
                BankText(title, color: .primary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                // Transparente em vez de ausente: o texto não muda de largura quando a opção é marcada.
                BankIconView(.check)
                    .foregroundStyle(Color.brandPrimary)
                    .opacity(isSelected ? 1 : 0)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        // Sem estilo próprio, uma linha de `List` acionaria todos os botões que tem.
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    VStack(spacing: 0) {
        BankOptionRow("Claro", isSelected: true) {}
        BankOptionRow("Escuro", isSelected: false) {}
    }
    .padding()
}
