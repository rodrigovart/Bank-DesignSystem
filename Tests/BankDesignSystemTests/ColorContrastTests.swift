import SwiftUI
import XCTest
@testable import BankDesignSystem

/// Texto comum precisa de contraste de pelo menos 4,5:1 (WCAG AA).
final class ColorContrastTests: XCTestCase {
    func testTextColorsAreReadableInEveryPalette() {
        let pairs: [(text: Color, background: Color)] = [
            (.brandPrimary, .surface), (.brandPrimary, .appBackground), (.onBrandPrimary, .brandPrimary),
            (.textSecondary, .surface), (.textSecondary, .appBackground),
            (.income, .surface), (.danger, .surface), (.danger, .appBackground),
        ]
        for palette in ThemePalette.allCases {
            for scheme in [ColorScheme.light, .dark] {
                var environment = EnvironmentValues()
                environment.themePalette = palette
                environment.colorScheme = scheme
                let theme = "paleta \(palette), modo \(scheme)"
                for pair in pairs {
                    let ratio = contrast(luminance(pair.text, environment), luminance(pair.background, environment))
                    XCTAssertGreaterThanOrEqual(ratio, 4.5, "\(pair.text) sobre \(pair.background), \(theme)")
                }
                // O selo é medido no pior caso, sobre branco.
                let tint = blend(.brandTint, over: .surface, environment)
                XCTAssertGreaterThanOrEqual(contrast(luminance(.brandPrimary, environment), luminance(tint)), 4.5, "Ícone, \(theme)")
                for background in [Color.surface, .appBackground] {
                    let track = blend(.track, over: background, environment)
                    XCTAssertGreaterThanOrEqual(contrast(luminance(.textSecondary, environment), luminance(track)), 4.5, "Desativado sobre \(background), \(theme)")
                }
                let dangerTint = blend(.dangerTint, over: .surface, environment)
                XCTAssertGreaterThanOrEqual(contrast(luminance(.danger, environment), luminance(dangerTint)), 4.5, "Alerta, \(theme)")
                // Um desenho precisa de 3:1 com o fundo.
                let series = blend(.chartSecondary, over: .surface, environment)
                XCTAssertGreaterThanOrEqual(contrast(luminance(series), luminance(.surface, environment)), 3, "Segunda série, \(theme)")
                for slice in Color.chartSlices + [.chartRest] {
                    XCTAssertGreaterThanOrEqual(contrast(luminance(slice, environment), luminance(.surface, environment)), 3, "Fatia \(slice), \(theme)")
                }
                let scrim = blend(.scrim, over: .white, environment)
                XCTAssertGreaterThanOrEqual(contrast(1, luminance(scrim)), 4.5, "Selo, \(theme)")
                for background in [Color.cardGradientStart, .cardGradientEnd, .virtualCardStart, .virtualCardEnd] {
                    XCTAssertGreaterThanOrEqual(contrast(1, luminance(background, environment)), 4.5, "Branco sobre \(background), \(theme)")
                }
            }
        }
    }

    private func contrast(_ first: Float, _ second: Float) -> Float {
        (max(first, second) + 0.05) / (min(first, second) + 0.05)
    }

    private func luminance(_ color: Color, _ environment: EnvironmentValues) -> Float {
        luminance(color.resolve(in: environment))
    }

    private func luminance(_ color: Color.Resolved) -> Float {
        0.2126 * color.linearRed + 0.7152 * color.linearGreen + 0.0722 * color.linearBlue
    }

    /// A cor que aparece quando uma cor transparente fica sobre outra.
    private func blend(_ top: Color, over bottom: Color, _ environment: EnvironmentValues) -> Color.Resolved {
        let top = top.resolve(in: environment)
        let bottom = bottom.resolve(in: environment)
        func mix(_ first: Float, _ second: Float) -> Float { first * top.opacity + second * (1 - top.opacity) }
        return Color.Resolved(
            red: mix(top.red, bottom.red), green: mix(top.green, bottom.green), blue: mix(top.blue, bottom.blue)
        )
    }
}
