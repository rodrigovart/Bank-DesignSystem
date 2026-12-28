import SwiftUI

/// Atalho redondo para uma jornada do banco.
public struct BankQuickAction: View {
    let title: String
    let icon: BankIcon
    let isProminent: Bool
    let action: () -> Void

    @ScaledMetric(relativeTo: .title3) private var diameter = 56

    public init(title: String, icon: BankIcon, isProminent: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.isProminent = isProminent
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            VStack(spacing: Spacing.small) {
                BankIconView(icon, size: 24, relativeTo: .title3)
                    .foregroundStyle(isProminent ? Color.onBrandPrimary : Color.brandPrimary)
                    .frame(width: diameter, height: diameter)
                    .background(isProminent ? Color.brandPrimary : Color.surface, in: Circle())
                BankText(title, .note)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    HStack {
        BankQuickAction(title: "Pix", icon: .transfer, isProminent: true) {}
        BankQuickAction(title: "Cartões", icon: .card) {}
    }
    .padding()
    .background(Color.appBackground)
}
