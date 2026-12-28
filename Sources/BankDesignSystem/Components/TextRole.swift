import SwiftUI

/// Papel de um texto na tela. O `BankText` usa o papel para escolher a fonte, a cor e o que o VoiceOver precisa.
public enum TextRole: CaseIterable, Sendable {
    /// Valor em destaque, como um saldo. Fica em uma linha e encolhe para caber.
    case amount
    /// Pergunta ou nome no topo de uma tela.
    case title
    /// Nome de uma seção ou de um card.
    case heading
    case body
    /// Nome de um item, como o título de uma linha ou o texto de um aviso.
    case label
    /// Valor de uma linha. Fica em uma linha só e encolhe para caber.
    case value
    /// Texto de apoio, como o nome acima de um valor.
    case detail
    /// Nota no fim de um bloco.
    case caption
    /// Texto curto junto de um desenho, como o nome de um atalho ou o valor ao lado de uma barra.
    case note

    /// O quanto `amount` e `value` podem encolher. Menos que isto cortaria um valor de bilhões com a maior letra
    /// do sistema.
    static let minimumAmountScale = 0.4

    /// Interna: serve ao que não é um texto simples, como o rótulo de um botão. No resto, use o `BankText`.
    var font: Font {
        switch self {
        case .amount: .largeTitle.bold()
        case .title: .title2.bold()
        case .heading: .headline
        case .body: .body
        case .label: .subheadline.weight(.medium)
        case .value: .subheadline.weight(.semibold).monospacedDigit()
        case .detail: .subheadline
        case .caption: .footnote
        case .note: .caption.weight(.medium).monospacedDigit()
        }
    }

    /// Sem cor padrão, o texto usa a de quem está em volta.
    var defaultColor: Color? {
        switch self {
        case .detail, .caption: .textSecondary
        case .amount, .title, .heading, .body, .label, .value, .note: nil
        }
    }
}
