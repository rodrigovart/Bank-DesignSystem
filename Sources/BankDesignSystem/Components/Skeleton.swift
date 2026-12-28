import SwiftUI

public extension View {
    /// Transforma a tela, montada com dados de mentira, no desenho do que está carregando.
    /// Não aceita toques, e o VoiceOver diz só "Carregando", sem ler os dados de mentira.
    func skeleton() -> some View {
        redacted(reason: .placeholder)
            .disabled(true)
            .accessibilityHidden(true)
            // Em um elemento à parte: com o nome na própria view, os textos de dentro continuam expostos.
            .overlay {
                Color.clear
                    .allowsHitTesting(false)
                    .accessibilityElement()
                    .accessibilityLabel("Carregando")
            }
    }
}

#Preview {
    BankListRow("Carregando", subtitle: "Exemplo", icon: .tag, value: "R$ 0,00")
        .skeleton()
        .padding()
}
