import SwiftUI

/// Uma opção de um seletor: o valor para quem usa e o nome que aparece na tela.
/// O apoio só aparece no `BankSegmentedPicker`.
public struct BankPickerOption<Value: Hashable>: Identifiable {
    let value: Value
    let title: String
    let note: String?

    public var id: Value { value }

    /// - Parameter note: apoio curto embaixo do nome, como o vencimento de uma fatura.
    public init(_ value: Value, _ title: String, note: String? = nil) {
        self.value = value
        self.title = title
        self.note = note
    }
}

/// Escolha entre poucas opções curtas, todas à vista, como o tipo de lançamento.
/// Quando não cabem lado a lado, como com letras grandes, as opções ficam uma embaixo da outra.
public struct BankSegmentedPicker<Value: Hashable>: View {
    let title: String
    @Binding var selection: Value
    let options: [BankPickerOption<Value>]

    /// - Parameter title: o que está sendo escolhido. Não aparece na tela, só para o VoiceOver.
    public init(_ title: String, selection: Binding<Value>, options: [BankPickerOption<Value>]) {
        self.title = title
        _selection = selection
        self.options = options
    }

    public var body: some View {
        ViewThatFits(in: .horizontal) {
            EqualWidthRow(spacing: Spacing.xSmall) { segments(isStacked: false) }
            VStack(spacing: Spacing.xSmall) { segments(isStacked: true) }
        }
        .padding(Spacing.xSmall)
        .background(Color.surface, in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
        .sensoryFeedback(.selection, trigger: selection)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(title)
    }

    private func segments(isStacked: Bool) -> some View {
        ForEach(options) { option in
            Button { selection = option.value } label: {
                VStack(spacing: 0) {
                    Text(option.title)
                    if let note = option.note { Text(note).font(TextRole.caption.font) }
                }
            }
                .buttonStyle(SegmentStyle(isSelected: option.value == selection, isStacked: isStacked))
                .accessibilityAddTraits(option.value == selection ? .isSelected : [])
        }
    }
}

private struct SegmentStyle: ButtonStyle {
    let isSelected: Bool
    let isStacked: Bool

    func makeBody(configuration: Configuration) -> some View {
        // O raio de dentro acompanha a curva de fora.
        let shape = RoundedRectangle(cornerRadius: Radius.card - Spacing.xSmall, style: .continuous)
        configuration.label
            .font(TextRole.label.font)
            .foregroundStyle(isSelected ? Color.onBrandPrimary : Color.textSecondary)
            // Empilhada, a opção tem a largura toda e pode quebrar em linhas em vez de ser cortada.
            .lineLimit(isStacked ? nil : 1)
            .minimumScaleFactor(isStacked ? 1 : 0.7)
            .multilineTextAlignment(.center)
            .padding(.horizontal, Spacing.small)
            .padding(.vertical, Spacing.xSmall)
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
