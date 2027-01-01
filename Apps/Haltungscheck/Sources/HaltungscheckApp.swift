import SwiftUI
import SwiftData
import UserNotifications
import PhotoCore

@main
struct HaltungscheckApp: App {
    @State private var core: CoreServices
    @State private var planStore: PlanStore
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    @State private var session = WorkoutSession()
    @State private var launcher = TechniqueLauncher()
    /// Sprachauswahl (leer = wie das iPhone); ein Wechsel zeichnet alles in der neuen Sprache neu.
    @AppStorage(AppLanguage.storageKey) private var language = ""

    init() {
        // Geteilte Dateien und Video-Kopien vom letzten Mal nicht liegen lassen.
        ShareFolder.clear()
        UNUserNotificationCenter.current().delegate = OpenAppReminders.shared
        AppLanguage.adoptSystemChange()
        // Ohne KI-Foto-Prüfung (1.0) kein Beispiel-Ergebnis und keine Adresse: Der Kern kann nichts senden (Recipe.proxyConfig).
        let demo = AppRecipe.demoResult(aiPhotoCheck: Features.aiPhotoCheck)
        let store = PlanStore()
        _planStore = State(initialValue: store)
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall(), demoResult: demo))
        AppLanguage.applyToCore()
    }

    /// Alles, was seinen Text beim Anlegen bekommt, in der neuen Sprache neu anlegen.
    private func followLanguage() {
        AppLanguage.applyToCore()
        core.paywall = AppRecipe.paywall()
        badges = BadgeStore(badges: AppRecipe.badges)
        session.syncLive()
        Task { await TechniqueReminders.renew() }
    }

    var body: some Scene {
        WindowGroup {
            SetfolioRoot()
            .environment(core)
            .environment(\.calendar, TextLanguage.calendar)
            .environment(planStore)
            .environment(badges)
            .environment(session)
            .environment(launcher)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppLanguage.locale)
            .tint(Brand.ink)
            .id(language)
            .onChange(of: language) { _, _ in followLanguage() }
        }
        .modelContainer(for: [TechniqueCheck.self, DrillLog.self, Workout.self, Routine.self, CustomLift.self, BodyMeasure.self])
    }
}

/// Ist die App gerade offen, zeigt iOS eine fällige Mitteilung nur, wenn die App es ausdrücklich will. Sonst gingen die Erinnerung ans
/// Üben und die vor dem Ende des Gratis-Tests verloren.
final class OpenAppReminders: NSObject, UNUserNotificationCenterDelegate {
    /// Die Mitteilungszentrale hält ihren Delegaten nicht fest.
    static let shared = OpenAppReminders()

    /// Das Ende der Pause zeigt die offene App selbst (Uhr und Vibration).
    static func options(for id: String) -> UNNotificationPresentationOptions {
        id == RestAlert.id ? [] : [.banner, .list, .sound]
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler(Self.options(for: notification.request.identifier))
    }
}
