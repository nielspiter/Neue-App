import SwiftUI
import SwiftData
import PhotoCore

@main
struct AspektaApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    /// Gewählte Sprache: Wechsel zeichnet die App-Bildschirme sofort neu.
    @AppStorage(AspektaLanguage.key) private var language = ""

    init() {
        // Reste einer früheren Weitergabe gehören nicht aufs Gerät.
        DiaryExport.removeFile()
        _core = State(initialValue: Self.makeCore())
    }

    private static func makeCore() -> CoreServices {
        let demo = Bundle.main.url(forResource: "DemoDiary", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        return CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo)
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { StartPage.save(answer: $0["use"]) },
                // Plan-Seite des Kerns = Geburtsdaten eingeben (bleiben auf dem Gerät).
                plan: { _, next in BirthSetupView(onDone: next) },
                main: { RootContainer() }
            )
            // Bezahlseite und eigene Kern-Texte in der neuen Sprache.
            .onChange(of: language) { _, _ in core = Self.makeCore() }
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AspektaLanguage.locale)
            .tint(Ink.midnight)
        }
        .modelContainer(for: [DiaryEntry.self, Companion.self])
    }
}

/// Abzeichen nach jeder Änderung prüfen.
@MainActor
enum Achievements {
    static func evaluate(entries: Int, companions: Int, badges: BadgeStore) {
        badges.evaluate("first_entry", when: entries >= 1)
        badges.evaluate("entries_14", when: entries >= 14)
        badges.evaluate("entries_28", when: entries >= 28)
        badges.evaluate("compare_1", when: companions >= 1)
    }
}
