import SwiftUI
import SwiftData
import UserNotifications
import PhotoCore

@main
struct ZutatenklarApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    /// Gewählte Sprache (Profil → Sprache): zeichnet alles neu, auch Abzeichen und Bezahlseite.
    @AppStorage(AppLanguageChoice.defaultsKey) private var language = ""

    /// Einstieg gesehen; `core.stage` ist der Stand im Kern (0 = noch vor der ersten Frage).
    @AppStorage(IntroView.storageKey) private var introSeen = false
    @AppStorage("core.stage") private var stage = 0

    init() {
        UNUserNotificationCenter.current().delegate = OpenAppReminders.shared
        // Bildschirmfotos: `-shotStage 0` zeigt den Einstieg, mit `-shotQuestion n` gleich die Fragen danach.
        let defaults = UserDefaults.standard
        if defaults.string(forKey: "shotStage") == "0" {
            defaults.set(defaults.object(forKey: "shotQuestion") != nil, forKey: IntroView.storageKey)
        }
        AppLanguageChoice.syncCore()
        // Nur für Bildschirmfotos: Ohne Dienst-Adresse bekäme sonst jedes eigene Foto das Beispiel als Ergebnis.
        let demo = !ScanService.usesSample() ? nil : Bundle.main.url(forResource: "DemoLabel", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
    }

    var body: some Scene {
        WindowGroup {
            // Vor dem Zeichnen: Nach einem Sprachwechsel sprechen auch die gemeinsamen Bildschirme sofort die neue Sprache.
            let _ = AppLanguageChoice.syncCore()
            Group {
                if IntroView.isDue(stage: stage, seen: introSeen) {
                    IntroView { withAnimation(.easeInOut(duration: 0.25)) { introSeen = true } }
                        .shotScreen("einstieg")
                } else if stage == 0 {
                    // Eigene Fragenseiten statt der Kacheln des Kerns; danach übernimmt der Kern (1 = Prüfprofil).
                    QuestionsView { answers in
                        DietProfile(answers: answers).save()
                        withAnimation(.easeInOut(duration: 0.25)) { stage = 1 }
                    }
                } else {
                    CoreRoot(
                        questions: AppRecipe.questions,
                        finishTitle: T("q.finish"),
                        onAnswers: { answers in DietProfile(answers: answers).save() },
                        plan: { answers, next in
                            PlanView(profile: DietProfile(answers: answers), onContinue: { PlanView.startFirstCheck(core, then: next) })
                        },
                        main: { RootView() }
                    )
                }
            }
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppLanguageChoice.locale)
            .environment(\.paywallPage, { close in AnyView(ListintaPaywall(onClose: close)) })
            // Darüber passen lange Zutatennamen in keine Zeile mehr und brächen mitten im Wort um.
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .onChange(of: language) { _, _ in
                core.paywall = AppRecipe.paywall
                badges = BadgeStore(badges: AppRecipe.badges)
            }
        }
        .modelContainer(for: Check.self)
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

/// Abzeichen. Belohnt Sorgfalt (nachfragen, Antwort eintragen), nie "viele rote Produkte".
@MainActor
enum Achievements {
    static func evaluate(checks: [Check], badges: BadgeStore) {
        badges.evaluate("first_check", when: !checks.isEmpty)
        badges.evaluate("checks_10", when: checks.count >= 10)
        badges.evaluate("asked", when: checks.contains { $0.askedMakerAt != nil })
        badges.evaluate("answered", when: checks.contains { $0.makerAnswered })
        badges.evaluate("shelf_5", when: checks.filter(\.onShelf).count >= 5)
        let device = AppLanguageChoice.current
        badges.evaluate("abroad", when: checks.contains { check in
            let code = check.reading?.product.labelLanguage.lowercased().prefix(2) ?? ""
            return !code.isEmpty && code != device.prefix(2)
        })
    }

    static func evaluate(context: ModelContext, badges: BadgeStore) {
        evaluate(checks: (try? context.fetch(FetchDescriptor<Check>())) ?? [], badges: badges)
    }
}

/// Einmalige Erinnerung, ob der Hersteller geantwortet hat (lokal auf dem iPhone).
enum AnswerReminder {
    /// Vorsilbe aller Erinnerungen dieser App; darüber werden sie beim Löschen aller Daten gefunden.
    static let prefix = "zutatenklar.answer."
    static let days = 7

    /// Kennung der Erinnerung; wird beim ersten Mal vergeben und mit der Prüfung gespeichert.
    static func identifier(for check: Check) -> String {
        if check.reminderID.isEmpty { check.reminderID = UUID().uuidString }
        return prefix + check.reminderID
    }

    /// `true`, wenn die Erinnerung wirklich geplant ist (Mitteilungen erlaubt).
    @MainActor static func schedule(for check: Check) async -> Bool {
        let defaults = UserDefaults.standard
        guard !defaults.bool(forKey: "shotScan"), !defaults.bool(forKey: "seedDemo") else { return false }
        let id = identifier(for: check)
        let body = T("rem.answer", check.productName.isEmpty ? T("product.unknown") : check.productName)
        guard await Reminders.requestPermission() else { return false }
        await Reminders.scheduleOnce(id: id, afterDays: days, hour: 18, title: AppRecipe.config.displayName, body: body)
        return true
    }

    /// Antwort eingetragen oder Prüfung gelöscht: nicht mehr erinnern.
    static func cancel(for check: Check) { cancel(reminderID: check.reminderID) }

    /// Nach dem Löschen: Dann lässt sich die Prüfung selbst nicht mehr lesen.
    static func cancel(reminderID: String) {
        guard !reminderID.isEmpty else { return }
        Reminders.cancel([prefix + reminderID])
    }

    /// Alle Erinnerungen dieser App, auch die mit alten Kennungen.
    static func cancelAll() {
        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { requests in
            center.removePendingNotificationRequests(withIdentifiers: requests.map(\.identifier).filter { $0.hasPrefix(prefix) })
        }
        center.getDeliveredNotifications { delivered in
            center.removeDeliveredNotifications(withIdentifiers: delivered.map(\.request.identifier).filter { $0.hasPrefix(prefix) })
        }
    }
}
