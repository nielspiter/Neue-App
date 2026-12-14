import SwiftUI
import PhotoCore

@main
struct NotenpultApp: App {
    @State private var core: CoreServices
    @State private var store = PieceStore()
    @State private var metronome = Metronome()
    @State private var tuner = TunerEngine()
    @State private var recorder = TakeRecorder()
    /// Gewählte Sprache (Profil → Sprache); ein Wechsel zeichnet alles neu.
    @AppStorage(AppSprache.key) private var language = ""

    init() {
        let demo = Bundle.main.url(forResource: "DemoSheetMusic", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
    }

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
            .environment(store)
            .environment(metronome)
            .environment(tuner)
            .environment(recorder)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppSprache.locale)
            .id(language)
        }
    }
}
