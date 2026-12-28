import SwiftUI

/// Valor grande com o nome em cima, como o total de uma fatura. O VoiceOver lê os dois juntos.
/// A cor do valor é a de quem está em volta.
public struct HighlightedValue: View {
    let label: String
    let value: String

    public init(label: String, value: String) {
        self.label = label
        self.value = value
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xSmall) {
            Text(label).textRole(.detail)
            Text(value).textRole(.amount)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    HighlightedValue(label: "Total", value: "R$ 1.234,56").padding()
}
