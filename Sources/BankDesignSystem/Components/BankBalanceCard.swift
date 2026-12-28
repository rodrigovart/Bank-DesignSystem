import SwiftUI

/// Valor principal de uma tela, como o saldo, com o botão de ocultar. Um por tela.
public struct BankBalanceCard: View {
    let title: String
    let value: String
    let spokenValue: String?
    let note: String?
    @Binding var isHidden: Bool

    /// - Parameters:
    ///   - value: já pronto para a tela. Com os valores ocultos, passe o texto que fica no lugar, como "R$ ••••".
    ///   - spokenValue: o que o VoiceOver lê, quando os símbolos na tela não dizem nada em voz alta.
    ///   - note: apoio embaixo do valor, como a agência e a conta.
    public init(
        _ title: String,
        value: String,
        spokenValue: String? = nil,
        note: String? = nil,
        isHidden: Binding<Bool>
    ) {
        self.title = title
        self.value = value
        self.spokenValue = spokenValue
        self.note = note
        _isHidden = isHidden
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: Spacing.small) {
            HStack {
                BankText(title, .detail, color: .white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                BankVisibilityToggle(isHidden: $isHidden)
            }
            BankText(value, .amount)
                .accessibilityLabel(spokenValue ?? value)
            if let note {
                BankText(note, .caption, color: .white)
                    .padding(.top, Spacing.small)
            }
        }
        .gradientCard()
    }
}

#Preview {
    BankBalanceCard("Saldo", value: "R$ 1.234,56", note: "Agência 0001", isHidden: .constant(false)).padding()
}
