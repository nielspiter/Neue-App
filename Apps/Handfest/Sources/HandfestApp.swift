import SwiftUI
import PhotoCore

@main
struct HandfestApp: App {
    @State private var core: CoreServices
    @State private var store = BillingStore()

    init() {
        let demo = Bundle.main.url(forResource: "DemoRepair", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        ScreenshotSupport.seedAnswersIfRequested()
        SharedFiles.removeAll()  // geteilte Dateien vom letzten Mal
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
        CoreTexts.apply()
        AppFont.applyToNavigationBar()
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { answers in AppRecipe.apply(answers, to: store) },
                plan: { answers, next in
                    BusinessPlanView(answers: answers, onContinue: next)
                },
                main: { RootView() }
            )
            .environment(core)
            .environment(store)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.onboardingHero, AnyView(WelcomeSheet()))
            .font(.app(.body))
            .environment(\.locale, LanguageSettings.shared.locale)
        }
    }
}
