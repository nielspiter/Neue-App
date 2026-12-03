import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// Paket P3 (Restliste Nr. 16–18): Zubereitungsschritte in eigenen Gerichten, mehr leichte Gerichte im Wochenplan,
/// Ziele je Mahlzeit.
final class P3PlanningTests: XCTestCase {

    // MARK: Nr. 18 Ziele je Mahlzeit

    func testMealGoalSharesMustAddUpToOneHundred() {
        XCTAssertTrue(MealGoals.standard.isValid)
        XCTAssertEqual(MealGoals.standard.sum, 100)
        XCTAssertEqual(MealGoals.standard, MealGoalShares(breakfast: 25, lunch: 30, dinner: 30, snack: 15))

        XCTAssertFalse(MealGoalShares(breakfast: 25, lunch: 30, dinner: 30, snack: 10).isValid, "95 %")
        XCTAssertFalse(MealGoalShares(breakfast: 30, lunch: 30, dinner: 30, snack: 15).isValid, "105 %")
        XCTAssertFalse(MealGoalShares(breakfast: -10, lunch: 40, dinner: 40, snack: 30).isValid, "kein Anteil unter 0")
        XCTAssertTrue(MealGoalShares(breakfast: 0, lunch: 50, dinner: 50, snack: 0).isValid, "Mahlzeit auslassen geht")

        // Regler: in Schritten, nie unter 0 oder über 100; die anderen Anteile bleiben, wie sie sind.
        var shares = MealGoals.adjusting(MealGoals.standard, .breakfast, by: MealGoals.step)
        XCTAssertEqual(shares.breakfast, 30)
        XCTAssertEqual(shares.lunch, 30)
        XCTAssertFalse(shares.isValid)
        shares = MealGoals.adjusting(shares, .snack, by: -MealGoals.step)
        XCTAssertTrue(shares.isValid)
        XCTAssertEqual(MealGoals.adjusting(shares, .snack, by: -100).snack, 0)
        XCTAssertEqual(MealGoals.adjusting(shares, .lunch, by: 500).lunch, 100)
    }

    func testStoredSharesRoundTripAndBrokenValuesFallBackToStandard() {
        let own = MealGoalShares(breakfast: 20, lunch: 35, dinner: 35, snack: 10)
        XCTAssertEqual(MealGoals.decode(MealGoals.encode(own)), own)
        XCTAssertEqual(MealGoals.decode(""), MealGoals.standard)
        XCTAssertEqual(MealGoals.decode("kaputt"), MealGoals.standard)
        let invalid = MealGoalShares(breakfast: 50, lunch: 50, dinner: 50, snack: 0)
        XCTAssertEqual(MealGoals.decode(MealGoals.encode(invalid)), MealGoals.standard, "ungültige Summe gilt nie")
    }

    func testMealGoalsAddUpExactlyToTheDayTarget() throws {
        let kcalShares = MealGoalShares(breakfast: 20, lunch: 35, dinner: 35, snack: 10)
        let proteinShares = MealGoalShares(breakfast: 30, lunch: 30, dinner: 30, snack: 10)
        let goals = MealGoals.goals(dayKcal: 2450, dayProtein: 140, kcalShares: kcalShares, proteinShares: proteinShares)
        XCTAssertEqual(Set(goals.keys), Set(MealGoalGroup.allCases))
        XCTAssertEqual(goals.values.reduce(0) { $0 + $1.kcal }, 2450, accuracy: 0.001)
        XCTAssertEqual(goals.values.reduce(0) { $0 + $1.protein }, 140, accuracy: 0.001)
        XCTAssertEqual(try XCTUnwrap(goals[.breakfast]).kcal, 490, accuracy: 0.001)
        XCTAssertEqual(try XCTUnwrap(goals[.breakfast]).protein, 42, accuracy: 0.001, "Eiweiß eigene Verteilung")
        XCTAssertEqual(try XCTUnwrap(goals[.snack]).kcal, 245, accuracy: 0.001)

        // Ungültige Verteilung (z. B. aus einer alten Sicherung): es gilt die Standard-Verteilung, die Summe stimmt.
        let broken = MealGoalShares(breakfast: 90, lunch: 90, dinner: 0, snack: 0)
        let fallback = MealGoals.goals(dayKcal: 2000, dayProtein: 100, kcalShares: broken, proteinShares: broken)
        XCTAssertEqual(try XCTUnwrap(fallback[.lunch]).kcal, 600, accuracy: 0.001)
        XCTAssertEqual(fallback.values.reduce(0) { $0 + $1.kcal }, 2000, accuracy: 0.001)

        // Anzeige gerundet: kcal auf 10, Eiweiß auf ganze Gramm.
        XCTAssertEqual(MealGoals.rounded(MealGoal(kcal: 612.5, protein: 31.6)), MealGoal(kcal: 610, protein: 32))
        // Kein Ziel (0 oder kleiner) ergibt keine negativen Zahlen.
        XCTAssertTrue(MealGoals.goals(dayKcal: -5, dayProtein: 0, kcalShares: .init(), proteinShares: .init())
            .values.allSatisfy { $0.kcal == 0 && $0.protein == 0 })
    }

