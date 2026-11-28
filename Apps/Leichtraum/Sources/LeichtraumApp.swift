import SwiftUI
import SwiftData
import PhotoCore

@main
struct LeichtraumApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)

    init() {
        let demo = Bundle.main.url(forResource: "DemoPlan", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { _ in },
                plan: { answers, next in
                    PlanIntroView(answers: answers, onContinue: next)
                },
                main: { RootView() }
            )
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
        }
        .modelContainer(for: [Space.self, FocusSession.self])
    }
}

/// Abzeichen und Kennzahlen über alle Räume.
@MainActor
enum Achievements {
    static func letGoTotal(_ spaces: [Space]) -> Int { spaces.reduce(0) { $0 + $1.letGoDone } }

    static func minutesTotal(_ sessions: [FocusSession]) -> Int { sessions.reduce(0) { $0 + $1.minutes } }

    static func sessionsThisWeek(_ sessions: [FocusSession]) -> Int {
        sessions.filter { Calendar.current.isDate($0.date, equalTo: .now, toGranularity: .weekOfYear) }.count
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
        badges.evaluate("streak_7", when: Streaks.compute(dates: sessions.map(\.date)).current >= 7)
    }
}
