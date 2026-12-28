import SwiftUI

/// Bloco de conteúdo com título e uma ação opcionais. Com letras muito grandes, a ação vai para baixo do título.
///
/// Para um conteúdo só, sem título, `surfaceCard()` basta.
public struct BankCard<Content: View>: View {
    let title: String
    let action: BankCardAction?
    let content: Content

    @Environment(\.dynamicTypeSize) private var typeSize

    public init(_ title: String, action: BankCardAction? = nil, @ViewBuilder content: () -> Content) {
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
                BankText(title, .heading)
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

/// Ação ao lado do título de um `BankCard`, como "Ver todas".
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
    /// Card em destaque, com texto branco. `detail` e `caption` são cinza: aqui dentro, passe `color: .white`.
    func gradientCard(_ gradient: CardGradient = .brand) -> some View {
        foregroundStyle(.white)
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
