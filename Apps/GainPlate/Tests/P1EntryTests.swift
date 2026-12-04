import XCTest
import PhotoCore
@testable import GainPlate

/// Paket P1 „Eintragen“: Haushaltsmaße, nach Makros, Gramm je Zutat, Etikett je Portion und US-Format, Favorit mit
/// anderer Menge, Sprache zu Text, Einstellungen. Nur reine Rechnung, ohne Ansicht.
final class P1EntryTests: XCTestCase {

    // MARK: Haushaltsmaße (Nr. 3)

    func testPinnedUnitsAlwaysTwoDistinct() {
        XCTAssertEqual(HouseholdUnit.pinned(from: ""), [.tablespoon, .cup])
        XCTAssertEqual(HouseholdUnit.pinned(from: "cup,cup,glass"), [.cup, .glass])
        XCTAssertEqual(HouseholdUnit.pinned(from: "bogus,teaspoon"), [.teaspoon, .tablespoon])
        XCTAssertEqual(HouseholdUnit.pinned(from: "glass, piece, cup"), [.glass, .piece])
        XCTAssertEqual(HouseholdUnit.storage([.glass, .glass]), "glass,tablespoon")
    }

    func testServingOnlyWhenPackageNamesOne() {
        XCTAssertFalse(HouseholdUnit.available(servingGrams: nil).contains(.serving))
        XCTAssertFalse(HouseholdUnit.available(servingGrams: 0).contains(.serving))
        XCTAssertTrue(HouseholdUnit.available(servingGrams: 30).contains(.serving))
    }

    func testPinnedUnitsComeFirst() {
        let all = HouseholdUnit.available(servingGrams: 30)
        XCTAssertEqual(Array(HouseholdUnit.ordered(available: all, pinned: [.cup, .teaspoon]).prefix(2)), [.cup, .teaspoon])
        // Angeheftete Portion ohne Portion auf der Packung: die andere angeheftete Einheit steht vorn.
        let noServing = HouseholdUnit.available(servingGrams: nil)
        XCTAssertEqual(HouseholdUnit.ordered(available: noServing, pinned: [.serving, .cup]).first, .cup)
        XCTAssertEqual(HouseholdUnit.ordered(available: all, pinned: [.cup, .glass]).count, all.count)
    }

    func testHouseholdGrams() {
        XCTAssertEqual(HouseholdUnit.grams(quantity: 2, unit: .tablespoon, servingGrams: nil, pieceGrams: nil), 30)
        XCTAssertEqual(HouseholdUnit.grams(quantity: 1, unit: .teaspoon, servingGrams: nil, pieceGrams: nil), 5)
        // Tasse: USDA „1 cup“ Wasser = 237 g; 1,5 × 237 = 355,5 → 356.
        XCTAssertEqual(HouseholdUnit.grams(quantity: 1.5, unit: .cup, servingGrams: nil, pieceGrams: nil), 356)
        XCTAssertEqual(HouseholdUnit.grams(quantity: 1, unit: .glass, servingGrams: nil, pieceGrams: nil), 200)
        XCTAssertEqual(HouseholdUnit.grams(quantity: 2, unit: .serving, servingGrams: 30, pieceGrams: nil), 60)
        XCTAssertEqual(HouseholdUnit.grams(quantity: 3, unit: .piece, servingGrams: nil, pieceGrams: 55), 165)
        XCTAssertNil(HouseholdUnit.grams(quantity: 1, unit: .piece, servingGrams: 30, pieceGrams: nil))
        XCTAssertNil(HouseholdUnit.grams(quantity: 1, unit: .serving, servingGrams: nil, pieceGrams: nil))
        XCTAssertNil(HouseholdUnit.grams(quantity: 0, unit: .cup, servingGrams: nil, pieceGrams: nil))
        XCTAssertNil(HouseholdUnit.grams(quantity: -1, unit: .cup, servingGrams: nil, pieceGrams: nil))
    }

