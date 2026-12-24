import SwiftUI
import SwiftData
import PhotoCore

@main
struct WortlautApp: App {
    @State private var core = WortlautApp.makeCore()
    /// Stand des Einstiegs, vom Kern verwaltet (0 = noch nicht begonnen, 2 = fertig).
    @AppStorage("core.stage") private var stage = 0
    /// Sprache der App (Ich › Sprache der App). Ein Wechsel zeichnet die Hauptansicht sofort neu.
    @AppStorage(AppLanguageChoice.storageKey) private var appLanguage = ""
    /// Was nach einem Absturz gerettet wurde. Liegt hier, weil ein Sprachwechsel die Hauptansicht neu anlegt.
    @State private var rescued = Rescue.Report()

    /// `-showPaywall YES` (Bildschirmfotos) öffnet `PlusView` in `RootView`, nicht die Bezahlseite des Kerns.
    @MainActor private static func makeCore() -> CoreServices {
        let core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
        core.isPaywallPresented = false
        return core
    }

    /// Nur Debug: `-qaSpeechFile YES` prüft die Abschrift einer gesprochenen Datei.
    private var isSpeechCheck: Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: "qaSpeechFile")
        #else
        return false
        #endif
    }

    @ViewBuilder private var speechCheck: some View {
        #if DEBUG
        QASpeechFileView()
        #endif
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if isSpeechCheck {
                    speechCheck
                } else if stage == 0 {
                    WelcomeView { use in
                        UserDefaults.standard.set(use, forKey: "wortlaut.use")
                        core.wantsImmediateScan = true
                        withAnimation(.easeInOut) { stage = 2 }
                    }
                } else {
                    CoreRoot(
                        questions: [],
                        onAnswers: { _ in },
                        plan: { _, next in Color.clear.onAppear(perform: next) },
                        main: { RootView(rescued: $rescued).id(appLanguage) }
                    )
                }
            }
            .tint(AppRecipe.Palette.brick)
            .environment(core)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppLanguageChoice.locale)
        }
        .modelContainer(for: [Conversation.self, Folder.self])
    }
}
