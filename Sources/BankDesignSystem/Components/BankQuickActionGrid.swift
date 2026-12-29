import SwiftUI

/// Os atalhos do topo de uma tela, até quatro por linha. Com letras muito grandes, dois.
public struct BankQuickActionGrid<Content: View>: View {
    let content: Content

    @Environment(\.dynamicTypeSize) private var typeSize

    /// - Parameter content: um `BankQuickAction` por atalho.
    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        LazyVGrid(columns: columns, spacing: Spacing.medium) { content }
    }

    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), alignment: .top), count: typeSize.isAccessibilitySize ? 2 : 4)
    }
}

#Preview {
    BankQuickActionGrid {
        BankQuickAction(title: "Lançar", icon: .add, isProminent: true) {}
        BankQuickAction(title: "Contas fixas", icon: .recurring) {}
        BankQuickAction(title: "Faturas", icon: .card) {}
        BankQuickAction(title: "Ano", icon: .chart) {}
    }
    .padding()
    .background(Color.appBackground)
}
