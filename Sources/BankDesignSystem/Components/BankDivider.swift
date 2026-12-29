import SwiftUI

/// Linha fina que separa partes de um card. É decorativa.
public struct BankDivider: View {
    private static let thickness: CGFloat = 1

    @Environment(\.isOnGradient) private var isOnGradient

    public init() {}

    public var body: some View {
        Rectangle()
            .fill(isOnGradient ? Color.gradientTrack : .track)
            .frame(height: Self.thickness)
            .accessibilityHidden(true)
    }
}

#Preview {
    BankDivider().padding()
}
