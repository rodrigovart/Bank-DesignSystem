import SwiftUI

/// Bloco de conteúdo com título e uma ação opcionais. Com letras muito grandes, a ação vai para baixo do título.
///
/// Para um conteúdo só, sem título, `surfaceCard()` basta.
public struct BankCard<Content: View>: View {
    let title: String
    let note: String?
    let action: BankCardAction?
    let content: Content

    @Environment(\.dynamicTypeSize) private var typeSize

    /// - Parameter note: apoio ao lado do título, como "9 compras".
    public init(
        _ title: String,
        note: String? = nil,
        action: BankCardAction? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.note = note
        self.action = action
        self.content = content()
    }

    public var body: some View {
        let header = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
            : AnyLayout(HStackLayout(spacing: Spacing.medium))

        VStack(alignment: .leading, spacing: Spacing.small) {
            header {
                BankText(title, .heading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if let note { BankText(note, .caption) }
                if let action {
                    Button(action.title, action: action.perform)
                        .buttonStyle(.text)
                }
            }
            content
        }
        .surfaceCard()
    }
}

private struct CardInkKey: EnvironmentKey {
    static let defaultValue: Color? = nil
}

extension EnvironmentValues {
    /// A cor de tudo o que fica em um `gradientCard` ou em um `brandCard`, onde o cinza e a cor da marca não se leem.
    /// `nil` fora deles.
    var cardInk: Color? {
        get { self[CardInkKey.self] }
        set { self[CardInkKey.self] = newValue }
    }

    var isOnGradient: Bool { cardInk != nil }
}

/// Ação de um card: ao lado do título de um `BankCard`, como "Ver todas", ou a resposta de um `BankQuestionCard`.
public struct BankCardAction {
    let title: String
    let perform: () -> Void

    public init(_ title: String, perform: @escaping () -> Void) {
        self.title = title
        self.perform = perform
    }
}

/// Fundo em degradê de um card em destaque.
public enum CardGradient: CaseIterable, Sendable {
    /// Muda com a paleta.
    case brand
    /// Igual em todas as paletas, para ficar ao lado do `brand` sem se confundir com ele.
    case neutral

    private var colors: [Color] {
        switch self {
        case .brand: [.cardGradientStart, .cardGradientEnd]
        case .neutral: [.virtualCardStart, .virtualCardEnd]
        }
    }

    fileprivate var fill: LinearGradient { Self.fill(colors) }

    fileprivate static func fill(_ colors: [Color]) -> LinearGradient {
        LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

public extension View {
    /// Card em destaque, com tudo em branco: textos, barra de progresso e divisória.
    func gradientCard(_ gradient: CardGradient = .brand) -> some View {
        coloredCard(gradient.fill, ink: .white)
    }

    /// Card com a cor de um banco, com tudo em branco ou em preto: o que for legível sobre ela.
    /// Sem marca conhecida, o fundo é o `neutral`.
    @ViewBuilder
    func brandCard(_ brand: BankBrand?) -> some View {
        if let brand {
            coloredCard(CardGradient.fill(brand.cardColors), ink: brand.cardInk)
        } else {
            gradientCard(.neutral)
        }
    }

    private func coloredCard(_ fill: LinearGradient, ink: Color) -> some View {
        environment(\.cardInk, ink)
            .foregroundStyle(ink)
            .padding(Spacing.medium)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(fill, in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
    }
}

#Preview {
    VStack(spacing: Spacing.medium) {
        BankCard("Últimos itens", action: BankCardAction("Ver todos") {}) {
            BankDetailRow(label: "Nome", value: "Valor")
        }
        BankText("Em destaque", .title).gradientCard()
        BankText("Neutro", .title).gradientCard(.neutral)
        BankListRow("Nubank", subtitle: "Atualizado hoje", badge: .monogram("Nu", BankBrand.nubank.color)).brandCard(.nubank)
    }
    .padding()
    .background(Color.appBackground)
}
