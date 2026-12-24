import SwiftUI
import SwiftData
import PhotoCore

@main
struct HaltungscheckApp: App {
    @State private var core: CoreServices
    @State private var planStore: PlanStore
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    @State private var session = WorkoutSession()
    @State private var launcher = TechniqueLauncher()
    /// Sprachauswahl (leer = wie das iPhone); ein Wechsel zeichnet alles in der neuen Sprache neu.
    @AppStorage(AppLanguage.storageKey) private var language = ""

    init() {
        // Geteilte Dateien und Video-Kopien vom letzten Mal nicht liegen lassen.
        ShareFolder.clear()
        AppLanguage.adoptSystemChange()
        // Ohne KI-Foto-Prüfung (1.0) kein Beispiel-Ergebnis und keine Adresse: Der Kern kann nichts senden (Recipe.proxyConfig).
        let demo = AppRecipe.demoResult(aiPhotoCheck: Features.aiPhotoCheck)
        let store = PlanStore()
        _planStore = State(initialValue: store)
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall(), demoResult: demo))
        AppLanguage.applyToCore()
    }

    /// Alles, was seinen Text beim Anlegen bekommt, in der neuen Sprache neu anlegen.
    private func followLanguage() {
        AppLanguage.applyToCore()
        core.paywall = AppRecipe.paywall()
        badges = BadgeStore(badges: AppRecipe.badges)
        session.syncLive()
        Task { await TechniqueReminders.renew() }
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { answers in
                    let plan = TechniquePlan.make(from: answers)
                    planStore.plan = plan
                    core.paywall = AppRecipe.paywall()
                },
                plan: { _, next in
                    DiaryPlanView(onContinue: next)
                },
                main: {
                    RootView()
                }
            )
            .environment(core)
            .environment(planStore)
            .environment(badges)
            .environment(session)
            .environment(launcher)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.onboardingHero, AnyView(ArcHero()))
            .environment(\.paywallHero, AnyView(ArcHero(width: 132)))
            .environment(\.locale, AppLanguage.locale)
            .tint(Brand.accentText)
            .id(language)
            .onChange(of: language) { _, _ in followLanguage() }
        }
        .modelContainer(for: [TechniqueCheck.self, DrillLog.self, Workout.self, Routine.self, CustomLift.self, BodyMeasure.self])
    }
}
