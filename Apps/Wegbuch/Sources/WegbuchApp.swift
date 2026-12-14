import SwiftUI
import PhotoCore

@main
struct WegbuchApp: App {
    @State private var core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
    @State private var store = LogbookStore()
    @AppStorage(AppLanguage.key) private var language = ""

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { answers in
                    store.saveWorkHours(AppRecipe.workHours(answers))
                },
                plan: { _, next in
                    FirstSetupView(onContinue: next)
                },
                main: { RootView() }
            )
            .environment(core)
            .environment(store)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppLanguage.locale)
            .id(language)
            .onChange(of: language) { _, _ in core.paywall = AppRecipe.paywall }
        }
    }
}
