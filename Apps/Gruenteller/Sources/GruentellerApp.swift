import SwiftUI
import SwiftData
import PhotoCore

@main
struct GruentellerApp: App {
    @State private var core: CoreServices
    @State private var targetsStore = TargetsStore()
    @State private var badges = BadgeStore(badges: AppRecipe.badges)

    init() {
        ScreenshotSupport.seedAnswersIfRequested()
        let demo = Bundle.main.url(forResource: "DemoPlate", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
    }

    var body: some Scene {
        WindowGroup {
            AppEntry {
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
            }
            .environment(core)
            .environment(targetsStore)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
            // Eigene Bezahlseite überall, auch im Foto-Ablauf des Kerns.
            .environment(\.paywallPage, { close in AnyView(PlatePaywall(onClose: close)) })
            // Letzte Seite des Fragebogens: der noch leere Teller statt eines Symbols.
            .environment(\.onboardingHero, AnyView(PlateView(radius: 96).accessibilityHidden(true)))
        }
        .modelContainer(for: [Plate.self, SupplementLog.self, ShoppingItem.self])
    }
}
