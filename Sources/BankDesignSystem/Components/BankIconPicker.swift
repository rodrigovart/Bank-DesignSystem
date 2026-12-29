import SwiftUI

/// Escolha de um desenho entre vários, como o ícone de uma categoria. Todos ficam à vista, em quantas linhas precisar.
/// Os círculos são suaves: use dentro de um card.
public struct BankIconPicker<Value: Hashable>: View {
    let title: String
    @Binding var selection: Value
    let options: [BankPickerOption<Value>]
    let icon: (Value) -> BankIcon

    @Environment(\.accessibilityDifferentiateWithoutColor) private var differentiatesWithoutColor
    @ScaledMetric private var scaledDiameter = 44

    /// - Parameters:
    ///   - title: o que está sendo escolhido. Não aparece na tela, só para o VoiceOver.
    ///   - options: o nome de cada opção é lido pelo VoiceOver, porque a tela só mostra o desenho.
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
        LazyVGrid(columns: [GridItem(.adaptive(minimum: diameter), spacing: Spacing.small)], spacing: Spacing.small) {
            ForEach(options) { option in
                Button { selection = option.value } label: {
                    BankIconView(icon(option.value), size: 22)
                }
                .buttonStyle(
                    IconOptionStyle(
                        isSelected: option.value == selection,
                        showsRing: differentiatesWithoutColor,
                        diameter: diameter
                    )
                )
                .accessibilityLabel(option.title)
                .accessibilityAddTraits(option.value == selection ? .isSelected : [])
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(title)
    }

    /// Com letra pequena, o círculo não encolhe junto: ele ainda precisa caber no dedo.
    private var diameter: CGFloat { max(44, scaledDiameter) }
}

private struct IconOptionStyle: ButtonStyle {
    let isSelected: Bool
    /// Para quem pediu ao sistema "Diferenciar sem cor": a opção marcada também ganha um anel.
    let showsRing: Bool
    let diameter: CGFloat

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(isSelected ? Color.onBrandPrimary : Color.brandPrimary)
            .frame(width: diameter, height: diameter)
            .background(isSelected ? Color.brandPrimary : Color.brandTint, in: Circle())
            .overlay {
                if isSelected && showsRing {
                    Circle().inset(by: Spacing.xSmall).strokeBorder(Color.onBrandPrimary, lineWidth: 2)
                }
            }
            .contentShape(Circle())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

#Preview {
    @Previewable @State var icon = BankIcon.gifts

    BankIconPicker("Ícone", selection: $icon, options: BankIcon.allCases.map { BankPickerOption($0, "\($0)") }) { $0 }
        .surfaceCard()
        .padding()
        .frame(maxHeight: .infinity)
        .background(Color.appBackground)
}
