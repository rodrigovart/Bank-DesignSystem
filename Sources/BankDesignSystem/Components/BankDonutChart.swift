import Charts
import SwiftUI

/// Uma fatia do `BankDonutChart`.
public struct BankDonutChartItem: Identifiable, Equatable, Sendable {
    let name: String
    let icon: BankIcon?
    let amount: Decimal
    let value: String
    let spokenValue: String

    /// O nome identifica a fatia: dois itens com o mesmo nome se confundiriam.
    public var id: String { name }

    /// - Parameters:
    ///   - amount: define o tamanho da fatia. Zero ou menos fica só na legenda.
    ///   - value: o texto da legenda, já formatado.
    ///   - spokenValue: o que o VoiceOver lê, quando não é o mesmo da tela.
    public init(_ name: String, icon: BankIcon? = nil, amount: Decimal, value: String, spokenValue: String? = nil) {
        self.name = name
        self.icon = icon
        self.amount = amount
        self.value = value
        self.spokenValue = spokenValue ?? BankHiddenAmount.spoken(value)
    }
}

/// Como um total se divide, com a legenda ao lado. Tocar em uma fatia, ou na linha dela na legenda, mostra
/// a porcentagem no centro, e tocar de novo volta ao total. O VoiceOver lê a porcentagem na legenda.
///
/// Passe até seis itens: junte o resto em um último, como "Outras". Do sexto em diante, a cor é a mesma.
public struct BankDonutChart: View {
    private static let innerRatio = 0.72

    let title: String
    let total: String
    let items: [BankDonutChartItem]
    let showsSlices: Bool

    @State private var selectedID: String?
    @ScaledMetric(relativeTo: .caption) private var scaledDiameter = 136
    @ScaledMetric(relativeTo: .caption) private var rowHeight = 28
    @Environment(\.dynamicTypeSize) private var typeSize

    /// - Parameter title: o que está no centro, em cima do total, como "Gastos".
    public init(_ title: String, total: String, items: [BankDonutChartItem]) {
        self.title = title
        self.total = total
        self.items = items
        // As fatias mostrariam a proporção de um valor oculto.
        showsSlices = ![total, items.map(\.value).joined()].contains(where: BankHiddenAmount.isPresent)
    }

    public var body: some View {
        if showsSlices {
            SideBySideOrStacked(spacing: Spacing.medium) {
                ring
                legend
            }
        } else {
            legend
        }
    }

    private var ring: some View {
        // Um item que saiu da lista não pode continuar escolhido.
        let selected = items.first { $0.id == selectedID }
        return Chart(Array(items.enumerated()), id: \.element.id) { index, item in
            SectorMark(
                angle: .value("Valor", max(item.amount, 0)),
                innerRadius: .ratio(Self.innerRatio),
                angularInset: 1
            )
            .foregroundStyle(Self.color(at: index))
            .opacity(selected == nil || selected == item ? 1 : 0.3)
        }
        .chartLegend(.hidden)
        .accessibilityHidden(true)
        .overlay {
            VStack(spacing: 0) {
                BankText(selected?.name ?? title, .caption)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                BankText(selected.map { Self.share(of: $0, in: items) } ?? total, .value)
            }
            .padding(.horizontal, diameter * (1 - Self.innerRatio) / 2 + Spacing.small)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            // O texto do centro encolhe para caber no anel. Quem ouve não depende desse espaço.
            .accessibilityRepresentation {
                Color.clear
                    .accessibilityElement()
                    .accessibilityLabel(spokenCenter(selected))
                    .accessibilityAddTraits(.isStaticText)
            }
        }
        .frame(width: diameter, height: diameter)
        .contentShape(Circle())
        .onTapGesture { point in
            let tapped = Self.fraction(at: point, in: diameter).flatMap { Self.item(at: $0, in: items)?.id }
            select(tapped)
        }
        .sensoryFeedback(.selection, trigger: selectedID)
    }

