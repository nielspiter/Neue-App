import SwiftUI
import SwiftData
import PhotoCore

@main
struct RestlosApp: App {
    @State private var core: CoreServices
    @State private var badges: BadgeStore
    /// Lauf 13: einmal beim Start angelegt (`RestlosStore.makeContainer`). Lauf 16 (F8): mit der Angabe, ob der Speicher
    /// nur im Arbeitsspeicher liegt (`RestlosStore.open`), dann Hinweis oben (`StoreWarning`).
    private let store: RestlosStore.Opening = RestlosStore.open()

    init() {
        // Lauf 17 (S6): Nur für Bildschirmfotos (`-seedDemo YES`): Abzeichen-Daten der Beispiel-Geschichte (erster Kochtag)
        // hinterlegen, bevor der `BadgeStore` sie liest. Sonst stand „Erstes Gericht 29. Dez.“ neben Montag „2 gerettet“.
        if UserDefaults.standard.bool(forKey: "seedDemo") { DemoData.prefillBadges() }
        _badges = State(initialValue: BadgeStore(badges: AppRecipe.badges))
        // Lauf 17: dieselbe Datei wie alle anderen Beispiel-Bilder (`DemoData`).
        let demo: Data? = DemoData.data()
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
        KitchenTabBar.apply()
        KitchenNavBar.apply()
        // Kochtimer klingelt auch, wenn die App offen ist.
        TimerForeground.install()
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                onAnswers: { _ in },
                plan: { answers, next in
                    KitchenProfileView(answers: answers, onContinue: next)
                },
                main: { RootView() }
            )
            .environment(core)
            .environment(\.calendar, TextLanguage.calendar)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
            .safeAreaInset(edge: .top, spacing: 0) {
                if store.temporary { StoreWarning() }
            }
        }
        // Dieselben Modelle wie im Test `testPantrySurvivesRestart` (RestlosStore). Lauf 13: mit Fassung 1 und Umzugsplan
        // (`RestlosStore.makeContainer`, Test `testLauf13SchemaVersionOne`).
        .modelContainer(store.container)
    }
}

/// Lauf 16 (F8): Hinweis, wenn sich der Speicher nicht öffnen ließ: Die App läuft, speichert aber nichts. Bleibt sichtbar,
/// bis die App neu startet; der Export im Profil („Vorrat und Rezepte exportieren“) sichert, was in dieser Sitzung dazukam.
struct StoreWarning: View {
    var body: some View {
        Label {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("store.temporary.title")).font(.footnote.weight(.semibold))
                Text(T("store.temporary.body")).font(.caption)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } icon: {
            Image(systemName: "exclamationmark.triangle.fill")
        }
        .foregroundStyle(Kitchen.ink)
        .padding(.horizontal, Kitchen.edge)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Kitchen.neutralFill)
        .accessibilityElement(children: .combine)
    }
}

/// Lauf 4, D17: Wie weit jedes Abzeichen ist (dieselben Regeln wie `Achievements.evaluate`), für die eigene Zeile
/// „Nächstes: … (2 von 5)“ unter „Gerettet“ statt des Rasters aus dem Kern.
enum BadgeProgress {
    struct Counts: Equatable {
        var saved: Int = 0
        var cooked: Int = 0
        var rescued: Int = 0
        var week: Int = 0
        var goal: Int = 3
        var streak: Int = 0
    }

    struct Step: Equatable {
        let id: String
        let have: Int
        let need: Int
        var fraction: Double { need > 0 ? Double(have) / Double(need) : 0 }
    }

    /// Stand eines Abzeichens, `have` höchstens `need`.
    static func step(_ id: String, counts: Counts) -> Step? {
        func make(_ value: Int, _ need: Int) -> Step {
            Step(id: id, have: min(max(value, 0), need), need: need)
        }
        switch id {
        case "first_scan": return make(counts.saved, 1)
        case "first_cook": return make(counts.cooked, 1)
        case "cook_5": return make(counts.cooked, 5)
        case "cook_20": return make(counts.cooked, 20)
        case "rescue_25": return make(counts.rescued, 25)
        case "week_goal": return make(counts.week, max(counts.goal, 1))
        case "streak_3": return make(counts.streak, 3)
        default: return nil
        }
    }

