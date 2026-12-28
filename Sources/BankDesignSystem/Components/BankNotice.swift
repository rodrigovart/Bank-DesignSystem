import SwiftUI

/// Aviso passageiro sobre uma ação que acabou de terminar. Mostre com `notice(_:)`.
public struct BankNotice: Identifiable, Equatable, Sendable {
    /// Dois avisos iguais em sequência são dois avisos: o segundo recomeça a contagem.
    public let id = UUID()
    public let outcome: BankOutcome
    public let message: String

    public init(_ outcome: BankOutcome, _ message: String) {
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
    func notice(_ notice: Binding<BankNotice?>) -> some View {
        modifier(NoticeModifier(notice: notice))
    }
}

private struct NoticeModifier: ViewModifier {
    @Binding var notice: BankNotice?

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
    let notice: BankNotice
    let dismiss: () -> Void

    var body: some View {
        Button(action: dismiss) {
            HStack(spacing: Spacing.small) {
                BankIconView(notice.outcome.icon, size: 24)
                    .foregroundStyle(notice.outcome.color)
                BankText(notice.message, .label)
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

#Preview {
    @Previewable @State var notice: BankNotice? = BankNotice(.failure, "Não foi possível bloquear o cartão.")

    Button("Deu certo") { notice = BankNotice(.success, "Cartão bloqueado") }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .notice($notice)
}
