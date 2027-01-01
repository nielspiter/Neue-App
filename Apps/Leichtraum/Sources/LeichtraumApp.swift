import SwiftUI
import SwiftData
import UserNotifications
import PhotoCore

@main
struct LeichtraumApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    @AppStorage(WelcomePage.key) private var welcomed = false
    /// Stufe des Kerns: 0 = Fragen noch nicht beantwortet.
    @AppStorage("core.stage") private var stage = 0

    init() {
        UNUserNotificationCenter.current().delegate = OpenAppReminders.shared
        // Texte des Kerns, Antwort der KI und Vorlesestimme in der Sprache, in der die App gerade spricht.
        CoreText.apply(language: AppText.language)
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: ServiceGate.demoResult()))
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if stage == 0 && !welcomed {
                    WelcomePage { withAnimation(.easeInOut) { welcomed = true } }
                } else if stage == 0 {
                    QuestionsPage(questions: AppRecipe.questions) { answers in
                        OnboardingStore.save(answers)
                        // Eine neue Antwort auf die Zeit-Frage gilt sofort, auch wenn vorher ein eigenes Limit gewählt war.
                        UserDefaults.standard.set(0, forKey: AppRecipe.limitKey)
                        withAnimation(.easeInOut) { stage = 1 }
                    }
                } else {
                    CoreRoot(
                        questions: AppRecipe.questions,
                        finishTitle: T("q.finish"),
                        onAnswers: { _ in UserDefaults.standard.set(0, forKey: AppRecipe.limitKey) },
                        plan: { answers, next in
                            PlanIntroView(answers: answers, onContinue: next)
                        },
                        main: { RootView() }
                    )
                }
            }
            .shotSize()
            .tellsWhenNotSaved()
            // Beginnt der Fragebogen später neu, kommt auch die erste Seite wieder.
            .onChange(of: stage) { _, new in if new != 0 { welcomed = false } }
            .environment(\.paywallPage, { close in AnyView(LeichtPaywall(onClose: close)) })
            .environment(core)
            .environment(\.calendar, TextLanguage.calendar)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
        }
        .modelContainer(for: [Space.self, FocusSession.self])
    }
}

/// Ist die App gerade offen, zeigt iOS eine fällige Mitteilung nur, wenn die App es ausdrücklich will. Sonst ginge die zugesagte
/// Erinnerung vor der ersten Abbuchung verloren.
final class OpenAppReminders: NSObject, UNUserNotificationCenterDelegate {
    /// Die Mitteilungszentrale hält ihren Delegaten nicht fest.
    static let shared = OpenAppReminders()

    /// Die Uhr meldet sich in der offenen App selbst, mit Ton und eigener Seite.
    static func options(for id: String) -> UNNotificationPresentationOptions {
        id == FocusTimerView.reminderID ? [] : [.banner, .list, .sound]
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler(Self.options(for: notification.request.identifier))
    }
}

/// Abzeichen und Kennzahlen über alle Räume.
@MainActor
enum Achievements {
    static func letGoTotal(_ spaces: [Space]) -> Int { spaces.reduce(0) { $0 + $1.letGoDone } }

    static func minutesTotal(_ sessions: [FocusSession]) -> Int { sessions.reduce(0) { $0 + $1.minutes } }

    static func sessionsThisWeek(_ sessions: [FocusSession]) -> Int {
        sessions.filter { TextLanguage.calendar.isDate($0.date, equalTo: .now, toGranularity: .weekOfYear) }.count
    }

    static func evaluate(context: ModelContext, badges: BadgeStore) {
        let spaces = (try? context.fetch(FetchDescriptor<Space>())) ?? []
        let sessions = (try? context.fetch(FetchDescriptor<FocusSession>())) ?? []
        let letGo = letGoTotal(spaces)
        badges.evaluate("first_space", when: !spaces.isEmpty)
        badges.evaluate("first_session", when: !sessions.isEmpty)
        badges.evaluate("sessions_10", when: sessions.count >= 10)
        badges.evaluate("letgo_25", when: letGo >= 25)
        badges.evaluate("letgo_100", when: letGo >= 100)
        badges.evaluate("space_done", when: spaces.contains { $0.isFinished })
        badges.evaluate("streak_7", when: Tally.gentleStreak(sessions.map(\.date)) >= 7)
    }
}
