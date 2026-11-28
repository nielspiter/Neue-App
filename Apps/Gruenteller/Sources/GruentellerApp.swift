import SwiftUI
import SwiftData
import PhotoCore

@main
struct GruentellerApp: App {
    @State private var core: CoreServices
    @State private var targetsStore = TargetsStore()
    @State private var badges = BadgeStore(badges: AppRecipe.badges)

    init() {
        let demo = Bundle.main.url(forResource: "DemoPlate", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { answers in
                    targetsStore.targets = NutrientTargets.make(from: answers)
                },
                plan: { _, next in
                    TargetsRevealView(onContinue: next)
                },
                main: { RootView() }
            )
            .environment(core)
            .environment(targetsStore)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
        }
        .modelContainer(for: [Plate.self, SupplementLog.self, ShoppingItem.self])
    }
}
