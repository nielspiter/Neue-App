import XCTest
import PhotoCore
@testable import Ketoblick

final class KetoblickTests: XCTestCase {
    private func demo() throws -> KetoAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoKeto", withExtension: "json"))
        return try JSONDecoder().decode(KetoAnalysis.self, from: Data(contentsOf: url))
    }

    func testDemoDecodes() throws {
        let analysis = try demo()
        XCTAssertTrue(analysis.isFood)
        XCTAssertEqual(analysis.items.count, 5)
        XCTAssertEqual(analysis.swaps.count, 2)
        XCTAssertEqual(analysis.adjustedTotal(applying: [], portion: 1).netCarbs, 61, accuracy: 0.01)
    }

    func testSwapLowersNetCarbs() throws {
        let analysis = try demo()
        let swapped = analysis.adjustedTotal(applying: [0], portion: 1)
        XCTAssertEqual(swapped.netCarbs, 16, accuracy: 0.01)
        XCTAssertEqual(analysis.carbsSaved(applying: [0, 1], portion: 1), 53, accuracy: 0.01)
        let items = analysis.adjustedItems(applying: [0], portion: 1)
        XCTAssertTrue(items.contains { $0.name == "Halloumi, gegrillt" })
        XCTAssertFalse(items.contains { $0.name == "Falafel" })
    }

    func testPortionScalesAndUnknownSwapIsIgnored() throws {
        var analysis = try demo()
        XCTAssertEqual(analysis.adjustedTotal(applying: [], portion: 0.5).netCarbs, 30.5, accuracy: 0.01)
        analysis.swaps.append(KetoSwap(item: "Gibt es nicht", swapTo: "Etwas", newNetCarbs: 0, reason: ""))
        XCTAssertNil(analysis.itemIndex(for: analysis.swaps[2]))
        XCTAssertEqual(analysis.adjustedTotal(applying: [2], portion: 1).netCarbs, 61, accuracy: 0.01)
    }

    func testCarbLight() {
        XCTAssertEqual(CarbLight.forDay(netCarbs: 0, budget: 25), .green)
        XCTAssertEqual(CarbLight.forDay(netCarbs: 25, budget: 25), .green)
        XCTAssertEqual(CarbLight.forDay(netCarbs: 30, budget: 25), .yellow)
        XCTAssertEqual(CarbLight.forDay(netCarbs: 37.5, budget: 25), .yellow)
        XCTAssertEqual(CarbLight.forDay(netCarbs: 40, budget: 25), .red)
    }

    func testPlanBudgetsAndSafety() {
        let base: [String: String] = ["goal": "lose", "style": "strict", "sex": "female", "birthYear": "1985",
                                      "height": "168", "weight": "80", "activity": "medium",
                                      "meds": "no", "pregnant": "no", "edHistory": "no"]
        let plan = KetoPlan.make(from: OnboardingAnswers(values: base))
        XCTAssertEqual(plan.netCarbBudget, 20)
        XCTAssertFalse(plan.hasCaution)
        XCTAssertGreaterThanOrEqual(plan.kcalTarget, 1400)
        XCTAssertGreaterThan(plan.fatTarget, plan.netCarbBudget)

        var pregnant = base
        pregnant["pregnant"] = "yes"
        let pregnantPlan = KetoPlan.make(from: OnboardingAnswers(values: pregnant))
        XCTAssertEqual(pregnantPlan.netCarbBudget, 100, "In der Schwangerschaft kein strenges Keto")
        XCTAssertTrue(pregnantPlan.pregnancyCaution)

        var ed = base
        ed["edHistory"] = "skip"
        let edPlan = KetoPlan.make(from: OnboardingAnswers(values: ed))
        XCTAssertTrue(edPlan.edCaution)
        XCTAssertFalse(edPlan.showsCalories)
        XCTAssertGreaterThan(edPlan.kcalTarget, plan.kcalTarget, "Kein Kaloriendefizit bei Hinweis auf Essstörung")

        var meds = base
        meds["meds"] = "unsure"
        XCTAssertTrue(KetoPlan.make(from: OnboardingAnswers(values: meds)).medsCaution)
    }

    @MainActor
    func testGreenStreak() {
        let calendar = Calendar.current
        let now = calendar.date(bySettingHour: 20, minute: 0, second: 0, of: .now) ?? .now
        func meal(_ daysAgo: Int, _ carbs: Double) -> KetoMeal {
            let date = calendar.date(byAdding: .day, value: -daysAgo, to: now) ?? now
            return KetoMeal(date: date, name: "x", macros: KetoMacros(netCarbs: carbs, fiber: 0, protein: 0, fat: 0, kcal: 0))
        }
        // Heute noch leer, gestern und vorgestern grün, davor rot.
        let meals = [meal(1, 18), meal(2, 10), meal(2, 12), meal(3, 60)]
        XCTAssertEqual(KetoStats.greenStreak(meals, budget: 25, now: now), 2)
        XCTAssertEqual(KetoStats.greenDays(meals, budget: 25), 2)
        // Heute schon drüber: Serie gerissen.
        XCTAssertEqual(KetoStats.greenStreak(meals + [meal(0, 50)], budget: 25, now: now), 0)
        let week = KetoStats.days(meals, budget: 25, count: 7, now: now)
        XCTAssertEqual(week.count, 7)
        XCTAssertEqual(week.last?.mealCount, 0)
        XCTAssertEqual(Journey.currentIndex(greenDays: 2), 1)
        XCTAssertNil(Journey.currentIndex(greenDays: 30))
    }

    func testExcludeItemAndRange() throws {
        let analysis = try demo()
        // Falafel weglassen (Index 1): 61 − 50 = 11 g.
        XCTAssertEqual(analysis.adjustedTotal(applying: [], excluding: [1], portion: 1).netCarbs, 11, accuracy: 0.01)
        XCTAssertEqual(analysis.adjustedItems(applying: [0], excluding: [1], portion: 1).count, 4)
        // Tausch auf weggelassenen Bestandteil spart nichts.
        XCTAssertEqual(analysis.carbsSaved(applying: [0], excluding: [1], portion: 1), 0, accuracy: 0.01)

        let sure = KetoAnalysis.range(netCarbs: 40, confidence: "high", itemCount: 1)
        XCTAssertEqual(sure.low, 36)
        XCTAssertEqual(sure.high, 44)
        let mixed = KetoAnalysis.range(netCarbs: 40, confidence: "medium", itemCount: 4)
        XCTAssertEqual(mixed.low, 28)
        XCTAssertEqual(mixed.high, 52)
        let tiny = KetoAnalysis.range(netCarbs: 1, confidence: "high", itemCount: 1)
        XCTAssertEqual(tiny.low, 0)
        XCTAssertEqual(tiny.high, 3)
    }

    func testAdviceFindsSmallestFix() throws {
        let analysis = try demo()
        // 61 g, Budget 30, noch nichts gegessen: Falafel tauschen (61 − 45 = 16) passt.
        XCTAssertEqual(KetoAdvice.best(for: analysis, applied: [], excluded: [], portion: 1, extra: 0, before: 0, budget: 30), .swap(0))
        // Tausch schon übernommen: passt.
        XCTAssertEqual(KetoAdvice.best(for: analysis, applied: [0], excluded: [], portion: 1, extra: 0, before: 0, budget: 30), .fits)
        // Schon 25 g gegessen: auch mit allen Tauschen (8 g) zu viel, den getauschten Halloumi ganz weglassen passt (28 g).
        XCTAssertEqual(KetoAdvice.best(for: analysis, applied: [0, 1], excluded: [], portion: 1, extra: 0, before: 25, budget: 30), .leaveOut(1))
        XCTAssertEqual(KetoAdvice.best(for: analysis, applied: [], excluded: [], portion: 1, extra: 0, before: 40, budget: 30), .over)
        XCTAssertEqual(analysis.items[0].basis, "ein Esslöffel, über die Bowl gestreut")
        XCTAssertFalse(analysis.hiddenQuestion.isEmpty)
    }

    func testLabelRangeIsNarrow() {
        let label = KetoAnalysis.range(netCarbs: 20, confidence: "medium", itemCount: 4, fromLabel: true)
        XCTAssertEqual(label.low, 19)
        XCTAssertEqual(label.high, 21)
    }

    /// Messlatte Nr. 37: Eine Schätzung erscheint in keiner Folgeansicht als sichere Zahl.
    func testEstimateStaysUncertainDownstream() {
        let estimate = KetoMeal(name: "Bowl", macros: KetoMacros(netCarbs: 20, fiber: 0, protein: 0, fat: 0, kcal: 80),
                                confidence: "medium")
        let label = KetoMeal(name: "Joghurt", macros: KetoMacros(netCarbs: 5, fiber: 0, protein: 0, fat: 0, kcal: 20),
                             confidence: "label")
        let manual = KetoMeal(name: "Kaffee", macros: KetoMacros(netCarbs: 1, fiber: 0, protein: 0, fat: 0, kcal: 4))
        XCTAssertTrue(estimate.isEstimate)
        XCTAssertFalse(label.isEstimate)
        XCTAssertFalse(manual.isEstimate)
        // Dieselbe Spanne wie im Ergebnis (mittel: ±20 %, mindestens 2 g).
        XCTAssertEqual(estimate.netRange.low, 16)
        XCTAssertEqual(estimate.netRange.high, 24)
        let meals = [estimate, label, manual]
        XCTAssertTrue(meals.containsEstimate)
        XCTAssertFalse([label, manual].containsEstimate)
        // Summe: Spanne über dieselbe Grundmenge wie die Tagessumme.
        XCTAssertEqual(meals.netRange.low, 22)
        XCTAssertEqual(meals.netRange.high, 30)
        XCTAssertEqual(meals.totals.netCarbs, 26, accuracy: 0.01)
        // Export: Spanne und Kennzeichen „Schätzung“ in der Zeile.
        let csv = KetoExport.csv(meals: meals)
        XCTAssertTrue(csv.contains(";\"Bowl\";20;16;24;yes;"))
        XCTAssertTrue(csv.contains(";\"Joghurt\";5;5;5;no;"))
    }
}
