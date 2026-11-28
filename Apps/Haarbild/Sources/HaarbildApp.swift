import SwiftUI
import SwiftData
import PhotoCore

@main
struct HaarbildApp: App {
    @State private var core: CoreServices
    @State private var planStore: PlanStore
    @State private var badges = BadgeStore(badges: AppRecipe.badges)

    init() {
        let demo = Bundle.main.url(forResource: "DemoHairCheck", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        let store = PlanStore()
        _planStore = State(initialValue: store)
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall(plan: store.plan), demoResult: demo))
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { answers in
                    let plan = HairPlan.make(from: answers)
                    planStore.plan = plan
                    core.paywall = AppRecipe.paywall(plan: plan)
                },
                plan: { _, next in
                    PlanRevealView(onContinue: next)
                },
                main: {
                    RootView()
                }
            )
            .environment(core)
            .environment(planStore)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
        }
        .modelContainer(for: [HairCheck.self, CareLog.self, Treatment.self])
    }
}
