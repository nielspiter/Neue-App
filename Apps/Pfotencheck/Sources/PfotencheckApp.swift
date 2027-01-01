import SwiftUI
import SwiftData
import UserNotifications
import PhotoCore

@main
struct PfotencheckApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    @State private var tab = "home"
    /// Sprachauswahl im Profil: Ein Wechsel zeichnet die ganze App neu, ohne Neustart.
    @AppStorage(AppLang.key) private var language = ""

    @MainActor init() {
        UNUserNotificationCenter.current().delegate = OpenAppReminders.shared
        _core = State(initialValue: AppRecipe.services())
    }

    var body: some Scene {
        WindowGroup {
            WelcomeGate {
                CoreRoot(
                    // Die Fragen stellt `PetQuestions` im Vorraum; der Kern beginnt beim Anlegen des Tiers.
                    questions: [],
                    onAnswers: { _ in },
                    plan: { answers, next in
                        PetSetupView(answers: answers, onContinue: next)
                    },
                    main: { RootView(tab: $tab) }
                )
            }
            .environment(core)
            .environment(\.calendar, TextLanguage.calendar)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.paywallPage, { close in AnyView(PaywallPage(onClose: close)) })
            .environment(\.locale, AppLang.locale)
            .id(language)
            .onChange(of: language) { _, new in
                // Auch Fenster von iOS (Kauf, Kamera-Frage) folgen ab dem nächsten Start der gewählten Sprache.
                if new.isEmpty {
                    UserDefaults.standard.removeObject(forKey: "AppleLanguages")
                } else {
                    UserDefaults.standard.set([new], forKey: "AppleLanguages")
                }
                // Der Kern liest seine Texte nur beim Anlegen: Dienste mit den Texten der neuen Sprache neu erzeugen.
                core = AppRecipe.services()
                badges = BadgeStore(badges: AppRecipe.badges)
            }
        }
        .modelContainer(for: [Pet.self, HealthCheck.self])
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

/// Abzeichen. Belohnt Vorsorge und Nachkontrolle, nie "viele Probleme".
@MainActor
enum Achievements {
    static func evaluate(context: ModelContext, badges: BadgeStore) {
        let checks = (try? context.fetch(FetchDescriptor<HealthCheck>())) ?? []
        let pets = (try? context.fetch(FetchDescriptor<Pet>())) ?? []
        badges.evaluate("first_check", when: !checks.isEmpty)
        badges.evaluate("follow_up", when: checks.contains { $0.followUpOfID != nil || $0.followUpDone })
        let allRound = pets.contains { pet in Set(checks.filter { $0.petID == pet.id }.map(\.areaRaw)).count >= 4 }
        badges.evaluate("all_round", when: allRound)
        badges.evaluate("checkup", when: pets.contains { pet in
            guard let last = pet.lastCheckup else { return false }
            return last > pet.createdAt.addingTimeInterval(-60)
        })
        badges.evaluate("checks_10", when: checks.count >= 10)
        badges.evaluate("family", when: pets.count >= 2)
        // Keine Feier über einem Ergebnis: Die Abzeichen stehen still im Profil.
        badges.justUnlocked = nil
    }
}
