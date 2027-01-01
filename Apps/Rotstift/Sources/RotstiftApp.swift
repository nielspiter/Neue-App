import SwiftUI
import SwiftData
import UserNotifications
import PhotoCore

@main
struct RotstiftApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    /// Gewählte Sprache (Profil → Sprache); ein Wechsel zeichnet alles neu.
    @AppStorage(AppSprache.key) private var language = ""
    /// Offener Reiter: liegt hier oben, damit ein Sprachwechsel im Profil nicht auf „Heute“ zurückwirft.
    @State private var tab = "home"

    init() {
        UNUserNotificationCenter.current().delegate = OpenAppReminders.shared
        AppSprache.syncCore()
        // PDFs vom letzten Teilen nicht liegen lassen.
        LocalTraces.clearSheets()
        // Nur für das Bildschirmfoto der Schwärz-Vorschau (`-shotRedact YES -qaPhoto qa-schwaerzen.jpg`):
        // Zustimmung als gegeben setzen und den Foto-Ablauf sofort öffnen, damit die Vorschau erscheint.
        if ScreenshotSupport.showsRedaction { AIConsent.give(for: AppRecipe.config.aiService) }
        let services = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: ScreenshotSupport.demoResult)
        if ScreenshotSupport.showsRedaction { services.wantsImmediateScan = true }
        _core = State(initialValue: services)
    }

    var body: some Scene {
        WindowGroup {
            let _ = AppSprache.syncCore()
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { _ in },
                // Bei diesem Einstieg gibt es keine Plan-Seite: nach der Begrüßung kommt sofort das erste Foto.
                plan: { _, next in Color.clear.onAppear(perform: next) },
                main: { RootView(tab: $tab) }
            )
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppSprache.locale)
            .environment(\.onboardingHero, AnyView(WelcomeHero()))
            .environment(\.consentHero, AnyView(ConsentHero()))
            // Eigene Bezahlseite; Kauf, Wiederherstellen und Erinnerung laufen über den Kern.
            .environment(\.paywallPage, { close in AnyView(PremiumPage(onClose: close)) })
            .id(language)
            // Schrift wächst bis gut zur doppelten Größe mit; darüber zerfielen auch kurze Wörter in Bruchstücke.
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .onChange(of: language) { _, _ in
                AppSprache.syncCore()
                core.paywall = AppRecipe.paywall
                badges = BadgeStore(badges: AppRecipe.badges)
            }
        }
        .modelContainer(for: Correction.self)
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
