import SwiftUI

/// Texto do design system. O papel define a aparência, e a cor é a do papel ou a que vier em `color`.
///
/// Para trocar a cor, use `color`: um `foregroundStyle` por fora não muda `detail` e `caption`, que têm cor própria.
public struct BankText: View {
    let text: String
    let role: TextRole
    let color: Color?

    /// - Parameter color: sem ela, `detail` e `caption` são `textSecondary`, e os outros papéis usam a cor
    ///   de quem está em volta.
    public init(_ text: String, _ role: TextRole = .body, color: Color? = nil) {
        self.text = text
        self.role = role
        self.color = color
    }

    public var body: some View {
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
        guard let color = color ?? role.defaultColor else { return content }
        return content.foregroundStyle(color)
    }
}

/// Texto corrido, de uma ou mais frases. Ocupa a largura toda, nunca é cortado e usa a cor de quem está em volta.
public struct BankParagraph: View {
    let text: String

    @ScaledMetric private var lineSpacing = 4

    public init(_ text: String) {
        self.text = text
    }

    public var body: some View {
        BankText(text)
            .lineSpacing(lineSpacing)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    VStack(alignment: .leading, spacing: Spacing.medium) {
        ForEach(TextRole.allCases, id: \.self) { BankText(String(describing: $0), $0) }
        BankText("Com outra cor", .detail, color: .income)
        BankParagraph("Um parágrafo tem mais de uma frase. Ele quebra em quantas linhas precisar.")
            .foregroundStyle(Color.textSecondary)
    }
    .padding()
}
