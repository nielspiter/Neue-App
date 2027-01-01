import SwiftUI
import SwiftData
import UserNotifications
import PhotoCore

@main
struct AspektaApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    /// Gewählte Sprache: Wechsel zeichnet die App-Bildschirme sofort neu.
    @AppStorage(AspektaLanguage.key) private var language = ""
    /// Stufe des Einstiegs im Kern (0 = Begrüßung, 1 = Geburtsdaten, 2 = App).
    @AppStorage("core.stage") private var stage = 0

    init() {
        UNUserNotificationCenter.current().delegate = OpenAppReminders.shared
        // Reste einer früheren Weitergabe gehören nicht aufs Gerät.
        DiaryExport.removeFile()
        _core = State(initialValue: Self.makeCore())
        CoreText.apply(language: AspektaLanguage.effective)
    }

    static func makeCore() -> CoreServices {
        CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: AppRecipe.demoResult())
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if WelcomeView.isShown(stage: stage) {
                    WelcomeView { withAnimation(.easeInOut) { stage = WelcomeView.nextStage } }.transition(.opacity)
                } else {
                    CoreRoot(
                        // Kein Fragebogen: Vor dem ersten Horoskop wird nur gefragt, was die Rechnung braucht.
                        questions: [],
                        onAnswers: { _ in },
                        // Plan-Seite des Kerns = Geburtsdaten eingeben (bleiben auf dem Gerät).
                        plan: { _, next in BirthSetupView(onDone: next) },
                        main: { RootContainer() }
                    )
                }
            }
            // Neue Sprache: allgemeine Seiten, Bezahlseite und Abzeichen sprechen sie sofort. Der Kaufstand bleibt, wie er ist.
            .onChange(of: language) { _, _ in
                CoreText.apply(language: AspektaLanguage.effective, overrides: AppRecipe.coreTexts)
                core.paywall = AppRecipe.paywall
                badges = BadgeStore(badges: AppRecipe.badges)
            }
            .environment(\.paywallPage, { close in AnyView(AspektaPaywall(onClose: close)) })
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AspektaLanguage.locale)
            .tint(Ink.midnight)
        }
        .modelContainer(for: [DiaryEntry.self, Companion.self])
    }
}

/// Ohne das zeigt iOS eine fällige Mitteilung (Tagessatz, Ende der Gratis-Tage) nicht, solange die App offen ist.
final class OpenAppReminders: NSObject, UNUserNotificationCenterDelegate {
    /// Die Mitteilungszentrale hält ihren Delegaten nicht fest.
    static let shared = OpenAppReminders()

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound])
    }
}

/// Abzeichen nach jeder Änderung prüfen.
@MainActor
enum Achievements {
    /// `days`: Tage mit Eintrag. Mehrere Einträge an einem Tag zählen einmal.
    static func evaluate(days: Int, companions: Int, badges: BadgeStore) {
        badges.evaluate("first_entry", when: days >= 1)
        badges.evaluate("entries_14", when: days >= 14)
        badges.evaluate("entries_28", when: days >= 28)
        badges.evaluate("compare_1", when: companions >= 1)
    }
}
