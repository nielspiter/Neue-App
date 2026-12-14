import SwiftUI
import SwiftData
import PhotoCore

@main
struct NachtbuchApp: App {
    @State private var core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
    @State private var engine = AlarmEngine()

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { AppRecipe.apply($0) },
                plan: { answers, next in
                    PlanView(answers: answers, onContinue: next)
                },
                main: { RootView() }
            )
            .environment(core)
            .environment(engine)
            .environment(\.theme, AppRecipe.theme)
        }
        .modelContainer(for: [Night.self])
    }
}
