import SwiftUI

/// Frente de um cartão de crédito ou débito, na proporção de um cartão de verdade.
/// Com letras muito grandes, o cartão perde a proporção e cresce com o texto.
public struct BankPaymentCard: View {
    let brand: String
    let kind: String
    let lastDigits: String
    let holderName: String
    let gradient: CardGradient
    let isBlocked: Bool

    @Environment(\.dynamicTypeSize) private var typeSize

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
        Group {
            if typeSize.isAccessibilitySize { tallCard } else { proportionalCard }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spokenText)
    }

    private var proportionalCard: some View {
        VStack(alignment: .leading) {
            HStack {
                brandName
                Spacer()
                BankText(kind, .label)
            }
            Spacer()
            number
            BankText(holderName, .caption, color: .white)
                .lineLimit(1)
        }
        .gradientCard(gradient)
        .aspectRatio(1.586, contentMode: .fit)
        .saturation(isBlocked ? 0 : 1)
        .overlay {
            if isBlocked { blockedTag }
        }
    }

    private var tallCard: some View {
        VStack(alignment: .leading, spacing: Spacing.small) {
            brandName
            BankText(kind, .label)
            // Por cima, o selo cobriria os números.
            if isBlocked { blockedTag }
            number
            BankText(holderName, .caption, color: .white)
        }
        .fixedSize(horizontal: false, vertical: true)
        .gradientCard(gradient)
        .saturation(isBlocked ? 0 : 1)
    }

    private var brandName: some View {
        Text(verbatim: brand).font(.title3.bold())
    }

    private var number: some View {
        Text(verbatim: "•••• \(lastDigits)")
            .font(.title3.monospaced())
            .lineLimit(1)
            .minimumScaleFactor(0.5)
    }

    private var blockedTag: some View {
        BankStatusTag("Bloqueado", icon: .locked)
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
