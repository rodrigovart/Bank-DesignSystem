import SwiftUI

/// Falha ao carregar, sempre com uma forma de tentar de novo.
public struct ErrorStateView: View {
    let message: String
    let retry: () async -> Void

    public init(message: String, retry: @escaping () async -> Void) {
        self.message = message
        self.retry = retry
    }

    public var body: some View {
        ContentUnavailableView {
            Label {
                Text("Algo deu errado")
            } icon: {
                IconView(.offline, size: 48, relativeTo: .largeTitle)
            }
        } description: {
            Text(message)
        } actions: {
            // A ação do botão é síncrona, por isso a `Task`.
            Button("Tentar novamente") { Task { await retry() } }
                .buttonStyle(.borderedProminent)
        }
    }
}

#Preview {
    ErrorStateView(message: "Não foi possível carregar seus dados.") {}
}
