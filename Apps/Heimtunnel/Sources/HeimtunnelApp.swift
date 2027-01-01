import SwiftUI
import UserNotifications

@main
struct HeimtunnelApp: App {
    @StateObject private var daten = AppDaten()
    @StateObject private var tunnel = TunnelController()
    @StateObject private var plus = PlusStore()
    @AppStorage(AppLanguageChoice.storageKey) private var sprache = AppLanguageChoice.system.rawValue

    init() {
        UNUserNotificationCenter.current().delegate = OffeneAppMitteilungen.shared
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(daten)
                .environmentObject(tunnel)
                .environmentObject(plus)
                .environment(\.locale, AppLanguageChoice.locale)
                .environment(\.calendar, .app)
                // Sprache sofort umschalten: alle Ansichten neu zeichnen (SOLL „Sprachen“).
                .id(sprache)
        }
    }
}

/// Ist die App gerade offen, zeigt iOS eine fällige Mitteilung nur, wenn die App es ausdrücklich will. Sonst ginge sie verloren.
final class OffeneAppMitteilungen: NSObject, UNUserNotificationCenterDelegate {
    /// Die Mitteilungszentrale hält ihren Delegaten nicht fest.
    static let shared = OffeneAppMitteilungen()

    /// Das Ende von Pause und Anmeldung erledigt die offene App selbst: „Tippe hier“ wäre dann falsch.
    static func zeigt(_ kennung: String) -> UNNotificationPresentationOptions {
        if kennung == AutoPause.mitteilungsID || kennung == AnmeldeAusnahme.mitteilungsID { return [] }
        return [.banner, .list, .sound]
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler(Self.zeigt(notification.request.identifier))
    }
}
