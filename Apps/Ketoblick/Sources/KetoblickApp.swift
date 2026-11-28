import SwiftUI
import SwiftData
import PhotoCore

@main
struct KetoblickApp: App {
    @State private var core: CoreServices
    @State private var planStore: PlanStore
    @State private var badges = BadgeStore(badges: Recipe.badges)

    init() {
        let demo = Bundle.main.url(forResource: "DemoKeto", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        let store = PlanStore()
        _planStore = State(initialValue: store)
        _core = State(initialValue: CoreServices(config: Recipe.config, paywall: Recipe.paywall(plan: store.plan), demoResult: demo))
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: Recipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { answers in
                    let plan = KetoPlan.make(from: answers)
                    planStore.plan = plan
                    core.paywall = Recipe.paywall(plan: plan)
                },
                plan: { _, next in
                    KetoPlanView(onContinue: next)
                },
                main: {
                    RootView()
                }
            )
            .environment(core)
            .environment(planStore)
            .environment(badges)
            .environment(\.theme, Recipe.theme)
        }
        .modelContainer(for: KetoMeal.self)
    }
}
