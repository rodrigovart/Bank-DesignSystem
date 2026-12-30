import SwiftUI

/// O que vai no círculo de uma linha ou no topo de uma tela.
public enum BankBadge: Sendable {
    case icon(BankIcon)
    /// Em `danger`, para o que pede uma ação da pessoa.
    case alert(BankIcon)
    /// As letras de uma marca, como um banco, na cor dela.
    case monogram(String, Color)
    /// O logo de um banco.
    case brand(BankBrand)
}

struct BadgeView: View {
    let badge: BankBadge
    var size = BadgeSize.regular

    var body: some View {
        switch badge {
        case .icon(let icon): BankIconBadge(icon, isAlert: false, size: size)
        case .alert(let icon): BankIconBadge(icon, isAlert: true, size: size)
        case .monogram(let letters, let color): BankMonogramBadge(letters, color: color, size: size)
        case .brand(let brand): BankBrandBadge(brand, size: size)
        }
    }
}

#Preview {
    HStack(spacing: Spacing.medium) {
        BadgeView(badge: .icon(.check))
        BadgeView(badge: .alert(.offline))
        BadgeView(badge: .monogram("Az", .blue), size: .large)
    }
    .padding()
}
