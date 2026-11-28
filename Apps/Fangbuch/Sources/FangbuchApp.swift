import SwiftUI
import SwiftData
import PhotoCore

@main
struct FangbuchApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)

    init() {
        let demo = Bundle.main.url(forResource: "DemoCatch", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { answers in
                    // Lieblingsköder als ersten Köder am Haken vormerken.
                    if let first = AnglerProfile(answers: answers).baits.first {
                        UserDefaults.standard.set(first.rawValue, forKey: Bait.storageKey)
                    }
                },
                plan: { answers, next in
                    SeasonPlanView(profile: AnglerProfile(answers: answers), onContinue: next)
                },
                main: { RootView() }
            )
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
        }
        .modelContainer(for: Catch.self)
    }
}

/// Abzeichen auswerten.
@MainActor
enum Achievements {
    static func evaluate(catches: [Catch], badges: BadgeStore, newRecord: Bool = false) {
        badges.evaluate("first_catch", when: !catches.isEmpty)
        badges.evaluate("measured", when: catches.contains(where: \.measured))
        badges.evaluate("species_5", when: CatchInsights.records(catches).count >= 5)
        badges.evaluate("catches_25", when: catches.count >= 25)
        badges.evaluate("release_10", when: catches.filter(\.released).count >= 10)
        badges.evaluate("waters_3", when: CatchInsights.waters(catches).count >= 3)
        if newRecord { badges.evaluate("record", when: true) }
    }

    static func evaluate(context: ModelContext, badges: BadgeStore, newRecord: Bool = false) {
        let all = (try? context.fetch(FetchDescriptor<Catch>())) ?? []
        evaluate(catches: all, badges: badges, newRecord: newRecord)
    }
}
