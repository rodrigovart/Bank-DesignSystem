import SwiftUI
import UIKit

/// Campo para um código curto, como o de conectar um aparelho. Os traços e as maiúsculas entram sozinhos,
/// ao digitar e ao colar, e o que passa do tamanho é ignorado.
///
/// O `code` não tem os traços: a tela só confere se ele está completo.
public struct BankCodeField: View {
    let title: String
    @Binding var code: String
    let input: CodeInput
    let error: String?
    let onSubmit: () -> Void

    @State private var isFocused = false

    /// - Parameters:
    ///   - length: quantas letras e números o código tem.
    ///   - groupSize: de quantas em quantas entra um traço.
    ///   - onSubmit: a pessoa tocou em "OK" no teclado.
    public init(
        _ title: String, code: Binding<String>, length: Int, groupSize: Int = 4, error: String? = nil,
        onSubmit: @escaping () -> Void = {}
    ) {
        self.title = title
        _code = code
        input = CodeInput(length: length, groupSize: max(groupSize, 1))
        self.error = error
        self.onSubmit = onSubmit
    }

    public var body: some View {
        BankFieldFrame(title: title, isEmpty: code.isEmpty, isFocused: isFocused, error: error) {
            isFocused = true
        } field: {
            CodeTextField(title: title, code: $code, isFocused: $isFocused, input: input, error: error, onSubmit: onSubmit)
        }
    }
}

/// Usa `UITextField` pelo mesmo motivo do `BankAmountField`: o `TextField` do SwiftUI formata depois da digitação,
/// e leva o cursor para o fim quando a pessoa corrige uma letra no meio.
private struct CodeTextField: UIViewRepresentable {
    let title: String
    @Binding var code: String
    @Binding var isFocused: Bool
    let input: CodeInput
    let error: String?
    let onSubmit: () -> Void

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> UITextField {
        let field = UITextField()
        field.delegate = context.coordinator
        field.keyboardType = .asciiCapable
        field.autocapitalizationType = .allCharacters
        field.autocorrectionType = .no
        field.spellCheckingType = .no
        field.returnKeyType = .done
        field.adjustsFontForContentSizeCategory = true
        field.adjustsFontSizeToFitWidth = true
        field.minimumFontSize = 12
        field.font = UIFontMetrics(forTextStyle: .title3).scaledFont(for: .monospacedSystemFont(ofSize: 20, weight: .regular))
        field.setContentHuggingPriority(.required, for: .vertical)
        field.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return field
    }

    func updateUIView(_ field: UITextField, context: Context) {
        context.coordinator.parent = self
        field.accessibilityLabel = title
        // Quem está no campo ouve o erro sem precisar passar para o próximo elemento.
        field.accessibilityHint = error
        let text = input.format(input.code(from: code))
        if field.text != text { field.text = text }
        if isFocused, !field.isFirstResponder, field.window != nil {
            // Fora da atualização da tela: abrir o teclado muda o estado que ela está lendo.
            Task { field.becomeFirstResponder() }
        }
    }

    final class Coordinator: NSObject, UITextFieldDelegate {
        var parent: CodeTextField

        init(_ parent: CodeTextField) { self.parent = parent }

        func textField(_ field: UITextField, shouldChangeCharactersIn range: NSRange, replacementString: String) -> Bool {
            // O texto do campo é a referência: ele já inclui a tecla anterior,
            // mesmo que o SwiftUI ainda não tenha redesenhado a tela. Só tem ASCII, e a posição vale nos dois.
            let edit = parent.input.edit(
                field.text ?? "", in: range.location..<(range.location + range.length), with: replacementString
            )
            field.text = parent.input.format(edit.code)
            if let caret = field.position(from: field.beginningOfDocument, offset: edit.caret) {
                field.selectedTextRange = field.textRange(from: caret, to: caret)
            }
            parent.code = edit.code
            return false
        }

        func textFieldDidBeginEditing(_ field: UITextField) { parent.isFocused = true }
        func textFieldDidEndEditing(_ field: UITextField) { parent.isFocused = false }

        func textFieldShouldReturn(_ field: UITextField) -> Bool {
            field.resignFirstResponder()
            parent.onSubmit()
            return false
        }
    }
}

#Preview {
    @Previewable @State var code = ""

    VStack(spacing: Spacing.large) {
        BankCodeField("Código", code: $code, length: 12)
        BankCodeField("Código", code: .constant("ABCD2345"), length: 12, error: "Faltam 4 letras ou números.")
    }
    .padding()
    .background(Color.appBackground)
}