    private var legend: some View {
        let texts = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
            : AnyLayout(HStackLayout(spacing: Spacing.small))
        return VStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                HStack(spacing: Spacing.small) {
                    LegendMark(icon: item.icon, color: Self.color(at: index))
                        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                    texts {
                        BankText(item.name, .note, color: .textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        BankText(item.value, .note)
                            .layoutPriority(1)
                    }
                }
                .frame(minHeight: rowHeight)
                .padding(.vertical, Spacing.xSmall / 2)
                .contentShape([.interaction, .accessibility], Rectangle())
                // Uma fatia pequena é estreita demais para o dedo.
                .onTapGesture { if showsSlices { select(item.id) } }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(spokenText(for: item))
            }
        }
    }

    /// Maior que isto, o anel não cabe em um card da tela mais estreita.
    private var diameter: CGFloat { min(scaledDiameter, 220) }

    private func select(_ id: String?) {
        selectedID = id == selectedID ? nil : id
    }

    private func spokenCenter(_ selected: BankDonutChartItem?) -> String {
        guard let selected else { return "\(title), \(BankHiddenAmount.spoken(total))" }
        return "\(selected.name), \(Self.share(of: selected, in: items))"
    }

    private func spokenText(for item: BankDonutChartItem) -> String {
        let text = "\(item.name), \(item.spokenValue)"
        return showsSlices ? "\(text), \(Self.share(of: item, in: items))" : text
    }

    static func color(at index: Int) -> Color {
        let slices = Color.chartSlices
        return index < slices.count ? slices[index] : .chartRest
    }

    static func share(of item: BankDonutChartItem, in items: [BankDonutChartItem]) -> String {
        let total = total(of: items)
        guard total > 0, item.amount > 0 else { return "0%" }
        let percent = NSDecimalNumber(decimal: item.amount / total * 100).doubleValue
        return percent < 1 ? "menos de 1%" : "\(Int(percent.rounded()))%"
    }

    /// Onde o toque caiu na volta, de 0 a 1, a partir do alto e no sentido do relógio. `nil` fora do anel.
    static func fraction(at point: CGPoint, in diameter: CGFloat) -> Double? {
        let radius = diameter / 2
        let x = point.x - radius
        let y = point.y - radius
        let distance = hypot(x, y)
        // O anel é fino para o dedo: vale também um pouco para dentro dele.
        guard distance >= radius * innerRatio - Spacing.medium, distance <= radius else { return nil }
        let turn = atan2(x, -y) / (2 * .pi)
        return turn < 0 ? turn + 1 : turn
    }

    static func item(at fraction: Double, in items: [BankDonutChartItem]) -> BankDonutChartItem? {
        let target = total(of: items) * Decimal(fraction)
        var end: Decimal = 0
        return items.first { item in
            end += max(item.amount, 0)
            return item.amount > 0 && target <= end
        }
    }

    private static func total(of items: [BankDonutChartItem]) -> Decimal {
        items.reduce(0) { $0 + max($1.amount, 0) }
    }
}

/// Tem a altura do selo com ícone mesmo sem ele, para as linhas não ficarem apertadas.
private struct LegendMark: View {
    let icon: BankIcon?
    let color: Color

    @ScaledMetric(relativeTo: .caption) private var diameter = 22
    @Environment(\.self) private var environment

    var body: some View {
        ZStack {
            Circle().fill(color).padding(icon == nil ? diameter / 4 : 0)
            if let icon {
                BankIconView(icon, size: 14, relativeTo: .caption)
                    .foregroundStyle(BankMonogramBadge.ink(on: color.resolve(in: environment)))
            }
        }
        .frame(width: diameter, height: diameter)
    }
}

#Preview {
    BankDonutChart("Gastos", total: "R$ 2.622,75", items: [
        BankDonutChartItem("Aluguel", icon: .housing, amount: 1800, value: "R$ 1.800,00"),
        BankDonutChartItem("Mercado", icon: .groceries, amount: 592.85, value: "R$ 592,85"),
        BankDonutChartItem("Restaurante", icon: .food, amount: 229.90, value: "R$ 229,90")
    ])
    .surfaceCard()
    .padding()
    .background(Color.appBackground)
}