    func testDiarySlotsMapToFourMealsAndSnacksAddUp() throws {
        XCTAssertEqual(MealGoalGroup.of(slotID: "breakfast"), .breakfast)
        XCTAssertEqual(MealGoalGroup.of(slotID: "lunch"), .lunch)
        XCTAssertEqual(MealGoalGroup.of(slotID: "dinner"), .dinner)
        for other in ["afternoon", "late", "own-1a2b3c4d", ""] {
            XCTAssertEqual(MealGoalGroup.of(slotID: other), .snack, other)
        }
        let eaten = MealGoals.eaten([
            (slotID: "breakfast", kcal: 400, protein: 20),
            (slotID: "afternoon", kcal: 150, protein: 10),
            (slotID: "late", kcal: 200, protein: 5),
            (slotID: "own-1a2b3c4d", kcal: 50, protein: 1)
        ])
        XCTAssertEqual(try XCTUnwrap(eaten[.breakfast]), MealGoal(kcal: 400, protein: 20))
        XCTAssertEqual(try XCTUnwrap(eaten[.snack]), MealGoal(kcal: 400, protein: 16))
        XCTAssertEqual(try XCTUnwrap(eaten[.lunch]), MealGoal(kcal: 0, protein: 0))
    }

    func testMealGoalsOffByDefaultAndNeverWithoutNumbers() {
        XCTAssertFalse(MealGoals.isShown(enabled: false, state: .normal), "ab Werk aus")
        XCTAssertTrue(MealGoals.isShown(enabled: true, state: .normal))
        XCTAssertTrue(MealGoals.isShown(enabled: true, state: .littleAppetiteOnly))
        XCTAssertFalse(MealGoals.isShown(enabled: true, state: .fewNumbersOnly))
        for state in GateState.allCombinations where state.protection {
            XCTAssertFalse(MealGoals.isShown(enabled: true, state: state), "nie im Schutzfall")
        }
        // Nur auf dem iPhone und mit der Sicherung: alle Schlüssel unter „gain.“.
        for key in MealGoals.allKeys { XCTAssertTrue(BackupSettings.includes(key), key) }
        let suite = "p3-goals-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { UserDefaults.standard.removePersistentDomain(forName: suite) }
        XCTAssertFalse(defaults.bool(forKey: MealGoals.enabledKey))
    }

    // MARK: Nr. 16 Zubereitungsschritte

