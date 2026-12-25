import SwiftUI
import SwiftData
import PhotoCore

@main
struct HabgutApp: App {
    @State private var core: CoreServices
    @State private var lock = AppLock()
    @State private var claim = ClaimBook()
    /// Sprachauswahl unter „Ich“: Ein Wechsel zeichnet die ganze App neu, ohne Neustart.
    @AppStorage(AppLang.key) private var language = ""

    init() {
        ScreenshotSupport.seedAnswersIfRequested()
        _core = State(initialValue: AppRecipe.services())
    }

    var body: some Scene {
        WindowGroup {
            LockedRoot(lock: lock) {
                CoreRoot(
                    questions: AppRecipe.questions,
                    finishTitle: T("q.finish"),
                    onAnswers: { _ in },
                    plan: { answers, next in
                        PlanView(answers: answers) {
                            // Erst der leere Grundriss, dann sofort das erste Raumfoto: das erste Ergebnis kommt vor jeder Bezahlseite.
                            core.wantsImmediateScan = true
                            next()
                        }
                    },
                    main: { RootView() }
                )
            }
            .environment(core)
            .environment(lock)
            .environment(claim)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.onboardingHero, AnyView(PlanPicture()))
            .environment(\.paywallHero, AnyView(PlanPicture(onlyTopRow: true).padding(.top, 24)))
            .environment(\.locale, AppLang.locale)
            .tint(Tone.line)
            .id(language)
            .onChange(of: language) { _, new in
                // Auch Fenster von iOS (Kauf, Kamera-Frage) folgen ab dem nächsten Start der gewählten Sprache.
                if new.isEmpty {
                    UserDefaults.standard.removeObject(forKey: "AppleLanguages")
                } else {
                    UserDefaults.standard.set([new], forKey: "AppleLanguages")
                }
                // Der Kern liest seine Texte beim Anlegen: Dienste mit den Texten der neuen Sprache neu erzeugen.
                core = AppRecipe.services()
            }
        }
        .modelContainer(for: [Room.self, Item.self, ItemPhoto.self, RoomPhoto.self])
    }
}

/// Sperrt und verdeckt beim Verlassen, sichert still und hält Erinnerungen aktuell.
struct LockedRoot<Content: View>: View {
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.modelContext) private var context
    let lock: AppLock
    @ViewBuilder let content: () -> Content

    var body: some View {
        ZStack {
            content()
            // Liegt zusätzlich in der App selbst, falls das eigene Fenster der Sperre noch nicht steht (erster Augenblick).
            if lock.isLocked { LockScreen(lock: lock) }
        }
        .onAppear { lock.phaseChanged(scenePhase) }
        .onChange(of: scenePhase) { _, phase in
            lock.phaseChanged(phase)
            switch phase {
            case .background:
                AutoBackup.write(context: context)
            case .active:
                RoomSetup.translateNames(RoomSetup.all(context))
                RoomSetup.refreshReminders(context)
                Task { await Yearly.refresh() }
            default:
                break
            }
        }
    }
}
