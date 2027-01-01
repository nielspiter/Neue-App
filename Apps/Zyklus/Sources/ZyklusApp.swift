import SwiftUI
import SwiftData
import PhotoCore

@main
struct ZyklusApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    @State private var store: CycleStore
    @State private var lock = AppLock()
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(AppLanguageChoice.storageKey) private var language = AppLanguageChoice.system.rawValue

    init() {
        OpenAppReminders.start()
        // SwiftData legt seine Datei unter "Application Support" ab. Fehlt der Ordner beim ersten Start, meldet
        // CoreData Fehler und repariert sich danach selbst. Ordner vorher anlegen, damit der erste Start sauber ist.
        if let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        // Wurde die App beim Teilen beendet, läge der Bericht sonst weiter im Zwischenspeicher.
        SharedFile.removeAll()
        let core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
        let store = CycleStore()
        // Bildschirmfotos (`-showPaywall YES`): die eigene Bezahlseite zeigen, nicht die des Kerns.
        if core.isPaywallPresented {
            core.isPaywallPresented = false
            store.showsPaywall = true
        }
        _core = State(initialValue: core)
        _store = State(initialValue: store)
        // Kern-Texte, die Calendula nicht selbst setzt, ebenfalls in der Sprache der App.
        CoreText.apply(language: AppLanguageChoice.resolvedCode)
    }

    var body: some Scene {
        WindowGroup {
            StartRoot()
                .environment(core)
                .environment(badges)
                .environment(store)
                .environment(lock)
                .onChange(of: scenePhase, initial: true) { _, phase in lock.phaseChanged(phase) }
                .environment(\.theme, AppRecipe.theme)
                .environment(\.locale, AppLanguageChoice.locale)
                .tint(Palette.coralText)
                // Sprache sofort umschalten: alle Ansichten neu zeichnen (SOLL-Nachtrag 04:40).
                .id(language)
                // Kern-Texte, Bezahlseite und Abzeichen in der neuen Sprache. Käufe und Erinnerungen bleiben, wie sie sind.
                .onChange(of: language) { _, _ in
                    CoreText.apply(language: AppLanguageChoice.resolvedCode, overrides: AppRecipe.coreTexts)
                    core.paywall = AppRecipe.paywall
                    badges = BadgeStore(badges: AppRecipe.badges)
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
