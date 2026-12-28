import SwiftUI

/// Bloco de conteúdo com título e uma ação opcionais. Com letras muito grandes, a ação vai para baixo do título.
///
/// Para um conteúdo só, sem título, `surfaceCard()` basta.
public struct Card<Content: View>: View {
    let title: String
    let action: CardAction?
    let content: Content

    @Environment(\.dynamicTypeSize) private var typeSize

    public init(_ title: String, action: CardAction? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.action = action
        self.content = content()
    }

    public var body: some View {
        let header = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
            : AnyLayout(HStackLayout(spacing: Spacing.medium))

        VStack(alignment: .leading, spacing: Spacing.small) {
            header {
                Text(title)
                    .textRole(.heading)
                    .frame(maxWidth: .infinity, alignment: .leading)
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

/// Ação ao lado do título de um `Card`, como "Ver todas".
public struct CardAction {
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
    /// Card em destaque, com texto branco. Um `textRole` cinza aqui dentro precisa de `foregroundStyle(.white)` antes.
    func gradientCard(_ gradient: CardGradient = .brand) -> some View {
        foregroundStyle(.white)
            .padding(Spacing.medium)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(gradient.fill, in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
    }
}

#Preview {
    VStack(spacing: Spacing.medium) {
        Card("Últimos itens", action: CardAction("Ver todos") {}) {
            DetailRow(label: "Nome", value: "Valor")
        }
        Text("Em destaque").textRole(.title).gradientCard()
        Text("Neutro").textRole(.title).gradientCard(.neutral)
    }
    .padding()
    .background(Color.appBackground)
}
