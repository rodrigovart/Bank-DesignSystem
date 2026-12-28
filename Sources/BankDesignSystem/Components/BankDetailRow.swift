import SwiftUI

/// Par de nome e valor. Com letras muito grandes, o valor vai para a linha de baixo.
public struct BankDetailRow: View {
    let label: String
    let value: String
    let valueColor: Color

    @Environment(\.dynamicTypeSize) private var typeSize

    public init(label: String, value: String, valueColor: Color = .primary) {
        self.label = label
        self.value = value
        self.valueColor = valueColor
    }

    public var body: some View {
        let isStacked = typeSize.isAccessibilitySize
        let layout = isStacked
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: Spacing.medium))

        layout {
            BankText(label, .detail)
            BankText(value, .detail, color: valueColor)
                .multilineTextAlignment(isStacked ? .leading : .trailing)
                .frame(maxWidth: .infinity, alignment: isStacked ? .leading : .trailing)
        }
        .accessibilityElement(children: .combine)
    }
}
