import SwiftUI
import UIKit

/// Campo de valor em reais. A pessoa digita só números, que entram pela direita como centavos.
public struct BankAmountField: View {
    /// Tamanho do valor na tela.
    public enum Size: Sendable {
        /// Dentro de um formulário, com outros campos.
        case regular
        /// O valor é o assunto da tela.
        case large

        fileprivate var textStyle: UIFont.TextStyle {
            switch self {
            case .regular: .title1
            case .large: .largeTitle
            }
        }
    }

    let title: String
    @Binding var amount: Decimal
    let size: Size
    let focusesOnAppear: Bool

    /// - Parameters:
    ///   - title: o que é o valor. Não aparece na tela, só para o VoiceOver.
    ///   - focusesOnAppear: abre o teclado quando o campo aparece.
    public init(_ title: String, amount: Binding<Decimal>, size: Size = .regular, focusesOnAppear: Bool = false) {
        self.title = title
        _amount = amount
        self.size = size
        self.focusesOnAppear = focusesOnAppear
    }

    public var body: some View {
        AmountTextField(title: title, amount: $amount, textStyle: size.textStyle, focusesOnAppear: focusesOnAppear)
    }
}

/// Usa `UITextField` porque o `TextField` do SwiftUI aplica a formatação depois da digitação,
/// e dígitos digitados rápido se perdem no caminho.
private struct AmountTextField: UIViewRepresentable {
    let title: String
    @Binding var amount: Decimal
    let textStyle: UIFont.TextStyle
    let focusesOnAppear: Bool

    func makeCoordinator() -> Coordinator {
        Coordinator(amount: $amount)
    }

    func makeUIView(context: Context) -> UITextField {
        let field = EndCaretTextField()
        field.focusesOnAppear = focusesOnAppear
        field.delegate = context.coordinator
        field.keyboardType = .numberPad
        field.adjustsFontForContentSizeCategory = true
        field.adjustsFontSizeToFitWidth = true
        field.minimumFontSize = 17
        field.font = UIFontMetrics(forTextStyle: textStyle).scaledFont(for: boldFont)
        field.setContentHuggingPriority(.required, for: .vertical)
        field.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return field
    }

    func updateUIView(_ field: UITextField, context: Context) {
        context.coordinator.amount = $amount
        field.accessibilityLabel = title
        // O cinza do sistema tem pouco contraste. A cor é resolvida aqui para acompanhar a troca de modo.
        let color = UIColor(cgColor: Color.textSecondary.resolve(in: context.environment).cgColor)
        field.attributedPlaceholder = NSAttributedString(
            string: AmountInput.format(0),
            attributes: [.foregroundColor: color]
        )
        let text = AmountInput.text(for: amount)
        if field.text != text { field.text = text }
    }

    private var boldFont: UIFont {
        let defaultSize = UITraitCollection(preferredContentSizeCategory: .large)
        let size = UIFont.preferredFont(forTextStyle: textStyle, compatibleWith: defaultSize).pointSize
        return .systemFont(ofSize: size, weight: .bold)
    }

    final class Coordinator: NSObject, UITextFieldDelegate {
        var amount: Binding<Decimal>

        init(amount: Binding<Decimal>) {
            self.amount = amount
        }

        func textField(
            _ field: UITextField,
            shouldChangeCharactersIn range: NSRange,
            replacementString: String
        ) -> Bool {
            // O texto do campo é a referência: ele já inclui a tecla anterior,
            // mesmo que o SwiftUI ainda não tenha redesenhado a tela.
            let current = field.text ?? ""
            let newAmount = AmountInput.amount(
                editing: current,
                with: replacementString,
                replacesAll: range.length > 0 && range.length == (current as NSString).length
            )
            field.text = AmountInput.text(for: newAmount)
            amount.wrappedValue = newAmount
            return false
        }
    }
}

/// Mantém o cursor no fim, já que os dígitos sempre entram pela direita.
private final class EndCaretTextField: UITextField {
    var focusesOnAppear = false

    override func didMoveToWindow() {
        super.didMoveToWindow()
        guard focusesOnAppear, window != nil else { return }
        focusesOnAppear = false
        becomeFirstResponder()
    }

    override func closestPosition(to point: CGPoint) -> UITextPosition? {
        endOfDocument
    }
}

#Preview {
    @Previewable @State var amount: Decimal = 1234.56

    BankAmountField("Valor", amount: $amount, size: .large).padding()
}
