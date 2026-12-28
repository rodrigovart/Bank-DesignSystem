import SwiftUI

/// Campo de texto com o nome sempre à vista e o erro logo abaixo.
///
/// O teclado e o que acontece no fim da digitação vêm de fora, como em um `TextField`:
/// `keyboardType`, `submitLabel`, `onSubmit` e `focused` funcionam aqui.
public struct InputField: View {
    let title: String
    @Binding var text: String
    let error: String?

    @FocusState private var isFocused: Bool

    public init(_ title: String, text: Binding<String>, error: String? = nil) {
        self.title = title
        _text = text
        self.error = error
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: Spacing.small) {
            Text(title)
                .textRole(.detail)
                // O campo já tem este nome para o VoiceOver.
                .accessibilityHidden(true)
            TextField(text: $text, prompt: Text(verbatim: "")) { Text(title) }
                .font(.title3)
                .focused($isFocused)
                .accessibilityLabel(title)
                .padding(Spacing.medium)
                .frame(minHeight: 52)
                .background(Color.surface, in: shape)
                .overlay { shape.strokeBorder(borderColor, lineWidth: isFocused || error != nil ? 2 : 1) }
                // A borda e a folga também abrem o teclado.
                .contentShape(shape)
                .onTapGesture { isFocused = true }
            if let error { InlineError(message: error) }
        }
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Radius.control, style: .continuous)
    }

    private var borderColor: Color {
        if error != nil { return .danger }
        return isFocused ? .brandPrimary : .textSecondary
    }
}

#Preview {
    @Previewable @State var text = ""

    VStack(spacing: Spacing.large) {
        InputField("Nome", text: $text)
        InputField("E-mail", text: .constant("ana@"), error: "Confira o e-mail.")
    }
    .padding()
    .background(Color.appBackground)
}