    /// Messlatte Nr. 38: EL, Tasse und Ei kommen aus den USDA-Portionen in `Ingredients.json`, nicht aus dem Code.
    func testHouseholdMeasuresComeFromTheUSDAPortions() throws {
        let file = try XCTUnwrap(USDATables.file, "Ingredients.json fehlt im App-Bündel")
        XCTAssertTrue(file.source.hasPrefix("USDA FoodData Central"), file.source)
        XCTAssertEqual(try XCTUnwrap(USDATables.portionGrams("milk.tbsp")), 15, accuracy: 0.001)
        XCTAssertEqual(try XCTUnwrap(USDATables.portionGrams("water.cup")), 237, accuracy: 0.001)
        XCTAssertEqual(try XCTUnwrap(USDATables.portionGrams("egg.large")), 50, accuracy: 0.001)
        XCTAssertEqual(HouseholdUnit.tablespoon.fixedGrams, USDATables.portionGrams("milk.tbsp"))
        XCTAssertEqual(HouseholdUnit.cup.fixedGrams, USDATables.portionGrams("water.cup"))
        XCTAssertEqual(HouseholdUnit.teaspoon.fixedGrams, 5, "21 CFR 101.9(b)(5)(viii): 1 tsp = 5 mL")
        XCTAssertEqual(HouseholdUnit.glass.fixedGrams, 200, "Vorgabe, vom Nutzer änderbar")
        for portion in file.portions { XCTAssertNotNil(portion.fdcId, portion.id) }
        // Eier im Einkauf und im Rezept: 50 g je Stück.
        XCTAssertEqual(PlanText.eggGrams, 50, accuracy: 0.001)
        XCTAssertEqual(PlanText.amountText("eggs", 100, exact: true), T("week.eggs", 2))
        XCTAssertEqual(PlanText.amountText("eggs", 110, exact: false), T("week.eggs", 3))
    }

