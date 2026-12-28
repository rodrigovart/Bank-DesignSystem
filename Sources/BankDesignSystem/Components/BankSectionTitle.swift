import SwiftUI

/// Título ou rodapé de uma seção de `Form` ou `List`, na fonte que o sistema dá a cada um.
/// O cinza do sistema tem pouco contraste no fundo do app.
public struct BankSectionTitle: View {
    let text: String

    public init(_ text: String) {
        self.text = text
    }

    public var body: some View {
        Text(verbatim: text)
            .foregroundStyle(Color.textSecondary)
            .textCase(nil)
            // O `List` pode reservar uma linha só para o título: melhor encolher do que cortar.
            .minimumScaleFactor(0.7)
    }
}

#Preview {
    List {
        Section { BankText("Conteúdo") } header: { BankSectionTitle("Título") } footer: { BankSectionTitle("Rodapé") }
    }
    .appBackground()
}
