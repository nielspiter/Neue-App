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

    init() {
        UNUserNotificationCenter.current().delegate = AlertPresenter.shared
        CoreText.apply(language: AppLang.current)
    }

    var body: some Scene {
        WindowGroup {
            AppWurzel {
                CoreRoot(
                    questions: [],
                    finishTitle: T("q.finish"),
                    onAnswers: { _ in },
                    plan: { _, next in Color.clear.onAppear(perform: next) },
                    main: { RootView() }
                )
            }
            .environment(core)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppLang.locale)
            // Auch die Auswahl eines Kauftags zeigt nie einen anderen Kalender als die übrige App.
            .environment(\.calendar, TextLanguage.calendar)
            .id(language)
            .onChange(of: language) { _, _ in
                // Meldungen aus dem gemeinsamen Kern (etwa „kein Netz“ beim Auslesen) folgen derselben Wahl.
                CoreText.apply(language: AppLang.current)
                core.paywall = AppRecipe.paywall
            }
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

    /// `false`, wenn nichts angemeldet wird, weil Plus nicht aktiv ist.
    @discardableResult
    static func schedule() -> Bool {
        guard UserDefaults.standard.bool(forKey: Prefs.backgroundKey) else { return false }
        let request = BGAppRefreshTaskRequest(identifier: id)
        request.earliestBeginDate = Date().addingTimeInterval(PriceRules.minInterval)
        try? BGTaskScheduler.shared.submit(request)
        return true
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
    /// Für welche Wache gerade bei anderen Shops gesucht wird (`Nachbarsuche`).
    static let searchKey = "preis.search"
    /// Die Goldlinie hat einmal gezeigt, dass sie sich ziehen lässt.
    static let goldHintKey = "preis.goldHint"
    /// Der Wunschpreis wurde schon einmal gezogen: „Wunschpreis ziehen“ steht danach nie wieder.
    static let goldDraggedKey = "preis.goldDragged"
    /// Treffer, deren Bewegung schon zu sehen war.
    static let playedHitsKey = "preis.playedHits"

    /// Alles, was diese App und ihr Kern in den Einstellungen ablegen und was „Alle Daten löschen“ entfernt. `backgroundKey` setzt die App
    /// beim nächsten Öffnen aus dem Abo neu.
    static let erased = [AppLang.key, alarmsKey, appearanceKey, backgroundKey, waitingLinksKey, searchKey, goldHintKey, goldDraggedKey, playedHitsKey,
                         LookVariant.storageKey, "core.positiveMoments", "core.reviewAskedVersion", "core.firstOfferShown",
                         "core.onboarding.answers", "core.onboarding.index", "core.stage", "core.aiConsent.service", "core.recipe." + AppRecipe.appID]
    /// Bleibt mit Absicht: der Testzugang (nur TestFlight), er steht wie ein Abo für den Zugang. Im Schlüsselbund bleiben die zufällige
    /// Kennung und die Zahl der Gratis-Fotos; das sagt die Rückfrage vor dem Löschen.
    static let kept = ["core.devUnlock"]

    /// „Alle Daten löschen“: alles wieder wie am ersten Tag.
    static func reset(_ defaults: UserDefaults = .standard) {
        for key in erased { defaults.removeObject(forKey: key) }
    }
}

/// Navigation zwischen den Reitern.
@MainActor
@Observable
final class AppNav {
    enum Tab: String, CaseIterable { case watch, bought, me }
    var tab: Tab = .watch
    var showAdd = false
    /// Was gerade gelöscht oder abgelegt wurde. Steht über der Leiste, bis es jemand nutzt, schließt oder woanders weitermacht.
    var rueck: Entfernen.Angebot?
    /// Höhe dieser Zeile: So viel mehr Platz lassen die Seiten unten.
    var rueckHoch: CGFloat = 0
    /// „Preis bewachen“ gleich beim Foto öffnen (leerer Anfang). Sonst steht der Link vorn, denn nur er wird geprüft.
    var addByPhoto = false
    /// Für diese Wache wurde „Ausführung wählen“ getippt: Ihre Seite stellt die Ausführungen gleich zur Wahl.
    var waehltFuer: UUID?
    /// Nur für Bildschirmfotos: Das Blatt ist wirklich aufgegangen, und es steht still.
    var addSeen = false
    var addRuhig = false
    /// Nur für Bildschirmfotos: Die gewünschte Unterseite oder das Blatt darauf ist offen. Bis dahin bleibt der Schirm leer.
    var fotoBereit = ShotDemo.detail == nil && ShotDemo.sheet != "kauf"
}
