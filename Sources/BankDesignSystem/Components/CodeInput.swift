import Foundation

/// Regras do `BankCodeField`: só letras sem acento e números, em maiúsculas, com um traço entre os grupos.
struct CodeInput: Equatable {
    let length: Int
    let groupSize: Int

    /// Um tamanho negativo ou um grupo de zero, vindos de uma conta do app, travariam ao digitar.
    init(length: Int, groupSize: Int) {
        self.length = max(length, 0)
        self.groupSize = max(groupSize, 1)
    }

    /// O código sem os traços, como a tela o recebe.
    func code(from text: String) -> String {
        String(Self.clean(text).prefix(length))
    }

    /// Com os traços, como aparece no campo.
    func format(_ code: String) -> String {
        var result = ""
        for (index, character) in code.enumerated() {
            if index > 0, index.isMultiple(of: groupSize) { result.append("-") }
            result.append(character)
        }
        return result
    }

    /// O código e a posição do cursor depois de digitar, colar ou apagar (`input` vazio).
    /// - Parameter range: o trecho trocado, no texto com os traços.
    func edit(_ text: String, in range: Range<Int>, with input: String) -> (code: String, caret: Int) {
        let characters = Array(text)
        var before = Self.clean(String(characters[..<range.lowerBound]))
        let removed = Self.clean(String(characters[range]))
        let after = Self.clean(String(characters[range.upperBound...]))
        // Apagar só o traço leva junto a letra de antes: sozinho, ele voltaria, e a pessoa ficaria presa.
        if input.isEmpty, removed.isEmpty { before = String(before.dropLast()) }
        let start = before + Self.clean(input)
        let code = String((start + after).prefix(length))
        return (code, format(String(code.prefix(start.count))).count)
    }

    private static func clean(_ text: String) -> String {
        text.uppercased().filter { $0.isASCII && ($0.isLetter || $0.isNumber) }
    }
}
