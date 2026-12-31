import SwiftUI

/// A moldura de `BankInputField` e `BankCodeField`: o nome dentro, que sobe quando há texto, a borda e o erro embaixo.
struct BankFieldFrame<Field: View>: View {
    let title: String
    let isEmpty: Bool
    let isFocused: Bool
    let error: String?
    /// Tocar na borda ou na folga também abre o teclado. O toque no texto é do próprio campo.
    let onTap: () -> Void
    @ViewBuilder let field: Field

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Altura do nome pequeno mais a do texto. É reservada desde o início, para a tela não pular quando o nome sobe.
    @ScaledMetric(relativeTo: .title3) private var contentHeight = 48

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.small) {
            VStack(alignment: .leading, spacing: 2) {
                if !isEmpty {
                    BankText(title, .caption)
                        .decorativeName()
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                field
                    .overlay(alignment: .leading) {
                        if isEmpty { placeholder }
                    }
            }
            .frame(maxWidth: .infinity, minHeight: contentHeight, alignment: .leading)
            .animation(reduceMotion ? nil : .snappy(duration: 0.2), value: isEmpty)
            .padding(.horizontal, Spacing.medium)
            .padding(.vertical, Spacing.small)
            .background {
                shape.fill(Color.surface)
                    .onTapGesture(perform: onTap)
                    .accessibilityHidden(true)
            }
            .overlay { shape.strokeBorder(borderColor, lineWidth: isFocused || error != nil ? 2 : 1) }
            if let error { BankInlineError(message: error) }
        }
    }

    /// Um `Text` em vez do `prompt` do sistema: o cinza dele tem pouco contraste.
    private var placeholder: some View {
        Text(verbatim: title)
            .font(.title3)
            .foregroundStyle(Color.textSecondary)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .decorativeName()
            // Some na hora: esmaecendo, ficaria por cima da primeira letra digitada.
            .transition(.identity)
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Radius.control, style: .continuous)
    }

    private var borderColor: Color {
        if error != nil { return .danger }
        return isFocused ? .brandPrimary : .textSecondary
    }
}

private extension View {
    /// O campo já tem este nome para o VoiceOver, e o toque no nome precisa chegar ao campo.
    func decorativeName() -> some View {
        accessibilityHidden(true).allowsHitTesting(false)
    }
}