    func testStepsAreCleanedAndReorderLikeTheList() {
        XCTAssertEqual(OwnDishSteps.clean(["  Reis kochen. ", "", "   ", "Servieren.\n"]), ["Reis kochen.", "Servieren."])
        XCTAssertEqual(OwnDishSteps.clean(Array(repeating: "x", count: 40)).count, OwnDishSteps.maxCount)
        XCTAssertEqual(OwnDishSteps.clean([String(repeating: "a", count: 900)]).first?.count, OwnDishSteps.maxLength)

        let steps = ["Eins", "Zwei", "Drei", "Vier"]
        // Gedrückt halten und ziehen: „Drei“ nach oben an die erste Stelle, „Eins“ ans Ende.
        XCTAssertEqual(OwnDishSteps.moved(steps, from: IndexSet(integer: 2), to: 0), ["Drei", "Eins", "Zwei", "Vier"])
        XCTAssertEqual(OwnDishSteps.moved(steps, from: IndexSet(integer: 0), to: 4), ["Zwei", "Drei", "Vier", "Eins"])
        XCTAssertEqual(OwnDishSteps.moved(steps, from: IndexSet([0, 1]), to: 4), ["Drei", "Vier", "Eins", "Zwei"])
        // VoiceOver „nach oben“/„nach unten“; am Rand bleibt alles.
        XCTAssertEqual(OwnDishSteps.moving(steps, at: 1, by: -1), ["Zwei", "Eins", "Drei", "Vier"])
        XCTAssertEqual(OwnDishSteps.moving(steps, at: 1, by: 1), ["Eins", "Drei", "Zwei", "Vier"])
        XCTAssertEqual(OwnDishSteps.moving(steps, at: 0, by: -1), steps)
        XCTAssertEqual(OwnDishSteps.moving(steps, at: 3, by: 1), steps)

        XCTAssertEqual(OwnDishSteps.decode(Data()), [])
        XCTAssertEqual(OwnDishSteps.decode(Data("kaputt".utf8)), [])
        XCTAssertEqual(OwnDishSteps.encode([" ", ""]), Data(), "keine Schritte = leer")
        XCTAssertEqual(OwnDishSteps.decode(OwnDishSteps.encode(steps)), steps)
    }

