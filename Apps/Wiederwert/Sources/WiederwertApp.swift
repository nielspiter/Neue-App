import SwiftUI
import SwiftData
import PhotoCore

@main
struct WiederwertApp: App {
    @State private var core: CoreServices
    @State private var badges: BadgeStore

    init() {
        // WW-0175: nur Debug-Bauten (UI-Rundgänge), `-qaReset YES`: Start wie nach einer frischen Installation.
        QAReset.runIfRequested()
        // WW-0177: Abzeichen erst nach dem Zurücksetzen laden (vorher las die Eigenschaft sie schon vor `init`).
        _badges = State(initialValue: BadgeStore(badges: AppRecipe.badges))
        // Nur für die Bildfolgen echter Aufgaben (`-seedDemo YES -taskShot …`); sonst ohne Wirkung.
        TaskShots.prepareStart()
        let demo = Bundle.main.url(forResource: "DemoItem", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { answers in if NewSurface.isOn { MonthGoal.apply(answers) } },
                // Bei diesem Einstieg gibt es keine Plan-Seite: nach der Begrüßung kommt sofort das erste Foto.
                plan: { _, next in Color.clear.onAppear(perform: next) },
                main: { RootView() }
            )
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
        }
        .modelContainer(for: ClosetItem.self)
    }
}
