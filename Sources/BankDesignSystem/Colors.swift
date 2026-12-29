import SwiftUI

/// Cores do design system. Cada uma tem versão clara e escura.
///
/// As que têm um tom por paleta mudam com a `ThemePalette` da tela. O verde é a cor original
/// do app; azul, roxo e laranja foram gerados com o Material Color Utilities, do Google
/// (esquema Tonal Spot).
public extension ShapeStyle where Self == Color {
    static var brandPrimary: Color {
        Color(PaletteColor(
            green: Shade(light: 0x0B5D4B, dark: 0x3ED6A4),
            blue: Shade(light: 0x415F91, dark: 0xAAC7FF),
            purple: Shade(light: 0x6C538B, dark: 0xD8BAFA),
            orange: Shade(light: 0x8C4E29, dark: 0xFFB68E)
        ))
    }

    /// Texto e ícone sobre `brandPrimary`.
    static var onBrandPrimary: Color {
        Color(PaletteColor(
            green: Shade(light: 0xFFFFFF, dark: 0x06231B),
            blue: Shade(light: 0xFFFFFF, dark: 0x0A305F),
            purple: Shade(light: 0xFFFFFF, dark: 0x3C245A),
            orange: Shade(light: 0xFFFFFF, dark: 0x532201)
        ))
    }

    /// Fundo suave atrás de um ícone em `brandPrimary`.
    static var brandTint: Color { brandPrimary.opacity(0.12) }

    /// Fundo de um trilho ou de um controle desativado. Não serve para texto.
    internal static var track: Color { textSecondary.opacity(0.2) }

    /// O `track` de um `gradientCard`.
    internal static var gradientTrack: Color { .white.opacity(0.3) }

    static var appBackground: Color {
        Color(PaletteColor(
            green: Shade(light: 0xF3F7F5, dark: 0x0B1210),
            blue: Shade(light: 0xF3F3FA, dark: 0x111318),
            purple: Shade(light: 0xF9F1F9, dark: 0x151218),
            orange: Shade(light: 0xFFF1EB, dark: 0x1A120D)
        ))
    }

    static var surface: Color {
        Color(PaletteColor(
            green: Shade(light: 0xFFFFFF, dark: 0x16211D),
            blue: Shade(light: 0xFFFFFF, dark: 0x282A2F),
            purple: Shade(light: 0xFFFFFF, dark: 0x2C292F),
            orange: Shade(light: 0xFFFFFF, dark: 0x322823)
        ))
    }

    static var textSecondary: Color {
        Color(PaletteColor(
            green: Shade(light: 0x52625B, dark: 0xA3B5AD),
            blue: Shade(light: 0x44474E, dark: 0xC4C6D0),
            purple: Shade(light: 0x4A454E, dark: 0xCCC4CF),
            orange: Shade(light: 0x52443C, dark: 0xD7C2B9)
        ))
    }

    static var cardGradientStart: Color {
        Color(PaletteColor(
            green: Shade(light: 0x0F7A62, dark: 0x0F6B57),
            blue: Shade(light: 0x4D6B9E, dark: 0x415F91),
            purple: Shade(light: 0x795F98, dark: 0x6C538B),
            orange: Shade(light: 0x9B5A34, dark: 0x8C4E29)
        ))
    }

    static var cardGradientEnd: Color {
        Color(PaletteColor(
            green: Shade(light: 0x063A30, dark: 0x052B24),
            blue: Shade(light: 0x0A305F, dark: 0x0A305F),
            purple: Shade(light: 0x3C245A, dark: 0x3C245A),
            orange: Shade(light: 0x532201, dark: 0x532201)
        ))
    }

    // Iguais em todas as paletas: a cor carrega o significado.
    static var income: Color { Color(Shade(light: 0x0A7A4F, dark: 0x4ADE9C)) }
    static var danger: Color { Color(Shade(light: 0xB3261E, dark: 0xFF9A90)) }

    /// Fundo suave atrás de um ícone em `danger`.
    internal static var dangerTint: Color { danger.opacity(0.1) }

    /// Segunda série de um gráfico, ao lado de `brandPrimary`. Não serve para texto.
    internal static var chartSecondary: Color { brandPrimary.opacity(0.7) }

    /// Fatias de um gráfico, na ordem em que aparecem. O nome fica sempre ao lado: a cor não identifica sozinha.
    internal static var chartSlices: [Color] {
        [
            Shade(light: 0x257DE0, dark: 0x257DE0), Shade(light: 0xF47230, dark: 0xF47230),
            Shade(light: 0x00B894, dark: 0x00A886), Shade(light: 0xF2A600, dark: 0xD99400),
            Shade(light: 0xEE7FAC, dark: 0xD9699A)
        ].map { Color($0) }
    }

    /// Da sexta fatia em diante, como "Outras".
    internal static var chartRest: Color { Color(Shade(light: 0x5F6D67, dark: 0x8A9791)) }

    /// Fundo de um texto branco sobre uma imagem ou um card de qualquer cor.
    static var scrim: Color { .black.opacity(0.75) }

    static var virtualCardStart: Color { Color(Shade(light: 0x2B3A55, dark: 0x2B3A55)) }
    static var virtualCardEnd: Color { Color(Shade(light: 0x121A2B, dark: 0x121A2B)) }
}

/// Uma cor nos modos claro e escuro, no formato `0xRRGGBB`.
private struct Shade: ShapeStyle, Hashable {
    let light: UInt32
    let dark: UInt32

    func resolve(in environment: EnvironmentValues) -> Color.Resolved {
        let hex = environment.colorScheme == .dark ? dark : light
        return Color.Resolved(
            red: Float((hex >> 16) & 0xFF) / 255,
            green: Float((hex >> 8) & 0xFF) / 255,
            blue: Float(hex & 0xFF) / 255
        )
    }
}

/// Lê a paleta do ambiente do SwiftUI, que redesenha a tela quando ela muda. Uma `UIColor`
/// dinâmica não serve: o SwiftUI guarda a cor já resolvida e ignora a troca de paleta.
private struct PaletteColor: ShapeStyle, Hashable {
    let green: Shade
    let blue: Shade
    let purple: Shade
    let orange: Shade

    func resolve(in environment: EnvironmentValues) -> Color.Resolved {
        let shade = switch environment.themePalette {
        case .green: green
        case .blue: blue
        case .purple: purple
        case .orange: orange
        }
        return shade.resolve(in: environment)
    }
}
