import SwiftUI
import SwiftData
import PhotoCore

@main
struct FundwertApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges + FurnitureRecipe.badges)

    init() {
        let demo = Bundle.main.url(forResource: "DemoFind", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { _ in },
                // Einstieg direkt mit Foto: keine Plan-Seite, nach der Begrüßung öffnet sich die Kamera.
                plan: { _, next in Color.clear.onAppear(perform: next) },
                main: { RootView() }
            )
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
        }
        .modelContainer(for: [Find.self, Piece.self])
    }
}
