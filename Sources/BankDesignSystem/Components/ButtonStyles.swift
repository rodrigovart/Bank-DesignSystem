import SwiftUI

// Um botão com `role: .destructive`, como "Apagar", fica em `danger` nos três estilos.

/// Botão da ação principal de uma tela. Uma por tela.
public struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        // Sobre `danger`, a cor do card é a que se lê nos dois modos: branca no claro e escura no escuro.
        let color: Color = configuration.isDestructive ? .surface : .onBrandPrimary
        WideButtonLabel(configuration: configuration, color: isEnabled ? color : .textSecondary)
            .background(
                isEnabled ? configuration.accent : Color.track,
                in: RoundedRectangle(cornerRadius: Radius.control, style: .continuous)
            )
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Botão de uma ação que acompanha a principal ou que a pessoa pode ignorar.
public struct SecondaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        let color = isEnabled ? configuration.accent : .textSecondary
        let shape = RoundedRectangle(cornerRadius: Radius.control, style: .continuous)
        WideButtonLabel(configuration: configuration, color: color)
            .overlay { shape.strokeBorder(color, lineWidth: 1.5) }
            .contentShape(shape)
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

/// Botão só de texto, para uma ação dentro de um bloco, como "Ver todas".
public struct TextButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(TextRole.label.font)
            .foregroundStyle(isEnabled ? configuration.accent : Color.textSecondary)
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

private extension ButtonStyleConfiguration {
    var isDestructive: Bool { role == .destructive }
    var accent: Color { isDestructive ? .danger : .brandPrimary }
}

/// O que o botão principal e o secundário têm em comum, inclusive a espera.
private struct WideButtonLabel: View {
    let configuration: ButtonStyleConfiguration
    let color: Color

    @Environment(\.isButtonLoading) private var isLoading
    @ScaledMetric(relativeTo: .headline) private var loaderSize = 24

    var body: some View {
        configuration.label
            .font(TextRole.heading.font)
            .multilineTextAlignment(.center)
            // Transparente em vez de escondido: o botão mantém o tamanho e o nome para o VoiceOver.
            .foregroundStyle(isLoading ? Color.clear : color)
            .padding(.horizontal, Spacing.medium)
            .padding(.vertical, Spacing.small)
            .frame(maxWidth: .infinity, minHeight: 52)
            .overlay {
                if isLoading { BankLoader(size: loaderSize, color: color).accessibilityHidden(true) }
            }
    }
}

public extension ButtonStyle where Self == PrimaryButtonStyle {
    static var primary: PrimaryButtonStyle { PrimaryButtonStyle() }
}

public extension ButtonStyle where Self == SecondaryButtonStyle {
    static var secondary: SecondaryButtonStyle { SecondaryButtonStyle() }
}

public extension ButtonStyle where Self == TextButtonStyle {
    static var text: TextButtonStyle { TextButtonStyle() }
}

public extension View {
    /// Troca o texto do botão principal ou secundário pelo `BankLoader` e recusa toques enquanto a ação não termina.
    func buttonLoading(_ isLoading: Bool) -> some View {
        environment(\.isButtonLoading, isLoading)
            .disabled(isLoading)
            .accessibilityValue(isLoading ? "Carregando" : "")
    }

    /// Fixa uma ou mais ações embaixo da tela, com o conteúdo rolando por trás.
    func bottomBar(@ViewBuilder _ actions: () -> some View) -> some View {
        let actions = VStack(spacing: Spacing.small, content: actions)
        return safeAreaInset(edge: .bottom) {
            actions
                .frame(maxWidth: .infinity)
                // Sem limite, a barra cobriria metade da tela na letra máxima. O conteúdo continua crescendo.
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .padding(Spacing.medium)
                .background(Color.appBackground)
        }
    }
}

private struct ButtonLoadingKey: EnvironmentKey {
    static let defaultValue = false
}

private extension EnvironmentValues {
    var isButtonLoading: Bool {
        get { self[ButtonLoadingKey.self] }
        set { self[ButtonLoadingKey.self] = newValue }
    }
}

#Preview {
    VStack {
        Button("Continuar") {}.buttonStyle(.primary)
        Button("Continuar") {}.buttonStyle(.primary).buttonLoading(true)
        Button("Continuar") {}.buttonStyle(.primary).disabled(true)
        Button("Compartilhar") {}.buttonStyle(.secondary)
        Button("Ver todas") {}.buttonStyle(.text)
        Button("Apagar", role: .destructive) {}.buttonStyle(.primary)
        Button("Apagar", role: .destructive) {}.buttonStyle(.secondary)
        Button("Apagar", role: .destructive) {}.buttonStyle(.text)
    }
    .padding()
}
