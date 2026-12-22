import SwiftUI
import PhotoCore

@main
struct AutolupeApp: App {
    @State private var core = AutolupeApp.services()
    @State private var store = GarageStore()
    @AppStorage(LupeLanguage.key) private var language = ""
    @AppStorage(Units.key) private var units = Units.km.rawValue

    init() {
        // Geteilte PDF-Dateien vom letzten Mal wegräumen.
        ReportExport.cleanUp()
    }

    @MainActor private static func services() -> CoreServices {
        CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: StationAnalysis.demoJSON)
    }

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
            // Einheit und Sprache sofort wirksam: Ansichten neu aufbauen. Bei der Sprache entstehen die Dienste neu, weil die
            // Texte des Kerns (Bezahlseite, Zustimmung, Einstellungen) beim Anlegen gesetzt werden.
            .id("\(ObjectIdentifier(core).hashValue)|\(units)")
            .onChange(of: language) { _, _ in core = Self.services() }
        }
    }
}
