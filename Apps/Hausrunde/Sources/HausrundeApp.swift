import SwiftUI
import SwiftData
import PhotoCore

@main
struct HausrundeApp: App {
    @State private var core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
    @State private var recorder = Recorder()
    @AppStorage(LanguageChoice.storageKey) private var language = ""

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { AppRecipe.apply($0) },
                plan: { _, next in PlanView(onContinue: next) },
                main: { RootView() }
            )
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
