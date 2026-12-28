import SwiftUI

/// Um ícone que acompanha o tamanho da letra. É decorativo: o VoiceOver lê o texto ao lado,
/// ou o `accessibilityLabel` do botão, quando ele só tem o ícone.
///
/// É imagem, e não a letra da fonte de ícones: como texto, ele aparece para a acessibilidade
/// do sistema com o nome em inglês, mesmo escondido.
public struct BankIconView: View {
    let icon: BankIcon
    @ScaledMetric private var size: CGFloat

    public init(_ icon: BankIcon, size: CGFloat = 20, relativeTo textStyle: Font.TextStyle = .body) {
        self.icon = icon
        _size = ScaledMetric(wrappedValue: size, relativeTo: textStyle)
    }

    public var body: some View {
        icon.image(size: size)
            .accessibilityHidden(true)
    }
}

public extension Label where Title == Text, Icon == BankIconView {
    /// Com outra fonte no texto, passe o tamanho e o estilo dela: o ícone não segue o `.font` do `Label`.
    @MainActor
    init(_ title: String, icon: BankIcon, size: CGFloat = 20, relativeTo textStyle: Font.TextStyle = .body) {
        self.init { Text(title) } icon: { BankIconView(icon, size: size, relativeTo: textStyle) }
    }
}

public extension Image {
    /// Para onde o sistema só aceita `Image`, como a barra de abas. No resto, prefira `BankIconView`,
    /// que acompanha o tamanho da letra.
    init(icon: BankIcon) {
        self = icon.image(size: 24)
    }
}

#Preview {
    LazyVGrid(columns: [GridItem(.adaptive(minimum: 64))], spacing: Spacing.medium) {
        ForEach(BankIcon.allCases, id: \.self) { BankIconView($0, size: 32) }
    }
    .padding()
}
