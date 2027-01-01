import SwiftUI
import SwiftData
import UserNotifications
import PhotoCore

@main
struct EntdeckerfuchsApp: App {
    @State private var core: CoreServices
    @State private var badges: BadgeStore
    @AppStorage(AppLang.key) private var language = ""
    /// Zählt „Alle Daten löschen“: Danach baut sich die App neu auf und kennt keine alten Antworten mehr.
    @AppStorage(Prefs.resets) private var resets = 0
    @AppStorage(Prefs.seenWelcome) private var seenWelcome = false
    /// Stand der Einrichtung, gespeichert vom Kern (0 = Fragebogen noch offen, 1 = Einrichtung durch die Eltern).
    @AppStorage("core.stage") private var coreStage = 0

    /// Die drei Fragen zeigt die App selbst (`FoxQuestions`), danach übernimmt der Kern bei Stufe 1 (Einrichtung).
    private var asking: Bool { coreStage == 0 }

    init() {
        UNUserNotificationCenter.current().delegate = OpenAppReminders.shared
        ExplorerBook.removeOldFiles()
        _core = State(initialValue: Self.makeCore())
        _badges = State(initialValue: BadgeStore(badges: AppRecipe.badges))
    }

    /// Dienste des Kerns mit Texten in der gewählten Sprache.
    @MainActor
    private static func makeCore() -> CoreServices {
        // Kern-Texte, Datum und die Sprache der KI-Antworten folgen sofort der Wahl in der App.
        CoreText.apply(language: AppLang.effective)
        let core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: DemoData.forShots)
        // Die Bezahlseite des Kerns bleibt immer zu: Diese App zeigt ihre eigene, nur hinter der Elternsperre.
        core.isPaywallPresented = false
        // Bildschirmfotos: `-shotStage 0` zeigt die Begrüßung, mit `-shotQuestion` gleich die Fragen.
        if ShotArgs.string("shotStage") == "0" {
            UserDefaults.standard.set(ShotArgs.string("shotQuestion") != nil, forKey: Prefs.seenWelcome)
        }
        return core
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if coreStage == 0, !seenWelcome {
                    WelcomePage { withAnimation(.easeInOut) { seenWelcome = true } }
                } else {
                    if asking {
                        FoxQuestions(questions: AppRecipe.questions) { coreStage = 1 }
                    } else {
                        CoreRoot(
                            questions: AppRecipe.questions,
                            finishTitle: T("q.finish"),
                            onAnswers: { _ in },
                            // Platz "persönlicher Plan": hier richten die Eltern die App ein (Elternsperre, Zustimmung).
                            plan: { _, next in ParentSetupView(onContinue: next) },
                            main: { RootView() }
                        )
                    }
                }
            }
            // Neue Sprache oder alles gelöscht: alle Ansichten neu aufbauen.
            .id("\(language)-\(resets)")
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppLang.locale)
            .onChange(of: language) { _, _ in
                core = Self.makeCore()
                badges = BadgeStore(badges: AppRecipe.badges)
                Task {
                    await WeekendReminder.refreshTexts()
                    await TrialReminder.refreshTexts()
                }
            }
        }
        .modelContainer(for: Find.self)
    }
}

/// Ist die App gerade offen, zeigt iOS eine fällige Mitteilung nur, wenn die App es ausdrücklich will. Sonst ginge die zugesagte
/// Erinnerung vor der ersten Abbuchung verloren.
final class OpenAppReminders: NSObject, UNUserNotificationCenterDelegate {
    /// Die Mitteilungszentrale hält ihren Delegaten nicht fest.
    static let shared = OpenAppReminders()

    /// Der Samstags-Tipp ist für die Eltern: Spielt das Kind gerade, wartet er still in der Mitteilungszentrale.
    static func options(for id: String) -> UNNotificationPresentationOptions {
        id == TrialReminder.id ? [.banner, .list, .sound] : [.list]
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler(Self.options(for: notification.request.identifier))
    }
}

/// Abzeichen auswerten. Keine Serien, die verfallen, und nichts, was nur mit Abo geht.
@MainActor
enum Achievements {
    static func evaluate(finds: [Find], badges: BadgeStore) {
        badges.evaluate("first", when: !finds.isEmpty)
        badges.evaluate("five", when: finds.count >= 5)
        badges.evaluate("twenty", when: finds.count >= 20)
        badges.evaluate("animals", when: finds.filter { $0.category == .animals }.count >= 3)
        badges.evaluate("vehicles", when: finds.filter { $0.category == .vehicles }.count >= 3)
        badges.evaluate("plants", when: finds.filter { $0.category == .plants }.count >= 3)
        for category in [FindCategory.nature, .home, .food, .tech, .buildings, .toys] {
            badges.evaluate(category.rawValue, when: finds.filter { $0.category == category }.count >= 3)
        }
        let month = MonthChallenge.ofTheMonth()
        badges.evaluate("month", when: month.progress(finds: finds) >= month.target)
        badges.evaluate("allpages", when: Set(finds.map(\.category)).count == FindCategory.allCases.count)
        badges.evaluate("quiz", when: finds.reduce(0) { $0 + $1.quizCorrect } >= 10)
        badges.evaluate("mission", when: finds.contains { find in
            Mission.ofTheDay(find.date).isMet(by: find)
        })
    }

    static func evaluate(context: ModelContext, badges: BadgeStore) {
        let all = (try? context.fetch(FetchDescriptor<Find>())) ?? []
        evaluate(finds: all, badges: badges)
    }
}
