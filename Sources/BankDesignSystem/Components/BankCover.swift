import SwiftUI

/// Tela lisa com o nome do app, para cobrir o conteúdo, como no seletor de apps.
public struct BankCover: View {
    let title: String

    public init(_ title: String) {
        self.title = title
    }

    public var body: some View {
        BankText(title, .title, color: .onBrandPrimary)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background { Color.brandPrimary.ignoresSafeArea() }
    }
}

#Preview {
    BankCover("Bank")
}
