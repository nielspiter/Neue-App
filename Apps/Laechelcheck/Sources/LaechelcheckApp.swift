import SwiftUI
import SwiftData
import PhotoCore

@main
struct LaechelcheckApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)

    init() {
        let demo = Bundle.main.url(forResource: "DemoSmile", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        ScreenshotSupport.seedAnswersIfRequested()
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
    }

    var body: some Scene {
        WindowGroup {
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
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
        }
        .modelContainer(for: [SmileCheck.self, StainEntry.self])
    }
}
