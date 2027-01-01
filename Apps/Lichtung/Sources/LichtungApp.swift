import SwiftUI
import UIKit
import PhotoCore
import UserNotifications

@main
struct LichtungApp: App {
    @State private var core: CoreServices
    @State private var store: LibraryStore
    /// Sprachauswahl im Profil: Der Wechsel zeichnet die ganze App neu, ohne Neustart.
    @AppStorage(LichtLanguage.key) private var language = ""
    @State private var generation = 0
    private let notifications: NotificationOpener

    init() {
        // Auf Bildschirmfotos steht jede Seite sofort, ohne Übergang.
        if ShotCurtain.shared.goal != nil { UIView.setAnimationsEnabled(false) }
        LichtLanguage.tellCore()
        let store = LibraryStore()
        _store = State(initialValue: store)
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall))
        notifications = NotificationOpener(store: store)
        UNUserNotificationCenter.current().delegate = notifications
    }

    var body: some Scene {
        WindowGroup {
            AppRoot()
            .environment(core)
            .environment(store)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, LichtLanguage.locale)
            .id(generation)
            .onChange(of: language) { _, _ in
                // Neue Dienste mit den Kern-Texten der neuen Sprache, dann alles neu zeichnen.
                LichtLanguage.tellCore()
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

    /// Ohne das zeigt iOS eine fällige Mitteilung nicht, solange die App offen ist.
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound])
    }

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
    /// `-shotDialog <Name>`: eine Meldung oder ein Bild gleich geöffnet zeigen. Nur mit Beispieldaten.
    static func opens(_ name: String) -> Bool { DemoLibrary.isOn && UserDefaults.standard.string(forKey: "shotDialog") == name }
    /// `-shotPicked YES`: zwei Einträge sind schon gewählt (Listen ohne Vorauswahl). Nur mit Beispieldaten.
    static var picks: Bool { DemoLibrary.isOn && UserDefaults.standard.bool(forKey: "shotPicked") }
    /// `-shotWipe YES`: die Rückfrage „Kein Bild bliebe übrig“ über dem Durchgang.
    static var asksWipe: Bool { DemoLibrary.isOn && UserDefaults.standard.bool(forKey: "shotWipe") }
}
