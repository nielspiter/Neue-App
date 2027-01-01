import SwiftUI
import SwiftData
import PhotoCore
import UserNotifications

@main
struct WiederwertApp: App {
    @State private var core: CoreServices
    @State private var badges: BadgeStore
    /// Sprachauswahl in der App (SOLL.md 14.12.2026 04:40): Wechsel zeichnet die App sofort neu, ohne Neustart.
    @AppStorage(AppLanguage.key) private var languageRaw = ""

    init() {
        UNUserNotificationCenter.current().delegate = OpenAppReminders.shared
        // WW-0175: nur Debug-Bauten (UI-Rundgänge), `-qaReset YES`: Start wie nach einer frischen Installation.
        QAReset.runIfRequested()
        // WW-0177: Abzeichen erst nach dem Zurücksetzen laden (vorher las die Eigenschaft sie schon vor `init`).
        _badges = State(initialValue: BadgeStore(badges: AppRecipe.badges))
        AppLanguage.applyToSystem()
        // Nur für die Bildfolgen echter Aufgaben (`-seedDemo YES -taskShot …`); sonst ohne Wirkung.
        TaskShots.prepareStart()
        // Grundstil „Preisauszeichner“ (14.12.2026): Titel der Navigationsleiste in der eigenen Titelschrift, nur neue Oberfläche.
        if NewSurface.isOn { WWFont.applyNavigationTitles() }
        let demo = Bundle.main.url(forResource: "DemoItem", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
    }

    var body: some Scene {
        WindowGroup {
            // Vor dem Zeichnen und nach jedem Wechsel: Auch Kamera, Zustimmung und Fragebogen sprechen die gewählte Sprache.
            let _ = AppRecipe.speak(languageRaw)
            // Eigene Wurzel statt der des Kerns, damit überall die Bezahlseite der App erscheint (`AppPaywall`).
            // Eine Plan-Seite gibt es nicht: Nach der Begrüßung kommt sofort das erste Foto.
            ShowcaseRoot(questions: AppRecipe.questions, finishTitle: T("q.finish"), onAnswers: { if NewSurface.isOn { MonthGoal.apply($0) } }) {
                RootView().id(languageRaw)
            }
            .environment(\.locale, AppLanguage.locale)
            .environment(\.calendar, .app)
            .onChange(of: languageRaw) {
                AppLanguage.applyToSystem()
                core.paywall = AppRecipe.paywall
            }
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.activeTheme)
        }
        .modelContainer(for: ClosetItem.self)
    }
}

/// Zeigt eine fällige Erinnerung auch, wenn die App gerade offen ist. Ohne das verschluckt iOS sie.
final class OpenAppReminders: NSObject, UNUserNotificationCenterDelegate {
    /// Die Mitteilungszentrale hält ihren Delegaten nicht fest.
    static let shared = OpenAppReminders()

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound])
    }
}
