import SwiftUI

/// Um banco que o pacote reconhece pelo nome, com a cor dele. O pacote não traz logos: são marcas dos bancos.
///
/// Banco novo entra como `case`, com a cor em `Colors.swift`.
public enum BankBrand: String, CaseIterable, Sendable {
    case itau, nubank, c6, mercadoPago, inter, bancoDoBrasil, bradesco, caixa, santander, xp, btg, sicredi, sicoob, stone

    /// Reconhece o nome que vem da conexão, como "Itaú Unibanco" ou "C6 Bank". `nil` se o pacote não o conhece.
    public init?(name: String) {
        let words = name.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil)
            .split { !$0.isLetter && !$0.isNumber }.map(String.init)
        // Por palavra inteira: "Intermedium" não é o Inter.
        guard let brand = Self.allCases.first(where: { words.contains(sequence: $0.words) }) else { return nil }
        self = brand
    }

    private var words: [String] {
        switch self {
        case .mercadoPago: ["mercado", "pago"]
        case .bancoDoBrasil: ["banco", "do", "brasil"]
        case .itau, .nubank, .c6, .inter, .bradesco, .caixa, .santander, .xp, .btg, .sicredi, .sicoob, .stone: [rawValue]
        }
    }

    /// Para o `BankMonogramBadge` fora do cartão.
    public var color: Color { cardColors[0] }
}

private extension [String] {
    func contains(sequence: [String]) -> Bool {
        indices.contains { self[$0...].starts(with: sequence) }
    }
}
