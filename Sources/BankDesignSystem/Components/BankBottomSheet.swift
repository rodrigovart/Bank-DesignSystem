import SwiftUI

/// Conteúdo de uma folha que sobe de baixo, para uma escolha curta, uma confirmação ou um recado.
/// Mostre com `bottomSheet(isPresented:content:)`.
///
/// A folha tem a altura do conteúdo. Quando ele não cabe na tela, rola.
public struct BankBottomSheet<Content: View>: View {
    let title: String
    let icon: BankIcon?
    let message: String?
    let content: Content

    @State private var contentHeight: CGFloat?

    /// - Parameter content: as opções ou os botões. Inclua um que feche a folha: arrastar não é óbvio para todo mundo.
    public init(
        _ title: String,
        icon: BankIcon? = nil,
        message: String? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.icon = icon
        self.message = message
        self.content = content()
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: Spacing.large) {
                VStack(spacing: Spacing.medium) {
                    if let icon { BankIconBadge(icon) }
                    BankText(title, .title)
                    if let message { BankText(message, .detail) }
                }
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

                VStack(spacing: Spacing.small) { content }
            }
            .frame(maxWidth: .infinity)
            .padding(Spacing.medium)
            // Espaço para a alça de arrastar.
            .padding(.top, Spacing.medium)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { contentHeight = $0 }
        }
        .scrollBounceBehavior(.basedOnSize)
        // O sistema limita a altura à da tela. O `medium` só vale até a primeira medida.
        .presentationDetents([contentHeight.map { .height($0) } ?? .medium])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(Radius.sheet)
        .presentationBackground(Color.surface)
    }
}

public extension View {
    /// Mostra um `BankBottomSheet` sobre a tela. A folha fecha ao arrastar, ao tocar fora ou quando `isPresented` volta a `false`.
    func bottomSheet(
        isPresented: Binding<Bool>,
        @ViewBuilder content: @escaping () -> BankBottomSheet<some View>
    ) -> some View {
        sheet(isPresented: isPresented, content: content)
    }
}

#Preview {
    @Previewable @State var isPresented = true

    Button("Abrir") { isPresented = true }
        .bottomSheet(isPresented: $isPresented) {
            BankBottomSheet("Em desenvolvimento", icon: .chart, message: "Esta área chega em uma próxima versão.") {
                Button("Entendi") { isPresented = false }.buttonStyle(.primary)
            }
        }
}
