import Foundation

/// Regras do `BankAmountField`: os dígitos entram pela direita, como centavos.
/// Assim, "1.234,56", "R$ 1.234,56" e "123456" significam o mesmo valor.
enum AmountInput {
    private static let maximumDigits = 11 // R$ 999.999.999,99

    static func amount(from text: String) -> Decimal {
        Decimal(cents(from: text)) / 100
    }

    /// Valor depois de uma tecla, de apagar (`input` vazio) ou de colar um texto.
    static func amount(editing text: String, with input: String, replacesAll: Bool) -> Decimal {
        if replacesAll { return amount(from: input) }
        if input.isEmpty { return Decimal(cents(from: text) / 10) / 100 }
        return amount(from: text + input)
    }

    /// Vazio para zero, para o campo mostrar o exemplo.
    static func text(for amount: Decimal) -> String {
        amount > 0 ? format(amount) : ""
    }

    static func format(_ amount: Decimal) -> String {
        amount.formatted(.currency(code: "BRL").locale(Locale(identifier: "pt_BR")))
    }

    private static func cents(from text: String) -> Int {
        let digits = text.filter { ("0"..."9").contains($0) }
        return Int(digits.drop { $0 == "0" }.prefix(maximumDigits)) ?? 0
    }
}
