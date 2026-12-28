import SwiftUI

/// Papel de um texto na tela. Aplique com `textRole(_:)`: ele traz a fonte, a cor e o que o VoiceOver precisa.
public enum TextRole: CaseIterable, Sendable {
    /// Valor em destaque, como um saldo. Fica em uma linha e encolhe para caber.
    case amount
    /// Pergunta ou nome no topo de uma tela.
    case title
    /// Nome de uma seção ou de um card.
    case heading
    case body
    /// Texto de apoio, como o nome acima de um valor.
    case detail
    /// Nota no fim de um bloco.
    case caption

    /// O quanto `amount` pode encolher. Menos que isto cortaria um valor de bilhões com a maior letra do sistema.
    static let minimumAmountScale = 0.4

    var font: Font {
        switch self {
        case .amount: .largeTitle.bold()
        case .title: .title2.bold()
        case .heading: .headline
        case .body: .body
        case .detail: .subheadline
        case .caption: .footnote
        }
    }
}

public extension View {
    /// Valor, título, seção e corpo usam a cor de quem está em volta. Detalhe e legenda são `textSecondary`:
    /// para trocar, ponha o `foregroundStyle` antes, como em `Text("…").foregroundStyle(.white).textRole(.detail)`.
    @ViewBuilder
    func textRole(_ role: TextRole) -> some View {
        switch role {
        case .amount:
            font(role.font).lineLimit(1).minimumScaleFactor(TextRole.minimumAmountScale)
        case .title, .heading:
            font(role.font).accessibilityAddTraits(.isHeader)
        case .body:
            font(role.font)
        case .detail, .caption:
            font(role.font).foregroundStyle(Color.textSecondary)
        }
    }
}

/// Texto corrido, de uma ou mais frases. Ocupa a largura toda, nunca é cortado e usa a cor de quem está em volta.
public struct Paragraph: View {
    let text: String

    @ScaledMetric private var lineSpacing = 4

    public init(_ text: String) {
        self.text = text
    }

    public var body: some View {
        Text(text)
            .textRole(.body)
            .lineSpacing(lineSpacing)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    VStack(alignment: .leading, spacing: Spacing.medium) {
        ForEach(TextRole.allCases, id: \.self) { Text(String(describing: $0)).textRole($0) }
        Paragraph("Um parágrafo tem mais de uma frase. Ele quebra em quantas linhas precisar.")
            .foregroundStyle(Color.textSecondary)
    }
    .padding()
}
