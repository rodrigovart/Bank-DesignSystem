import SwiftUI

/// Número que sobe e desce em passos, como a quantidade de parcelas. Segurar o botão repete o passo.
public struct BankStepper: View {
    let title: String
    let badge: BankBadge?
    @Binding var value: Int
    let range: ClosedRange<Int>
    let step: Int

    /// - Parameter title: já com o número, como "12 parcelas".
    public init(
        _ title: String,
        badge: BankBadge? = nil,
        value: Binding<Int>,
        in range: ClosedRange<Int>,
        step: Int = 1
    ) {
        self.title = title
        self.badge = badge
        _value = value
        self.range = range
        self.step = step
    }

    public var body: some View {
        HStack(spacing: Spacing.small) {
            HStack(spacing: Spacing.medium) {
                if let badge {
                    BadgeView(badge: badge).dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                }
                BankText(title)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(.accessibility, Rectangle())
            .accessibilityElement(children: .combine)
            button("Diminuir", icon: .remove, by: -step)
            button("Aumentar", icon: .add, by: step)
        }
        .sensoryFeedback(.selection, trigger: value)
    }

    private func button(_ name: String, icon: BankIcon, by amount: Int) -> some View {
        // O passo é calculado na hora do toque: enquanto o botão está preso, o valor muda sem ele ser refeito.
        Button { value = Self.value(value, movedBy: amount, in: range) } label: { BankTappableIcon(name, icon: icon) }
            .buttonStyle(StepStyle())
            .buttonRepeatBehavior(.enabled)
            .disabled(Self.value(value, movedBy: amount, in: range) == value)
            // Quem usa o VoiceOver ouve o número novo sem sair do botão.
            .accessibilityValue(title)
    }

    /// O último passo para no limite, mesmo que falte menos que um passo inteiro.
    static func value(_ value: Int, movedBy amount: Int, in range: ClosedRange<Int>) -> Int {
        min(max(value + amount, range.lowerBound), range.upperBound)
    }
}

private struct StepStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(isEnabled ? Color.brandPrimary : Color.textSecondary)
            .background(isEnabled ? Color.brandTint : Color.track, in: Circle())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

#Preview {
    @Previewable @State var installments = 12

    BankStepper("\(installments) parcelas", value: $installments, in: 6...48, step: 6).padding()
}
