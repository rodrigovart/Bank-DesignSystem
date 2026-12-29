import SwiftUI

/// Marca grande de resultado, para o topo de um comprovante ou de uma tela final.
/// Ao aparecer, o aparelho vibra. O desenho é decorativo: ponha ao lado um texto com o resultado, que é o que o VoiceOver lê.
public struct BankOutcomeMark: View {
    let outcome: BankOutcome

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hasAppeared = false

    public init(_ outcome: BankOutcome) {
        self.outcome = outcome
    }

    public var body: some View {
        BankIconView(outcome.icon, size: 64, relativeTo: .largeTitle)
            .foregroundStyle(outcome.color)
            // A primeira fase é o tamanho final, usado também quando a tela vira imagem.
            .phaseAnimator([1, reduceMotion ? 1 : 0.4], trigger: hasAppeared) { mark, scale in
                mark.scaleEffect(scale)
            } animation: { scale in
                scale == 1 ? .bouncy(duration: 0.6) : nil
            }
            .sensoryFeedback(outcome.feedback, trigger: hasAppeared)
            .task { hasAppeared = true }
    }
}

#Preview {
    HStack(spacing: Spacing.large) {
        BankOutcomeMark(.success)
        BankOutcomeMark(.failure)
    }
}
