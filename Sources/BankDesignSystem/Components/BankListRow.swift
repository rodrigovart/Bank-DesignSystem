import SwiftUI

/// Linha com ícone, título e, se precisar, apoio e valor. Com letras muito grandes, o valor vai para baixo do título.
///
/// O VoiceOver lê tudo junto. Para outra leitura, aplique `accessibilityElement(children: .ignore)`
/// e um `accessibilityLabel` por fora.
public struct BankListRow: View {
    let title: String
    let subtitle: String?
    let icon: BankIcon
    let value: String?
    let valueColor: Color

    @Environment(\.dynamicTypeSize) private var typeSize

    public init(
        _ title: String,
        subtitle: String? = nil,
        icon: BankIcon,
        value: String? = nil,
        valueColor: Color = .primary
    ) {
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
        self.value = value
        self.valueColor = valueColor
    }

    public var body: some View {
        let texts = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
            : AnyLayout(HStackLayout(spacing: Spacing.small))

        HStack(spacing: Spacing.medium) {
            BankIconBadge(icon)
                // Com letra grande, a largura faz mais falta ao texto do que ao ícone.
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            texts {
                VStack(alignment: .leading, spacing: 2) {
                    BankText(title, .label)
                    if let subtitle { BankText(subtitle, .caption) }
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                if let value {
                    BankText(value, .value, color: valueColor)
                        // Um valor espremido é difícil de ler: a largura é dele primeiro, e quem quebra é o título.
                        .layoutPriority(1)
                }
            }
        }
        .padding(.vertical, Spacing.small)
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
