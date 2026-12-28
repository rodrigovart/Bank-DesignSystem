import SwiftUI

/// Linha fina que separa partes de um card. É decorativa.
public struct BankDivider: View {
    public init() {}

    public var body: some View {
        Rectangle()
            .fill(Color.textSecondary.opacity(0.2))
            .frame(height: 1)
            .accessibilityHidden(true)
    }
}

#Preview {
    BankDivider().padding()
}
