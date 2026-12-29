import SwiftUI

/// Valor principal de uma tela, como o saldo. Um por tela.
///
/// Pode ter o botão de ocultar e, embaixo, o que explica o valor, como um `BankProgressBar` ou dois `BankFlowTotal`.
public struct BankBalanceCard<Content: View>: View {
    let title: String
    let value: String
    let spokenValue: String?
    let note: String?
    let isHidden: Binding<Bool>?
    let content: Content

    /// - Parameters:
    ///   - value: já pronto para a tela. Com os valores ocultos, passe o texto que fica no lugar, como "R$ ••••".
    ///   - spokenValue: o que o VoiceOver lê, quando não é o mesmo da tela. O título vem antes.
    ///   - note: apoio embaixo do valor, como a agência e a conta.
    ///   - isHidden: sem ele, o card não tem o botão de ocultar.
    public init(
        _ title: String,
        value: String,
        spokenValue: String? = nil,
        note: String? = nil,
        isHidden: Binding<Bool>? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.value = value
        self.spokenValue = spokenValue
        self.note = note
        self.isHidden = isHidden
        self.content = content()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: Spacing.small) {
            HStack {
                BankText(title, .detail, color: .white)
                    // Lido junto com o valor, que sozinho não diz do que é.
                    .accessibilityHidden(true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if let isHidden { BankVisibilityToggle(isHidden: isHidden) }
            }
            BankText(value, .amount, spokenText: "\(title), \(spokenValue ?? BankHiddenAmount.spoken(value))")
            if let note {
                BankText(note, .caption, color: .white)
                    .padding(.top, Spacing.small)
            }
            content
        }
        .gradientCard()
    }
}

public extension BankBalanceCard where Content == EmptyView {
    init(
        _ title: String,
        value: String,
        spokenValue: String? = nil,
        note: String? = nil,
        isHidden: Binding<Bool>? = nil
    ) {
        self.init(title, value: value, spokenValue: spokenValue, note: note, isHidden: isHidden) { EmptyView() }
    }
}

#Preview {
    BankBalanceCard("Saldo", value: "R$ 1.234,56", note: "Agência 0001", isHidden: .constant(false)).padding()
}
