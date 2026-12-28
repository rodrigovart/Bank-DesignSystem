import BankDesignSystem
import SwiftUI

/// Mostra todos os componentes do pacote em todos os estados. É o app que o QA fotografa.
@main
struct CatalogApp: App {
    @State private var palette = ThemePalette.green
    @State private var isDark = false

    var body: some Scene {
        WindowGroup {
            CatalogView(palette: $palette, isDark: $isDark)
                .tint(Color.brandPrimary)
                .themePalette(palette)
                .preferredColorScheme(isDark ? .dark : .light)
        }
    }
}
