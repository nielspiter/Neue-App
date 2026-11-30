import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// Nährstoff-Übersicht: weitere Nährwerte je Eintrag speichern (nur aus der Datenbank), ehrlich zusammenzählen
/// (bekannt aus X von Y Einträgen, Foto = nicht bekannt), Richtwerte, Verlauf, Quellen, Tageszeit, Alkohol, Schutzfall.
final class NutrientTests: XCTestCase {
    private var container: ModelContainer?
    private let cal = Calendar.current
    private lazy var now: Date = cal.date(bySettingHour: 20, minute: 0, second: 0, of: Date(timeIntervalSince1970: 1_796_000_000))!

    private func day(_ offset: Int, hour: Int = 12) -> Date {
        let d = cal.date(byAdding: .day, value: offset, to: cal.startOfDay(for: now))!
        return cal.date(bySettingHour: hour, minute: 0, second: 0, of: d)!
    }

    private func entry(_ offset: Int, hour: Int = 12, name: String = "x", kcal: Double = 500, carbs: Double = 0,
                       _ micros: [String: Double] = [:]) -> NutrientEntry {
        NutrientEntry(date: day(offset, hour: hour), name: name, kcal: kcal, carbs: carbs, micros: micros)
    }

    private func plan(sex: String = "male", ed: String = "no") -> GainPlan {
        let year = cal.component(.year, from: .now) - 30
        return GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "gain", "sex": sex, "birthYear": String(year), "height": "180",
            "weight": "70", "target": "78", "edHistory": ed
        ]))
    }

    private let product = #"""
    {"code":"4000000000001","status":1,"product":{"product_name":"Radler","serving_size":"500 ml",
     "nutriments":{"energy-kcal_100g":40,"proteins_100g":0.3,"carbohydrates_100g":8,"fat_100g":0,
      "fiber_100g":2,"calcium_100g":0.12,"alcohol_100g":2.5}}}
    """#

    // MARK: Speichern

    func testAlcoholFromDatabaseIsConvertedFromVolumePercentToGrams() throws {
        let p = try XCTUnwrap(OpenFoodFacts.parseProductResponse(Data(product.utf8)))
        let alcohol = try XCTUnwrap(p.extras.first { $0.spec.key == "alcohol" })
        XCTAssertEqual(alcohol.per100, 2.5 * 0.789, accuracy: 0.0001)
        XCTAssertEqual(alcohol.spec.group, .other)
        // Unmöglich oder leer: weg.
        XCTAssertNil(OpenFoodFacts.alcoholNutrient(["alcohol_100g": 140]))
        XCTAssertNil(OpenFoodFacts.alcoholNutrient(["alcohol_100g": ""]))
        XCTAssertNil(OpenFoodFacts.alcoholNutrient([:]))
    }

    @MainActor
    func testDatabaseEntryStoresExtrasScaledToTheAmountEaten() throws {
        let made = try ModelContainer(for: Meal.self, FavoriteMeal.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        container = made
        let p = try XCTUnwrap(OpenFoodFacts.parseProductResponse(Data(product.utf8)))
        let meal = p.diaryMeal(amount: 250)
        made.mainContext.insert(meal)
        XCTAssertEqual(meal.micros["fiber"] ?? 0, 5, accuracy: 0.0001)          // 2 g je 100 → 5 g für 250
        XCTAssertEqual(meal.micros["calcium"] ?? 0, 300, accuracy: 0.0001)      // 0,12 g = 120 mg je 100
        XCTAssertEqual(meal.micros["alcohol"] ?? 0, 2.5 * 0.789 * 2.5, accuracy: 0.0001)
        XCTAssertNil(meal.micros["iron"], "was die Datenbank nicht hat, bleibt unbekannt")
        XCTAssertEqual(meal.items.first?.micros?["fiber"] ?? 0, 5, accuracy: 0.0001)
        // Wiederholen und Favorit nehmen die Werte mit.
        XCTAssertEqual(meal.repeated().micros, meal.micros)
        let favorite = FavoriteMeal(from: meal)
        made.mainContext.insert(favorite)
        XCTAssertEqual(favorite.booking().micros, meal.micros)
    }

    @MainActor
    func testPhotoAndOwnNumbersHaveNoMicros() throws {
        let made = try ModelContainer(for: Meal.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        container = made
        let photo = Meal(name: "Teller", kcal: 700, protein: 40, confidence: "medium", origin: .photo)
        made.mainContext.insert(photo)
        XCTAssertTrue(photo.micros.isEmpty)
        XCTAssertNil(photo.microsData)
        photo.micros = [:]
        XCTAssertNil(photo.microsData, "leer wird nicht gespeichert")
    }

    @MainActor
    func testOwnDishKnowsANutrientOnlyIfEveryIngredientKnowsIt() throws {
        let made = try ModelContainer(for: OwnDish.self, Meal.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        container = made
        let oats = MealItem(name: "Hafer", grams: 100, kcal: 370, protein: 13, carbs: 59, fat: 7, micros: ["fiber": 10, "iron": 4])
        let milk = MealItem(name: "Milch", grams: 200, kcal: 130, protein: 7, carbs: 10, fat: 7, micros: ["calcium": 240, "iron": 0.1])
        let dish = OwnDish(name: "Porridge", portions: 2, items: [oats, milk])
        made.mainContext.insert(dish)
        let meal = dish.portionMeal()
        XCTAssertEqual(Set(meal.micros.keys), ["iron"], "nur, was beide Zutaten kennen")
        XCTAssertEqual(meal.micros["iron"] ?? 0, 2.05, accuracy: 0.0001)
        let withOwn = OwnDish(name: "Mit eigener Zahl", portions: 1, items: [oats, OwnDishMath.item(name: "Eigenes", grams: 50, kcal100: 100, protein100: 1)])
        made.mainContext.insert(withOwn)
        XCTAssertTrue(withOwn.portionMeal().micros.isEmpty, "eine Zutat ohne Angabe macht das Gericht unbekannt")
    }

    func testCombineAndStorageRoundTrip() {
        XCTAssertEqual(NutrientStorage.combine([["a": 1, "b": 2], ["a": 3]]), ["a": 4])
        XCTAssertEqual(NutrientStorage.combine([["a": 1], nil]), [:])
        XCTAssertEqual(NutrientStorage.combine([]), [:])
        XCTAssertEqual(NutrientStorage.decode(NutrientStorage.encode(["fiber": 3.5])), ["fiber": 3.5])
        XCTAssertNil(NutrientStorage.encode(["x": -1]))
        XCTAssertEqual(NutrientStorage.scale(["a": 10], 0.25), ["a": 2.5])
    }

    // MARK: Zusammenzählen

    func testTotalSaysFromHowManyEntriesItIsKnown() {
        let entries = [entry(0, kcal: 600), entry(0, kcal: 200, ["fiber": 4]), entry(0, kcal: 200, ["fiber": 6])]
        let t = NutrientMath.total("fiber", entries: entries)
        XCTAssertEqual(t.value, 10)
        XCTAssertEqual(t.knownEntries, 2)
        XCTAssertEqual(t.totalEntries, 3)
        XCTAssertFalse(t.isComplete)
        XCTAssertEqual(t.kcalShare, 0.4, accuracy: 0.0001)
        let none = NutrientMath.total("iron", entries: entries)
        XCTAssertFalse(none.isKnown, "unbekannt, nicht 0")
        let cov = NutrientMath.coverage(entries)
        XCTAssertEqual(cov.knownEntries, 2)
        XCTAssertEqual(cov.totalEntries, 3)
    }

    func testDailyAverageOnlyOverDaysWithKnownValues() {
        let entries = [entry(-3, ["fiber": 10]), entry(-3, ["fiber": 5]), entry(-2), entry(-1, ["fiber": 20])]
        let avg = NutrientMath.dailyAverage("fiber", entries: entries)
        XCTAssertEqual(avg.days, 2, "Tag -2 hat nur ein Foto: zählt nicht als 0")
        XCTAssertEqual(avg.value, 17.5, accuracy: 0.0001)
        XCTAssertEqual(NutrientMath.dailyAverage("iron", entries: entries).days, 0)
    }

    func testSeriesHasNoBarForDaysWithoutKnownValue() {
        let entries = [entry(-2, ["calcium": 300]), entry(-1), entry(0, ["calcium": 100]), entry(0, ["calcium": 50])]
        let points = NutrientMath.series("calcium", entries: entries, from: day(-6), now: now)
        XCTAssertEqual(points.count, 2)
        XCTAssertEqual(points.last?.value ?? 0, 150, accuracy: 0.0001)
    }

    func testTopSourcesGroupSameFoodWithoutAmount() {
        XCTAssertEqual(NutrientMath.sourceName("Skyr (150 g)"), "Skyr")
        XCTAssertEqual(NutrientMath.sourceName("Brot"), "Brot")
        let entries = [entry(0, name: "Skyr (150 g)", ["calcium": 200]), entry(-1, name: "Skyr (250 g)", ["calcium": 300]),
                       entry(0, name: "Käse (30 g)", ["calcium": 240]), entry(0, name: "Foto")]
        let top = NutrientMath.topSources(entries) { $0.value("calcium") }
        XCTAssertEqual(top.map(\.name), ["Skyr", "Käse"])
        XCTAssertEqual(top.first?.value, 500)
        XCTAssertEqual(top.first?.count, 2)
    }

    func testDayPartsShareOfKnownValues() {
        let entries = [entry(0, hour: 8, kcal: 500), entry(0, hour: 13, kcal: 300), entry(0, hour: 20, kcal: 200), entry(0, hour: 2, kcal: 0)]
        let parts = NutrientMath.dayParts(entries) { $0.kcal }
        XCTAssertEqual(parts[.morning] ?? 0, 0.5, accuracy: 0.0001)
        XCTAssertEqual(parts[.midday] ?? 0, 0.3, accuracy: 0.0001)
        XCTAssertEqual(parts[.evening] ?? 0, 0.2, accuracy: 0.0001)
        XCTAssertNil(parts[.afternoon])
        XCTAssertEqual(DayPart.of(hour: 2), .evening)
        XCTAssertEqual(DayPart.of(hour: 16), .afternoon)
        XCTAssertTrue(NutrientMath.dayParts([entry(0)]) { $0.value("fiber") }.isEmpty)
    }

    func testNetCarbsOnlyWithKnownPolyols() {
        XCTAssertNil(NutrientMath.netCarbs([entry(0, carbs: 50)]))
        XCTAssertEqual(NutrientMath.netCarbs([entry(0, carbs: 50, ["polyols": 12]), entry(0, carbs: 30)]), 68)
    }

    // MARK: Richtwerte

    func testDefaultsFollowSexAndCanBeOverriddenOrSwitchedOff() {
        let male = NutrientTargets.defaults(sex: .male, age: 30)
        let female = NutrientTargets.defaults(sex: .female, age: 30)
        XCTAssertEqual(male["iron"]?.low, 11)
        XCTAssertEqual(female["iron"]?.low, 16)
        XCTAssertEqual(NutrientTargets.defaults(sex: .female, age: 60)["iron"]?.low, 10)
        XCTAssertEqual(male["salt"]?.high, 6)
        XCTAssertNil(male["salt"]?.low)
        XCTAssertNil(male["alcohol"], "kein Standard für Alkohol")
        let p = plan()
        XCTAssertEqual(NutrientTargets.effective("fiber", overrides: [:], plan: p)?.low, 30)
        XCTAssertEqual(NutrientTargets.effective("fiber", overrides: ["fiber": NutrientTarget(low: 40, high: nil)], plan: p)?.low, 40)
        XCTAssertNil(NutrientTargets.effective("fiber", overrides: ["fiber": NutrientTarget(low: nil, high: nil)], plan: p))
    }

    func testSettingATargetKeepsHistory() throws {
        let store = try XCTUnwrap(UserDefaults(suiteName: "NutrientTests.\(UUID().uuidString)"))
        NutrientTargets.set(NutrientTarget(low: 35, high: nil), for: "fiber", defaults: store, now: day(-2))
        NutrientTargets.set(NutrientTarget(low: 40, high: nil), for: "fiber", defaults: store, now: day(-1))
        NutrientTargets.set(nil, for: "fiber", defaults: store, now: day(0))
        let overrides = NutrientTargets.overrides(store.string(forKey: NutrientTargets.storageKey) ?? "")
        XCTAssertNil(overrides["fiber"], "zurück auf Standard")
        let history = NutrientTargets.history(for: "fiber", store)
        XCTAssertEqual(history.map(\.low), [nil, 40, 35], "neueste zuerst")
    }

    func testStatusNeverSaysTooLittleWhileValuesAreMissing() {
        let target = NutrientTarget(low: 30, high: nil)
        let complete = NutrientMath.total("fiber", entries: [entry(0, ["fiber": 10])])
        let partial = NutrientMath.total("fiber", entries: [entry(0, ["fiber": 10]), entry(0)])
        XCTAssertEqual(NutrientTargetStatus.make(total: complete, target: target), .below)
        XCTAssertEqual(NutrientTargetStatus.make(total: partial, target: target), .open)
        let reached = NutrientMath.total("fiber", entries: [entry(0, ["fiber": 31]), entry(0)])
        XCTAssertEqual(NutrientTargetStatus.make(total: reached, target: target), .within)
        let salt = NutrientMath.total("salt", entries: [entry(0, ["salt": 7]), entry(0)])
        XCTAssertEqual(NutrientTargetStatus.make(total: salt, target: NutrientTarget(low: nil, high: 6)), .above,
                       "über der Obergrenze schon mit den bekannten Werten")
        XCTAssertEqual(NutrientTargetStatus.make(total: NutrientMath.total("iron", entries: [entry(0)]), target: target), .none)
        XCTAssertEqual(NutrientTargetStatus.fill(value: 15, target: target), 0.5, accuracy: 0.0001)
    }

    func testTargetTextAndFormat() {
        XCTAssertEqual(NutrientCatalog.format(0.25, .mg), "\(0.25.formatted(.number.precision(.fractionLength(0...2)))) mg")
        XCTAssertFalse(NutrientTargets.text(NutrientTarget(low: 30, high: nil), unit: .g).isEmpty)
    }

    // MARK: Angeheftet, Schnell-Eintrag, Schutz

    func testPinsDefaultToggleAndEmpty() {
        XCTAssertEqual(NutrientPins.decode(""), NutrientPins.defaultKeys)
        let removed = NutrientPins.toggle("fiber", in: "")
        XCTAssertFalse(NutrientPins.decode(removed).contains("fiber"))
        XCTAssertTrue(NutrientPins.decode(NutrientPins.toggle("zinc", in: removed)).contains("zinc"))
        XCTAssertEqual(NutrientPins.decode(NutrientPins.encode([])), [], "alle gelöst bleibt leer, nicht Standard")
        XCTAssertEqual(NutrientPins.decode("fiber,unknown"), ["fiber"])
    }

    func testQuickAddKcalFromMacrosIncludesAlcohol() {
        XCTAssertEqual(NutrientPrefs.kcal(protein: 10, carbs: 20, fat: 5, alcohol: 0), 165)
        XCTAssertEqual(NutrientPrefs.kcal(protein: 0, carbs: 0, fat: 0, alcohol: 16), 110)  // 112 → auf 5 gerundet
    }

    func testProtectionHidesNutrientTargets() {
        XCTAssertTrue(Protection.showsNutrientTargets(plan: plan()))
        XCTAssertTrue(Protection.showsNutrientTargets(plan: nil))
        XCTAssertFalse(Protection.showsNutrientTargets(plan: plan(ed: "yes")))
    }

    func testCatalogHasAlcoholAndTitlesWithoutDavon() {
        XCTAssertNotNil(NutrientCatalog.spec("alcohol"))
        XCTAssertEqual(NutrientCatalog.all.count, OpenFoodFacts.nutrientSpecs.count + 1)
        let sugars = try? XCTUnwrap(NutrientCatalog.spec("sugars"))
        XCTAssertNotEqual(sugars.map(NutrientCatalog.title), sugars.map(NutrientCatalog.rowLabel))
    }
}
