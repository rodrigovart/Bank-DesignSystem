import SwiftUI

/// Linha com ícone, título e, se precisar, apoio e valor. Com letras muito grandes, o valor vai para baixo do título.
///
/// O VoiceOver lê tudo junto. Para outra leitura, aplique `accessibilityElement(children: .ignore)`
/// e um `accessibilityLabel` por fora.
public struct ListRow: View {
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
            IconBadge(icon)
                // Com letra grande, a largura faz mais falta ao texto do que ao ícone.
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            texts {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.subheadline.weight(.medium))
                    if let subtitle { Text(subtitle).textRole(.caption) }
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                if let value {
                    Text(value)
                        .font(.subheadline.weight(.semibold))
                        .monospacedDigit()
                        .foregroundStyle(valueColor)
                        // Um valor partido em duas linhas é difícil de ler: ele encolhe, e quem quebra é o título.
                        .lineLimit(1)
                        .minimumScaleFactor(TextRole.minimumAmountScale)
                        .layoutPriority(1)
                }
            }
        }
        .padding(.vertical, Spacing.small)
        .accessibilityElement(children: .combine)
    }
}

/// Ícone dentro de um círculo suave, para reconhecer uma linha de longe. É decorativo, como o `IconView`.
public struct IconBadge: View {
    let icon: BankIcon

    @ScaledMetric(relativeTo: .subheadline) private var diameter = 40

    public init(_ icon: BankIcon) {
        self.icon = icon
    }

    public var body: some View {
        IconView(icon, size: 20, relativeTo: .subheadline)
            .foregroundStyle(Color.brandPrimary)
            .frame(width: diameter, height: diameter)
            .background(Color.brandTint, in: Circle())
    }
}

/// Selo curto de estado sobre uma imagem ou um card, como "Bloqueado". É legível sobre qualquer fundo.
public struct StatusTag: View {
    let title: String
    let icon: BankIcon

    public init(_ title: String, icon: BankIcon) {
        self.title = title
        self.icon = icon
    }

    public var body: some View {
        Label(title, icon: icon, size: 18, relativeTo: .subheadline)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, Spacing.medium)
            .padding(.vertical, Spacing.small)
            .background(Color.scrim, in: Capsule())
            // Um selo é curto e fica sobre outra coisa: maior que isto, a palavra se parte ao meio.
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}

public extension View {
    /// Transforma a tela, montada com dados de mentira, no desenho do que está carregando.
    /// Não aceita toques, e o VoiceOver diz só "Carregando", sem ler os dados de mentira.
    func skeleton() -> some View {
        redacted(reason: .placeholder)
            .disabled(true)
            .accessibilityHidden(true)
            // Em um elemento à parte: com o nome na própria view, os textos de dentro continuam expostos.
            .overlay {
                Color.clear
                    .allowsHitTesting(false)
                    .accessibilityElement()
                    .accessibilityLabel("Carregando")
            }
    }
}

#Preview {
    VStack(spacing: Spacing.medium) {
        ListRow("Mercado", subtitle: "Compras", icon: .groceries, value: "− R$ 80,00")
        ListRow("Salário", icon: .salary, value: "+ R$ 5.000,00", valueColor: .income)
        ListRow("Carregando", subtitle: "Exemplo", icon: .tag, value: "R$ 0,00").skeleton()
        StatusTag("Bloqueado", icon: .locked)
    }
    .padding()
}
