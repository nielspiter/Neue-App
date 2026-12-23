import SwiftUI
import SwiftData
import BackgroundTasks
import UserNotifications
import PhotoCore

@main
struct PreiswachtApp: App {
    @State private var core = Kasse.dienste(CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: AppRecipe.demoResult))
    /// Sprachauswahl im Profil: Wechsel zeichnet die ganze App neu, ohne Neustart.
    @AppStorage(AppLang.key) private var language = ""
    @Environment(\.scenePhase) private var phase

    static let container: ModelContainer = {
        // Bildschirmfotos beginnen immer mit leerem Speicher, unabhängig von der Reihenfolge.
        let shot = UserDefaults.standard.object(forKey: "shotStage") != nil
        do { return try ModelContainer(for: Watch.self, configurations: ModelConfiguration(isStoredInMemoryOnly: shot)) } catch { fatalError("Speicher nicht verfügbar: \(error)") }
    }()

    init() { UNUserNotificationCenter.current().delegate = AlertPresenter.shared }

    var body: some Scene {
        WindowGroup {
            AppWurzel(fragen: AppRecipe.fragen, onAntworten: { _ in }) {
                CoreRoot(
                    questions: AppRecipe.fragen,
                    finishTitle: T("q.finish"),
                    onAnswers: { _ in },
                    plan: { _, next in Color.clear.onAppear(perform: next) },
                    main: { RootView() }
                )
            }
            .environment(core)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppLang.locale)
            .id(language)
            .onChange(of: language) { _, _ in core.paywall = AppRecipe.paywall }
        }
        .modelContainer(Self.container)
        .onChange(of: phase) { _, now in if now == .background { BackgroundCheck.schedule() } }
        .backgroundTask(.appRefresh(BackgroundCheck.id)) {
            BackgroundCheck.schedule()
            await WatchService.backgroundRefresh(container: PreiswachtApp.container)
        }
    }
}

/// Hintergrundprüfung etwa stündlich (iOS entscheidet den genauen Zeitpunkt). Nur mit Plus (SOLL.md 8);
/// ohne Plus wird beim Öffnen der App geprüft.
enum BackgroundCheck {
    static let id = "com.nielspiter.preiswacht.refresh"

    static func schedule() {
        guard UserDefaults.standard.bool(forKey: Prefs.backgroundKey) else { return }
        let request = BGAppRefreshTaskRequest(identifier: id)
        request.earliestBeginDate = Date().addingTimeInterval(PriceRules.minInterval)
        try? BGTaskScheduler.shared.submit(request)
    }
}

/// Einstellungen der App (nur lokal).
enum Prefs {
    static let alarmsKey = "preis.alarms"
    static let appearanceKey = "preis.appearance"
    /// Wird gesetzt, solange Plus aktiv ist (Hintergrundprüfung).
    static let backgroundKey = "preis.background"
    /// Geteilte Links, für die gerade kein Gratis-Platz frei ist.
    static let waitingLinksKey = "preis.waitingLinks"
    /// Die Goldlinie hat einmal gezeigt, dass sie sich ziehen lässt.
    static let goldHintKey = "preis.goldHint"
    /// Der Wunschpreis wurde schon einmal gezogen: „Wunschpreis ziehen“ steht danach nie wieder.
    static let goldDraggedKey = "preis.goldDragged"
    /// Treffer, deren Bewegung schon zu sehen war.
    static let playedHitsKey = "preis.playedHits"

    /// „Alle Daten löschen“: Sprache, Aussehen, Mitteilungen und wartende Links wieder wie am ersten Tag.
    static func reset(_ defaults: UserDefaults = .standard) {
        for key in [AppLang.key, alarmsKey, appearanceKey, waitingLinksKey, goldHintKey, goldDraggedKey, playedHitsKey] { defaults.removeObject(forKey: key) }
    }
}

/// Navigation zwischen den Reitern.
@MainActor
@Observable
final class AppNav {
    enum Tab: String, CaseIterable { case watch, bought, me }
    var tab: Tab = .watch
    var showAdd = false
    /// „Preis bewachen“ gleich beim Link öffnen (leerer Anfang).
    var addByLink = false
}
