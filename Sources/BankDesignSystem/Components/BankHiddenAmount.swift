import Foundation

/// O texto que fica no lugar de um valor quando a pessoa pede para ocultar.
///
/// Os componentes o reconhecem sozinhos: o VoiceOver diz "Valor oculto", em vez de ler os pontos um a um,
/// e os gráficos deixam de mostrar a proporção.
public enum BankHiddenAmount {
    public static let text = "R$ ••••"
    static let spokenText = "Valor oculto"

    static func isPresent(in text: String) -> Bool { text.contains(Self.text) }

    static func spoken(_ text: String) -> String { text.replacingOccurrences(of: Self.text, with: spokenText) }
}
