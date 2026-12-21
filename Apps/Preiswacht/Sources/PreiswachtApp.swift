import SwiftUI
import SwiftData
import BackgroundTasks
import UserNotifications
import PhotoCore

@main
struct PreiswachtApp: App {
    @State private var core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: AppRecipe.demoResult)
    /// Sprachauswahl im Profil: Wechsel zeichnet die ganze App neu, ohne Neustart.
    @AppStorage(AppLang.key) private var language = ""
    @Environment(\.scenePhase) private var phase

    static let container: ModelContainer = {
        do { return try ModelContainer(for: Watch.self) } catch { fatalError("Speicher nicht verfügbar: \(error)") }
    }()

    init() { UNUserNotificationCenter.current().delegate = AlertPresenter.shared }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { answers in
                    if let focus = answers["focus"] { UserDefaults.standard.set(focus, forKey: Prefs.focusKey) }
                },
                plan: { _, next in Color.clear.onAppear(perform: next) },
                main: { RootView() }
            )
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
    static let focusKey = "preis.focus"
    static let alarmsKey = "preis.alarms"
    static let appearanceKey = "preis.appearance"
    /// Wird gesetzt, solange Plus aktiv ist (Hintergrundprüfung).
    static let backgroundKey = "preis.background"
    /// Geteilte Links, für die gerade kein Gratis-Platz frei ist.
    static let waitingLinksKey = "preis.waitingLinks"
}

/// Navigation zwischen den Reitern.
@MainActor
@Observable
final class AppNav {
    enum Tab: String, CaseIterable { case watch, bought, me }
    var tab: Tab = .watch
    var showAdd = false
}
