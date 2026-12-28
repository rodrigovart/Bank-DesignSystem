import SwiftUI

/// Selo curto de estado sobre uma imagem ou um card, como "Bloqueado". É legível sobre qualquer fundo.
public struct BankStatusTag: View {
    let title: String
    let icon: BankIcon

    public init(_ title: String, icon: BankIcon) {
        self.title = title
        self.icon = icon
    }

    public var body: some View {
        Label(title, icon: icon, size: 18, relativeTo: .subheadline)
            .font(TextRole.value.font)
            .foregroundStyle(.white)
            .padding(.horizontal, Spacing.medium)
            .padding(.vertical, Spacing.small)
            .background(Color.scrim, in: Capsule())
            // Um selo é curto e fica sobre outra coisa: maior que isto, a palavra se parte ao meio.
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}

#Preview {
    BankStatusTag("Bloqueado", icon: .locked).padding()
}
