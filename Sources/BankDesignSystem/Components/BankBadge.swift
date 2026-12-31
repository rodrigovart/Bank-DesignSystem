import SwiftUI

/// O que vai no círculo de uma linha ou no topo de uma tela.
public enum BankBadge: Sendable {
    case icon(BankIcon)
    /// Em `danger`, para o que pede uma ação da pessoa.
    case alert(BankIcon)
    /// As letras de uma marca, como um banco, na cor dela.
    case monogram(String, Color)
    /// O logo de um banco. Sem um de uso livre, as iniciais, na cor dele.
    case brand(BankBrand, initials: String)
}

struct BadgeView: View {
    let badge: BankBadge
    var size = BadgeSize.regular

    var body: some View {
        switch badge {
        case .icon(let icon): BankIconBadge(icon, isAlert: false, size: size)
        case .alert(let icon): BankIconBadge(icon, isAlert: true, size: size)
        case .monogram(let letters, let color): BankMonogramBadge(letters, color: color, size: size)
        case .brand(let brand, let initials): BankBrandBadge(brand, initials: initials, size: size)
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
