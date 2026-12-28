import SwiftUI

/// Rótulo de um botão ou link que só tem o ícone: dá a área de toque e o nome para o VoiceOver.
public struct BankTappableIcon: View {
    let title: String
    let icon: BankIcon

    /// - Parameter title: o que acontece ao tocar. Não aparece na tela.
    public init(_ title: String, icon: BankIcon) {
        self.title = title
        self.icon = icon
    }

    public var body: some View {
        BankIconView(icon, size: 24, relativeTo: .title3)
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(Rectangle())
            .accessibilityElement()
            .accessibilityLabel(title)
    }
}

#Preview {
    Button {} label: { BankTappableIcon("Ajustes", icon: .settings) }
}
