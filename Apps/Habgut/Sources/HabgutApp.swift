import SwiftUI
import SwiftData
import PhotoCore

@main
struct HabgutApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    @State private var lock = AppLock()

    init() {
        let demo = Bundle.main.url(forResource: "DemoInventory", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        ScreenshotSupport.seedAnswersIfRequested()
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
    }

    var body: some Scene {
        WindowGroup {
            LockedRoot(lock: lock) {
                CoreRoot(
                    questions: AppRecipe.questions,
                    finishTitle: T("q.finish"),
                    onAnswers: { Household.adopt($0) },
                    plan: { answers, next in
                        PlanView(answers: answers) {
                            // Erst der Plan, dann sofort das erste Raumfoto: das erste Ergebnis kommt vor jeder Bezahlseite.
                            core.wantsImmediateScan = true
                            next()
                        }
                    },
                    main: { RootView() }
                )
            }
            .environment(core)
            .environment(badges)
            .environment(lock)
            .environment(\.theme, AppRecipe.theme)
        }
        .modelContainer(for: [Room.self, Item.self, ItemPhoto.self])
    }
}

/// Legt die Sperre über alles, sobald die App in den Hintergrund geht (wenn eingeschaltet), und sichert still.
struct LockedRoot<Content: View>: View {
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.modelContext) private var context
    let lock: AppLock
    @ViewBuilder let content: () -> Content

    var body: some View {
        ZStack {
            content()
            if lock.isLocked {
                LockScreen { Task { await lock.unlock() } }
                    .transition(.opacity)
                    .task { await lock.unlock() }
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background {
                lock.lockIfEnabled()
                AutoBackup.write(context: context)
            }
        }
    }
}
