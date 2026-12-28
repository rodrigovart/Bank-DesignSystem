import Charts
import SwiftUI

/// Uma barra do `BankBarChart`.
public struct BankBarChartItem: Identifiable, Equatable, Sendable {
    let name: String
    let icon: BankIcon
    let amount: Decimal
    let value: String

    /// O nome identifica a barra: dois itens com o mesmo nome virariam uma barra só.
    public var id: String { name }

    /// - Parameters:
    ///   - amount: define o comprimento da barra.
    ///   - value: o texto ao lado dela, já formatado.
    public init(_ name: String, icon: BankIcon, amount: Decimal, value: String) {
        self.name = name
        self.icon = icon
        self.amount = amount
        self.value = value
    }
}

/// Barras deitadas para comparar valores, como os gastos por categoria. Uma cor só: quem identifica
/// a barra é o nome, e o comprimento mostra o valor.
///
/// Com letras muito grandes, os valores sairiam do gráfico, e as barras dão lugar a linhas.
public struct BankBarChart: View {
    let items: [BankBarChartItem]
    let showsBars: Bool

    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .subheadline) private var rowHeight = 44

    /// - Parameter showsBars: `false` quando os valores estão ocultos, porque as barras mostrariam a proporção.
    public init(_ items: [BankBarChartItem], showsBars: Bool = true) {
        self.items = items
        self.showsBars = showsBars
    }

    public var body: some View {
        if typeSize.isAccessibilitySize || !showsBars {
            VStack(spacing: 0) {
                ForEach(items) { BankListRow($0.name, icon: $0.icon, value: $0.value) }
            }
        } else {
            chart
        }
    }

    private var chart: some View {
        Chart(items) { item in
            BarMark(
                x: .value("Valor", item.amount),
                y: .value("Nome", item.name),
                height: .fixed(16)
            )
            .cornerRadius(4)
            .foregroundStyle(Color.brandPrimary)
            .annotation(position: .trailing, spacing: 6) { BankText(item.value, .note) }
            .accessibilityLabel(item.name)
            .accessibilityValue(item.value)
        }
        .chartXAxis(.hidden)
        .chartXScale(domain: 0...Self.upperBound(of: items))
        .chartYAxis {
            AxisMarks(preset: .aligned, position: .leading) { _ in
                AxisValueLabel()
                    .font(TextRole.detail.font)
                    .foregroundStyle(Color.textSecondary)
            }
        }
        .frame(height: rowHeight * CGFloat(items.count))
    }

    /// Folga à direita para o texto da maior barra caber no gráfico. Sem valor nenhum, a escala ainda precisa de um fim.
    static func upperBound(of items: [BankBarChartItem]) -> Decimal {
        let largest = items.map(\.amount).max() ?? 0
        return largest > 0 ? largest * Decimal(1.5) : 1
    }
}

#Preview {
    BankBarChart([
        BankBarChartItem("Mercado", icon: .groceries, amount: 820, value: "R$ 820,00"),
        BankBarChartItem("Transporte", icon: .transport, amount: 310, value: "R$ 310,00")
    ])
    .padding()
}
