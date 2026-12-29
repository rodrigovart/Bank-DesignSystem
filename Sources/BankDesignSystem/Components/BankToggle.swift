import SwiftUI

/// Chave de liga e desliga, com um apoio opcional que explica o que ela faz.
public struct BankToggle: View {
    let title: String
    let note: String?
    @Binding var isOn: Bool

    public init(_ title: String, note: String? = nil, isOn: Binding<Bool>) {
        self.title = title
        self.note = note
        _isOn = isOn
    }

    public var body: some View {
        Toggle(isOn: $isOn) {
            VStack(alignment: .leading, spacing: Spacing.xSmall) {
                BankText(title)
                if let note { BankText(note, .caption) }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .tint(Color.brandPrimary)
        .frame(minHeight: 44)
        // O VoiceOver lê o apoio como dica, depois do nome e do estado. O nome é explícito porque a chave
        // junta todos os textos dela, até os escondidos com `accessibilityHidden`.
        .accessibilityLabel(title)
        .accessibilityHint(note ?? "")
    }
}

#Preview {
    @Previewable @State var isOn = true

    BankToggle("Bloquear", note: "Para desbloquear, confirmamos que é você.", isOn: $isOn).padding()
}
