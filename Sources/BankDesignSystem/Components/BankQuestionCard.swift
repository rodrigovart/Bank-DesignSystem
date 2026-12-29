import SwiftUI

/// Pergunta que o app faz e a pessoa responde com um toque, como confirmar uma sugestão.
public struct BankQuestionCard: View {
    let title: String
    let message: String?
    let badge: BankBadge
    let confirm: BankCardAction
    let decline: BankCardAction

    public init(
        _ title: String,
        message: String? = nil,
        badge: BankBadge,
        confirm: BankCardAction,
        decline: BankCardAction
    ) {
        self.title = title
        self.message = message
        self.badge = badge
        self.confirm = confirm
        self.decline = decline
    }

    public var body: some View {
        VStack(spacing: Spacing.small) {
            BankListRow(title, subtitle: message, badge: badge)
            BankAdaptiveRow {
                Button(confirm.title, action: confirm.perform).buttonStyle(.primary)
                Button(decline.title, action: decline.perform).buttonStyle(.secondary)
            }
        }
        .surfaceCard()
    }
}

#Preview {
    BankQuestionCard(
        "Armazenamento é conta fixa?",
        message: "R$ 9,90 por volta do dia 23, há 3 meses",
        badge: .icon(.recurring),
        confirm: BankCardAction("Adicionar") {},
        decline: BankCardAction("Não é") {}
    )
    .padding()
    .background(Color.appBackground)
}
