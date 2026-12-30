import SwiftUI

/// O logo de um banco em um quadrado branco, legível no modo escuro e sobre qualquer cor.
/// É do tamanho do `BankIconBadge` e, como ele, é decorativo: o nome fica no texto ao lado.
public struct BankBrandBadge: View {
    let brand: BankBrand

    @ScaledMetric private var side: CGFloat

    public init(_ brand: BankBrand) {
        self.init(brand, size: .regular)
    }

    init(_ brand: BankBrand, size: BadgeSize) {
        self.brand = brand
        _side = ScaledMetric(wrappedValue: size.diameter, relativeTo: size.textStyle)
    }

    public var body: some View {
        brand.logo
            .resizable()
            .scaledToFit()
            .padding(side * 0.14)
            .frame(width: side, height: side)
            .background(.white, in: RoundedRectangle(cornerRadius: side * 0.28, style: .continuous))
            .accessibilityHidden(true)
    }
}

#Preview {
    HStack(spacing: Spacing.medium) {
        BankBrandBadge(.itau)
        BankBrandBadge(.nubank)
        BankBrandBadge(.c6, size: .large)
    }
    .padding()
    .background(Color.appBackground)
}
