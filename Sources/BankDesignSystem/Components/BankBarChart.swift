import SwiftUI

/// Uma barra do `BankBarChart`.
public struct BankBarChartItem: Identifiable, Equatable, Sendable {
    let name: String
    let icon: BankIcon
    let amount: Decimal
    let value: String
    let spokenValue: String

    /// O nome identifica a barra: dois itens com o mesmo nome virariam uma barra só.
    public var id: String { name }

    /// - Parameters:
    ///   - amount: define o comprimento da barra.
    ///   - value: o texto ao lado dela, já formatado.
    ///   - spokenValue: o que o VoiceOver lê, quando não é o mesmo da tela.
    public init(_ name: String, icon: BankIcon, amount: Decimal, value: String, spokenValue: String? = nil) {
        self.name = name
        self.icon = icon
        self.amount = amount
        self.value = value
        self.spokenValue = spokenValue ?? BankHiddenAmount.spoken(value)
    }
}

/// Barras deitadas para comparar valores, como os gastos por categoria. Uma cor só: quem identifica
/// a barra é o nome, e o comprimento mostra o valor.
///
/// Com letras muito grandes ou com os valores ocultos, as barras dão lugar a linhas.
public struct BankBarChart: View {
    /// Fina o bastante para sobrar um respiro entre as linhas de 44 pt.
    private static let barHeight: CGFloat = 16

    let items: [BankBarChartItem]
    let showsBars: Bool

    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .subheadline) private var rowHeight = 44

    /// - Parameter showsBars: `false` troca as barras por linhas. Um valor oculto já faz isso sozinho,
    ///   porque as barras mostrariam a proporção.
    public init(_ items: [BankBarChartItem], showsBars: Bool = true) {
        self.items = items
        self.showsBars = showsBars && !items.contains { BankHiddenAmount.isPresent(in: $0.value) }
    }

    public var body: some View {
        if typeSize.isAccessibilitySize || !showsBars {
            VStack(spacing: 0) {
                ForEach(items) { item in
                    BankListRow(item.name, badge: .icon(item.icon), value: item.value, spokenValue: item.spokenValue)
                }
            }
        } else {
            chart
        }
    }

    private var chart: some View {
        let end = Self.upperBound(of: items)
        return VStack(spacing: 0) {
            ForEach(items) { item in
                HStack(spacing: Spacing.small) {
                    // Cada linha reserva a largura do maior nome, e as barras começam todas no mesmo ponto.
                    ZStack(alignment: .leading) {
                        ForEach(items) { BankText($0.name, .detail).hidden() }
                        BankText(item.name, .detail)
                    }
                    GeometryReader { area in
                        HStack(spacing: Spacing.xSmall) {
                            RoundedRectangle(cornerRadius: Spacing.xSmall, style: .continuous)
                                .fill(Color.brandPrimary)
                                .frame(width: area.size.width * Self.fraction(item.amount, of: end), height: Self.barHeight)
                            BankText(item.value, .note).fixedSize()
                        }
                        .frame(maxHeight: .infinity)
                    }
                }
                .frame(minHeight: rowHeight)
                .fixedSize(horizontal: false, vertical: true)
                .contentShape(.accessibility, Rectangle())
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(item.name), \(item.spokenValue)")
            }
        }
    }

    /// Folga à direita para o texto da maior barra caber no gráfico. Sem valor nenhum, a escala ainda precisa de um fim.
    static func upperBound(of items: [BankBarChartItem]) -> Decimal {
        let largest = items.map(\.amount).max() ?? 0
        return largest > 0 ? largest * Decimal(1.5) : 1
    }

    static func fraction(_ amount: Decimal, of end: Decimal) -> Double {
        NSDecimalNumber(decimal: max(amount, 0) / end).doubleValue
    }
}

#Preview {
    BankBarChart([
        BankBarChartItem("Mercado", icon: .groceries, amount: 820, value: "R$ 820,00"),
        BankBarChartItem("Transporte", icon: .transport, amount: 310, value: "R$ 310,00")
    ])
    .padding()
}
