import SwiftUI

public enum Spacing {
    public static let xSmall: CGFloat = 4
    public static let small: CGFloat = 8
    public static let medium: CGFloat = 16
    public static let large: CGFloat = 24
}

public enum Radius {
    public static let control: CGFloat = 14
    public static let card: CGFloat = 20
    static let sheet: CGFloat = 28
}

public extension View {
    /// Bloco de conteúdo sobre o fundo do app.
    func surfaceCard() -> some View {
        padding(Spacing.medium)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.surface, in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
    }

    /// Sombra do que flutua sobre a tela, como um aviso.
    func floatingShadow() -> some View {
        shadow(color: .black.opacity(0.2), radius: 12, y: 4)
    }

    /// Fundo padrão das telas, inclusive das que usam `List` ou `Form`.
    func appBackground() -> some View {
        scrollContentBackground(.hidden)
            .background(Color.appBackground)
    }
}
