import SwiftUI

/// Quanto já foi usado do limite de um item, como uma categoria do orçamento, com a barra embaixo do nome.
///
/// O VoiceOver lê tudo junto, na ordem da tela.
public struct BankBudgetRow: View {
    let title: String
    let badge: BankBadge
    let value: String
    let fraction: Double?
    let limit: String
    let status: String?
    let isOver: Bool
    let note: String?

    @Environment(\.dynamicTypeSize) private var typeSize

    /// - Parameters:
    ///   - fraction: de 0 a 1. `nil` tira a barra, assim como um valor oculto.
    ///   - limit: o total, já com a palavra que o explica, como "de R$ 300,00".
    ///   - status: o que falta ou o que passou, como "restam R$ 70,10".
    ///   - isOver: põe a barra e o `status` em `danger`.
    ///   - note: uma linha a mais, como o que ainda vai ser cobrado.
    public init(
        _ title: String,
        badge: BankBadge,
        value: String,
        fraction: Double?,
        limit: String,
        status: String? = nil,
        isOver: Bool = false,
        note: String? = nil
    ) {
        self.title = title
        self.badge = badge
        self.value = value
        // A barra mostraria a proporção de um valor oculto.
        self.fraction = BankHiddenAmount.isPresent(in: value + limit) ? nil : fraction
        self.limit = limit
        self.status = status
        self.isOver = isOver
        self.note = note
    }

    public var body: some View {
        HStack(alignment: .top, spacing: Spacing.medium) {
            BadgeView(badge: badge)
                // Com letra grande, a largura faz mais falta ao texto do que ao selo.
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            VStack(alignment: .leading, spacing: Spacing.xSmall) {
                pair {
                    BankText(title, .label).frame(maxWidth: .infinity, alignment: .leading)
                    BankText(value, .value).layoutPriority(1)
                }
                if let fraction {
                    BankProgressBar(title, fraction: fraction, color: isOver ? .danger : nil)
                }
                pair {
                    BankText(limit, .caption).frame(maxWidth: .infinity, alignment: .leading)
                    if let status { BankText(status, .caption, color: isOver ? .danger : nil) }
                }
                if let note { BankText(note, .caption) }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, Spacing.small)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    /// Dois textos nas pontas da linha. Com letras muito grandes, um embaixo do outro.
    private func pair(@ViewBuilder content: () -> some View) -> some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: Spacing.small))
        return layout(content)
    }
}

#Preview {
    VStack {
        BankBudgetRow(
            "Roupa", badge: .icon(.clothing), value: "R$ 133,30", fraction: 1,
            limit: "de R$ 120,00", status: "R$ 13,30 acima", isOver: true
        )
        BankBudgetRow(
            "Restaurante", badge: .icon(.food), value: "R$ 229,90", fraction: 0.77,
            limit: "de R$ 300,00", status: "restam R$ 70,10"
        )
    }
    .surfaceCard()
    .padding()
    .background(Color.appBackground)
}
