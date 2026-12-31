import SwiftUI

/// Uma ou duas letras em um círculo colorido, para o que tem marca própria, como um banco.
/// É do tamanho do `BankIconBadge` e, como ele, é decorativo: o nome fica no texto ao lado.
///
/// As letras saem em preto ou em branco, o que der mais contraste com a cor recebida.
/// Sobre um cartão colorido, o círculo usa a cor do texto dele: a do banco sumiria no fundo.
public struct BankMonogramBadge: View {
    let letters: String
    let color: Color

    @Environment(\.self) private var environment
    @Environment(\.cardInk) private var cardInk
    @ScaledMetric private var diameter: CGFloat

    public init(_ letters: String, color: Color) {
        self.init(letters, color: color, size: .regular)
    }

    init(_ letters: String, color: Color, size: BadgeSize) {
        self.letters = letters
        self.color = color
        _diameter = ScaledMetric(wrappedValue: size.diameter, relativeTo: size.textStyle)
    }

    public var body: some View {
        let fill = cardInk ?? color
        Text(letters)
            // Proporcional ao círculo, que já acompanha o tamanho da letra do sistema.
            .font(.system(size: diameter * 0.35, weight: .semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .foregroundStyle(Self.ink(on: fill.resolve(in: environment)))
            .padding(.horizontal, Spacing.xSmall)
            .frame(width: diameter, height: diameter)
            .background(fill, in: Circle())
            .accessibilityHidden(true)
    }

    /// Entre preto e branco, um dos dois sempre passa de 4,5:1.
    static func ink(on background: Color.Resolved) -> Color {
        let luminance = 0.2126 * background.linearRed + 0.7152 * background.linearGreen + 0.0722 * background.linearBlue
        let withBlack = (luminance + 0.05) / 0.05
        let withWhite = 1.05 / (luminance + 0.05)
        return withBlack >= withWhite ? .black : .white
    }
}

#Preview {
    HStack(spacing: Spacing.medium) {
        BankMonogramBadge("Az", color: .blue)
        BankMonogramBadge("Am", color: .yellow)
        BankIconBadge(.tag)
    }
    .padding()
}
