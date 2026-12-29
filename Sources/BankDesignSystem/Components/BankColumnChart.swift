import SwiftUI

/// Um período do `BankColumnChart`, como um mês.
public struct BankColumnChartItem<ID: Hashable>: Identifiable {
    public let id: ID
    let label: String
    let name: String
    let amounts: [Decimal]
    let value: String
    let spokenValue: String

    /// - Parameters:
    ///   - label: o que cabe embaixo da coluna, como "J".
    ///   - name: o nome inteiro, como "Janeiro de 2026". É o que o VoiceOver lê.
    ///   - amounts: um valor por série, na mesma ordem delas. Negativo conta como zero.
    ///   - value: os valores já formatados, para quando as colunas dão lugar a linhas.
    ///   - spokenValue: o que o VoiceOver lê, quando não é o mesmo da tela.
    public init(_ id: ID, label: String, name: String, amounts: [Decimal], value: String, spokenValue: String? = nil) {
        self.id = id
        self.label = label
        self.name = name
        self.amounts = amounts
        self.value = value
        self.spokenValue = spokenValue ?? BankHiddenAmount.spoken(value)
    }
}

/// Média de um `BankColumnChart`, em uma linha tracejada.
public struct BankColumnChartAverage {
    let title: String
    let amount: Decimal

    /// - Parameter title: já com o valor, como "Média gasta R$ 5.577,27".
    public init(_ title: String, amount: Decimal) {
        self.title = title
        self.amount = amount
    }
}

