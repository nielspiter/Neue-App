import SwiftUI
import SwiftData
import PhotoCore

@main
struct BibelGlaubeApp: App {
    @State private var core = AppRecipe.makeCore()
    @State private var badges = BadgeStore(badges: Achievements.badges)
    /// Sprachauswahl im Profil: Wechsel zeichnet die ganze App neu, ohne Neustart.
    @AppStorage(AppLang.key) private var language = ""
    /// Begrüßung gesehen? Danach folgt der Fragebogen des Kerns.
    @AppStorage(WelcomeView.seenKey) private var welcomed = false
    /// Stand des Einstiegs im Kern (0 = Fragebogen).
    @AppStorage(WelcomeView.stageKey) private var stage = 0
    /// Steigt erst, wenn auch die Kern-Texte in der neuen Sprache geladen sind.
    @State private var textVersion = 0

    init() { DemoData.freezeClock() }

    var body: some Scene {
        WindowGroup {
            Group {
                // `-shotQuestions YES` (nur Bildschirmfotos): gleich der Fragebogen.
                if stage == 0 && !welcomed && !UserDefaults.standard.bool(forKey: "shotQuestions") {
                    WelcomeView { withAnimation { welcomed = true } }.transition(.opacity)
                } else {
                    root
                }
            }
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppLang.locale)
            // Größer als „Bedienungshilfen 3“ brächen lange Buchnamen mitten im Wort; der Bibeltext lässt sich im Leser
            // über „Aa“ noch weiter vergrößern.
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .id(textVersion)
            .onChange(of: language) { _, _ in
                badges = BadgeStore(badges: Achievements.badges)
                core = AppRecipe.makeCore()
                textVersion += 1
                Task { await ReminderPlanner.refresh() }
            }
        }
        .modelContainer(for: [VerseMark.self, Prayer.self, PlanEnrollment.self, ReadingDay.self, ReadChapter.self])
    }

    private var root: some View {
        CoreRoot(
            questions: AppRecipe.questions,
            finishTitle: T("q.finish"),
            onAnswers: { answers in
                let time = AppRecipe.reminderTime(answers)
                if let time {
                    let d = UserDefaults.standard
                    d.set(time.hour, forKey: Prefs.reminderHourKey)
                    d.set(time.minute, forKey: Prefs.reminderMinuteKey)
                }
                // „Ohne Erinnerung“ schaltet eine früher gewählte auch wirklich aus.
                ReminderPlanner.set(time != nil)
                if time == nil { Task { await ReminderPlanner.refresh() } }
            },
            plan: { answers, next in
                FirstPlanView(plan: AppRecipe.suggestedPlan(answers), onContinue: next)
            },
            main: { RootView() }
        )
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
        badges.evaluate("streak_7", when: ReadingStats.streak(days) >= 7)
        badges.evaluate("first_plan", when: plans.contains { $0.finishedAt != nil })
        badges.evaluate("notes_10", when: marks.filter(\.hasNote).count >= 10)
        // Bildschirmfotos (`-seedDemo YES`): Abzeichen still freischalten, ohne Banner über der Tageszahl.
        if UserDefaults.standard.bool(forKey: "seedDemo") { badges.justUnlocked = nil }
    }
}
