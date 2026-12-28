import SwiftUI

/// Ícone dentro de um círculo suave, para reconhecer uma linha de longe. É decorativo, como o `BankIconView`.
public struct BankIconBadge: View {
    let icon: BankIcon

    @ScaledMetric(relativeTo: .subheadline) private var diameter = 40

    public init(_ icon: BankIcon) {
        self.icon = icon
    }

    public var body: some View {
        BankIconView(icon, size: 20, relativeTo: .subheadline)
            .foregroundStyle(Color.brandPrimary)
            .frame(width: diameter, height: diameter)
            .background(Color.brandTint, in: Circle())
    }
}

#Preview {
    BankIconBadge(.groceries).padding()
}
