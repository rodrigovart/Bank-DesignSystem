import SwiftUI

/// Ícone dentro de um círculo suave, para reconhecer uma linha de longe. É decorativo, como o `BankIconView`.
public struct BankIconBadge: View {
    let icon: BankIcon
    let isAlert: Bool
    let size: BadgeSize

    @Environment(\.cardInk) private var cardInk
    @ScaledMetric private var diameter: CGFloat

    /// - Parameter isAlert: em `danger`, para o que pede uma ação da pessoa, como reconectar um banco.
    public init(_ icon: BankIcon, isAlert: Bool = false) {
        self.init(icon, isAlert: isAlert, size: .regular)
    }

    init(_ icon: BankIcon, isAlert: Bool, size: BadgeSize) {
        self.icon = icon
        self.isAlert = isAlert
        self.size = size
        _diameter = ScaledMetric(wrappedValue: size.diameter, relativeTo: size.textStyle)
    }

    public var body: some View {
        BankIconView(icon, size: size.diameter / 2, relativeTo: size.textStyle)
            .foregroundStyle(cardInk ?? (isAlert ? .danger : .brandPrimary))
            .frame(width: diameter, height: diameter)
            .background(cardInk?.opacity(0.2) ?? (isAlert ? .dangerTint : .brandTint), in: Circle())
    }
}

/// O tamanho de um selo redondo: em uma linha ou no topo de uma tela.
enum BadgeSize {
    case regular, large

    var diameter: CGFloat {
        switch self {
        case .regular: 40
        case .large: 64
        }
    }

    var textStyle: Font.TextStyle {
        switch self {
        case .regular: .subheadline
        case .large: .largeTitle
        }
    }
}

#Preview {
    HStack(spacing: Spacing.medium) {
        BankIconBadge(.groceries)
        BankIconBadge(.offline, isAlert: true)
    }
    .padding()
}
