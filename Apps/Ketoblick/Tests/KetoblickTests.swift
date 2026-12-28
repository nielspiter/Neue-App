import XCTest
import PhotoCore
@testable import Ketoblick

final class KetoblickTests: XCTestCase {
    private func demo() throws -> KetoAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoKeto", withExtension: "json"))
        return try JSONDecoder().decode(KetoAnalysis.self, from: Data(contentsOf: url))
    }

    /// Gemischtes Gericht mit fünf Bestandteilen und zwei Tauschen für die Rechenregeln.
    private func bowl() throws -> KetoAnalysis {
        try JSONDecoder().decode(KetoAnalysis.self, from: Data(Self.bowlJSON.utf8))
    }

    private static let bowlJSON = #"""
    {"items": [
     {"name": "Kürbis- und Sesamkerne", "grams": 15, "net_carbs_g": 0, "fiber_g": 1, "protein_g": 4, "fat_g": 7, "kcal": 85, "main_carb_source": false, "basis": "ein Esslöffel, über die Bowl gestreut"},
     {"name": "Falafel", "grams": 160, "net_carbs_g": 50, "fiber_g": 8, "protein_g": 21, "fat_g": 28, "kcal": 530, "main_carb_source": true, "basis": "vier Stück, Kichererbsen-Teig, frittiert"},
     {"name": "Avocado-Creme", "grams": 60, "net_carbs_g": 1, "fiber_g": 4, "protein_g": 1, "fat_g": 9, "kcal": 96, "main_carb_source": false, "basis": "etwa zwei Esslöffel"},
     {"name": "Kichererbsen in Tomatensoße", "grams": 50, "net_carbs_g": 9, "fiber_g": 3, "protein_g": 4, "fat_g": 2, "kcal": 70, "main_carb_source": true, "basis": "Menge unter dem Salat nicht genau sichtbar"},
     {"name": "Gurke und Rotkohl", "grams": 60, "net_carbs_g": 1, "fiber_g": 1, "protein_g": 0, "fat_g": 0, "kcal": 12, "main_carb_source": false, "basis": "ein paar Würfel und Streifen"}],
     "swaps": [
     {"item": "Falafel", "swap_to": "Halloumi, gegrillt", "new_net_carbs_g": 5, "reason": "Ähnlich sättigend.", "item_short": "Falafel", "swap_short": "Halloumi"},
     {"item": "Kichererbsen in Tomatensoße", "swap_to": "Gurkenwürfel mit Olivenöl", "new_net_carbs_g": 1, "reason": "Hülsenfrüchte bringen viel Stärke, Gurke kaum.", "item_short": "Kichererbsen", "swap_short": "Gurke"}],
     "is_food": true, "meal_name": "Falafel-Bowl", "total": {"net_carbs_g": 61, "fiber_g": 17, "protein_g": 30, "fat_g": 46, "kcal": 793}, "hidden_carbs": ["Falafel-Teig enthält oft Mehl.", "Fertige Bowls haben oft ein gesüßtes Dressing."], "keto_rating": "high_carb", "confidence": "medium", "note": "Beispiel-Ergebnis: Die echte Auswertung ist noch nicht eingerichtet.", "hidden_question": "War ein Dressing oder eine Joghurt-Soße dabei?", "from_label": false, "label_kind": "none"}
    """#

    func testBowlDecodes() throws {
        let analysis = try bowl()
        XCTAssertTrue(analysis.isFood)
        XCTAssertEqual(analysis.items.count, 5)
        XCTAssertEqual(analysis.swaps.count, 2)
        XCTAssertEqual(analysis.adjustedTotal(applying: [], portion: 1).netCarbs, 61, accuracy: 0.01)
    }

    /// Das mitgelieferte Beispiel: Zahlen, Name und Fotos passen zusammen, und der eine Tausch genügt.
    func testDemoSwapIsConsistent() throws {
        let analysis = try demo()
        XCTAssertTrue(analysis.isFood)
        XCTAssertEqual(analysis.items.count, 1)
        XCTAssertEqual(analysis.items.map(\.netCarbs).reduce(0, +), analysis.total.netCarbs, accuracy: 0.01)
        XCTAssertEqual(analysis.adjustedTotal(applying: [], portion: 1).netCarbs, 46, accuracy: 0.01)
        XCTAssertEqual(analysis.adjustedTotal(applying: [0], portion: 1).netCarbs, 9, accuracy: 0.01)
        XCTAssertEqual(analysis.carbsSaved(applying: [0], portion: 1), 37, accuracy: 0.01)
        XCTAssertEqual(KetoAdvice.best(for: analysis, applied: [], excluded: [], portion: 1, extra: 0, before: 7, budget: 30), .swap(0))
        XCTAssertEqual(KetoAdvice.best(for: analysis, applied: [0], excluded: [], portion: 1, extra: 0, before: 7, budget: 30), .fits)
        // Diese Spanne steht auch auf der Bezahlseite.
        let range = KetoAnalysis.range(netCarbs: 46, confidence: analysis.confidence, itemCount: 1)
        XCTAssertEqual(range.low, 37)
        XCTAssertEqual(range.high, 55)
        let photo = try XCTUnwrap(analysis.swaps[0].samplePhoto)
        for name in ["demo-scan", "demo-tofu", "demo-chicken", "demo-ei", photo] {
            XCTAssertNotNil(MealPhotos.sample(name), name)
        }
        // Der Grund der Schätzung galt den Nudeln, nicht dem Salat.
        XCTAssertEqual(analysis.adjustedItems(applying: [0], portion: 1)[0].basis, "")
    }

    func testSwapLowersNetCarbs() throws {
        let analysis = try bowl()
        let swapped = analysis.adjustedTotal(applying: [0], portion: 1)
        XCTAssertEqual(swapped.netCarbs, 16, accuracy: 0.01)
        XCTAssertEqual(analysis.carbsSaved(applying: [0, 1], portion: 1), 53, accuracy: 0.01)
        let items = analysis.adjustedItems(applying: [0], portion: 1)
        XCTAssertTrue(items.contains { $0.name == "Halloumi, gegrillt" })
        XCTAssertFalse(items.contains { $0.name == "Falafel" })
    }

    func testPortionScalesAndUnknownSwapIsIgnored() throws {
        var analysis = try bowl()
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
                                      "sglt2": "no", "insulin": "no", "pressure": "no", "pregnant": "no", "edHistory": "no"]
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
        meds["insulin"] = "unsure"
        XCTAssertTrue(KetoPlan.make(from: OnboardingAnswers(values: meds)).insulinCaution)
        XCTAssertNil(KetoPlan.make(from: OnboardingAnswers(values: meds)).limit)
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
        let analysis = try bowl()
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
        let analysis = try bowl()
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

    // MARK: Laufender Tag und Wochenbilanz

    @MainActor
    func testRunningDayDoesNotCount() {
        let calendar = Calendar.current
        let now = calendar.date(bySettingHour: 18, minute: 0, second: 0, of: .now) ?? .now
        func meal(_ daysAgo: Int, _ carbs: Double) -> KetoMeal {
            let date = calendar.date(byAdding: .day, value: -daysAgo, to: now) ?? now
            return KetoMeal(date: date, name: "x", macros: KetoMacros(netCarbs: carbs, fiber: 0, protein: 0, fat: 0, kcal: 0))
        }
        // Beispielwoche: sechs abgeschlossene Tage, einer darüber; heute passt bisher, zählt aber noch nicht.
        let meals = [meal(6, 20), meal(5, 41), meal(4, 18), meal(3, 22), meal(2, 16), meal(1, 23), meal(0, 7)]
        let result = KetoStats.weekResult(meals, budget: 30, now: now)
        XCTAssertEqual(result.fitting, 5)
        XCTAssertEqual(result.finished, 6)
        XCTAssertEqual(KetoStats.greenDays(meals, budget: 30, now: now), 5)
        XCTAssertEqual(KetoStats.greenStreak(meals, budget: 30, now: now), 4)
        // Nur heute eingetragen: noch keine Bilanz, noch keine Etappe.
        XCTAssertEqual(KetoStats.weekResult([meal(0, 7)], budget: 30, now: now).finished, 0)
        XCTAssertEqual(KetoStats.greenDays([meal(0, 7)], budget: 30, now: now), 0)
    }

    func testCalendarWeeksStartOnFirstWeekday() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
        // Donnerstag, 14. Januar 2027
        let now = try XCTUnwrap(calendar.date(from: DateComponents(year: 2027, month: 1, day: 14, hour: 18)))
        for (first, day) in [(2, 14), (1, 13)] {
            calendar.firstWeekday = first
            let weeks = KetoStats.calendarWeeks(now: now, calendar: calendar)
            XCTAssertEqual(weeks.map(\.count), [7, 7, 7, 7, 7])
            XCTAssertEqual(weeks[0].first.map { calendar.component(.day, from: $0) }, day)
            XCTAssertTrue(weeks.allSatisfy { calendar.component(.weekday, from: $0[0]) == first })
            XCTAssertTrue(weeks[4].contains(calendar.startOfDay(for: now)))
        }
    }

    /// Nach einem Tausch zeigt die Dose nie das alte Foto, auch nicht beim erneuten Eintragen.
    @MainActor
    func testSwappedMealHidesOldPhoto() {
        let macros = KetoMacros(netCarbs: 16, fiber: 0, protein: 0, fat: 0, kcal: 0)
        let swapped = KetoMeal(name: "Bowl", macros: macros, confidence: "medium", swapsUsed: 1, photo: Data([1]), photoIsOutdated: true)
        XCTAssertTrue(swapped.showsOldFood)
        XCTAssertTrue(swapped.repeated().showsOldFood)
        XCTAssertEqual(swapped.repeated().swapsUsed, 0)
        XCTAssertFalse(KetoMeal(name: "Bowl", macros: macros, confidence: "medium", photo: Data([1])).showsOldFood)
    }

    /// Nur ein Foto, das ausdrücklich das getauschte Gericht zeigt, darf nach einem Tausch stehen bleiben.
    @MainActor
    func testPhotoOfSwappedMealStays() {
        let macros = KetoMacros(netCarbs: 9, fiber: 0, protein: 0, fat: 0, kcal: 0)
        let meal = KetoMeal(name: "Salat", macros: macros, confidence: "medium", swapsUsed: 1, photo: Data([1]), photoShowsSwap: true)
        XCTAssertFalse(meal.showsOldFood)
        XCTAssertFalse(meal.repeated().showsOldFood)
    }

    /// Fach ohne Foto: Name und Grammzahl, „≈“ nur bei einer Schätzung; das Zeichen folgt dem ersten Lebensmittel im Namen.
    @MainActor
    func testTileWithoutPhotoShowsNameAndAmount() throws {
        let items = try bowl().adjustedItems(applying: [0], portion: 1)
        let macros = KetoMacros(netCarbs: 16, fiber: 0, protein: 0, fat: 0, kcal: 0)
        let tile = KetoMeal(name: "Bowl", macros: macros, confidence: "medium", swapsUsed: 1, photo: Data([1]), photoIsOutdated: true, items: items).tile
        XCTAssertNil(tile.image)
        XCTAssertEqual(tile.name, "Bowl")
        XCTAssertTrue(tile.parts.contains(FoodPart(name: "Halloumi, gegrillt", weight: 160)))
        XCTAssertTrue(tile.showsParts(in: CGSize(width: 110, height: 270)), "Großes Fach: farbige, benannte Bestandteile")
        XCTAssertFalse(tile.showsParts(in: CGSize(width: 40, height: 270)), "Schmales Fach bleibt ruhig")
        XCTAssertEqual(FoodFields.shown(tile.parts).count, 4)
        XCTAssertEqual(FoodFields.shares(tile.parts).reduce(0, +), 1, accuracy: 0.001)
        XCTAssertEqual(tile.amount, T("unit.g.approx", 16.0.whole))
        XCTAssertEqual(KetoMeal(name: "Kaffee", macros: macros).tile.amount, T("unit.g", 16.0.whole), "Selbst eingetragen: ohne ≈")
        XCTAssertEqual(Food.symbol(for: "Kaffee mit Sahne"), "cup.and.saucer.fill")
        XCTAssertEqual(Food.hex(for: "Kaffee mit Sahne"), Food.hex(for: "Coffee"))
        XCTAssertEqual(Food.hex(for: "Blumenkohlreis"), Food.hex(for: "Joghurt"))
        XCTAssertNotEqual(Food.hex(for: "Reis"), Food.hex(for: "Ei"))
    }

    // MARK: Etikett Europa / USA

    func testLabelCarbsByRegion() {
        XCTAssertEqual(LabelCarbs.net(carbs: 12, fiber: 5, kind: .available), 12, "Europa: Ballaststoffe sind schon abgezogen")
        XCTAssertEqual(LabelCarbs.net(carbs: 12, fiber: 5, kind: .total), 7)
        XCTAssertEqual(LabelCarbs.net(carbs: 3, fiber: 5, kind: .total), 0)
        XCTAssertEqual(LabelCarbs.Kind.usual(region: "DE"), .available)
        XCTAssertEqual(LabelCarbs.Kind.usual(region: "us"), .total)
    }

    /// Neue Felder der KI sind freiwillig: Ohne sie gelten die langen Namen.
    func testShortSwapNamesAreOptional() throws {
        let old = Data(#"{"item": "Falafel", "swap_to": "Halloumi, gegrillt", "new_net_carbs_g": 5, "reason": ""}"#.utf8)
        let swap = try JSONDecoder().decode(KetoSwap.self, from: old)
        XCTAssertEqual(swap.newName, "Halloumi, gegrillt")
        XCTAssertEqual(swap.oldName, "Falafel")
        XCTAssertEqual(try bowl().swaps[0].newName, "Halloumi")
        XCTAssertEqual(KetoSwap(item: "Reis", swapTo: "Blumenkohlreis", newNetCarbs: 3, reason: "", swapShort: " ").newName, "Blumenkohlreis")
    }

    // MARK: Dose

    private let inner = CGSize(width: 327, height: 278)

    func testTileAreaIsProportionalToNetCarbs() {
        for budget in [15.0, 30, 50, 100, 150] {
            let nets = [budget * 0.1, budget * 0.14, budget * 0.5]
            let slots = BoxLayout.slots(nets, budget: budget, inner: inner)
            XCTAssertEqual(slots.count, 3)
            let perGram = inner.width * inner.height / CGFloat(budget)
            for slot in slots {
                XCTAssertEqual(slot.rect.width * slot.rect.height, perGram * CGFloat(nets[slot.index]), accuracy: 0.5, "Budget \(budget)")
            }
        }
    }

    func testTilesKeepOrderAndStackWhenNarrow() {
        // Ei 3 und Huhn 4 liegen untereinander, die Bowl daneben (wie im Entwurf).
        XCTAssertEqual(BoxLayout.columns([3, 4, 16], pointsPerGram: inner.width / 30, height: inner.height), [[0, 1], [2]])
        // Ohne Kohlenhydrate kein Fach.
        XCTAssertEqual(BoxLayout.slots([0, 4, 0.2], budget: 30, inner: inner).map(\.index), [1])
        XCTAssertTrue(BoxLayout.slots([], budget: 30, inner: inner).isEmpty)
        XCTAssertTrue(BoxLayout.slots([5], budget: 0, inner: inner).isEmpty)
    }

    func testOverflowLeavesTheBoxOnlyWhenOverBudget() {
        let over = BoxLayout.slots([3, 4, 61], budget: 30, inner: inner)
        XCTAssertGreaterThan(over.map(\.rect.maxX).max() ?? 0, inner.width)
        // Viele winzige Mahlzeiten: Die Mindestbreite drückt nie etwas über den Rand, solange das Budget reicht.
        let tiny = BoxLayout.slots(Array(repeating: 0.6, count: 40), budget: 150, inner: CGSize(width: 200, height: 50))
        XCTAssertLessThanOrEqual(tiny.map(\.rect.maxX).max() ?? 0, 200.5)
    }

    func testBoxShrinksUntilOverflowFits() {
        XCTAssertEqual(BoxLayout.innerWidth(total: 23, budget: 30, available: 353, rim: 13), 327)
        let width = BoxLayout.innerWidth(total: 68, budget: 30, available: 353, rim: 10)
        XCTAssertEqual(width, 151.3, accuracy: 0.1)
        XCTAssertLessThanOrEqual(10 + width * 68 / 30, 353.01)
        XCTAssertEqual(BoxLayout.innerWidth(total: 400, budget: 30, available: 353, rim: 10), 130, "Nie kleiner als 130")
    }
}
