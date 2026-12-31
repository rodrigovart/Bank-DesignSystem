import SwiftUI

/// Um código em destaque, para a pessoa digitar em outro lugar. É o par do `BankCodeField`: mostra os mesmos grupos.
///
/// O código fica em uma linha só e encolhe para caber. O VoiceOver lê um caractere de cada vez.
public struct BankCodeCard: View {
    let code: String
    let note: String
    private let input: CodeInput

    @ScaledMetric(relativeTo: .title) private var size = 28

    /// - Parameters:
    ///   - code: com ou sem os traços, como "ABCD2345EFGH".
    ///   - note: o que a pessoa precisa saber sobre ele, como por quanto tempo vale.
    public init(_ code: String, note: String, groupSize: Int = 4) {
        input = CodeInput(length: .max, groupSize: groupSize)
        self.code = input.code(from: code)
        self.note = note
    }

    public var body: some View {
        VStack(spacing: Spacing.small) {
            Text(verbatim: input.format(code))
                // Largura fixa: os grupos ficam alinhados e o zero não se confunde com o O.
                .font(.system(size: size, weight: .bold, design: .monospaced))
                .lineLimit(1)
                .minimumScaleFactor(0.2)
                .accessibilityLabel(spokenCode)
            BankText(note, .detail)
                .monospacedDigit()
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .surfaceCard()
    }

    /// Junto, o VoiceOver tentaria pronunciar o código como uma palavra.
    var spokenCode: String {
        code.map(String.init).joined(separator: ", ")
    }
}

#Preview {
    BankCodeCard("ABCD2345EFGH", note: "Vale por 9:58 e só uma vez")
        .padding()
        .background(Color.appBackground)
}
