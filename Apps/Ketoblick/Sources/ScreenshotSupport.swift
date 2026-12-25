import SwiftUI
import SwiftData
import PhotoCore

/// Nur für automatische Bildschirmfotos in der CI (Startargumente, z. B. `-seedDemo YES -startTab week`).
/// Im normalen Betrieb ohne Wirkung.
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }

    /// `-shotSwap YES`: Ergebnis mit schon übernommenem Tausch zeigen.
    static var showsSwap: Bool { UserDefaults.standard.bool(forKey: "shotSwap") }

    /// Beispiel-Mahlzeit: `manual` = selbst eingetragen, sonst Schätzung vom Foto.
    private struct Sample {
        let name: String
        let net: Double
        let protein: Double
        let fat: Double
        let confidence: String
        let photo: String?

        static var eggs: Sample { Sample(name: T("seed.eggs"), net: 3, protein: 21, fat: 28, confidence: "manual", photo: "demo-ei") }
        static var chicken: Sample { Sample(name: T("seed.chicken"), net: 4, protein: 38, fat: 32, confidence: "high", photo: "demo-chicken") }
        static var salad: Sample { Sample(name: T("seed.salad"), net: 9, protein: 14, fat: 24, confidence: "high", photo: "demo-salat") }
        static var tofu: Sample { Sample(name: T("seed.tofu"), net: 11, protein: 24, fat: 30, confidence: "high", photo: "demo-tofu") }
        static var pasta: Sample { Sample(name: T("seed.pasta"), net: 38, protein: 30, fat: 22, confidence: "high", photo: "demo-nudeln") }
        static var coffee: Sample { Sample(name: T("seed.coffee"), net: 2, protein: 1, fat: 6, confidence: "manual", photo: nil) }
    }

    /// `-seedDemo YES`: Plan und Mahlzeiten einer Beispielwoche. Ersetzt vorhandene Einträge.
    /// `-seedDay before|full|over|empty|none`: Stand des heutigen Tages (`none` = noch nie etwas eingetragen).
    static func seedIfRequested(context: ModelContext, planStore: PlanStore, badges: BadgeStore) {
        guard UserDefaults.standard.bool(forKey: "seedDemo") else { return }
        for meal in (try? context.fetch(FetchDescriptor<KetoMeal>())) ?? [] { context.delete(meal) }
        badges.reset()
        let calendar = Calendar.current
        let year = calendar.component(.year, from: .now) - 38
        let plan = KetoPlan.make(
            from: OnboardingAnswers(values: [
                "goal": "lose", "style": "standard", "sex": "female", "birthYear": String(year), "height": "168",
                "weight": "79", "activity": "medium", "meds": "no", "pregnant": "no", "edHistory": "no"
            ]),
            now: calendar.date(byAdding: .day, value: -9, to: .now) ?? .now
        )
        planStore.plan = plan
        let day = UserDefaults.standard.string(forKey: "seedDay") ?? "before"
        if day != "none" {
            // Tag zurück: Mahlzeiten in der Reihenfolge des Tages (8:10, 12:30, 19:10).
            let past: [(Int, [Sample])] = [
                (6, [.salad, .tofu]), (5, [.eggs, .pasta]), (4, [.eggs, .chicken, .tofu]), (3, [.coffee, .salad, .tofu]),
                (2, [.eggs, .chicken, .salad]), (1, [.eggs, .salad, .tofu])
            ]
            for (back, meals) in past { insert(meals, daysAgo: back, context: context) }
        }
        switch day {
        case "before": insert([.eggs, .chicken], daysAgo: 0, context: context)
        case "over": insert([.eggs, .pasta], daysAgo: 0, context: context)
        case "full":
            insert([.eggs, .chicken], daysAgo: 0, context: context)
            insertSwappedBowl(context: context)
        default: break
        }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges, budget: plan.netCarbBudget)
        badges.justUnlocked = nil
    }

    private static func insert(_ samples: [Sample], daysAgo: Int, context: ModelContext) {
        let times = samples.count == 2 ? [(8, 10), (daysAgo == 0 && samples[1].net < 10 ? 12 : 19, 30)] : [(8, 10), (12, 30), (19, 10)]
        for (sample, time) in zip(samples, times) {
            let kcal = sample.net * 4 + sample.protein * 4 + sample.fat * 9
            let macros = KetoMacros(netCarbs: sample.net, fiber: 4, protein: sample.protein, fat: sample.fat, kcal: kcal)
            context.insert(KetoMeal(date: date(daysAgo, time.0, time.1), name: sample.name, macros: macros, confidence: sample.confidence,
                                    photo: sample.photo.flatMap { demoPhoto($0) }))
        }
    }

    /// Die Falafel-Bowl aus dem Beispiel-Ergebnis, mit Halloumi statt Falafel.
    private static func insertSwappedBowl(context: ModelContext) {
        guard let url = Bundle.main.url(forResource: "DemoKeto", withExtension: "json"), let data = try? Data(contentsOf: url),
              let bowl = try? JSONDecoder().decode(KetoAnalysis.self, from: data) else { return }
        context.insert(KetoMeal(date: date(0, 18, 5), name: T("result.swapped", bowl.mealName, bowl.swaps[0].newName), macros: bowl.adjustedTotal(applying: [0], portion: 1),
                                confidence: bowl.confidence, swapsUsed: 1, carbsSaved: bowl.carbsSaved(applying: [0], portion: 1),
                                photo: demoPhoto("demo-scan"), photoIsOutdated: true, items: bowl.adjustedItems(applying: [0], portion: 1)))
    }

    private static func date(_ daysAgo: Int, _ hour: Int, _ minute: Int) -> Date {
        let calendar = Calendar.current
        let day = calendar.date(byAdding: .day, value: -daysAgo, to: .now) ?? .now
        return calendar.date(bySettingHour: hour, minute: minute, second: 0, of: day) ?? day
    }

    private static func demoPhoto(_ name: String) -> Data? {
        MealPhotos.sample(name).flatMap { ImagePrep.thumbnailJPEG($0) }
    }
}
