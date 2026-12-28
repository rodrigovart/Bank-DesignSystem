import GoogleMaterialDesignIcons
import SwiftUI

/// Ícones do design system. O app escolhe pelo significado e não conhece a biblioteca que os desenha.
public enum BankIcon: CaseIterable, Sendable {
    case home, statement, card, credit, transfer, settings
    case locked, share, visible, hidden, success, error, offline
    case chart, empty, swatch
    case groceries, food, transport, health, subscriptions, salary, tag

    /// Os que indicam estado ou preenchem uma amostra de cor são cheios.
    private var isFilled: Bool {
        switch self {
        case .success, .error, .locked, .swatch: true
        default: false
        }
    }

    private var symbol: GMD.Icon {
        switch self {
        case .home: .home
        case .statement: .receiptLong
        case .card: .creditCard
        case .credit: .percent
        case .transfer: .syncAlt
        case .settings: .settings
        case .locked: .lock
        case .share: .iosShare
        case .visible: .visibility
        case .hidden: .visibilityOff
        case .success: .checkCircle
        case .error: .error
        case .offline: .cloudOff
        case .chart: .barChart
        case .empty: .inbox
        case .swatch: .circle
        case .groceries: .shoppingCart
        case .food: .restaurant
        case .transport: .directionsCar
        case .health: .medicalServices
        case .subscriptions: .subscriptions
        case .salary: .work
        case .tag: .sell
        }
    }

    fileprivate func image(size: CGFloat) -> Image {
        Image(gmd: symbol, size: size, variant: GMD.Variant(fill: isFilled))
    }
}

/// Um ícone que acompanha o tamanho da letra. É decorativo: o VoiceOver lê o texto ao lado,
/// ou o `accessibilityLabel` do botão, quando ele só tem o ícone.
///
/// É imagem, e não a letra da fonte de ícones: como texto, ele aparece para a acessibilidade
/// do sistema com o nome em inglês, mesmo escondido.
public struct IconView: View {
    let icon: BankIcon
    @ScaledMetric private var size: CGFloat

    public init(_ icon: BankIcon, size: CGFloat = 20, relativeTo textStyle: Font.TextStyle = .body) {
        self.icon = icon
        _size = ScaledMetric(wrappedValue: size, relativeTo: textStyle)
    }

    public var body: some View {
        icon.image(size: size)
            .accessibilityHidden(true)
    }
}

public extension Label where Title == Text, Icon == IconView {
    /// Com outra fonte no texto, passe o tamanho e o estilo dela: o ícone não segue o `.font` do `Label`.
    @MainActor
    init(_ title: String, icon: BankIcon, size: CGFloat = 20, relativeTo textStyle: Font.TextStyle = .body) {
        self.init { Text(title) } icon: { IconView(icon, size: size, relativeTo: textStyle) }
    }
}

public extension Image {
    /// Para onde o sistema só aceita `Image`, como a barra de abas. No resto, prefira `IconView`,
    /// que acompanha o tamanho da letra.
    init(icon: BankIcon) {
        self = icon.image(size: 24)
    }
}

#Preview {
    LazyVGrid(columns: [GridItem(.adaptive(minimum: 64))], spacing: Spacing.medium) {
        ForEach(BankIcon.allCases, id: \.self) { IconView($0, size: 32) }
    }
    .padding()
}
