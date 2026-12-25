import SwiftUI
import SwiftData
import PhotoCore

@main
struct RestlosApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    @AppStorage(WelcomePage.key) private var welcomed = false
    /// Stufe des Kerns: 0 = Fragebogen noch nicht beantwortet.
    @AppStorage("core.stage") private var stage = 0

    /// Nur für Bildschirmfotos: `-shotQuestion 1` zeigt den Fragebogen ohne die Seite davor.
    private static var startsAtQuestion: Bool {
        #if DEBUG
        return UserDefaults.standard.object(forKey: "shotQuestion") != nil
        #else
        return false
        #endif
    }

    init() {
        let demo = Bundle.main.url(forResource: "DemoFridge", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if stage == 0 && !welcomed && !Self.startsAtQuestion {
                    WelcomePage { withAnimation(.easeInOut) { welcomed = true } }
                } else if stage == 0 {
                    // Eigene Fragen auf Brettern; danach übernimmt der Kern mit dem Küchenprofil.
                    KitchenQuestions(questions: AppRecipe.questions, onBack: { withAnimation(.easeInOut) { welcomed = false } }) {
                        withAnimation(.easeInOut) { stage = 1 }
                    }
                } else {
                    CoreRoot(
                        questions: AppRecipe.questions,
                        onAnswers: { _ in },
                        plan: { answers, next in
                            KitchenProfileView(answers: answers) {
                                // Der Knopf heißt „Kühlschrank fotografieren“, also öffnet sich danach die Kamera.
                                core.wantsImmediateScan = true
                                next()
                            }
                        },
                        main: { RootView() }
                    )
                }
            }
            .schriftgrenze()
            // Nach „Alle Daten löschen“ oder „Einführung noch einmal“ beginnt es wieder mit der ersten Seite.
            .onChange(of: stage) { old, new in if new == 0, old != 0 { welcomed = false } }
            .environment(\.paywallPage, { close in AnyView(RestlosPaywall(onClose: close).schriftgrenze()) })
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
        }
        .modelContainer(for: [SavedRecipe.self, PantryItem.self, ShoppingItem.self])
    }
}

/// Wöchentliches Ziel und Abzeichen.
@MainActor
enum Achievements {
    static var weeklyGoal: Int { OnboardingStore.load().int("goal") ?? 3 }

    static func cookedThisWeek(_ recipes: [SavedRecipe]) -> Int {
        let calendar = Calendar.current
        return recipes.filter { recipe in
            guard let cooked = recipe.cookedAt else { return false }
            return calendar.isDate(cooked, equalTo: .now, toGranularity: .weekOfYear)
        }.count
    }

    static func evaluate(context: ModelContext, badges: BadgeStore) {
        let all = (try? context.fetch(FetchDescriptor<SavedRecipe>())) ?? []
        let cooked = all.filter { $0.cookedAt != nil }
        let rescued = cooked.reduce(0) { $0 + ($1.idea?.uses.count ?? 0) }
        badges.evaluate("first_scan", when: !all.isEmpty)
        badges.evaluate("first_cook", when: !cooked.isEmpty)
        badges.evaluate("cook_5", when: cooked.count >= 5)
        badges.evaluate("cook_20", when: cooked.count >= 20)
        badges.evaluate("rescue_25", when: rescued >= 25)
        badges.evaluate("week_goal", when: cookedThisWeek(all) >= weeklyGoal)
        badges.evaluate("streak_3", when: Streaks.compute(dates: cooked.compactMap(\.cookedAt)).current >= 3)
    }
}
