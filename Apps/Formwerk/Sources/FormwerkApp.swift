import SwiftUI
import SwiftData
import PhotoCore

@main
struct FormwerkApp: App {
    @State private var core: CoreServices
    @State private var planStore: PlanStore
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    @State private var lock = AppLock()
    @AppStorage(FormLanguage.key) private var language = ""
    private let container: ModelContainer
    private let isPersistent: Bool

    init() {
        let store = PlanStore()
        let opened = FormStore.open()
        container = opened.container
        isPersistent = opened.isPersistent
        // Reste vom letzten Teilen (Tabelle, Bilder) liegen nie länger als bis zum nächsten Start.
        PhotoVault.clearTemporaryFiles()
        PhotoVault.tidyAnswerCache()
        FormLanguage.applyToCore()
        _planStore = State(initialValue: store)
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall(plan: store.plan),
                                                 demoResult: AppRecipe.demoResult))
    }

    var body: some Scene {
        WindowGroup {
            root
                .onChange(of: language) { _, _ in
                    core.paywall = AppRecipe.paywall(plan: planStore.plan)
                    badges = BadgeStore(badges: AppRecipe.badges)
                }
        }
        .modelContainer(container)
    }

    private var root: some View {
        // Vor dem Zeichnen: Auch Bezahlseite, Zustimmung und Hilfe sprechen die gewählte Sprache.
        let _ = language
        FormLanguage.applyToCore()
        return CoreRoot(
            questions: AppRecipe.questions,
            finishTitle: T("q.finish"),
            onAnswers: { answers in
                let plan = BodyPlan.make(from: answers)
                planStore.plan = plan
                core.paywall = AppRecipe.paywall(plan: plan)
            },
            plan: { _, next in
                PlanRevealView(onContinue: next)
            },
            main: {
                RootView(isPersistent: isPersistent)
            }
        )
        // Nach „Alle Daten löschen“ beginnt auch der Fragebogen wieder leer.
        .id(planStore.resets)
        .environment(core)
        .environment(planStore)
        .environment(badges)
        .environment(\.theme, AppRecipe.theme)
        .environment(\.locale, FormLanguage.locale)
        .environment(\.onboardingHero, AnyView(SetupSketch()))
        .environment(\.paywallHero, AnyView(PaywallLines()))
        .privacyShield()
        .environment(lock)
        .tint(AppRecipe.theme.accent)
    }
}
