import SwiftUI

/// Quanto entrou ou quanto saiu em um período. Serve dentro de um `gradientCard` e sobre um card comum.
public struct BankFlowTotal: View {
    public enum Direction: Sendable {
        case incoming, outgoing

        var icon: BankIcon {
            switch self {
            case .incoming: .incoming
            case .outgoing: .outgoing
            }
        }

        var color: Color {
            switch self {
            case .incoming: .income
            case .outgoing: .danger
            }
        }
    }

    let title: String
    let value: String
    let spokenValue: String?
    let direction: Direction

    /// - Parameter spokenValue: o que o VoiceOver lê, quando não é o mesmo da tela.
    public init(_ title: String, value: String, spokenValue: String? = nil, direction: Direction) {
        self.title = title
        self.value = value
        self.spokenValue = spokenValue
        self.direction = direction
    }

    public var body: some View {
        HStack(spacing: Spacing.small) {
            FlowMark(direction: direction)
                // Com letra grande, a largura faz mais falta ao texto do que ao ícone.
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            VStack(alignment: .leading, spacing: 0) {
                BankText(title, .caption)
                BankText(value, .value)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title), \(spokenValue ?? BankHiddenAmount.spoken(value))")
    }
}

private struct FlowMark: View {
    let direction: BankFlowTotal.Direction

    @Environment(\.isOnGradient) private var isOnGradient
    @Environment(\.colorScheme) private var colorScheme
    @ScaledMetric(relativeTo: .subheadline) private var diameter = 36

    var body: some View {
        BankIconView(direction.icon, size: 20, relativeTo: .subheadline)
            .foregroundStyle(direction.color)
            .frame(width: diameter, height: diameter)
            .background(isOnGradient ? Color.white : direction.color.opacity(0.1), in: Circle())
            // O círculo do degradê é branco nos dois modos, e a cor do modo escuro sumiria nele.
            .environment(\.colorScheme, isOnGradient ? .light : colorScheme)
    }
}

#Preview {
    VStack(spacing: Spacing.medium) {
        BankAdaptiveRow {
            BankFlowTotal("Entradas", value: "R$ 7.400,00", direction: .incoming)
            BankFlowTotal("Gastos", value: "R$ 3.545,60", direction: .outgoing)
        }
        .gradientCard()
        BankFlowTotal("Entradas", value: "R$ 7.400,00", direction: .incoming).surfaceCard()
    }
    .padding()
    .background(Color.appBackground)
}
