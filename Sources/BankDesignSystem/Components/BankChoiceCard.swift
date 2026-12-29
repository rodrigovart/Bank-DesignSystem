import SwiftUI

/// Card que se marca com um toque, para escolher entre poucos itens com conteúdo próprio, como de qual cartão é a fatura.
public struct BankChoiceCard<Content: View>: View {
    let isSelected: Bool
    let select: () -> Void
    let content: Content

    public init(isSelected: Bool, select: @escaping () -> Void, @ViewBuilder content: () -> Content) {
        self.isSelected = isSelected
        self.select = select
        self.content = content()
    }

    public var body: some View {
        Button(action: select) {
            content
                .surfaceCard()
                .overlay {
                    RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
                        .strokeBorder(Color.brandPrimary, lineWidth: 2)
                        .opacity(isSelected ? 1 : 0)
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: isSelected) { _, new in new }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    @Previewable @State var isFirst = true

    BankAdaptiveRow {
        BankChoiceCard(isSelected: isFirst) { isFirst = true } content: {
            BankListRow("Azul", badge: .monogram("Az", .blue))
        }
        BankChoiceCard(isSelected: !isFirst) { isFirst = false } content: {
            BankListRow("Verde", badge: .monogram("Ve", .green))
        }
    }
    .padding()
    .background(Color.appBackground)
}
