import SwiftUI

/// O logo de um banco em um quadrado branco, legível no modo escuro e sobre qualquer cor.
/// Banco sem logo no pacote mostra as iniciais, na cor dele.
/// É do tamanho do `BankIconBadge` e, como ele, é decorativo: o nome fica no texto ao lado.
public struct BankBrandBadge: View {
    let brand: BankBrand
    let initials: String
    let size: BadgeSize

    @ScaledMetric private var side: CGFloat

    public init(_ brand: BankBrand, initials: String) {
        self.init(brand, initials: initials, size: .regular)
    }

    init(_ brand: BankBrand, initials: String, size: BadgeSize) {
        self.brand = brand
        self.initials = initials
        self.size = size
        _side = ScaledMetric(wrappedValue: size.diameter, relativeTo: size.textStyle)
    }

    public var body: some View {
        if let logo = brand.logo {
            logo
                .resizable()
                .scaledToFit()
                .padding(side * 0.14)
                .frame(width: side, height: side)
                .background(.white, in: RoundedRectangle(cornerRadius: side * 0.28, style: .continuous))
                .accessibilityHidden(true)
        } else {
            BankMonogramBadge(initials, color: brand.cardColors[0], size: size)
        }
    }
}

#Preview {
    HStack(spacing: Spacing.medium) {
        BankBrandBadge(.itau, initials: "It")
        BankBrandBadge(.bradesco, initials: "Br")
        BankBrandBadge(.c6, initials: "C6", size: .large)
    }
    .padding()
    .background(Color.appBackground)
}
