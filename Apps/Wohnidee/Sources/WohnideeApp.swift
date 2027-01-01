import SwiftUI
import SwiftData
import PhotoCore

@main
struct WohnideeApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    /// Gewählte Sprache; ein Wechsel zeichnet die ganze App neu (Inhaber 14.12.: sofort, ohne Neustart).
    @AppStorage(AppLanguage.storageKey) private var language = ""
    /// Begrüßung gesehen; `core.stage` ist der Stand des Einstiegs im Kern (0 = noch vor der Frage).
    @AppStorage(EinstiegView.storageKey) private var hasSeenIntro = false
    @AppStorage("core.stage") private var stage = 0

    init() {
        OpenAppReminders.start()
        // Bildschirmfotos: `-shotStage 0` zeigt die Begrüßung, mit `-shotIntro YES` gleich die Frage danach.
        if UserDefaults.standard.string(forKey: "shotStage") == "0" {
            UserDefaults.standard.set(UserDefaults.standard.bool(forKey: "shotIntro"), forKey: EinstiegView.storageKey)
        }
        AppLanguage.applyToCore()
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: DemoProposal.scanResult))
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if EinstiegView.isDue(stage: stage, isSeen: hasSeenIntro) {
                    EinstiegView { withAnimation(.easeInOut(duration: 0.25)) { hasSeenIntro = true } }
                } else if FrageView.isDue(stage: stage) {
                    FrageView { answer in
                        var answers = OnboardingStore.load()
                        answers["housing"] = answer
                        OnboardingStore.save(answers)
                        core.wantsImmediateScan = true
                        // 2 = Einstieg fertig, wie nach dem Fragebogen des Kerns.
                        withAnimation(.easeInOut) { stage = 2 }
                    }
                } else {
                    CoreRoot(
                        questions: AppRecipe.questions,
                        finishTitle: T("q.finish"),
                        onAnswers: { _ in },
                        // Einstieg „sofort erstes Foto“: keine Plan-Seite.
                        plan: { _, next in Color.clear.onAppear(perform: next) },
                        main: { RootView() }
                    )
                }
            }
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.config.theme)
            .environment(\.locale, AppLanguage.locale)
            .environment(\.paywallPage, { close in AnyView(EtapioPaywall(onClose: close)) })
            // Ab der drittgrößten Bedienungshilfe-Stufe wächst nichts mehr, sonst zerbrechen lange Wörter.
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .id(language)
            .onChange(of: language) { _, _ in
                // Abzeichen und Abo-Angaben tragen fertige Texte: in der neuen Sprache neu anlegen.
                badges = BadgeStore(badges: AppRecipe.badges)
                core.paywall = AppRecipe.paywall
            }
        }
        .modelContainer(for: [SavedRoom.self])
    }
}
