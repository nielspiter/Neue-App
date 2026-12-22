import SwiftUI
import PhotoCore
import UserNotifications

@main
struct LichtungApp: App {
    @State private var core: CoreServices
    @State private var store: LibraryStore
    /// Sprachauswahl im Profil: Der Wechsel zeichnet die ganze App neu, ohne Neustart.
    @AppStorage(LichtLanguage.key) private var language = ""
    @AppStorage(IntroStage.key) private var stage = IntroStage.questions
    @State private var generation = 0
    private let notifications: NotificationOpener

    init() {
        let store = LibraryStore()
        _store = State(initialValue: store)
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall))
        notifications = NotificationOpener(store: store)
        UNUserNotificationCenter.current().delegate = notifications
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if stage == IntroStage.questions {
                    IntroView { withAnimation(.easeInOut) { stage = IntroStage.access } }
                } else {
                    CoreRoot(
                        questions: AppRecipe.questions,
                        finishTitle: T("access.continue"),
                        onAnswers: { _ in },
                        plan: { _, next in
                            AccessView(onContinue: next)
                        },
                        main: { RootView() }
                    )
                }
            }
            .environment(core)
            .environment(store)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, LichtLanguage.locale)
            .id(generation)
            .onChange(of: language) { _, _ in
                // Neue Dienste mit den Kern-Texten der neuen Sprache, dann alles neu zeichnen.
                core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
                generation += 1
                Task { await LibraryStore.renewReminder(title: T("reminder.title"), body: T("reminder.body")) }
            }
        }
    }
}

/// Antippen der Monats-Mitteilung öffnet den Durchgang, denn davon spricht sie.
final class NotificationOpener: NSObject, UNUserNotificationCenterDelegate {
    private let store: LibraryStore

    init(store: LibraryStore) { self.store = store }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        let id = response.notification.request.identifier
        Task { @MainActor in
            if id == LibraryStore.reminderID { store.showsPass = true }
            completionHandler()
        }
    }
}

/// Startargumente für Bildschirmfotos in der CI (`-startTab expired|serie|pass|videos|me`).
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }
}
