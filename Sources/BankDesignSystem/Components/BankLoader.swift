import SwiftUI

/// Espera sem duração conhecida. Com "Reduzir movimento", pulsa em vez de girar.
public struct BankLoader: View {
    let size: CGFloat
    let color: Color

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(size: CGFloat = 24, color: Color = .brandPrimary) {
        self.size = size
        self.color = color
    }

    public var body: some View {
        // O tempo dita o desenho, então não sobra animação rodando quando a view sai da tela.
        TimelineView(.animation) { context in
            let turn = context.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 1)
            Circle()
                .trim(from: 0, to: reduceMotion ? 1 : 0.7)
                .stroke(color, style: StrokeStyle(lineWidth: size / 8, lineCap: .round))
                .rotationEffect(.degrees(reduceMotion ? 0 : turn * 360))
                .opacity(reduceMotion ? 0.65 + 0.35 * cos(turn * 2 * .pi) : 1)
        }
        .padding(size / 16)
        .frame(width: size, height: size)
        // Para o sistema, é um indicador de atividade. Como desenho, a área medida mudava enquanto o arco girava,
        // e a auditoria de acessibilidade às vezes o tomava por um botão pequeno demais.
        .accessibilityRepresentation { ProgressView().accessibilityLabel("Carregando") }
    }
}

#Preview {
    BankLoader()
}
