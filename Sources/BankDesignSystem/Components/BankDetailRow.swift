import SwiftUI

/// Par de nome e valor. Com letras muito grandes, o valor vai para a linha de baixo.
public struct BankDetailRow: View {
    let label: String
    let value: String
    let valueColor: Color?
    let isTotal: Bool

    @Environment(\.dynamicTypeSize) private var typeSize

    @Environment(\.isOnGradient) private var isOnGradient

    /// - Parameter isTotal: destaca o nome e o valor, como na soma do fim de um card.
    public init(label: String, value: String, valueColor: Color? = nil, isTotal: Bool = false) {
        self.label = label
        self.value = value
        self.valueColor = valueColor
        self.isTotal = isTotal
    }

    public var body: some View {
        let isStacked = typeSize.isAccessibilitySize
        let layout = isStacked
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: Spacing.medium))

        layout {
            BankText(label, isTotal ? .value : .detail)
            BankText(value, isTotal ? .value : .detail, color: valueColor ?? (isOnGradient ? .white : .primary))
                .multilineTextAlignment(isStacked ? .leading : .trailing)
                .frame(maxWidth: .infinity, alignment: isStacked ? .leading : .trailing)
        }
        .accessibilityElement(children: .combine)
    }
}
