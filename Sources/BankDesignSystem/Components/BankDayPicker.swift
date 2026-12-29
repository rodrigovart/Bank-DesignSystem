import SwiftUI

/// Escolha de um dia do mês, de 1 a 31, como o fechamento de uma fatura. Use dentro de um card.
/// Não é um calendário: o dia vale para todos os meses.
public struct BankDayPicker: View {
    private static let days = 1...31
    private static let daysInAWeek = 7

    let title: String
    @Binding var selection: Int?

    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric private var scaledDiameter = 44

    /// - Parameter title: o que está sendo escolhido. Não aparece na tela, só para o VoiceOver.
    public init(_ title: String, selection: Binding<Int?>) {
        self.title = title
        _selection = selection
    }

    public var body: some View {
        LazyVGrid(columns: columns, spacing: 0) {
            ForEach(Self.days, id: \.self) { day in
                Button { selection = day } label: { BankText("\(day)", .body) }
                    .buttonStyle(DayStyle(isSelected: day == selection, diameter: max(44, scaledDiameter)))
                    .accessibilityLabel("Dia \(day)")
                    .accessibilityAddTraits(day == selection ? .isSelected : [])
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(title)
    }

    /// Sete por linha, como em um calendário. Com letras muito grandes, quantos couberem.
    private var columns: [GridItem] {
        typeSize.isAccessibilitySize
            ? [GridItem(.adaptive(minimum: scaledDiameter), spacing: 0)]
            : Array(repeating: GridItem(.flexible(), spacing: 0), count: Self.daysInAWeek)
    }
}

private struct DayStyle: ButtonStyle {
    let isSelected: Bool
    let diameter: CGFloat

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .fontWeight(isSelected ? .semibold : nil)
            .foregroundStyle(isSelected ? Color.onBrandPrimary : Color.primary)
            .lineLimit(1)
            .frame(maxWidth: .infinity, minHeight: diameter)
            .background { if isSelected { Circle().fill(Color.brandPrimary) } }
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

#Preview {
    @Previewable @State var day: Int? = 24

    BankDayPicker("Dia do fechamento", selection: $day)
        .surfaceCard()
        .padding()
        .background(Color.appBackground)
}
