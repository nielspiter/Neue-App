import SwiftUI
import SwiftData
import UserNotifications
import PhotoCore

@main
struct LaechelcheckApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)

    init() {
        UNUserNotificationCenter.current().delegate = OpenAppReminders.shared
        ScreenshotSupport.seedAnswersIfRequested()
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: ScreenshotSupport.demoData()))
    }

    var body: some Scene {
        WindowGroup {
            EntryView()
                .environment(core)
                .environment(badges)
                .environment(\.theme, AppRecipe.theme)
                // Auch die Datumswähler zählen gregorianisch.
                .environment(\.calendar, TextLanguage.calendar)
                // Auch der Foto-Ablauf des Kerns zeigt diese Bezahlseite.
                .environment(\.paywallPage, { close in AnyView(PaywallPage(onClose: close)) })
        }
        .modelContainer(for: [SmileCheck.self, StainEntry.self])
    }
}

/// Beim ersten Start die Begrüßung mit den zwei Beispielfotos, danach die eigene Ziel-Seite, Fragebogen, Plan und App.
struct EntryView: View {
    static let welcomeKey = "laechelcheck.welcomeSeen"
    /// Schlüssel des Kerns: Bei dieser Frage beginnt der Fragebogen.
    static let questionKey = "core.onboarding.index"
    /// Schlüssel des Kerns: 0 = Fragebogen, 1 = Plan, 2 = App.
    @AppStorage("core.stage") private var stage = 0
    @AppStorage(EntryView.welcomeKey) private var isWelcomeSeen = false
    @State private var isGoalKnown = ScreenshotSupport.showsGoal ? false : OnboardingStore.load()["goal"] != nil

    /// „Aufhellen erst ab 18“ gelesen, danach folgt der Plan.
    @State private var isMinorRead = false
    /// Von dort zurück zum Geburtsjahr: Der Fragebogen beginnt dann nicht wieder ganz vorn.
    @State private var returnsToYear = false
    @State private var isMinorShot = ScreenshotSupport.showsMinor

    var body: some View {
        Group {
            if stage == 0 && !isWelcomeSeen && !ScreenshotSupport.skipsWelcome {
                WelcomeView { withAnimation(.easeInOut) { isWelcomeSeen = true } }
                    .transition(.opacity)
            } else if stage == 0 && !isGoalKnown && !ScreenshotSupport.skipsGoal {
                GoalView(onChoose: choose).transition(.opacity)
            } else if stage == 0 && isMinorShot {
                MinorView(onBack: { isMinorShot = false }, onContinue: { isMinorShot = false })
            } else {
                root.transition(.opacity)
            }
        }
        // „Begrüßung noch einmal zeigen“, „Fragebogen neu“ und „Alles löschen“ beginnen wieder ganz vorn.
        .onChange(of: stage) { old, new in
            if new == 0, old != 0 {
                isMinorRead = false
                if returnsToYear {
                    returnsToYear = false
                    return
                }
                isWelcomeSeen = false
                isGoalKnown = false
            }
        }
    }

    /// Die Ziel-Frage bleibt im Fragebogen (über „Zurück“ erreichbar), der beginnt aber gleich bei der zweiten.
    private func choose(_ goal: String) {
        var answers = OnboardingStore.load()
        answers["goal"] = goal
        OnboardingStore.save(answers)
        UserDefaults.standard.set(1, forKey: Self.questionKey)
        withAnimation(.easeInOut) { isGoalKnown = true }
    }

    /// Vom Hinweis „Aufhellen erst ab 18“ zurück zur Frage nach dem Geburtsjahr.
    private func backToYear() {
        let index = AppRecipe.flowQuestions.firstIndex { $0.id == "birthYear" } ?? 0
        UserDefaults.standard.set(index, forKey: Self.questionKey)
        returnsToYear = true
        withAnimation(.easeInOut) { stage = 0 }
    }

    private var root: some View {
        let isRead = isMinorRead
        return CoreRoot(
            questions: AppRecipe.flowQuestions,
            // Nach dem Geburtsjahr kommt je nach Ziel noch ein Hinweis vor dem Plan, darum „Weiter“ statt „Plan ansehen“.
            finishTitle: CoreText.current("common.continue"),
            onAnswers: { answers in
                DentistPlan.seedFromAnswers(answers)
                WhiteningPlan.seedFromAnswers(answers)
                PhotoRhythm.applyDefault(for: WhiteningPlan.method)
            },
            plan: { answers, next in
                if WhiteningPlan.losesGoal(answers), !isRead {
                    MinorView(onBack: backToYear, onContinue: { withAnimation(.easeInOut) { isMinorRead = true } })
                } else {
                    PlanView(answers: answers) {
                        // Nennt der Plan einen Termin beim Zahnarzt, ist hier klar, wofür die Mitteilung ist.
                        if DentistPlan.lastVisit != nil { Task { await DentistPlan.scheduleReminder(asks: true) } }
                        next()
                    }
                }
            },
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
