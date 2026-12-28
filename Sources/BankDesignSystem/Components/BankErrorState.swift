import SwiftUI

/// Falha ao carregar, sempre com uma forma de tentar de novo.
public struct BankErrorState: View {
    let message: String
    let retry: () async -> Void

    @State private var isRetrying = false

    public init(message: String, retry: @escaping () async -> Void) {
        self.message = message
        self.retry = retry
    }

    public var body: some View {
        ContentUnavailableView {
            Label {
                Text("Algo deu errado")
            } icon: {
                BankIconView(.offline, size: 48, relativeTo: .largeTitle)
            }
        } description: {
            // O cinza do sistema tem pouco contraste neste fundo.
            Text(message).foregroundStyle(Color.textSecondary)
        } actions: {
            Button("Tentar novamente", action: startRetry)
                .buttonStyle(.secondary)
                .buttonLoading(isRetrying)
        }
    }

    /// Dois toques seguidos rodam a ação uma vez só: o segundo pode chegar antes de o botão ser desativado.
    private func startRetry() {
        guard !isRetrying else { return }
        isRetrying = true
        // Solta de propósito: a nova tentativa costuma tirar esta view da tela, e com `.task` seria cancelada.
        Task {
            await retry()
            isRetrying = false
        }
    }
}

#Preview {
    BankErrorState(message: "Não foi possível carregar seus dados.") {}
}