/// Colunas para comparar períodos, com uma ou duas séries, como entradas e gastos por mês.
/// Tocar em um período o escolhe: mostre os valores dele logo abaixo.
///
/// Com letras muito grandes ou com os valores ocultos, as colunas dão lugar a uma lista.
///
/// Com muitos períodos, cada coluna fica mais estreita que os 44 pt de um toque confortável: 12 meses cabem
/// inteiros na tela, com cerca de 26 pt cada um. Ofereça a mesma escolha em um `BankPickerButton`.
public struct BankColumnChart<ID: Hashable>: View {
    let title: String
    let items: [BankColumnChartItem<ID>]
    let series: [String]
    let average: BankColumnChartAverage?
    let showsColumns: Bool
    @Binding var selection: ID

    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityDifferentiateWithoutColor) private var differentiatesWithoutColor
    @ScaledMetric(relativeTo: .caption) private var plotHeight = 150

    /// - Parameters:
    ///   - title: o que o gráfico compara. Não aparece na tela, só para o VoiceOver.
    ///   - series: o nome de cada série, uma ou duas. A última fica na cor da marca.
    public init(
        _ title: String,
        items: [BankColumnChartItem<ID>],
        series: [String],
        average: BankColumnChartAverage? = nil,
        selection: Binding<ID>
    ) {
        self.title = title
        self.items = items
        self.series = series
        self.average = average
        // As colunas mostrariam a proporção de um valor oculto.
        showsColumns = !items.contains { BankHiddenAmount.isPresent(in: $0.value) }
        _selection = selection
    }

    public var body: some View {
        Group {
            if typeSize.isAccessibilitySize || !showsColumns {
                VStack(alignment: .leading, spacing: 0) {
                    // O título costuma trazer o valor da média, que também fica oculto.
                    if showsColumns, let average {
                        BankText(average.title, .caption)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    ForEach(items, content: row)
                }
            } else {
                VStack(alignment: .leading, spacing: Spacing.medium) {
                    legend
                    columns
                }
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(title)
    }

    private func row(_ item: BankColumnChartItem<ID>) -> some View {
        Button { selection = item.id } label: {
            HStack(spacing: Spacing.small) {
                VStack(alignment: .leading, spacing: 0) {
                    BankText(item.name, .label)
                    BankText(item.value, .caption)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                BankIconView(.check)
                    .foregroundStyle(Color.brandPrimary)
                    .opacity(item.id == selection ? 1 : 0)
            }
            .padding(.vertical, Spacing.xSmall)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .modifier(SpokenPeriod(item: item, isSelected: item.id == selection))
    }

    private var columns: some View {
        let largest = Self.largest(items, average: average)
        return HStack(spacing: 0) {
            ForEach(items) { item in
                Button { selection = item.id } label: {
                    VStack(spacing: Spacing.small) {
                        HStack(alignment: .bottom, spacing: 2) {
                            ForEach(Array(item.amounts.prefix(series.count).enumerated()), id: \.offset) { index, amount in
                                UnevenRoundedRectangle(
                                    topLeadingRadius: Spacing.xSmall, topTrailingRadius: Spacing.xSmall, style: .continuous
                                )
                                .fill(color(ofSeriesAt: index))
                                .frame(maxWidth: Spacing.medium / CGFloat(series.count))
                                .frame(height: plotHeight * Self.fraction(amount, of: largest))
                            }
                        }
                        .frame(height: plotHeight, alignment: .bottom)
                        BankText(item.label, .note, color: item.id == selection ? .brandPrimary : .textSecondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .padding(.vertical, Spacing.small)
                    .frame(maxWidth: .infinity)
                    .background(
                        item.id == selection ? Color.brandTint : .clear,
                        in: RoundedRectangle(cornerRadius: Spacing.small, style: .continuous)
                    )
                    .overlay {
                        if item.id == selection, differentiatesWithoutColor {
                            RoundedRectangle(cornerRadius: Spacing.small, style: .continuous)
                                .strokeBorder(Color.brandPrimary, lineWidth: 2)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .modifier(SpokenPeriod(item: item, isSelected: item.id == selection))
            }
        }
        .overlay(alignment: .top) {
            if let average {
                DashedLine()
                    .offset(y: Spacing.small + plotHeight * (1 - Self.fraction(average.amount, of: largest)))
                    .allowsHitTesting(false)
            }
        }
    }

    private var legend: some View {
        WrappingLayout(spacing: Spacing.small) {
            // Com uma série só, não há o que diferenciar.
            if series.count > 1 {
                ForEach(Array(series.enumerated()), id: \.offset) { index, name in
                    HStack(spacing: Spacing.xSmall) {
                        Circle().fill(color(ofSeriesAt: index)).frame(width: Spacing.small, height: Spacing.small)
                        BankText(name, .note, color: .textSecondary)
                    }
                }
            }
            if let average {
                HStack(spacing: Spacing.xSmall) {
                    DashedLine().frame(width: Spacing.medium)
                    BankText(average.title, .note, color: .textSecondary)
                }
            }
        }
    }

    private func color(ofSeriesAt index: Int) -> Color {
        index == series.count - 1 ? .brandPrimary : .chartSecondary
    }

    /// A média também precisa caber no gráfico.
    static func largest(_ items: [BankColumnChartItem<ID>], average: BankColumnChartAverage?) -> Decimal {
        max(items.flatMap(\.amounts).max() ?? 0, average?.amount ?? 0)
    }

    static func fraction(_ amount: Decimal, of largest: Decimal) -> Double {
        guard largest > 0, amount > 0 else { return 0 }
        return min(NSDecimalNumber(decimal: amount / largest).doubleValue, 1)
    }
}

private struct SpokenPeriod<ID: Hashable>: ViewModifier {
    let item: BankColumnChartItem<ID>
    let isSelected: Bool

    func body(content: Content) -> some View {
        content
            .accessibilityLabel(item.name)
            .accessibilityValue(item.spokenValue)
            .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// É decorativa: a legenda diz o que ela marca.
private struct DashedLine: View {
    private static let thickness: CGFloat = 1.5

    var body: some View {
        GeometryReader { area in
            Path { path in
                path.move(to: CGPoint(x: 0, y: Self.thickness / 2))
                path.addLine(to: CGPoint(x: area.size.width, y: Self.thickness / 2))
            }
            .stroke(Color.textSecondary, style: StrokeStyle(lineWidth: Self.thickness, dash: [Spacing.xSmall, 3]))
        }
        .frame(height: Self.thickness)
        .accessibilityHidden(true)
    }
}

#Preview {
    @Previewable @State var month = 1

    BankColumnChart(
        "Entradas e gastos por mês",
        items: [
            BankColumnChartItem(12, label: "D", name: "Dezembro", amounts: [9200, 6600], value: "R$ 9.200 e R$ 6.600"),
            BankColumnChartItem(1, label: "J", name: "Janeiro", amounts: [7400, 3545], value: "R$ 7.400 e R$ 3.545")
        ],
        series: ["Entradas", "Gastos"],
        average: BankColumnChartAverage("Média gasta R$ 5.577,27", amount: 5577.27),
        selection: $month
    )
    .surfaceCard()
    .padding()
    .background(Color.appBackground)
}
