import SwiftUI
import SwiftData
import PhotoCore

@main
struct MenuewahlApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)

    init() {
        let demo = Bundle.main.url(forResource: "DemoMenu", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { _ in },
                // Bei diesem Einstieg gibt es keine Plan-Seite: nach dem Fragebogen öffnet sich sofort die Kamera.
                plan: { _, next in Color.clear.onAppear(perform: next) },
                main: { RootView() }
            )
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
        }
        .modelContainer(for: Visit.self)
    }
}

/// Abzeichen auswerten.
@MainActor
enum Achievements {
    static func evaluate(visits: [Visit], badges: BadgeStore) {
        let menus = visits.filter { $0.analysis?.isUsable ?? true }
        badges.evaluate("first_menu", when: !menus.isEmpty)
        badges.evaluate("first_pick", when: !MenuInsights.chosen(visits).isEmpty)
        badges.evaluate("waiter", when: visits.contains { $0.usedWaiterCard })
        let places = MenuInsights.places(visits).count
        badges.evaluate("places_3", when: places >= 3)
        badges.evaluate("places_10", when: places >= 10)
        badges.evaluate("fit_10", when: MenuInsights.goodChoices(visits) >= 10)
        badges.evaluate("abroad", when: visits.contains { MenuInsights.isForeign($0) })
    }

    static func evaluate(context: ModelContext, badges: BadgeStore) {
        let all = (try? context.fetch(FetchDescriptor<Visit>())) ?? []
        evaluate(visits: all, badges: badges)
    }
}