    @MainActor
    func testStepsSurviveBackupCopyAndShareInTheirOrder() throws {
        let made = try ModelContainer(for: OwnDish.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let item = MealItem(name: "Reis", grams: 300, kcal: 1050, protein: 21, carbs: 234, fat: 2)
        let dish = OwnDish(name: "Chili", portions: 4, items: [item])
        made.mainContext.insert(dish)
        XCTAssertEqual(dish.steps, [], "neu ohne Schritte")
        dish.steps = ["Reis kochen.", " ", "Hack braten.", "Alles mischen."]
        XCTAssertEqual(dish.steps, ["Reis kochen.", "Hack braten.", "Alles mischen."])
        dish.steps = OwnDishSteps.moved(dish.steps, from: IndexSet(integer: 2), to: 0)
        let order = ["Alles mischen.", "Reis kochen.", "Hack braten."]
        XCTAssertEqual(dish.steps, order)

        // Sicherung: als Datei geschrieben, gelesen und als neues Gericht angelegt.
        XCTAssertTrue(BackupArchive.recordFields["OwnDish"]?.contains("stepsData") == true)
        let record = try JSONDecoder().decode(OwnDishRecord.self, from: JSONEncoder().encode(OwnDishRecord(dish)))
        let restored = record.model()
        made.mainContext.insert(restored)
        XCTAssertEqual(restored.steps, order)
        // Ältere Sicherung ohne Schritte: das Gericht kommt ohne Schritte an.
        var old = OwnDishRecord(dish)
        old.stepsData = nil
        XCTAssertEqual(old.model().steps, [])

        // Kopie und geteilte Datei behalten die Reihenfolge.
        XCTAssertEqual(dish.duplicate(name: "Chili 2").steps, order)
        let file = OwnShareFile.dish(dish, includeValues: false)
        XCTAssertEqual(file.steps, order)
        XCTAssertEqual(try JSONDecoder().decode(OwnShareFile.self, from: file.encoded()), file)
        XCTAssertTrue(file.previewLines.contains("1. Alles mischen."))
        XCTAssertNil(OwnShareFile.dish(OwnDish(name: "Leer", portions: 1, items: [item]), includeValues: false).steps)
        withExtendedLifetime(made) {}
    }

    // MARK: Nr. 17 Gerichte je Ziel

    private func options(losing: Bool, excluding: Set<FoodExclusion> = []) -> [PlanDish] {
        PlanDish.Slot.allCases.flatMap {
            WeekPlan.options(slot: $0, appetite: nil, setup: PlanSetup(), excluding: excluding, disliked: [], losing: losing)
        }
    }

    func testAtLeastFortyDishesPerGoal() {
        let losing = options(losing: true)
        XCTAssertGreaterThanOrEqual(losing.count, 40, "Abnehmen")
        XCTAssertTrue(losing.allSatisfy { $0.lean && $0.fitsLosing })
        // Halten und Zunehmen bekommen die übrigen Gerichte (nie die leichten, siehe LeanWeekPlanTests).
        let other = options(losing: false)
        XCTAssertGreaterThanOrEqual(other.count, 40, "Halten")
        XCTAssertTrue(other.allSatisfy { !$0.lean })
        for slot in PlanDish.Slot.allCases {
            XCTAssertGreaterThanOrEqual(losing.filter { $0.slot == slot }.count, 10, "\(slot)")
        }
    }

    func testLighterDishesAreVariedAndKeepTheLoseDayBounds() throws {
        let lean = PlanDish.all.filter(\.lean)
        // Etwa ein Drittel oder mehr ohne Fleisch und Fisch, einige ganz pflanzlich, in jeder Mahlzeit.
        let vegetarian = lean.filter { $0.tags.contains(.vegetarian) }
        XCTAssertGreaterThanOrEqual(Double(vegetarian.count), Double(lean.count) / 3)
        let plantOnly: Set<FoodExclusion> = [.meat, .fish, .dairy, .eggs]
        for slot in PlanDish.Slot.allCases {
            XCTAssertGreaterThanOrEqual(lean.filter { $0.slot == slot && !$0.isExcluded(by: plantOnly) }.count, 2, "\(slot)")
            XCTAssertGreaterThanOrEqual(lean.filter { $0.slot == slot && $0.cheap }.count, 3, "\(slot)")
            XCTAssertGreaterThanOrEqual(lean.filter { $0.slot == slot && $0.minutes <= 20 }.count, 1, "\(slot)")
        }
        // Grenzen, auf denen die Abnehm-Tests beruhen: bei 1200 kcal reichen drei Mahlzeiten mit Portion 0,75, und
        // vier Mahlzeiten sind immer zu viel (dann fällt „Zwischendurch“ weg).
        func kcal(_ slot: PlanDish.Slot) -> [Double] { lean.filter { $0.slot == slot }.map(\.kcal) }
        let maxMain = try [PlanDish.Slot.breakfast, .lunch, .dinner].map { try XCTUnwrap(kcal($0).max()) }.reduce(0, +)
        let minAll = try PlanDish.Slot.allCases.map { try XCTUnwrap(kcal($0).min()) }.reduce(0, +)
        XCTAssertLessThanOrEqual(maxMain * 0.75, 1200)
        XCTAssertGreaterThan(minAll * 0.75, 1200)
        XCTAssertGreaterThanOrEqual(minAll * WeekPlan.maxLoseFactor, 3400)
    }

    func testNewIngredientsCarryTheRightHints() throws {
        func dish(_ id: String) throws -> PlanDish { try XCTUnwrap(PlanDish.all.first { $0.id == id }, id) }
        XCTAssertTrue(try dish("leanturkeypasta").isExcluded(by: [.meat]), "Pute ist Fleisch")
        XCTAssertFalse(try dish("leanturkeypasta").tags.contains(.vegetarian))
        XCTAssertTrue(try dish("leancodpotato").isExcluded(by: [.fish]), "Kabeljau ist Fisch")
        XCTAssertTrue(try dish("leancottagebread").isExcluded(by: [.dairy]), "Hüttenkäse ist Milch")
        XCTAssertTrue(try dish("leanbeanchili").tags.contains(.vegetarian))
        XCTAssertFalse(try dish("leanbeanchili").isExcluded(by: [.meat, .fish, .dairy, .eggs, .gluten]))
        XCTAssertEqual(ShopArea.of("cucumber"), .produce)
        XCTAssertEqual(ShopArea.of("turkey"), .meatFish)
        XCTAssertEqual(ShopArea.of("cod"), .frozen)
        XCTAssertEqual(ShopArea.of("cottagecheese"), .dairy)
        for id in ["cucumber", "zucchini", "mushrooms", "onions", "turkey", "cod", "cottagecheese"] {
            XCTAssertNotEqual(PlanText.ingredientName(id), id, id)
        }
        for dish in PlanDish.leanMore { XCTAssertNotEqual(PlanText.dishName(dish.id), dish.id, dish.id) }
    }
}
