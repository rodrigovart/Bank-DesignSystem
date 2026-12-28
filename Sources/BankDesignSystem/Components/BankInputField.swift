import SwiftUI

/// Campo de texto com o nome dentro e o erro logo abaixo. Quando a pessoa digita, o nome sobe e continua à vista.
///
/// O teclado e o que acontece no fim da digitação vêm de fora, como em um `TextField`:
/// `keyboardType`, `submitLabel`, `onSubmit` e `focused` funcionam aqui.
public struct BankInputField: View {
    let title: String
    @Binding var text: String
    let error: String?

    @FocusState private var isFocused: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Altura do nome pequeno mais a do texto. É reservada desde o início, para a tela não pular quando o nome sobe.
    @ScaledMetric(relativeTo: .title3) private var contentHeight = 48

    public init(_ title: String, text: Binding<String>, error: String? = nil) {
        self.title = title
        _text = text
        self.error = error
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: Spacing.small) {
            VStack(alignment: .leading, spacing: 2) {
                if !text.isEmpty {
                    BankText(title, .caption)
                        .decorativeName()
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                TextField(text: $text, prompt: Text(verbatim: "")) { Text(title) }
                    .font(.title3)
                    .focused($isFocused)
                    .accessibilityLabel(title)
                    // Quem está no campo ouve o erro sem precisar passar para o próximo elemento.
                    .accessibilityHint(error ?? "")
                    .overlay(alignment: .leading) {
                        if text.isEmpty { placeholder }
                    }
            }
            .frame(maxWidth: .infinity, minHeight: contentHeight, alignment: .leading)
            .animation(reduceMotion ? nil : .snappy(duration: 0.2), value: text.isEmpty)
            .padding(.horizontal, Spacing.medium)
            .padding(.vertical, Spacing.small)
            .background {
                // Tocar na borda ou na folga também abre o teclado. O toque no texto é do próprio campo.
                shape.fill(Color.surface)
                    .onTapGesture { isFocused = true }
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

#Preview {
    @Previewable @State var text = ""

    VStack(spacing: Spacing.large) {
        BankInputField("Nome", text: $text)
        BankInputField("E-mail", text: .constant("ana@"), error: "Confira o e-mail.")
    }
    .padding()
    .background(Color.appBackground)
}
