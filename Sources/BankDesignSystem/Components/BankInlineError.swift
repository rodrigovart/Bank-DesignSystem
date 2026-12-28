import SwiftUI

/// Erro de uma ação, mostrado perto do que precisa ser corrigido.
public struct BankInlineError: View {
    let message: String

    public init(message: String) {
        self.message = message
    }

    public var body: some View {
        Label(message, icon: .error, size: 18, relativeTo: .subheadline)
            .font(TextRole.detail.font)
            .foregroundStyle(Color.danger)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
