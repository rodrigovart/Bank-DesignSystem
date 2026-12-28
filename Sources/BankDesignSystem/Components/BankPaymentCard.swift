import SwiftUI

/// Frente de um cartão de crédito ou débito, na proporção de um cartão de verdade.
public struct BankPaymentCard: View {
    let brand: String
    let kind: String
    let lastDigits: String
    let holderName: String
    let gradient: CardGradient
    let isBlocked: Bool

    /// - Parameters:
    ///   - kind: o tipo, como "Físico" ou "Virtual".
    ///   - lastDigits: só os quatro últimos aparecem, mesmo que venha o número inteiro.
    public init(
        brand: String,
        kind: String,
        lastDigits: String,
        holderName: String,
        gradient: CardGradient = .brand,
        isBlocked: Bool = false
    ) {
        self.brand = brand
        self.kind = kind
        self.lastDigits = String(lastDigits.suffix(4))
        self.holderName = holderName
        self.gradient = gradient
        self.isBlocked = isBlocked
    }

    public var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Text(verbatim: brand).font(.title3.bold())
                Spacer()
                BankText(kind, .label)
            }
            Spacer()
            Text(verbatim: "•••• \(lastDigits)")
                .font(.title3.monospaced())
            BankText(holderName, .caption, color: .white)
                .lineLimit(1)
        }
        .gradientCard(gradient)
        .aspectRatio(1.586, contentMode: .fit)
        .saturation(isBlocked ? 0 : 1)
        .overlay {
            if isBlocked { BankStatusTag("Bloqueado", icon: .locked) }
        }
        // O cartão não cresce com o texto: maior que isto, as linhas não cabem na proporção.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spokenText)
    }

    var spokenText: String {
        "Cartão \(kind), final \(lastDigits)\(isBlocked ? ", bloqueado" : "")"
    }
}

#Preview {
    VStack(spacing: Spacing.medium) {
        BankPaymentCard(brand: "Bank", kind: "Físico", lastDigits: "1234", holderName: "Ana Souza")
        BankPaymentCard(
            brand: "Bank", kind: "Virtual", lastDigits: "5678", holderName: "Ana Souza",
            gradient: .neutral, isBlocked: true
        )
    }
    .padding()
}
