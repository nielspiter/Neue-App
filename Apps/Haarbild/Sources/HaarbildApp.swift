import SwiftUI
import SwiftData
import PhotoCore

@main
struct HaarbildApp: App {
    @State private var core: CoreServices
    @State private var planStore: PlanStore
    @State private var badges: BadgeStore
    /// Sprachauswahl unter „Ich“: Der Wechsel zeichnet die ganze App neu, ohne Neustart.
    @AppStorage(AppLang.key) private var language = ""

    @MainActor init() {
        AppLang.applyToCore()
        HairReport.removeOldFiles()
        let store = PlanStore()
        _planStore = State(initialValue: store)
        _core = State(initialValue: AppRecipe.services(plan: store.plan))
        _badges = State(initialValue: BadgeStore(badges: AppRecipe.badges))
        HairWidget.shareLanguage(AppLang.choice)
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { answers in
                    let fresh = HairPlan.make(from: answers)
                    // Wer den Fragebogen wiederholt, behält Beginn, Rhythmus und übernommene Vorschläge.
                    let plan = planStore.plan.map(fresh.keeping) ?? fresh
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
            .environment(\.onboardingHero, AnyView(Haarfeld(levels: AppRecipe.heroLevels, height: 190)))
            .environment(\.paywallHero, AnyView(Haarfeld(levels: AppRecipe.heroLevels, previous: AppRecipe.heroPrevious, height: 130)))
            .environment(\.locale, AppLang.locale)
            .id(language)
            .onChange(of: language) { _, new in
                // Auch Fenster von iOS (Kauf, Kamera-Frage) folgen ab dem nächsten Start der gewählten Sprache.
                if new.isEmpty {
                    UserDefaults.standard.removeObject(forKey: "AppleLanguages")
                } else {
                    UserDefaults.standard.set([new], forKey: "AppleLanguages")
                }
                AppLang.applyToCore()
                core = AppRecipe.services(plan: planStore.plan)
                badges = BadgeStore(badges: AppRecipe.badges)
                HairWidget.shareLanguage(new)
            }
        }
        .modelContainer(for: [HairCheck.self, CareLog.self, Treatment.self])
    }
}
