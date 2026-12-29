import SwiftUI

/// Põe poucos itens lado a lado, com a mesma largura, como dois botões. Quando não cabem, como com letras grandes,
/// ficam um embaixo do outro.
public struct BankAdaptiveRow<Content: View>: View {
    let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        ViewThatFits(in: .horizontal) {
            EqualWidthRow(spacing: Spacing.small) { content }
            VStack(spacing: Spacing.small) { content }
        }
    }
}

#Preview {
    BankAdaptiveRow {
        Button("Está certo") {}.buttonStyle(.primary)
        Button("Outra categoria") {}.buttonStyle(.secondary)
    }
    .padding()
}
