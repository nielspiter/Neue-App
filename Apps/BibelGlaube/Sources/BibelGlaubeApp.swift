import SwiftUI
import SwiftData
import UserNotifications
import PhotoCore

@main
struct BibelGlaubeApp: App {
    @State private var core = AppRecipe.makeCore()
    @State private var badges = BadgeStore(badges: Achievements.badges)
    /// Sprachauswahl im Profil: Wechsel zeichnet die ganze App neu, ohne Neustart.
    @AppStorage(AppLang.key) private var language = ""
    /// Begrüßung gesehen? Danach geht es gleich in die App: Der Tagesvers steht nach einem Tipp da, ohne Pflichtfragen.
    @AppStorage(WelcomeView.seenKey) private var welcomed = false
    /// Stand des Einstiegs im Kern (0 = Begrüßung steht noch aus, 2 = App).
    @AppStorage(WelcomeView.stageKey) private var stage = 0
    /// Steigt erst, wenn auch die Kern-Texte in der neuen Sprache geladen sind.
    @State private var textVersion = 0

    init() {
        DemoData.freezeClock()
        FirstStart.skipOldQuestions()
        UNUserNotificationCenter.current().delegate = OpenAppReminders.shared
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if stage != FirstStart.done {
                    WelcomeView {
                        withAnimation {
                            welcomed = true
                            stage = FirstStart.done
                        }
                    }
                    .listTypeSize()
                    .transition(.opacity)
                } else {
                    root
                }
            }
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppLang.locale)
            // Auch die Auswahl des Starttags zeigt den gregorianischen Kalender.
            .environment(\.calendar, Calendar.autoupdatingCurrent.inGregorian)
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

    /// Fragen und Planvorschlag des Kerns kommen hier nie an die Reihe: Sie stehen freiwillig unter „Pläne“ (`PlanFinder`).
    private var root: some View {
        CoreRoot(
            questions: [],
            onAnswers: { _ in },
            plan: { _, _ in EmptyView() },
            main: { RootView() }
        )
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

/// Erster Start: Begrüßung, dann gleich „Heute“.
enum FirstStart {
    /// Wert des Kerns für „Einstieg fertig“.
    static let done = 2

    /// Wer in einer früheren Fassung mitten im Fragebogen oder beim Planvorschlag aufgehört hat, landet in der App.
    static func skipOldQuestions(defaults: UserDefaults = .standard) {
        let stage = defaults.integer(forKey: WelcomeView.stageKey)
        guard stage == 1 || (stage == 0 && defaults.bool(forKey: WelcomeView.seenKey)) else { return }
        defaults.set(done, forKey: WelcomeView.stageKey)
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
        badges.evaluate("streak_7", when: ReadingStats.best(days) >= 7)
        badges.evaluate("first_plan", when: plans.contains { $0.finishedAt != nil })
        badges.evaluate("notes_10", when: marks.filter(\.hasNote).count >= 10)
        // Bildschirmfotos (`-seedDemo YES`): Abzeichen still freischalten, ohne Banner über der Tageszahl.
        if UserDefaults.standard.bool(forKey: "seedDemo") { badges.justUnlocked = nil }
    }
}
