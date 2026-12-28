import SwiftUI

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
    BankParagraph("Um parágrafo tem mais de uma frase. Ele quebra em quantas linhas precisar.")
        .foregroundStyle(Color.textSecondary)
        .padding()
}
