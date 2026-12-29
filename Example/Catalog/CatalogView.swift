import BankDesignSystem
import SwiftUI

/// Uma página por grupo do pacote. Componente novo entra em uma delas.
enum CatalogPage: String, CaseIterable, Identifiable {
    case colors = "Cores"
    case icons = "Ícones"
    case texts = "Textos"
    case buttons = "Botões"
    case cards = "Cards"
    case fields = "Campos"
    case controls = "Controles"
    case lists = "Listas"
    case charts = "Gráficos"
    case donut = "Rosca"
    case columns = "Colunas"
    case summaries = "Resumos"
    case budget = "Orçamento"
    case choices = "Escolhas"
    case content = "Conteúdo"
    case sheets = "Folhas"
    case notices = "Avisos"
    case errors = "Erros"

    var id: Self { self }
}

struct CatalogView: View {
    @Binding var palette: ThemePalette
    @Binding var isDark: Bool
    @State private var notice: BankNotice?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker("Paleta", selection: $palette) {
                        ForEach(ThemePalette.allCases) { Text($0.name).tag($0) }
                    }
                    Toggle("Modo escuro", isOn: $isDark)
                } header: {
                    BankSectionTitle("Tema")
                }
                .listRowBackground(Color.surface)

                Section {
                    ForEach(CatalogPage.allCases) { NavigationLink($0.rawValue, value: $0) }
                } header: {
                    BankSectionTitle("Componentes")
                }
                .listRowBackground(Color.surface)
            }
            .appBackground()
            .navigationTitle("Catálogo")
            .navigationDestination(for: CatalogPage.self) { page in
                content(of: page)
                    .navigationTitle(page.rawValue)
                    .navigationBarTitleDisplayMode(.inline)
            }
        }
    }

    @ViewBuilder
    private func content(of page: CatalogPage) -> some View {
        let content = ScrollView {
            VStack(alignment: .leading, spacing: Spacing.medium) {
                switch page {
                case .colors: ColorsPage()
                case .icons: IconsPage()
                case .texts: TextsPage()
                case .buttons: ButtonsPage()
                case .cards: CardsPage()
                case .fields: FieldsPage()
                case .controls: ControlsPage()
                case .lists: ListsPage()
                case .charts: ChartsPage()
                case .donut: DonutPage()
                case .columns: ColumnsPage()
                case .summaries: SummariesPage()
                case .budget: BudgetPage()
                case .choices: ChoicesPage()
                case .content: ContentPage()
                case .sheets: SheetsPage()
                case .notices: NoticesPage(notice: $notice)
                case .errors: ErrorsPage()
                }
            }
            .padding(Spacing.medium)
        }
        .appBackground()
        .notice($notice)

        if page == .buttons {
            content.bottomBar {
                Button("Ação fixa") { notice = BankNotice(.success, "O aviso fica acima da ação fixa") }
                    .buttonStyle(.primary)
            }
        } else {
            content
        }
    }
}

private extension ThemePalette {
    var name: String {
        switch self {
        case .green: "Verde"
        case .blue: "Azul"
        case .purple: "Roxo"
        case .orange: "Laranja"
        }
    }
}
