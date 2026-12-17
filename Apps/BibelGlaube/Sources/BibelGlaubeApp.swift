import SwiftUI
import SwiftData
import PhotoCore

@main
struct BibelGlaubeApp: App {
    @State private var core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
    @State private var badges = BadgeStore(badges: Achievements.badges)
    /// Sprachauswahl im Profil: Wechsel zeichnet die ganze App neu, ohne Neustart.
    @AppStorage(AppLang.key) private var language = ""

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { answers in
                    if let time = AppRecipe.reminderTime(answers) {
                        let d = UserDefaults.standard
                        d.set(true, forKey: Prefs.reminderOnKey)
                        d.set(time.hour, forKey: Prefs.reminderHourKey)
                        d.set(time.minute, forKey: Prefs.reminderMinuteKey)
                    }
                },
                plan: { answers, next in
                    FirstPlanView(plan: AppRecipe.suggestedPlan(answers), onContinue: next)
                },
                main: { RootView() }
            )
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppLang.locale)
            .id(language)
            .onChange(of: language) { _, _ in
                badges = BadgeStore(badges: Achievements.badges)
                core.paywall = AppRecipe.paywall
                Task { await ReminderPlanner.refresh() }
            }
        }
        .modelContainer(for: [VerseMark.self, Prayer.self, PlanEnrollment.self, ReadingDay.self])
    }
}

/// Abzeichen (ruhig gehalten: Lesen, nicht Leisten).
@MainActor
enum Achievements {
    static var badges: [Badge] { [
        Badge(id: "first_day", title: T("badge.first_day"), detail: T("badge.first_day.d"), systemImage: "book"),
        Badge(id: "streak_7", title: T("badge.streak_7"), detail: T("badge.streak_7.d"), systemImage: "flame"),
        Badge(id: "first_plan", title: T("badge.first_plan"), detail: T("badge.first_plan.d"), systemImage: "checkmark.seal"),
        Badge(id: "notes_10", title: T("badge.notes_10"), detail: T("badge.notes_10.d"), systemImage: "note.text")
    ] }

    static func evaluate(context: ModelContext, badges: BadgeStore) {
        let days = (try? context.fetch(FetchDescriptor<ReadingDay>())) ?? []
        let plans = (try? context.fetch(FetchDescriptor<PlanEnrollment>())) ?? []
        let marks = (try? context.fetch(FetchDescriptor<VerseMark>())) ?? []
        badges.evaluate("first_day", when: !days.isEmpty)
        badges.evaluate("streak_7", when: Streaks.compute(dates: days.map(\.day)).current >= 7)
        badges.evaluate("first_plan", when: plans.contains { $0.finishedAt != nil })
        badges.evaluate("notes_10", when: marks.filter(\.hasNote).count >= 10)
        // Bildschirmfotos (`-seedDemo YES`): Abzeichen still freischalten, ohne Banner über der Tageszahl.
        if UserDefaults.standard.bool(forKey: "seedDemo") { badges.justUnlocked = nil }
    }
}
