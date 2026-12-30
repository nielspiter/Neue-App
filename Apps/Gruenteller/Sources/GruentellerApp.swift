import SwiftUI
import SwiftData
import UserNotifications
import PhotoCore

@main
struct GruentellerApp: App {
    @State private var core: CoreServices
    @State private var targetsStore = TargetsStore()
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    @State private var clock = DayClock()

    init() {
        ScreenshotSupport.seedAnswersIfRequested()
        UNUserNotificationCenter.current().delegate = ReminderTap.shared
        _core = State(initialValue: AppRecipe.makeCore())
    }

    var body: some Scene {
        WindowGroup {
            AppEntry(onAnswers: { answers in
                targetsStore.targets = NutrientTargets.make(from: answers)
            }) {
                CoreRoot(
                    questions: AppRecipe.questions,
                    finishTitle: T("q.finish"),
                    onAnswers: { answers in
                        targetsStore.targets = NutrientTargets.make(from: answers)
                    },
                    plan: { _, next in
                        TargetsRevealView(onContinue: next)
                    },
                    main: { RootView() }
                )
            }
            .shotWidth()
            // Auch die Datumswahl zeigt gregorianische Daten.
            .environment(\.calendar, TextLanguage.calendar)
            .environment(core)
            .environment(targetsStore)
            .environment(badges)
            .environment(clock)
            .environment(\.theme, AppRecipe.theme)
            // Eigene Bezahlseite überall, auch im Foto-Ablauf des Kerns.
            .environment(\.paywallPage, { close in AnyView(PlatePaywall(onClose: close)) })
        }
        .modelContainer(for: [Plate.self, SupplementLog.self, ShoppingItem.self])
    }
}
