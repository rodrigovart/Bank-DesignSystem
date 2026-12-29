import SwiftUI

/// Círculo que marca um item como feito, como uma conta paga. Fica ao lado da linha e tem o próprio toque.
public struct BankCheckButton: View {
    let title: String
    @Binding var isOn: Bool

    /// - Parameter title: o que fica marcado, com o nome do item, como "Internet paga". Não aparece na tela.
    public init(_ title: String, isOn: Binding<Bool>) {
        self.title = title
        _isOn = isOn
    }

    public var body: some View {
        Button { isOn.toggle() } label: {
            BankTappableIcon(title, icon: isOn ? .success : .unselected)
                .foregroundStyle(Color.brandPrimary)
        }
        // Sem estilo próprio, uma linha de `List` acionaria todos os botões que tem.
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: isOn)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

#Preview {
    @Previewable @State var isPaid = false

    HStack {
        BankListRow("Internet", subtitle: "Vence em 3 dias", icon: .utilities, value: "R$ 99,90")
        BankCheckButton("Internet paga", isOn: $isPaid)
    }
    .padding()
}
