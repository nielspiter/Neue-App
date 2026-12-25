import SwiftUI
import SwiftData
import PhotoCore

@main
struct BriefklarApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    @AppStorage(AppLang.key) private var language = ""

    @MainActor init() {
        PostFont.styleBars()
        let demo = BriefklarApp.demoData()
        // Nur für das Bildschirmfoto der Schwärz-Vorschau (`-shotRedact YES -qaPhoto demo-scan.jpg`):
        // Zustimmung als gegeben setzen und den Foto-Ablauf sofort öffnen, damit die Vorschau erscheint.
        #if DEBUG
        let redactShot = UserDefaults.standard.bool(forKey: "shotRedact")
        #else
        let redactShot = false
        #endif
        if redactShot { AIConsent.give(for: AppRecipe.config.aiService) }
        let services = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo)
        if redactShot { services.wantsImmediateScan = true }
        // Nach dem Anlegen der Dienste: Der Kern setzt dort seine Texte auf den Stand der iPhone-Sprache.
        AppLang.applyToCore()
        _core = State(initialValue: services)
    }

    /// Beispiel-Ergebnis für den Demo-Modus. Der Brief ist immer eine Woche alt, damit Beispiel und Bildschirmfotos nicht
    /// mit der Zeit „überfällig“ werden. Die Erklärung kommt in der Sprache der App, der Brief bleibt deutsch.
    static func demoData() -> Data? {
        guard let url = Bundle.main.url(forResource: "DemoLetter", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        guard var analysis = try? JSONDecoder().decode(LetterAnalysis.self, from: data) else { return data }
        if let letterDate = Calendar.current.date(byAdding: .day, value: -7, to: .now) {
            let printed = "20.11.2026"
            analysis.letterDate = Letters.dayString(letterDate)
            let german = letterDate.formatted(.dateTime.day(.twoDigits).month(.twoDigits).year().locale(Locale(identifier: "de_DE")))
            analysis.reply.body = analysis.reply.body.replacingOccurrences(of: printed, with: german)
        }
        analysis.useAppLanguage()
        return (try? JSONEncoder().encode(analysis)) ?? data
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { _ in },
                // Bei diesem Einstieg gibt es keine Plan-Seite: nach der Begrüßung kommt sofort der erste Brief.
                plan: { _, next in Color.clear.onAppear(perform: next) },
                main: { RootView() }
            )
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.onboardingHero, AnyView(WelcomeLetter()))
            .environment(\.paywallHero, AnyView(SlipPair()))
            .environment(\.font, Font.post(.body))
            .environment(\.locale, AppLang.locale)
            .modifier(DayWatcher())
            .onChange(of: language) { _, _ in
                AppLang.applyToCore()
                core.paywall = AppRecipe.paywall
            }
        }
        .modelContainer(for: LetterCase.self)
    }
}
