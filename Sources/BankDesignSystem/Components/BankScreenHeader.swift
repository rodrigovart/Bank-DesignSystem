import SwiftUI

/// Topo centralizado de uma tela com um assunto só, como o fim de uma etapa: selo grande, título e apoio.
/// Para o resultado de uma ação, use um `BankOutcomeMark`.
public struct BankScreenHeader: View {
    let title: String
    let message: String?
    let badge: BankBadge

    public init(_ title: String, message: String? = nil, badge: BankBadge) {
        self.title = title
        self.message = message
        self.badge = badge
    }

    public var body: some View {
        VStack(spacing: Spacing.medium) {
            BadgeView(badge: badge, size: .large)
            VStack(spacing: Spacing.small) {
                BankText(title, .title)
                if let message { BankText(message, .detail) }
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    BankScreenHeader("Banco conectado", message: "Os lançamentos estão chegando.", badge: .icon(.check)).padding()
}
