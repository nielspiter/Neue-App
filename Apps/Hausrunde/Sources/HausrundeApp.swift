import SwiftUI
import SwiftData
import PhotoCore

@main
struct HausrundeApp: App {
    @State private var core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
    @State private var recorder = Recorder()
    @AppStorage(LanguageChoice.storageKey) private var language = ""
    /// Stand des Einstiegs im Kern: 0 = Fragebogen, 1 = Plan, 2 = fertig. Den Fragebogen zeigt Lapio selbst (Hausschrift).
    @AppStorage("core.stage") private var stage = 0

    var body: some Scene {
        WindowGroup {
            Group {
                if stage == 0 {
                    StartFragen { answers in
                        AppRecipe.apply(answers)
                        withAnimation(.easeInOut) { stage = 1 }
                    }
                } else {
                    CoreRoot(
                        questions: [],
                        onAnswers: { _ in },
                        plan: { _, next in PlanView(onContinue: next) },
                        main: { RootView() }
                    )
                }
            }
            .environment(core)
            .environment(recorder)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, LanguageChoice.locale)
            .id(language)
            .onChange(of: language) { _, _ in core.paywall = AppRecipe.paywall }
        }
        .modelContainer(for: [Activity.self, HomeRoute.self])
    }
}
