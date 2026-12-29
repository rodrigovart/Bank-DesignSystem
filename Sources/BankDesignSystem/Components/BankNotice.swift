import SwiftUI

/// Aviso passageiro sobre uma ação que acabou de terminar. Mostre com `notice(_:)`.
public struct BankNotice: Identifiable, Equatable, Sendable {
    /// Dois avisos iguais em sequência são dois avisos: o segundo recomeça a contagem.
    public let id = UUID()
    public let outcome: BankOutcome
    public let message: String
    let action: Action?

    struct Action: Sendable {
        let title: String
        let perform: @MainActor @Sendable () -> Void
    }

    public init(_ outcome: BankOutcome, _ message: String) {
        self.outcome = outcome
        self.message = message
        action = nil
    }

    /// Com um botão ao lado, como "Desfazer". O toque nele também fecha o aviso.
    public init(
        _ outcome: BankOutcome,
        _ message: String,
        actionTitle: String,
        action: @escaping @MainActor @Sendable () -> Void
    ) {
        self.outcome = outcome
        self.message = message
        self.action = Action(title: actionTitle, perform: action)
    }

    /// Cada aviso tem o seu `id`: o mesmo `id` é o mesmo aviso.
    public static func == (first: BankNotice, second: BankNotice) -> Bool { first.id == second.id }

    /// Tempo para ler: no mínimo 4 segundos, e mais para uma mensagem longa ou para decidir se toca no botão.
    var readingTime: Duration {
        .seconds(max(action == nil ? 4 : 8, Double(message.count) / 10))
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

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        // Lado a lado, com letras muito grandes, a mensagem e o botão quebrariam no meio das palavras.
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
            : AnyLayout(HStackLayout(spacing: Spacing.small))

        layout {
            Button(action: dismiss) {
                HStack(spacing: Spacing.small) {
                    BankIconView(notice.outcome.icon, size: 24)
                        .foregroundStyle(notice.outcome.color)
                    BankText(notice.message, .label)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint("Toque para fechar o aviso")
            if let action = notice.action {
                Button(action.title) {
                    dismiss()
                    action.perform()
                }
                .buttonStyle(.text)
            }
        }
        .surfaceCard()
        .floatingShadow()
    }
}

#Preview {
    @Previewable @State var notice: BankNotice? = BankNotice(.failure, "Não foi possível bloquear o cartão.")

    Button("Deu certo") { notice = BankNotice(.success, "Cartão bloqueado") }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .notice($notice)
}
