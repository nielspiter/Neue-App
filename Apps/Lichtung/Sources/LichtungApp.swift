import SwiftUI
import PhotoCore

@main
struct LichtungApp: App {
    @State private var core: CoreServices
    @State private var store = LibraryStore()
    /// Sprachauswahl im Profil: Wechsel zeichnet die ganze App neu, ohne Neustart.
    @AppStorage(LichtLanguage.key) private var language = ""

    init() {
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall))
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { _ in },
                plan: { _, next in
                    AccessView(onContinue: next)
                },
                main: { RootView() }
            )
            .environment(core)
            .environment(store)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, LichtLanguage.locale)
            .id(language)
            .onChange(of: language) { _, _ in
                core.paywall = AppRecipe.paywall
            }
        }
    }
}

/// Startargumente für Bildschirmfotos in der CI (`-startTab expired|serie|pass|videos|me`).
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }
}
