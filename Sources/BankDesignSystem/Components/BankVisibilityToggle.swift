import SwiftUI

/// Botão que mostra ou oculta os valores da tela. Quem usa guarda a escolha e troca os textos.
public struct BankVisibilityToggle: View {
    @Binding var isHidden: Bool

    public init(isHidden: Binding<Bool>) {
        _isHidden = isHidden
    }

    public var body: some View {
        Button {
            isHidden.toggle()
        } label: {
            BankTappableIcon(isHidden ? "Mostrar valores" : "Ocultar valores", icon: isHidden ? .hidden : .visible)
        }
    }
}

#Preview {
    @Previewable @State var isHidden = false

    BankVisibilityToggle(isHidden: $isHidden)
}