    /// Das gesperrte Abzeichen, das am nächsten ist; bei Gleichstand das frühere in der Liste. `nil`, wenn alle da sind.
    static func next(order: [String], unlocked: Set<String>, counts: Counts) -> Step? {
        var best: Step?
        for id in order where !unlocked.contains(id) {
            guard let candidate = step(id, counts: counts) else { continue }
            if let current = best, candidate.fraction <= current.fraction { continue }
            best = candidate
        }
        return best
    }

    /// Linien-Fassung eines SF-Symbols („leaf.fill“ → „leaf“).
    static func lineSymbol(_ name: String) -> String {
        name.hasSuffix(".fill") ? String(name.dropLast(5)) : name
    }
}

/// Wöchentliches Ziel und Abzeichen.
@MainActor
enum Achievements {
    /// FM3: Nicht mehr im Fragebogen. Vorgabe 3, änderbar im Profil; wer früher im Fragebogen gewählt hat, behält es.
    static var weeklyGoal: Int {
        weeklyGoal(stored: UserDefaults.standard.integer(forKey: RestlosKeys.weeklyGoal), answers: OnboardingStore.load())
    }

    static let weeklyGoalChoices: [Int] = [2, 3, 5]

    static func weeklyGoal(stored: Int, answers: OnboardingAnswers) -> Int {
        stored > 0 ? stored : answers.int("goal") ?? 3
    }

    static func cookedThisWeek(_ recipes: [SavedRecipe]) -> Int {
        let calendar = TextLanguage.calendar
        return recipes.filter { recipe in
            guard let cooked = recipe.cookedAt else { return false }
            return calendar.isDate(cooked, equalTo: .now, toGranularity: .weekOfYear)
        }.count
    }

    /// Lauf 16 (F3): die Zahlen der Abzeichen an einer Stelle, für `evaluate` und die Medaillen auf „Gerettet“.
    /// „gerettet“ wie die große Zahl und „Insgesamt“: jedes verbrauchte Vorrats-Ding (`Pantry.rescuedTotal`), nicht mehr
    /// nur, was beim Kochen abgebucht wurde (`SavedRecipe.rescuedTotal`, das bleibt die Zahl je Rezeptkarte).
    static func counts(recipes: [SavedRecipe], pantry: [PantryItem], goal: Int) -> BadgeProgress.Counts {
        let cooked: [SavedRecipe] = recipes.filter { $0.cookedAt != nil }
        return BadgeProgress.Counts(
            saved: recipes.count,
            cooked: cooked.count,
            rescued: Pantry.rescuedTotal(pantry),
            week: cookedThisWeek(recipes),
            goal: goal,
            streak: Streaks.compute(dates: cooked.compactMap(\.cookedAt)).current
        )
    }

    static func evaluate(context: ModelContext, badges: BadgeStore) {
        let all = (try? context.fetch(FetchDescriptor<SavedRecipe>())) ?? []
        let pantry = (try? context.fetch(FetchDescriptor<PantryItem>())) ?? []
        let counts: BadgeProgress.Counts = self.counts(recipes: all, pantry: pantry, goal: weeklyGoal)
        badges.evaluate("first_scan", when: counts.saved > 0)
        badges.evaluate("first_cook", when: counts.cooked > 0)
        badges.evaluate("cook_5", when: counts.cooked >= 5)
        badges.evaluate("cook_20", when: counts.cooked >= 20)
        badges.evaluate("rescue_25", when: counts.rescued >= 25)
        badges.evaluate("week_goal", when: counts.week >= counts.goal)
        badges.evaluate("streak_3", when: counts.streak >= 3)
    }
}
