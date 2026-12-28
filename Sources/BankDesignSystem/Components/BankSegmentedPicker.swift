import SwiftUI

/// Uma opção de um seletor: o valor para quem usa e o nome que aparece na tela.
public struct BankPickerOption<Value: Hashable>: Identifiable {
    let value: Value
    let title: String

    public var id: Value { value }

    public init(_ value: Value, _ title: String) {
        self.value = value
        self.title = title
    }
}

/// Escolha entre poucas opções curtas, todas à vista, como o tipo de lançamento.
/// Com letras muito grandes, as opções ficam uma embaixo da outra.
public struct BankSegmentedPicker<Value: Hashable>: View {
    let title: String
    @Binding var selection: Value
    let options: [BankPickerOption<Value>]

    @Environment(\.dynamicTypeSize) private var typeSize

    /// - Parameter title: o que está sendo escolhido. Não aparece na tela, só para o VoiceOver.
    public init(_ title: String, selection: Binding<Value>, options: [BankPickerOption<Value>]) {
        self.title = title
        _selection = selection
        self.options = options
    }

    public var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: Spacing.xSmall))
            : AnyLayout(HStackLayout(spacing: Spacing.xSmall))

        layout {
            ForEach(options) { option in
                Button(option.title) { selection = option.value }
                    .buttonStyle(SegmentStyle(isSelected: option.value == selection))
                    .accessibilityAddTraits(option.value == selection ? .isSelected : [])
            }
        }
        .padding(Spacing.xSmall)
        .background(Color.surface, in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
        .sensoryFeedback(.selection, trigger: selection)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(title)
    }
}

private struct SegmentStyle: ButtonStyle {
    let isSelected: Bool

    func makeBody(configuration: Configuration) -> some View {
        // O raio de dentro acompanha a curva de fora.
        let shape = RoundedRectangle(cornerRadius: Radius.card - Spacing.xSmall, style: .continuous)
        configuration.label
            .font(TextRole.label.font)
            .foregroundStyle(isSelected ? Color.onBrandPrimary : Color.textSecondary)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, Spacing.small)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(isSelected ? Color.brandPrimary : .clear, in: shape)
            .contentShape(shape)
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

#Preview {
    @Previewable @State var kind = 0

    BankSegmentedPicker("Tipo", selection: $kind, options: [
        BankPickerOption(0, "Todas"), BankPickerOption(1, "Entradas"), BankPickerOption(2, "Saídas")
    ])
    .padding()
    .background(Color.appBackground)
}
