import SwiftUI

/// Texto do design system. O papel define a aparência, e a cor é a do papel ou a que vier em `color`.
///
/// Um valor oculto, o `BankHiddenAmount.text`, já é lido como "Valor oculto" pelo VoiceOver.
///
/// Para trocar a cor, use `color`: um `foregroundStyle` por fora não muda `detail` e `caption`, que têm cor própria.
public struct BankText: View {
    let text: String
    let role: TextRole
    let color: Color?
    let spokenText: String?

    @Environment(\.isOnGradient) private var isOnGradient

    /// - Parameters:
    ///   - color: sem ela, `detail` e `caption` são `textSecondary`, e os outros papéis usam a cor
    ///     de quem está em volta. Em um card colorido, todos usam a cor do texto dele.
    ///   - spokenText: o que o VoiceOver lê, quando não é o mesmo da tela, como "Saída de R$ 80,00" para "− R$ 80,00".
    public init(_ text: String, _ role: TextRole = .body, color: Color? = nil, spokenText: String? = nil) {
        self.text = text
        self.role = role
        self.color = color
        self.spokenText = spokenText
    }

    public var body: some View {
        if let spoken = spokenText ?? (BankHiddenAmount.isPresent(in: text) ? BankHiddenAmount.spoken(text) : nil) {
            // Com a frase lida em um `Text`, a auditoria do sistema a mediria no espaço da desenhada, que é mais curta.
            roleText.accessibilityRepresentation {
                Color.clear
                    .accessibilityElement()
                    .accessibilityLabel(spoken)
                    .accessibilityAddTraits(isHeader ? [.isStaticText, .isHeader] : .isStaticText)
            }
        } else {
            roleText
        }
    }

    private var isHeader: Bool { role == .title || role == .heading }

    @ViewBuilder
    private var roleText: some View {
        switch role {
        case .amount, .value:
            styledText.lineLimit(1).minimumScaleFactor(TextRole.minimumAmountScale)
        case .title, .heading:
            styledText.accessibilityAddTraits(.isHeader)
        case .body, .label, .detail, .caption, .note:
            styledText
        }
    }

    private var styledText: Text {
        // `verbatim`: o texto vem do app e não pode virar formatação ou link.
        let content = Text(verbatim: text).font(role.font)
        guard let color = color ?? (isOnGradient ? nil : role.defaultColor) else { return content }
        return content.foregroundStyle(color)
    }
}

#Preview {
    VStack(alignment: .leading, spacing: Spacing.medium) {
        ForEach(TextRole.allCases, id: \.self) { BankText(String(describing: $0), $0) }
        BankText("Com outra cor", .detail, color: .income)
    }
    .padding()
}
