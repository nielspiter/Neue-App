import SwiftUI
import SwiftData
import PhotoCore

/// Für die Modultests startet eine leere App. Die echte fragt sofort nach dem Start Apples Laden (`Purchases` im Kern) und könnte den Tests
/// dazwischenkommen. (Dass die Kauf-Prüfung zeitweise keine Abos bekam, lag nicht daran: Das kam auch mit der leeren App vor.)
/// Bedientests und Nutzer bekommen immer die echte App.
@main
enum Launch {
    static var isUnitTest: Bool {
        #if DEBUG
        return ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
        #else
        return false
        #endif
    }

    @MainActor
    static func main() {
        #if DEBUG
        if isUnitTest { UnitTestApp.main(); return }
        #endif
        WortlautApp.main()
    }
}

#if DEBUG
struct UnitTestApp: App {
    var body: some Scene { WindowGroup { Color.clear } }
}
#endif

struct WortlautApp: App {
    /// Wurde die echte App in diesem Programm schon angelegt? (Nur für die Modultests.)
    @MainActor private(set) static var didStart = false

    @State private var core = WortlautApp.makeCore()
    /// Stand des Einstiegs, vom Kern verwaltet (0 = noch nicht begonnen, 2 = fertig).
    @AppStorage("core.stage") private var stage = 0
    /// Sprache der App (Ich › Sprache der App). Ein Wechsel zeichnet die Hauptansicht sofort neu.
    @AppStorage(AppLanguageChoice.storageKey) private var appLanguage = ""
    /// Was nach einem Absturz gerettet wurde. Liegt hier, weil ein Sprachwechsel die Hauptansicht neu anlegt.
    @State private var rescued = Rescue.Report()

    /// `-showPaywall YES` (Bildschirmfotos) öffnet `PlusView` in `RootView`, nicht die Bezahlseite des Kerns.
    @MainActor private static func makeCore() -> CoreServices {
        didStart = true
        OpenAppReminders.start()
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
                    WelcomeView {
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
            #if DEBUG
            .onAppear { PhotoCurtain.shared.cover() }
            #endif
            // Geteilte Tondatei oder Tipp auf das Widget. Gesammelt wird hier, damit auch vor dem Ende des Einstiegs nichts verloren geht.
            .onOpenURL { url in
                if url.isFileURL { ImportInbox.shared.add(url) } else if RecordLink.matches(url) { RecordRequest.shared.ask() }
            }
            .tint(AppRecipe.Palette.ink)
            .environment(core)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppLanguageChoice.locale)
        }
        .modelContainer(for: [Conversation.self, Folder.self])
    }
}
