import SwiftUI

/// Linha com um selo opcional, título e, se precisar, apoio e valor. Com letras muito grandes, o valor vai para baixo do título.
///
/// O VoiceOver lê tudo junto, na ordem da tela. Em um `brandCard` ou em um `gradientCard`, todos os textos têm a cor do card:
/// verde e vermelho não se leem sobre a cor de um banco.
public struct BankListRow: View {
    let title: String
    let subtitle: String?
    let subtitleColor: Color?
    let badge: BankBadge?
    let value: String?
    let valueColor: Color
    let showsDisclosure: Bool
    let spokenSubtitle: String?
    let spokenValue: String?

    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.cardInk) private var cardInk

    public init(
        _ title: String,
        subtitle: String? = nil,
        icon: BankIcon,
        value: String? = nil,
        valueColor: Color = .primary
    ) {
        self.init(title, subtitle: subtitle, badge: .icon(icon), value: value, valueColor: valueColor)
    }

    /// - Parameters:
    ///   - subtitleColor: `danger` para um apoio que avisa de um problema.
    ///   - badge: `nil` deixa a linha só com os textos, como dentro de um `insetCard()`.
    ///   - showsDisclosure: a seta de que a linha abre outra tela. Em uma `List`, o `NavigationLink` já põe a dele.
    ///   - spokenSubtitle: o que o VoiceOver lê no lugar do apoio, como "parcela 1 de 3" para "1/3".
    ///   - spokenValue: o que o VoiceOver lê no lugar do valor, como "Saída de R$ 80,00" para "− R$ 80,00".
    public init(
        _ title: String,
        subtitle: String? = nil,
        subtitleColor: Color? = nil,
        badge: BankBadge?,
        value: String? = nil,
        valueColor: Color = .primary,
        showsDisclosure: Bool = false,
        spokenSubtitle: String? = nil,
        spokenValue: String? = nil
    ) {
        self.title = title
        self.subtitle = subtitle
        self.subtitleColor = subtitleColor
        self.badge = badge
        self.value = value
        self.valueColor = valueColor
        self.showsDisclosure = showsDisclosure
        self.spokenSubtitle = spokenSubtitle
        self.spokenValue = spokenValue
    }

    public var body: some View {
        let texts = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
            : AnyLayout(HStackLayout(spacing: Spacing.small))

        HStack(spacing: Spacing.medium) {
            if let badge {
                BadgeView(badge: badge)
                    // Com letra grande, a largura faz mais falta ao texto do que ao selo.
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            }
            texts {
                VStack(alignment: .leading, spacing: 2) {
                    BankText(title, .label)
                    if let subtitle { 
                        BankText(subtitle, .caption, color: cardInk ?? subtitleColor, spokenText: spokenSubtitle)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                if let value {
                    BankText(value, .value, color: cardInk ?? valueColor, spokenText: spokenValue)
                        // Um valor espremido é difícil de ler: a largura é dele primeiro, e quem quebra é o título.
                        .layoutPriority(1)
                }
            }
            if showsDisclosure {
                BankIconView(.disclosure, relativeTo: .subheadline)
                    .foregroundStyle(cardInk ?? Color.textSecondary)
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            }
        }
        .padding(.vertical, Spacing.small)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    VStack(spacing: Spacing.medium) {
        BankListRow("Mercado", subtitle: "Compras", icon: .groceries, value: "− R$ 80,00")
        BankListRow("Salário", icon: .salary, value: "+ R$ 5.000,00", valueColor: .income)
    }
    .padding()
}
