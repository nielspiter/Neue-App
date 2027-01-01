import SwiftUI
import SwiftData
import UserNotifications
import PhotoCore

@main
struct StilfadenApp: App {
    @State private var core: CoreServices
    @State private var badges: BadgeStore
    /// Sprachauswahl unter „Ich“: Der Wechsel zeichnet die ganze App neu, ohne Neustart.
    @AppStorage(AppLang.key) private var language = ""

    @MainActor init() {
        _core = State(initialValue: AppRecipe.services())
        _badges = State(initialValue: BadgeStore(badges: AppRecipe.badges))
        PlanStore.purge()
        UNUserNotificationCenter.current().delegate = OpenAppReminders.shared
    }

    var body: some Scene {
        WindowGroup {
            WelcomeGate {
                CoreRoot(
                    questions: AppRecipe.questions,
                    finishTitle: T("q.finish"),
                    onAnswers: { _ in },
                    plan: { answers, next in StyleThreadView(answers: answers, onContinue: next) },
                    main: { RootView() }
                )
            }
            .environment(core)
            .environment(\.calendar, TextLanguage.calendar)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppLang.locale)
            .environment(\.paywallPage, { onClose in AnyView(StilPaywall(onClose: onClose)) })
            .id(language)
            .onChange(of: language) { _, new in
                // Auch Fenster von iOS (Kauf, Kamera-Frage) folgen ab dem nächsten Start der gewählten Sprache.
                if new.isEmpty { UserDefaults.standard.removeObject(forKey: "AppleLanguages") }
                else { UserDefaults.standard.set([new], forKey: "AppleLanguages") }
                core = AppRecipe.services()
                badges = BadgeStore(badges: AppRecipe.badges)
                Task { await MorningReminder.refresh() }
            }
        }
        .modelContainer(for: [Garment.self, Look.self, WearEvent.self])
    }
}

/// Ist die App gerade offen, zeigt iOS eine fällige Mitteilung nur, wenn die App es ausdrücklich will. Sonst ginge die Erinnerung verloren.
final class OpenAppReminders: NSObject, UNUserNotificationCenterDelegate {
    /// Die Mitteilungszentrale hält ihren Delegaten nicht fest.
    static let shared = OpenAppReminders()

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound])
    }
}