    func testPieceWeightsRemembered() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "p1.tests.piece"))
        defaults.removePersistentDomain(forName: "p1.tests.piece")
        XCTAssertNil(PieceWeights.grams(for: "4001", defaults))
        PieceWeights.save(55, for: "4001", defaults)
        PieceWeights.save(-3, for: "4002", defaults)
        XCTAssertEqual(PieceWeights.grams(for: "4001", defaults), 55)
        XCTAssertNil(PieceWeights.grams(for: "4002", defaults))
    }

    // MARK: Nach Makros (Nr. 4)

    private var skyr: FoodProduct {
        FoodProduct(id: "1", name: "Skyr", brand: "", kcal100: 63, protein100: 11, carbs100: 4, fat100: 0.2, servingGrams: 150)
    }

    func testAmountForProteinTarget() {
        let chicken = FoodProduct(id: "2", name: "Hähnchen", brand: "", kcal100: 110, protein100: 25, carbs100: 0,
                                  fat100: 1.5, servingGrams: nil)
        XCTAssertEqual(MacroAmount.grams(target: 30, kind: .protein, product: chicken), 120)
        XCTAssertEqual(MacroAmount.grams(target: 55, kind: .kcal, product: chicken), 50)
        // 33 g Eiweiß aus Skyr: 300 g, und die Mengen-Auswahl bucht dafür gerundet 33 g Eiweiß.
        let grams = MacroAmount.grams(target: 33, kind: .protein, product: skyr)
        XCTAssertEqual(grams, 300)
        XCTAssertEqual(skyr.amount(grams: grams ?? 0).protein, 33)
    }

    func testAmountWithoutThatMacroOrTooMuch() {
        let chicken = FoodProduct(id: "2", name: "Hähnchen", brand: "", kcal100: 110, protein100: 25, carbs100: 0,
                                  fat100: 1.5, servingGrams: nil)
        XCTAssertNil(MacroAmount.grams(target: 20, kind: .carbs, product: chicken))
        XCTAssertNil(MacroAmount.grams(target: 0, kind: .protein, product: chicken))
        XCTAssertNil(MacroAmount.grams(target: 100, kind: .fat, product: skyr), "50 kg Skyr sind keine Menge")
        let own = Nutrients(kcal: 350, protein: 10, carbs: 60, fat: 5)
        XCTAssertEqual(MacroAmount.grams(target: 30, kind: .carbs, per100: own), 50)
    }

    // MARK: Gramm je Zutat (Nr. 2)

    private let rice = MealItem(name: "Reis", grams: 200, kcal: 260, protein: 5, carbs: 56, fat: 0.6,
                                household: "1 Tasse", micros: ["fiber": 1.2])

    func testItemScalesAllValues() {
        let less = ItemGrams.scaled(rice, toGrams: 100)
        XCTAssertEqual(less.grams, 100)
        XCTAssertEqual(less.kcal, 130, accuracy: 0.001)
        XCTAssertEqual(less.protein, 2.5, accuracy: 0.001)
        XCTAssertEqual(less.carbs, 28, accuracy: 0.001)
        XCTAssertEqual(less.fat, 0.3, accuracy: 0.001)
        XCTAssertEqual(less.micros?["fiber"] ?? 0, 0.6, accuracy: 0.001)
        XCTAssertNil(less.household, "„1 Tasse“ stimmt nach dem Ändern nicht mehr")
        XCTAssertEqual(less.name, "Reis")
    }

    func testItemUnchangedWithoutGramsOrSameAmount() {
        XCTAssertEqual(ItemGrams.scaled(rice, toGrams: 200), rice)
        let noGrams = MealItem(name: "Soße", grams: 0, kcal: 80, protein: 1, carbs: 5, fat: 6)
        XCTAssertEqual(ItemGrams.scaled(noGrams, toGrams: 50), noGrams)
    }

    func testShownGramsBackToWholePortion() {
        // Portion 1,5 × gezeigt 300 g → 200 g je ganzer Portion.
        XCTAssertEqual(ItemGrams.baseGrams(shown: 300, amount: 1.5), 200)
        XCTAssertNil(ItemGrams.baseGrams(shown: 100, amount: 0))
        let edited = ItemGrams.apply([1: 50], to: [rice, rice])
        XCTAssertEqual(edited[0], rice)
        XCTAssertEqual(edited[1].grams, 50)
        XCTAssertEqual(edited[1].kcal, 65, accuracy: 0.001)
    }

    func testGramInputParsing() {
        XCTAssertEqual(ItemGrams.parse("120"), 120)
        XCTAssertEqual(ItemGrams.parse("120,5"), 120.5)
        XCTAssertEqual(ItemGrams.parse(" 80 g "), 80)
        XCTAssertEqual(ItemGrams.parse("0"), 0)
        XCTAssertNil(ItemGrams.parse(""))
        XCTAssertNil(ItemGrams.parse("-5"))
        XCTAssertNil(ItemGrams.parse("viel"))
        XCTAssertNil(ItemGrams.parse("9000"))
    }

    // MARK: Etikett (Nr. 6)

    func testGermanPer100StillWorksAndAddsFiberSugarSalt() throws {
        let lines = ["Nährwerte", "pro 100 g", "Brennwert 1554 kJ / 368 kcal", "Fett 6,1 g",
                     "davon gesättigte Fettsäuren 1,2 g", "Kohlenhydrate 60 g", "davon Zucker 1,1 g",
                     "Ballaststoffe 9 g", "Eiweiß 13,5 g", "Salz 0,02 g"]
        let v = try XCTUnwrap(LabelReader.read(lines))
        XCTAssertEqual(v.kcal, 368)
        XCTAssertEqual(v.protein, 13.5)
        XCTAssertEqual(v.carbs, 60)
        XCTAssertEqual(v.fat, 6.1)
        XCTAssertEqual(v.fiber, 9)
        XCTAssertEqual(v.sugar, 1.1)
        XCTAssertEqual(v.salt, 0.02)
        XCTAssertNil(v.servingGrams)
    }

    func testTwoColumnsKeepPer100AndTakeServing() throws {
        let lines = ["Nährwerte", "pro 100 g pro Portion (30 g)", "Brennwert 1554 kJ / 368 kcal 466 kJ / 110 kcal",
                     "Fett 6,1 g 1,8 g", "Kohlenhydrate 60 g 18 g", "davon Zucker 1,1 g 0,3 g",
                     "Ballaststoffe 9 g 2,7 g", "Eiweiß 13,5 g 4,1 g", "Salz 0,02 g 0,01 g"]
        let v = try XCTUnwrap(LabelReader.read(lines))
        XCTAssertEqual(v.kcal, 368)
        XCTAssertEqual(v.protein, 13.5)
        XCTAssertEqual(v.servingGrams, 30)
        XCTAssertEqual(v.fiber, 9)
    }

    func testPerServingOnlyLabelIsConvertedTo100g() throws {
        let lines = ["Nährwerte pro Portion (30 g)", "Brennwert 450 kJ / 108 kcal", "Fett 2 g", "Kohlenhydrate 18 g",
                     "davon Zucker 6 g", "Ballaststoffe 3 g", "Eiweiß 3 g", "Salz 0,3 g"]
        let v = try XCTUnwrap(LabelReader.read(lines))
        XCTAssertEqual(v.servingGrams, 30)
        XCTAssertEqual(v.kcal, 360)
        XCTAssertEqual(v.protein ?? 0, 10, accuracy: 0.05)
        XCTAssertEqual(v.carbs ?? 0, 60, accuracy: 0.05)
        XCTAssertEqual(v.fat ?? 0, 6.7, accuracy: 0.05)
        XCTAssertEqual(v.sugar ?? 0, 20, accuracy: 0.05)
        XCTAssertEqual(v.fiber ?? 0, 10, accuracy: 0.05)
        XCTAssertEqual(v.salt ?? 0, 1.0, accuracy: 0.01)
    }

    func testUSNutritionFactsPerServing() throws {
        let lines = ["Nutrition Facts", "8 servings per container", "Serving size 2/3 cup (55g)", "Amount per serving",
                     "Calories 230", "% Daily Value*", "Total Fat 8g 10%", "Saturated Fat 1g 5%", "Trans Fat 0g",
                     "Cholesterol 0mg 0%", "Sodium 160mg 7%", "Total Carbohydrate 37g 13%", "Dietary Fiber 4g 14%",
                     "Total Sugars 12g", "Includes 10g Added Sugars 20%", "Protein 3g",
                     "*The % Daily Value tells you how much a nutrient contributes. 2,000 calories a day is used for general nutrition advice."]
        let v = try XCTUnwrap(LabelReader.read(lines))
        XCTAssertEqual(v.servingGrams, 55)
        XCTAssertEqual(v.kcal, 418)
        XCTAssertEqual(v.fat ?? 0, 14.5, accuracy: 0.05)
        XCTAssertEqual(v.carbs ?? 0, 67.3, accuracy: 0.05)
        XCTAssertEqual(v.protein ?? 0, 5.5, accuracy: 0.05)
        XCTAssertEqual(v.fiber ?? 0, 7.3, accuracy: 0.05)
        XCTAssertEqual(v.sugar ?? 0, 21.8, accuracy: 0.05, "Gesamtzucker, nicht der zugesetzte")
        XCTAssertEqual(v.salt ?? 0, 0.73, accuracy: 0.01, "160 mg Natrium je 55 g → 0,4 g Salz je Portion")
    }

    func testUSCaloriesOnNextLine() throws {
        let lines = ["Nutrition Facts", "Serving size", "1 cup (228g)", "Calories", "250", "Total Fat 12g",
                     "Total Carbohydrate 31g", "Protein 5g"]
        let v = try XCTUnwrap(LabelReader.read(lines))
        XCTAssertEqual(v.servingGrams, 228)
        XCTAssertEqual(v.kcal, 110)
        XCTAssertEqual(v.protein ?? 0, 2.2, accuracy: 0.05)
    }

    func testSaltFromSodiumAndExtras() {
        XCTAssertEqual(LabelReader.saltGrams(sodiumMg: 400), 1.0, accuracy: 0.0001)
        let v = NutritionLabel.Values(kcal: 100, protein: 5, carbs: 10, fat: 2, fiber: 3, sugar: nil, salt: 0.5)
        let extras = LabelReader.extras(v)
        XCTAssertEqual(Set(extras.map(\.id)), ["fiber", "salt"])
        XCTAssertEqual(extras.first { $0.id == "fiber" }?.per100, 3)
        let product = FoodProduct.fromLabel(NutritionLabel.Values(kcal: 400, protein: 10, carbs: 50, fat: 10, servingGrams: 40))
        XCTAssertEqual(product.servingGrams, 40)
        XCTAssertTrue(product.isFromLabel)
    }

    func testNoLabelNoValues() {
        XCTAssertNil(LabelReader.read(["Zutaten: Haferflocken, Salz", "Mindestens haltbar bis"]))
        XCTAssertNil(LabelReader.read([]))
    }

    // MARK: Favorit mit anderer Menge (Nr. 5)

    func testSameDishAgainAsFavoriteWithOtherAmount() {
        let original = Meal(name: "Müsli", kcal: 380, protein: 12, origin: .label)
        let bigger = PortionConfirm.meal(MealValues(original), factor: 1.5, at: .now)
        XCTAssertNotEqual(Favorites.key(bigger.name), Favorites.key(original.name))
        XCTAssertEqual(bigger.kcal, 570, accuracy: 1)
        XCTAssertTrue(FavoriteAmounts.canAdd(bigger, factor: 1.5, favoriteKeys: [Favorites.key(original.name)]))
        XCTAssertFalse(FavoriteAmounts.canAdd(bigger, factor: 1.5, favoriteKeys: [Favorites.key(bigger.name)]))
        XCTAssertFalse(FavoriteAmounts.canAdd(original, factor: 1, favoriteKeys: []))
    }

    // MARK: Sprache, Fotos, Einstellungen (Nr. 1, 7, 8, 9)

    func testSpokenTextIsAppendedAndCut() {
        XCTAssertEqual(DictationText.merged(prefix: "2 Eier", spoken: " und Toast ", limit: 200), "2 Eier und Toast")
        XCTAssertEqual(DictationText.merged(prefix: "", spoken: "Nudeln", limit: 200), "Nudeln")
        XCTAssertEqual(DictationText.merged(prefix: "Reis", spoken: "", limit: 200), "Reis")
        XCTAssertEqual(DictationText.merged(prefix: "", spoken: "Spaghetti Bolognese", limit: 9), "Spaghetti")
    }

    func testExtraPhotosAtMostThreeAndOffByDefault() throws {
        XCTAssertEqual(MealExtraPhotos.textKeys.count, MealExtraPhotos.maxExtra)
        XCTAssertEqual(MealExtraPhotos.maxPhotos(enabled: false), 1)
        XCTAssertEqual(MealExtraPhotos.maxPhotos(enabled: true), 4, "der Vermittler nimmt höchstens 4 Bilder")
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "p1.tests.prefs"))
        defaults.removePersistentDomain(forName: "p1.tests.prefs")
        XCTAssertFalse(EntryPrefs.extraPhotos(defaults))
        XCTAssertTrue(EntryPrefs.showsMic(defaults))
        XCTAssertFalse(EntryPrefs.plateFirst(defaults))
        XCTAssertEqual(EntryPrefs.pinnedUnits(defaults), HouseholdUnit.defaultPinned)
        XCTAssertEqual(EntryBarStyle.current(defaults), .full)
        defaults.set(false, forKey: EntryPrefs.micKey)
        defaults.set("compact", forKey: EntryPrefs.barStyleKey)
        defaults.set("glass,serving", forKey: EntryPrefs.pinnedUnitsKey)
        XCTAssertFalse(EntryPrefs.showsMic(defaults))
        XCTAssertEqual(EntryBarStyle.current(defaults), .compact)
        XCTAssertEqual(EntryPrefs.pinnedUnits(defaults), [.glass, .serving])
    }

    func testSettingsTextsExistInBothLanguages() {
        let keys = HouseholdUnit.allCases.map(\.titleKey) + MacroTarget.allCases.map(\.titleKey)
            + EntryBarStyle.allCases.map(\.titleKey) + MealExtraPhotos.textKeys.flatMap { [$0.title, $0.hint] }
        for key in keys {
            XCTAssertNotEqual(T(key), key, "Text fehlt: \(key)")
        }
    }
}
