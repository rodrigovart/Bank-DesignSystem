import SwiftUI

/// Uma etapa de um fluxo, como as de um envio: conteúdo que rola e a ação principal fixa embaixo.
public struct BankStepLayout<Content: View>: View {
    let buttonTitle: String
    let isEnabled: Bool
    let isWorking: Bool
    @Binding var notice: BankNotice?
    let action: () -> Void
    let content: Content

    /// - Parameters:
    ///   - isWorking: a ação está em andamento. O botão mostra a espera e recusa toques.
    ///   - notice: aparece acima do botão, sem cobri-lo.
    public init(
        buttonTitle: String,
        isEnabled: Bool = true,
        isWorking: Bool = false,
        notice: Binding<BankNotice?> = .constant(nil),
        action: @escaping () -> Void,
        @ViewBuilder content: () -> Content
    ) {
        self.buttonTitle = buttonTitle
        self.isEnabled = isEnabled
        self.isWorking = isWorking
        _notice = notice
        self.action = action
        self.content = content()
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.large) { content }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(Spacing.medium)
        }
        .appBackground()
        .scrollDismissesKeyboard(.interactively)
        // Antes da barra do botão, para o aviso não cobri-lo.
        .notice($notice)
        .bottomBar {
            Button(buttonTitle, action: action)
                .buttonStyle(.primary)
                .buttonLoading(isWorking)
                .disabled(!isEnabled)
        }
    }
}

#Preview {
    BankStepLayout(buttonTitle: "Continuar", action: {}) {
        BankText("Qual é o valor?", .title)
        BankParagraph("Para Ana Souza")
    }
}
