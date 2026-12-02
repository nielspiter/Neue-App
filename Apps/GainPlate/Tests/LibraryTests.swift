import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// Etappe 7c–7e: eigene Lebensmittel, Gerichte (Gewicht nach dem Kochen, verschachtelt, Kopie), Teller, Vorschläge
/// nach Uhrzeit und die Reihenfolge der Favoriten.
final class LibraryTests: XCTestCase {
    private var container: ModelContainer?

    @MainActor
    private func context() throws -> ModelContext {
        let made = try ModelContainer(for: Meal.self, OwnDish.self, OwnFood.self, FavoriteMeal.self,
                                      configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        container = made
        return made.mainContext
    }

    // MARK: Eigene Lebensmittel

    func testPerPortionValuesAreConvertedTo100g() {
        let per100 = OwnFoodMath.per100(fromPortion: Nutrients(kcal: 246, protein: 18, carbs: 22.8, fat: 8.4), grams: 60)
        XCTAssertEqual(per100.kcal, 410, accuracy: 0.001)
        XCTAssertEqual(per100.protein, 30, accuracy: 0.001)
        XCTAssertEqual(per100.carbs, 38, accuracy: 0.001)
        XCTAssertEqual(per100.fat, 14, accuracy: 0.001)
        XCTAssertEqual(OwnFoodMath.per100(fromPortion: per100, grams: 0), .zero, "ohne Portionsgewicht keine Umrechnung")
    }

    func testAmountRounding() {
        let v = OwnFoodMath.amount(per100: Nutrients(kcal: 452, protein: 10, carbs: 58, fat: 20), grams: 45)
        XCTAssertEqual(v.kcal, 203)
        XCTAssertEqual(v.protein, 4.5, accuracy: 0.001)
        XCTAssertEqual(v.carbs, 26.1, accuracy: 0.001)
        XCTAssertEqual(v.fat, 9, accuracy: 0.001)
    }

    func testPlausibility() {
        XCTAssertTrue(OwnFoodMath.isPlausible(Nutrients(kcal: 410, protein: 30, carbs: 38, fat: 14)))
        XCTAssertFalse(OwnFoodMath.isPlausible(Nutrients(kcal: 4100, protein: 30, carbs: 38, fat: 14)), "Tippfehler")
        XCTAssertFalse(OwnFoodMath.isPlausible(Nutrients(kcal: 400, protein: 60, carbs: 50, fat: 10)), "mehr als 100 g je 100 g")
    }

    @MainActor
    func testOwnFoodLogsFixedValuesWithOwnOrigin() throws {
        let ctx = try context()
        let bar = OwnFood(name: "Riegel", per100: Nutrients(kcal: 410, protein: 30, carbs: 38, fat: 14), servingGrams: 60,
                          servingName: "1 Riegel", source: "label")
        ctx.insert(bar)
        XCTAssertEqual(bar.defaultGrams, 60, "eigene Portion als Vorschlag")
        let meal = bar.meal(grams: 60)
        XCTAssertEqual(meal.kcal, 246)
        XCTAssertEqual(meal.protein, 18)
        XCTAssertEqual(meal.origin, .label, "vom Etikett gelesen bleibt Etikett")
        XCTAssertFalse(meal.isEstimate)
        XCTAssertEqual(meal.name, bar.defaultMealName)
        let own = OwnFood(name: "Müsli", per100: Nutrients(kcal: 452, protein: 10, carbs: 58, fat: 19))
        XCTAssertEqual(own.defaultGrams, 100)
        XCTAssertEqual(own.meal(grams: 50).origin, .own)
    }

    func testDraftFromDatabaseProductIsAnEditableCopy() {
        let product = FoodProduct(id: "4000000000001", name: "Skyr", brand: "Arla", kcal100: 63, protein100: 11,
                                  carbs100: 4, fat100: 0.2, servingGrams: 150)
        let d = OwnFoodDraft.from(product: product)
        XCTAssertEqual(d.name, "Skyr")
        XCTAssertEqual(d.source, "copy")
        XCTAssertEqual(d.per100.protein, 11)
        XCTAssertEqual(d.servingGrams, 150)
        let label = OwnFoodDraft.from(product: .fromLabel(NutritionLabel.Values(kcal: 368, protein: 13.5, carbs: 60, fat: 6.1)))
        XCTAssertEqual(label.source, "label")
        XCTAssertEqual(label.name, "", "Name vom Etikett gibt der Nutzer selbst")
    }

    func testDraftFromLoggedMealSkipsEstimates() {
        let item = MealItem(name: "Skyr · Arla", grams: 150, kcal: 95, protein: 16.5, carbs: 6, fat: 0.3)
        let packaged = Meal(name: "Skyr (150 g)", kcal: 95, protein: 16.5, items: [item], origin: .package)
        let d = OwnFoodDraft.from(meal: packaged)
        XCTAssertEqual(d?.per100.kcal ?? 0, 63.33, accuracy: 0.01)
        XCTAssertEqual(d?.per100.protein ?? 0, 11, accuracy: 0.001)
        let estimate = Meal(name: "Bowl", kcal: 700, protein: 30, confidence: "medium", items: [item], origin: .photo)
        XCTAssertNil(OwnFoodDraft.from(meal: estimate), "eine Schätzung wird kein fester Wert")
    }

    func testLibrarySearchIgnoresCaseAndAccents() {
        XCTAssertTrue(LibrarySearch.matches("Knuspermüsli selbst gemacht", query: "MUSLI selbst"))
        XCTAssertFalse(LibrarySearch.matches("Proteinriegel", query: "müsli"))
        XCTAssertTrue(LibrarySearch.matches("egal", query: "  "))
    }

    // MARK: Gerichte

    @MainActor
    func testCookedWeightDrivesGrams() throws {
        let ctx = try context()
        let rice = OwnDishMath.item(name: "Reis", grams: 300, kcal100: 350, protein100: 7)
        let mince = MealItem(name: "Hack", grams: 500, kcal: 1250, protein: 100, carbs: 0, fat: 95)
        let dish = OwnDish(name: "Chili", portions: 4, items: [rice, mince])
        ctx.insert(dish)
        XCTAssertEqual(dish.rawGrams, 800)
        XCTAssertEqual(dish.totalGrams, 800, "ohne Wiegen zählt das Rohgewicht")
        dish.cookedGrams = 1150
        XCTAssertEqual(dish.totalGrams, 1150)
        XCTAssertEqual(dish.portionGrams, 287.5, accuracy: 0.001)
        let meal = dish.meal(grams: 230)
        // 2300 kcal × 230/1150 = 460
        XCTAssertEqual(meal.kcal, 460)
        XCTAssertEqual(meal.protein, 24)
        XCTAssertEqual(meal.origin, .recipe)
        XCTAssertEqual(meal.items.count, 2)
        XCTAssertEqual(meal.items.first?.grams ?? 0, 60, accuracy: 0.001, "Zutaten anteilig")
    }

    @MainActor
    func testNestedDishAndDuplicate() throws {
        let ctx = try context()
        let sauce = OwnDish(name: "Tomatensoße", portions: 1,
                            items: [MealItem(name: "Tomaten", grams: 800, kcal: 160, protein: 8, carbs: 24, fat: 2),
                                    MealItem(name: "Öl", grams: 20, kcal: 180, protein: 0, carbs: 0, fat: 20)])
        sauce.cookedGrams = 600
        ctx.insert(sauce)
        let part = sauce.ingredient(grams: 150)
        XCTAssertEqual(part.name, "Tomatensoße")
        XCTAssertEqual(part.kcal, 85, accuracy: 0.001, "340 kcal × 150/600")
        let pasta = OwnDish(name: "Nudeln mit Soße", portions: 2,
                            items: [MealItem(name: "Nudeln", grams: 250, kcal: 900, protein: 32, carbs: 180, fat: 4), part])
        XCTAssertEqual(pasta.total.kcal, 985, accuracy: 0.001)
        let copy = sauce.duplicate(name: "Tomatensoße (Kopie)")
        XCTAssertEqual(copy.cookedGrams, 600)
        XCTAssertEqual(copy.items, sauce.items)
        XCTAssertEqual(copy.portions, sauce.portions)
    }

    func testItemScalingKeepsProportions() {
        let item = MealItem(name: "Reis", grams: 300, kcal: 1050, protein: 21, carbs: 231, fat: 3)
        let half = item.scaled(toGrams: 150)
        XCTAssertEqual(half.kcal, 525, accuracy: 0.001)
        XCTAssertEqual(half.grams, 150, accuracy: 0.001)
        XCTAssertEqual(item.scaled(toGrams: 0), item, "0 g wird ignoriert")
    }

    // MARK: Teller

    func testPlateLogsSeparatelyAndTogetherWithHonestSpan() {
        let skyr = Meal(name: "Skyr (150 g)", kcal: 95, protein: 16, carbs: 6, fat: 0,
                        items: [MealItem(name: "Skyr", grams: 150, kcal: 95, protein: 16, carbs: 6, fat: 0)], origin: .package)
        let bowl = Meal(name: "Bowl", kcal: 700, protein: 40, carbs: 80, fat: 20, confidence: "medium",
                        items: [MealItem(name: "Reis", grams: 200, kcal: 400, protein: 10, carbs: 80, fat: 2),
                                MealItem(name: "Hähnchen", grams: 150, kcal: 300, protein: 30, carbs: 0, fat: 18)],
                        origin: .photo, kcalLow: 560, kcalHigh: 900, proteinLow: 32, proteinHigh: 50)
        var plate = [PlateItem(meal: skyr), PlateItem(meal: bowl)]
        plate[0].factor = 2
        XCTAssertEqual(Plate.totals(plate).kcal, 890, accuracy: 0.001)
        XCTAssertTrue(Plate.hasEstimates(plate))
        let span = Plate.kcalSpan(plate)
        XCTAssertEqual(span.low, 190 + 560, accuracy: 0.001)
        XCTAssertEqual(span.high, 190 + 900, accuracy: 0.001)

        let separate = Plate.separate(plate, date: .now)
        XCTAssertEqual(separate.count, 2)
        XCTAssertEqual(separate[0].kcal, 190)
        XCTAssertEqual(separate[0].origin, .package)
        XCTAssertEqual(separate[0].items.first?.grams ?? 0, 300, accuracy: 0.001)
        XCTAssertTrue(separate[1].isEstimate, "Schätzung bleibt Schätzung")
        XCTAssertEqual(separate[1].kcalSpan.low, 560, accuracy: 0.001)

        let one = Plate.combined(plate, name: "Mittag", date: .now)
        XCTAssertEqual(one.kcal, 890)
        XCTAssertEqual(one.origin, .photo)
        XCTAssertTrue(one.isEstimate)
        XCTAssertEqual(one.kcalSpan.low, 750, accuracy: 0.001)
        XCTAssertEqual(one.kcalSpan.high, 1090, accuracy: 0.001)
        XCTAssertEqual(one.items.count, 3)
        XCTAssertNil(Plate.dish(plate, name: "x"), "mit Schätzung kein Gericht")
    }

    func testPlateWithoutEstimatesStaysFixed() {
        let a = Meal(name: "Brot", kcal: 250, protein: 8, origin: .package)
        let b = Meal(name: "Käse", kcal: 120, protein: 8, origin: .own)
        let plate = [PlateItem(meal: a), PlateItem(meal: b)]
        let one = Plate.combined(plate, name: "Brot mit Käse", date: .now)
        XCTAssertFalse(one.isEstimate)
        XCTAssertEqual(one.origin, .recipe, "gemischte Herkunft: aus Teilen gerechnet")
        XCTAssertEqual(one.kcal, 370)
        XCTAssertNotNil(Plate.dish(plate, name: "Brot mit Käse"))
        XCTAssertEqual(Plate.combinedOrigin([PlateItem(meal: a)]), .package)
    }

    func testSplitDishIntoIngredientsKeepsTotals() {
        let bowl = Meal(name: "Bowl", kcal: 700, protein: 40, carbs: 80, fat: 20, confidence: "medium",
                        items: [MealItem(name: "Reis", grams: 200, kcal: 400, protein: 10, carbs: 80, fat: 2),
                                MealItem(name: "Hähnchen", grams: 150, kcal: 300, protein: 30, carbs: 0, fat: 18)],
                        origin: .photo, kcalLow: 560, kcalHigh: 900, proteinLow: 32, proteinHigh: 50)
        let item = PlateItem(meal: bowl)
        XCTAssertTrue(item.canSplit)
        let parts = item.split()
        XCTAssertEqual(parts.count, 2)
        XCTAssertEqual(Plate.totals(parts).kcal, 700, accuracy: 0.001)
        XCTAssertEqual(Plate.kcalSpan(parts).low, 560, accuracy: 0.001)
        XCTAssertEqual(Plate.kcalSpan(parts).high, 900, accuracy: 0.001)
        XCTAssertTrue(parts.allSatisfy(\.isEstimate))
    }

    func testPlateFactorSteps() {
        XCTAssertEqual(Plate.nextFactor(1, up: true), 1.25)
        XCTAssertEqual(Plate.nextFactor(0.25, up: false), 0.25)
        XCTAssertEqual(Plate.nextFactor(5, up: true), 5)
    }

    // MARK: Vorschläge nach Uhrzeit

    func testTimeSuggestionsUseHourOfDayAndSkipToday() {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Europe/Berlin")!
        let now = cal.date(from: DateComponents(year: 2026, month: 11, day: 30, hour: 8, minute: 0))!
        func at(_ daysAgo: Int, _ hour: Int, _ minute: Int = 0) -> Date {
            let day = cal.date(byAdding: .day, value: -daysAgo, to: now)!
            return cal.date(bySettingHour: hour, minute: minute, second: 0, of: day)!
        }
        let names = ["Haferbrei", "Haferbrei", "Haferbrei", "Hähnchen", "Hähnchen", "Skyr", "Brot", "Brot", "Haferbrei"]
        let dates = [at(1, 7, 30), at(2, 8, 15), at(3, 9, 0), at(1, 13), at(2, 13), at(1, 8), at(4, 6, 45), at(5, 7), at(0, 7)]
        let picks = TimeSuggestions.pick(names: names, dates: dates, at: now, calendar: cal)
        XCTAssertEqual(picks.map { names[$0] }, ["Haferbrei", "Brot"], "nur ±90 Minuten, mindestens zweimal, häufigste zuerst")
        XCTAssertEqual(picks.first, 0, "jüngster Eintrag vor heute")
        let hidden = TimeSuggestions.pick(names: names, dates: dates, at: now, hidden: ["haferbrei"], calendar: cal)
        XCTAssertEqual(hidden.map { names[$0] }, ["Brot"], "ausgeblendet bleibt weg")
        XCTAssertEqual(TimeSuggestions.distance(23 * 60 + 30, 30), 60, "über Mitternacht")
    }

    func testTimeSuggestionsHideStoreRoundTrip() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "LibraryTests.hidden"))
        TimeSuggestions.resetHidden(defaults)
        TimeSuggestions.hide("  Haferbrei ", defaults)
        XCTAssertEqual(TimeSuggestions.hidden(defaults), ["haferbrei"])
        TimeSuggestions.resetHidden(defaults)
        XCTAssertTrue(TimeSuggestions.hidden(defaults).isEmpty)
    }

    // MARK: Favoriten

    func testReorderedLikeOnMove() {
        let list = ["a", "b", "c", "d"]
        XCTAssertEqual(FavoriteOrder.reordered(list, from: [0], to: 3), ["b", "c", "a", "d"])
        XCTAssertEqual(FavoriteOrder.reordered(list, from: [3], to: 0), ["d", "a", "b", "c"])
        XCTAssertEqual(FavoriteOrder.reordered(list, from: [1, 2], to: 4), ["a", "d", "b", "c"])
    }

    @MainActor
    func testFavoriteOrderIsSaved() throws {
        let ctx = try context()
        let base = Date(timeIntervalSince1970: 1_000_000)
        let names = ["Skyr", "Shake", "Brot"]
        for (i, name) in names.enumerated() {
            ctx.insert(FavoriteMeal(from: Meal(name: name, kcal: 100, protein: 10, origin: .own), created: base.addingTimeInterval(Double(i))))
        }
        let all = try ctx.fetch(FetchDescriptor<FavoriteMeal>())
        XCTAssertEqual(FavoriteOrder.sorted(all).map(\.name), ["Brot", "Shake", "Skyr"], "ohne Reihenfolge: neueste zuerst")
        FavoriteOrder.move(all, from: [0], to: 3)
        XCTAssertEqual(FavoriteOrder.sorted(all).map(\.name), ["Shake", "Skyr", "Brot"])
    }

    // MARK: Schutz

    func testNoTimeSuggestionsInProtection() {
        XCTAssertTrue(Protection.showsTimeSuggestions(plan: nil))
        let year = Calendar.current.component(.year, from: .now) - 25
        let ed = GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "muscle", "sex": "male", "birthYear": String(year), "height": "180",
            "weight": "65", "target": "72", "activity": "medium", "trainingDays": "4", "edHistory": "yes"
        ]))
        XCTAssertFalse(Protection.showsTimeSuggestions(plan: ed))
    }
}
