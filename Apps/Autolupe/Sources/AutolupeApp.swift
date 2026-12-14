import SwiftUI
import PhotoCore

@main
struct AutolupeApp: App {
    @State private var core = CoreServices(
        config: AppRecipe.config,
        paywall: AppRecipe.paywall,
        demoResult: StationAnalysis.demoJSON
    )
    @State private var store = GarageStore()
    @AppStorage(LupeLanguage.key) private var language = ""
    @AppStorage(Units.key) private var units = Units.km.rawValue

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { _ in },
                plan: { _, next in
                    // Einstieg `.straightToScan`: Diese Seite zeigt der Kern nicht; sie bleibt als Rückfall.
                    Color.clear.onAppear(perform: next)
                },
                main: { RootView() }
            )
            .environment(core)
            .environment(store)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, LupeLanguage.locale)
            // Sprache und Einheit sofort wirksam: Ansichten neu aufbauen.
            .id(language + units)
            .onChange(of: language) { _, _ in core.paywall = AppRecipe.paywall }
        }
    }
}
