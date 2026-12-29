import SwiftUI

/// Quanto já foi usado de um total, como o limite de um cartão ou um orçamento.
/// O número fica em um texto ao lado: a barra sozinha só dá a ideia do tamanho.
public struct BankProgressBar: View {
    let title: String
    let fraction: Double
    let color: Color?

    @Environment(\.isOnGradient) private var isOnGradient
    @ScaledMetric(relativeTo: .subheadline) private var height = 8

    /// - Parameters:
    ///   - title: o que a barra mede. Não aparece na tela, só para o VoiceOver.
    ///   - fraction: de 0 a 1. Fora disso, a barra fica vazia ou cheia.
    ///   - color: sem ela, a barra é da cor da marca ou, em um `gradientCard`, branca.
    public init(_ title: String, fraction: Double, color: Color? = nil) {
        self.title = title
        // Uma divisão por zero chega aqui como `nan`, que não tem largura.
        self.fraction = fraction.isNaN ? 0 : min(max(fraction, 0), 1)
        self.color = color
    }

    public var body: some View {
        Capsule()
            .fill(isOnGradient ? Color.gradientTrack : .track)
            .overlay {
                GeometryReader { bar in
                    Capsule().fill(color ?? (isOnGradient ? .white : .brandPrimary)).frame(width: bar.size.width * fraction)
                }
            }
            .clipShape(Capsule())
            .frame(height: height)
            // Para o sistema, é um indicador de progresso, com o valor lido em porcentagem, e não um desenho.
            .accessibilityRepresentation {
                ProgressView(value: fraction)
                    .accessibilityLabel(title)
                    .accessibilityValue(spokenValue)
            }
    }

    var spokenValue: String {
        "\(Int((fraction * 100).rounded()))%"
    }
}

#Preview {
    VStack(spacing: Spacing.medium) {
        BankProgressBar("Limite usado", fraction: 0.4)
        BankProgressBar("Orçamento", fraction: 1.2, color: .danger)
    }
    .padding()
}
