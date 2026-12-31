import SwiftUI

/// Um banco que o pacote reconhece pelo nome, com a cor dele e, quando há um de uso livre, o logo.
///
/// Banco novo entra como `case`, com a cor em `Colors.swift`. Um logo só entra com a origem e a licença no README.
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

    var logo: Image? {
        switch self {
        case .itau, .nubank, .c6, .inter, .santander, .xp: Image(rawValue, bundle: .module)
        case .mercadoPago, .bancoDoBrasil, .bradesco, .caixa, .btg, .sicredi, .sicoob, .stone: nil
        }
    }
}

private extension [String] {
    func contains(sequence: [String]) -> Bool {
        indices.contains { self[$0...].starts(with: sequence) }
    }
}
