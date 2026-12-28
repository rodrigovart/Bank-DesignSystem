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
            Button(option.title) { selection = option.value }
                .buttonStyle(SegmentStyle(isSelected: option.value == selection, isStacked: isStacked))
                .accessibilityAddTraits(option.value == selection ? .isSelected : [])
        }
    }
}

/// Divide a largura em partes iguais. A largura ideal conta o nome mais longo em todas elas:
/// é o que faz o `ViewThatFits` desistir da fila antes de cortar esse nome.
private struct EqualWidthRow: Layout {
    let spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let ideal = subviews.map { $0.sizeThatFits(.unspecified) }
        let gaps = spacing * CGFloat(max(subviews.count - 1, 0))
        let widest = ideal.map(\.width).max() ?? 0
        let width = proposal.width ?? widest * CGFloat(subviews.count) + gaps
        return CGSize(width: width, height: ideal.map(\.height).max() ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard !subviews.isEmpty else { return }
        let gaps = spacing * CGFloat(subviews.count - 1)
        let size = CGSize(width: (bounds.width - gaps) / CGFloat(subviews.count), height: bounds.height)
        for (index, subview) in subviews.enumerated() {
            let x = bounds.minX + CGFloat(index) * (size.width + spacing)
            subview.place(at: CGPoint(x: x, y: bounds.minY), proposal: ProposedViewSize(size))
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
