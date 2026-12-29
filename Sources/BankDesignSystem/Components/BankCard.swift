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

private struct OnGradientKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    /// Dentro de um `gradientCard`, onde o cinza e a cor da marca não se leem.
    var isOnGradient: Bool {
        get { self[OnGradientKey.self] }
        set { self[OnGradientKey.self] = newValue }
    }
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

    fileprivate var fill: LinearGradient {
        LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

public extension View {
    /// Card em destaque, com tudo em branco: textos, barra de progresso e divisória.
    func gradientCard(_ gradient: CardGradient = .brand) -> some View {
        environment(\.isOnGradient, true)
            .foregroundStyle(.white)
            .padding(Spacing.medium)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(gradient.fill, in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
    }
}

#Preview {
    VStack(spacing: Spacing.medium) {
        BankCard("Últimos itens", action: BankCardAction("Ver todos") {}) {
            BankDetailRow(label: "Nome", value: "Valor")
        }
        BankText("Em destaque", .title).gradientCard()
        BankText("Neutro", .title).gradientCard(.neutral)
    }
    .padding()
    .background(Color.appBackground)
}
