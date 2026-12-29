import SwiftUI

/// Escolha entre nomes de tamanhos diferentes, em uma fila que rola para o lado, como um filtro por banco.
/// Os botões são claros: use sobre o fundo da tela, e não dentro de um card.
///
/// Cada opção pode levar um ícone ou a cor de uma marca.
public struct BankChipPicker<Value: Hashable>: View {
    let title: String
    @Binding var selection: Value
    let options: [BankPickerOption<Value>]
    let mark: (Value) -> BankChipMark?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// - Parameters:
    ///   - title: o que está sendo escolhido. Não aparece na tela, só para o VoiceOver.
    ///   - mark: o que vai antes do nome. `nil` deixa só o nome.
    public init(
        _ title: String,
        selection: Binding<Value>,
        options: [BankPickerOption<Value>],
        mark: @escaping (Value) -> BankChipMark? = { _ in nil }
    ) {
        self.title = title
        _selection = selection
        self.options = options
        self.mark = mark
    }

    public var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal) {
                HStack(spacing: Spacing.small) {
                    ForEach(options) { option in
                        Button {
                            selection = option.value
                            // Tocado pela metade, na beirada, o botão termina inteiro à vista, mesmo que já estivesse marcado.
                            scroll(to: option.value, with: proxy)
                        } label: {
                            HStack(spacing: Spacing.small) {
                                if let mark = mark(option.value) {
                                    ChipMarkView(mark: mark, isSelected: option.value == selection)
                                }
                                Text(option.title)
                            }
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

/// O que vai antes do nome em um `BankChipPicker`.
public enum BankChipMark: Sendable {
    case icon(BankIcon)
    case color(Color)
}

private struct ChipMarkView: View {
    let mark: BankChipMark
    let isSelected: Bool

    @ScaledMetric(relativeTo: .subheadline) private var diameter = 10

    var body: some View {
        switch mark {
        case .icon(let icon):
            BankIconView(icon, size: 18, relativeTo: .subheadline)
                .foregroundStyle(isSelected ? Color.onBrandPrimary : .brandPrimary)
        case .color(let color):
            // O contorno separa a cor da marca do fundo: preto some no modo escuro, e verde, no botão marcado.
            Circle()
                .fill(color)
                .strokeBorder(isSelected ? Color.onBrandPrimary : .textSecondary, lineWidth: 1)
                .frame(width: diameter, height: diameter)
        }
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
