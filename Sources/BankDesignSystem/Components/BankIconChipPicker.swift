import SwiftUI

/// Escolha entre opções com desenho e nome, como a categoria de uma compra. Todas ficam à vista, em quantas linhas precisar.
/// Os botões são suaves: use dentro de um card.
public struct BankIconChipPicker<Value: Hashable>: View {
    let title: String
    @Binding var selection: Value
    let options: [BankPickerOption<Value>]
    let icon: (Value) -> BankIcon

    @Environment(\.accessibilityDifferentiateWithoutColor) private var differentiatesWithoutColor

    /// - Parameter title: o que está sendo escolhido. Não aparece na tela, só para o VoiceOver.
    public init(
        _ title: String,
        selection: Binding<Value>,
        options: [BankPickerOption<Value>],
        icon: @escaping (Value) -> BankIcon
    ) {
        self.title = title
        _selection = selection
        self.options = options
        self.icon = icon
    }

    public var body: some View {
        WrappingLayout(spacing: Spacing.small) {
            ForEach(options) { option in
                Button { selection = option.value } label: {
                    HStack(spacing: Spacing.xSmall) {
                        BankIconView(icon(option.value), size: 18, relativeTo: .subheadline)
                            .foregroundStyle(option.value == selection ? Color.onBrandPrimary : Color.brandPrimary)
                        Text(option.title)
                    }
                }
                .buttonStyle(IconChipStyle(isSelected: option.value == selection, showsRing: differentiatesWithoutColor))
                .accessibilityLabel(option.title)
                .accessibilityAddTraits(option.value == selection ? .isSelected : [])
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(title)
    }
}

private struct IconChipStyle: ButtonStyle {
    let isSelected: Bool
    /// Para quem pediu ao sistema "Diferenciar sem cor": a opção marcada também ganha um anel.
    let showsRing: Bool

    private let minimumHeight: CGFloat = 44

    func makeBody(configuration: Configuration) -> some View {
        // Com letra grande, um nome comprido ocupa mais de uma linha, e a cápsula viraria um ovo.
        let shape = RoundedRectangle(cornerRadius: minimumHeight / 2, style: .continuous)
        configuration.label
            .font(TextRole.label.font)
            .multilineTextAlignment(.leading)
            .foregroundStyle(isSelected ? Color.onBrandPrimary : Color.primary)
            .padding(.horizontal, Spacing.small + Spacing.xSmall)
            .padding(.vertical, Spacing.small)
            .frame(minWidth: minimumHeight, minHeight: minimumHeight)
            .background(isSelected ? Color.brandPrimary : Color.brandTint, in: shape)
            .overlay {
                if isSelected && showsRing {
                    shape.inset(by: Spacing.xSmall).strokeBorder(Color.onBrandPrimary, lineWidth: 2)
                }
            }
            .contentShape(shape)
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

#Preview {
    @Previewable @State var category = "Mercado"
    let icons: KeyValuePairs<String, BankIcon> = ["Mercado": .groceries, "Restaurante": .food, "Transporte": .transport, "Presentes": .gifts]

    BankIconChipPicker("Categoria", selection: $category, options: icons.map { BankPickerOption($0.key, $0.key) }) { name in
        icons.first { $0.key == name }?.value ?? .tag
    }
    .surfaceCard()
    .padding()
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
