import SwiftUI
import SwiftData
import PhotoCore

@main
struct LaechelcheckApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)

    init() {
        ScreenshotSupport.seedAnswersIfRequested()
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: ScreenshotSupport.demoData()))
    }

    var body: some Scene {
        WindowGroup {
            EntryView()
                .environment(core)
                .environment(badges)
                .environment(\.theme, AppRecipe.theme)
                // Auch der Foto-Ablauf des Kerns zeigt diese Bezahlseite.
                .environment(\.paywallPage, { close in AnyView(PaywallPage(onClose: close)) })
        }
        .modelContainer(for: [SmileCheck.self, StainEntry.self])
    }
}

/// Beim ersten Start die Begrüßung mit den zwei Beispielfotos, danach Fragebogen, Plan und App.
struct EntryView: View {
    static let welcomeKey = "laechelcheck.welcomeSeen"
    /// Schlüssel des Kerns: 0 = Fragebogen, 1 = Plan, 2 = App.
    @AppStorage("core.stage") private var stage = 0
    @AppStorage(EntryView.welcomeKey) private var isWelcomeSeen = false

    var body: some View {
        Group {
            if stage == 0 && !isWelcomeSeen && !ScreenshotSupport.skipsWelcome {
                WelcomeView { withAnimation(.easeInOut) { isWelcomeSeen = true } }
                    .transition(.opacity)
            } else {
                root.transition(.opacity)
            }
        }
        // „Begrüßung noch einmal zeigen“, „Fragebogen neu“ und „Alles löschen“ beginnen wieder ganz vorn.
        .onChange(of: stage) { old, new in
            if new == 0, old != 0 { isWelcomeSeen = false }
        }
    }

    private var root: some View {
        CoreRoot(
            questions: AppRecipe.questions,
            finishTitle: T("q.finish"),
            onAnswers: { answers in
                DentistPlan.seedFromAnswers(answers)
                WhiteningPlan.seedFromAnswers(answers)
                PhotoRhythm.intervalDays = WhiteningPlan.method == .none ? 28 : 7
            },
            plan: { answers, next in PlanView(answers: answers, onContinue: next) },
            main: { RootView() }
        )
    }
}
