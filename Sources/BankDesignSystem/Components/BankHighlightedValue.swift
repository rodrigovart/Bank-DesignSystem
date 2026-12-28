import SwiftUI

/// Valor grande com o nome em cima, como o total de uma fatura. O VoiceOver lê os dois juntos.
/// A cor do valor é a de quem está em volta.
public struct BankHighlightedValue: View {
    let label: String
    let value: String

    public init(label: String, value: String) {
        self.label = label
        self.value = value
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xSmall) {
            BankText(label, .detail)
            BankText(value, .amount)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    BankHighlightedValue(label: "Total", value: "R$ 1.234,56").padding()
}
