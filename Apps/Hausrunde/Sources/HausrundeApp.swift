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

    init() { OpenAppReminders.start() }

    var body: some Scene {
        WindowGroup {
            // Preise, Tage und Kern-Texte folgen der Sprache in Lapio, auch gleich nach einem Wechsel.
            let _ = CoreText.apply(language: LanguageChoice.effective, overrides: CoreTexts.all)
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
            .environment(\.calendar, TextLanguage.calendar)
            .id(language)
            .modifier(ShotWidth())
            .onChange(of: language) { _, _ in core.paywall = AppRecipe.paywall }
        }
        .modelContainer(for: [Activity.self, HomeRoute.self])
    }
}

/// Bildschirmfotos in der Anzeige „Größerer Text“ (`-shotWidth 320`): Das Fenster der App wird so schmal, auf jedem Simulator.
struct ShotWidth: ViewModifier {
    func body(content: Content) -> some View {
        #if DEBUG
        content.onAppear {
            guard let width = DemoData.shot("shotWidth").flatMap(Double.init) else { return }
            DispatchQueue.main.async {
                for scene in UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }) {
                    for window in scene.windows { window.frame = CGRect(x: 0, y: 0, width: width, height: 693) }
                }
            }
        }
        #else
        content
        #endif
    }
}
