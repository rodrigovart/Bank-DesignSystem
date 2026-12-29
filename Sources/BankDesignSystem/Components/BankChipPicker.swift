import SwiftUI

/// Escolha entre nomes de tamanhos diferentes, em uma fila que rola para o lado, como um filtro por banco.
/// Os botões são claros: use sobre o fundo da tela, e não dentro de um card.
public struct BankChipPicker<Value: Hashable>: View {
    let title: String
    @Binding var selection: Value
    let options: [BankPickerOption<Value>]

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// - Parameter title: o que está sendo escolhido. Não aparece na tela, só para o VoiceOver.
    public init(_ title: String, selection: Binding<Value>, options: [BankPickerOption<Value>]) {
        self.title = title
        _selection = selection
        self.options = options
    }

    public var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal) {
                HStack(spacing: Spacing.small) {
                    ForEach(options) { option in
                        Button(option.title) {
                            selection = option.value
                            // Tocado pela metade, na beirada, o botão termina inteiro à vista, mesmo que já estivesse marcado.
                            scroll(to: option.value, with: proxy)
                        }
                            .buttonStyle(ChipStyle(isSelected: option.value == selection))
                            .accessibilityAddTraits(option.value == selection ? .isSelected : [])
                    }
                }
            }
            .scrollIndicators(.hidden)
            // A fila passa pela margem da tela em vez de ser cortada nela.
            .scrollClipDisabled()
            // A opção marcada fica à vista também quando a tela abre ou quando a escolha muda por fora.
            .onAppear { proxy.scrollTo(selection) }
            .onChange(of: selection) { _, new in scroll(to: new, with: proxy) }
        }
        .sensoryFeedback(.selection, trigger: selection)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(title)
    }

    private func scroll(to value: Value, with proxy: ScrollViewProxy) {
        withAnimation(reduceMotion ? nil : .default) { proxy.scrollTo(value) }
    }
}

private struct ChipStyle: ButtonStyle {
    let isSelected: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(TextRole.label.font)
            .foregroundStyle(isSelected ? Color.onBrandPrimary : Color.primary)
            .lineLimit(1)
            .padding(.horizontal, Spacing.medium)
            .padding(.vertical, Spacing.small)
            .frame(minWidth: 44, minHeight: 44)
            .background(isSelected ? Color.brandPrimary : Color.surface, in: Capsule())
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

#Preview {
    @Previewable @State var bank = "Todos"

    BankChipPicker(
        "Banco",
        selection: $bank,
        options: ["Todos", "Banco Azul", "Banco Verde", "Cooperativa Roxa"].map { BankPickerOption($0, $0) }
    )
    .padding()
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
