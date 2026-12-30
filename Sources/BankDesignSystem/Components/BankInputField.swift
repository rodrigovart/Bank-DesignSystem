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

    public init(_ title: String, text: Binding<String>, error: String? = nil) {
        self.title = title
        _text = text
        self.error = error
    }

    public var body: some View {
        BankFieldFrame(title: title, isEmpty: text.isEmpty, isFocused: isFocused, error: error) {
            isFocused = true
        } field: {
            TextField(text: $text, prompt: Text(verbatim: "")) { Text(title) }
                .font(.title3)
                .focused($isFocused)
                .accessibilityLabel(title)
                // Quem está no campo ouve o erro sem precisar passar para o próximo elemento.
                .accessibilityHint(error ?? "")
        }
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
