import SwiftUI

/// Tela ou seção que ainda não tem o que mostrar.
public struct BankLoadingState: View {
    let message: String

    /// - Parameter message: sem reticências no fim. A auditoria de acessibilidade do sistema as recusa,
    ///   e o movimento já mostra que a espera continua.
    public init(_ message: String = "Carregando") {
        self.message = message
    }

    public var body: some View {
        VStack(spacing: Spacing.medium) {
            BankLoader(size: 40)
                .accessibilityHidden(true)
            BankText(message, .detail)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

#Preview {
    BankLoadingState()
}
