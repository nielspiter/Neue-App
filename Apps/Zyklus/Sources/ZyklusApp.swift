import SwiftUI
import SwiftData
import PhotoCore

@main
struct ZyklusApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    @AppStorage(AppLanguageChoice.storageKey) private var language = AppLanguageChoice.system.rawValue

    init() {
        // SwiftData legt seine Datei unter "Application Support" ab. Fehlt der Ordner beim ersten Start, meldet
        // CoreData Fehler und repariert sich danach selbst. Ordner vorher anlegen, damit der erste Start sauber ist.
        if let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall))
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { AppRecipe.apply($0) },
                plan: { _, next in PlanView(onContinue: next) },
                main: { RootView() }
            )
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppLanguageChoice.locale)
            // Sprache sofort umschalten: alle Ansichten neu zeichnen (SOLL-Nachtrag 04:40).
            .id(language)
            // Kern-Texte (Bezahlseite, Fragebogen, Hinweise) folgen der App-Sprache: Der Kern liest seine eigenen Wortlaute
            // nur beim Anlegen der Dienste (`CoreServices.init` setzt `CoreText.overrides` aus `config.texts`). Darum beim
            // Umschalten neu anlegen, mit den Texten in der neuen Sprache (Prüfung Zugang 2, 19.12.). Kaufstand und
            // Erinnerungen liegen bei Apple bzw. im System und gehen dabei nicht verloren.
            .onChange(of: language) { _, _ in
                core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
            }
        }
        .modelContainer(for: DayLog.self)
    }
}

/// Abzeichen auswerten (leise, ohne Druck).
@MainActor
enum Achievements {
    static func evaluate(periods: [PeriodSpan], hasEntries: Bool, badges: BadgeStore, sharedReport: Bool = false) {
        badges.evaluate("first", when: hasEntries)
        badges.evaluate("cycle", when: periods.count >= 2)
        if sharedReport { badges.evaluate("report", when: true) }
    }
}
