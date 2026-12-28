import SwiftUI

/// Resultado de uma ação: deu certo ou não.
public enum Outcome: Hashable, Sendable {
    case success, failure

    var icon: BankIcon {
        switch self {
        case .success: .success
        case .failure: .error
        }
    }

    var color: Color {
        switch self {
        case .success: .income
        case .failure: .danger
        }
    }

    var feedback: SensoryFeedback {
        switch self {
        case .success: .success
        case .failure: .error
        }
    }
}

/// Aviso passageiro sobre uma ação que acabou de terminar. Mostre com `notice(_:)`.
public struct Notice: Identifiable, Equatable, Sendable {
    /// Dois avisos iguais em sequência são dois avisos: o segundo recomeça a contagem.
    public let id = UUID()
    public let outcome: Outcome
    public let message: String

    public init(_ outcome: Outcome, _ message: String) {
        self.outcome = outcome
        self.message = message
    }

    /// Tempo para ler: no mínimo 4 segundos, e mais para uma mensagem longa.
    var readingTime: Duration {
        .seconds(max(4, Double(message.count) / 10))
    }
}

public extension View {
    /// Mostra o aviso embaixo da tela. O de sucesso some sozinho, menos com o VoiceOver ligado.
    /// O de erro espera o toque, porque a pessoa pode não ter visto que a ação falhou.
    func notice(_ notice: Binding<Notice?>) -> some View {
        modifier(NoticeModifier(notice: notice))
    }
}

private struct NoticeModifier: ViewModifier {
    @Binding var notice: Notice?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var isVoiceOverOn

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .bottom) {
                if let notice {
                    NoticeView(notice: notice) { self.notice = nil }
                        .padding(Spacing.medium)
                        .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
                        .id(notice.id)
                }
            }
            .animation(.snappy, value: notice)
            .sensoryFeedback(trigger: notice) { _, new in new?.outcome.feedback }
            .task(id: notice?.id) {
                guard let notice else { return }
                AccessibilityNotification.Announcement(notice.message).post()
                guard notice.outcome == .success, !isVoiceOverOn else { return }
                // Cancelada quando chega outro aviso ou a tela some: aí não há o que esconder.
                guard (try? await Task.sleep(for: notice.readingTime)) != nil else { return }
                self.notice = nil
            }
    }
}

private struct NoticeView: View {
    let notice: Notice
    let dismiss: () -> Void

    var body: some View {
        Button(action: dismiss) {
            HStack(spacing: Spacing.small) {
                IconView(notice.outcome.icon, size: 24)
                    .foregroundStyle(notice.outcome.color)
                Text(notice.message)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .surfaceCard()
            .floatingShadow()
        }
        .buttonStyle(.plain)
        .accessibilityHint("Toque para fechar o aviso")
    }
}

/// Marca grande de resultado, para o topo de um comprovante ou de uma tela final.
/// É decorativa: ponha ao lado um texto com o resultado, que é o que o VoiceOver lê.
public struct OutcomeMark: View {
    let outcome: Outcome

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hasAppeared = false

    public init(_ outcome: Outcome) {
        self.outcome = outcome
    }

    public var body: some View {
        IconView(outcome.icon, size: 64, relativeTo: .largeTitle)
            .foregroundStyle(outcome.color)
            // A primeira fase é o tamanho final, usado também quando a tela vira imagem.
            .phaseAnimator([1, reduceMotion ? 1 : 0.4], trigger: hasAppeared) { mark, scale in
                mark.scaleEffect(scale)
            } animation: { scale in
                scale == 1 ? .bouncy(duration: 0.6) : nil
            }
            .task { hasAppeared = true }
    }
}

#Preview {
    @Previewable @State var notice: Notice? = Notice(.failure, "Não foi possível bloquear o cartão.")

    VStack(spacing: Spacing.large) {
        OutcomeMark(.success)
        Button("Deu certo") { notice = Notice(.success, "Cartão bloqueado") }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .notice($notice)
}
