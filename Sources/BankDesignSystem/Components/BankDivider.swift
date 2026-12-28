import SwiftUI

/// Linha fina que separa partes de um card. É decorativa.
public struct BankDivider: View {
    private static let thickness: CGFloat = 1

    public init() {}

    public var body: some View {
        Rectangle()
            .fill(Color.track)
            .frame(height: Self.thickness)
            .accessibilityHidden(true)
    }
}

#Preview {
    BankDivider().padding()
}
