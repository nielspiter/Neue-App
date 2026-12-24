import SwiftUI
import PhotoCore

@main
struct AutolupeApp: App {
    @State private var core = AutolupeApp.services()
    @State private var store = GarageStore()
    @AppStorage(LupeLanguage.key) private var language = ""
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(Units.key) private var units = Units.km.rawValue

    init() {
        // Geteilte PDF-Dateien vom letzten Mal wegräumen.
        ReportExport.cleanUp()
    }

    @MainActor private static func services() -> CoreServices {
        // Texte, Datum und Zahlen des Kerns in der Sprache, die im Profil gewählt ist.
        let language = LupeLanguage.current
        CoreText.apply(language: language.isEmpty ? nil : language, overrides: AppRecipe.coreTexts)
        return CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: StationAnalysis.demoJSON)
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
            // Bis gut zur doppelten Größe; darüber zerfielen auch kurze Wörter in Bruchstücke.
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            // Einheit und Sprache sofort wirksam: Ansichten neu aufbauen. Bei der Sprache entstehen die Dienste neu, weil die
            // Texte des Kerns (Bezahlseite, Zustimmung, Einstellungen) beim Anlegen gesetzt werden.
            .id("\(ObjectIdentifier(core).hashValue)|\(units)")
            .onChange(of: language) { _, _ in core = Self.services() }
            // War die Datei beim Start noch gesperrt (iPhone nicht entsperrt), jetzt erneut lesen.
            .onChange(of: scenePhase) { _, phase in if phase == .active { store.reloadIfLocked() } }
            .environment(\.onboardingHero, AnyView(WelcomeCar()))
        }
    }
}
