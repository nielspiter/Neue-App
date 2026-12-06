import XCTest
import SwiftUI
import SwiftData
import PhotoCore
@testable import GainPlate

/// GP-0108 (D278): „Gespeichert“ (Stufe 2: „Gemerkt“) als Karten mit Werten, Bearbeiten und Löschen, Rückgängig in der einen
/// Leiste. Stufe 2 wird nur über `SurfaceStyle.isStage2(defaults:)` abgefragt (D237); Stufe 1 bleibt unverändert.
@MainActor
final class Z2Gp0108SavedCardsTests: XCTestCase {
    private var containers: [ModelContainer] = []

    private func context() throws -> ModelContext {
        let schema = Schema(GainPlateStore.modelTypes)
        let made = try ModelContainer(for: schema, configurations: [ModelConfiguration(UUID().uuidString, isStoredInMemoryOnly: true)])
        containers.append(made)
        return made.mainContext
    }

    private func defaults(stage2: Bool) -> UserDefaults {
        let d = UserDefaults(suiteName: "z2gp0108-" + UUID().uuidString)!
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey)
        return d
    }

    private func table(_ language: String) throws -> [String: String] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                subdirectory: nil, localization: language), language)
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
    }

    private func favorite(name: String = "Hähnchen mit Reis", origin: Meal.Origin? = nil, confirmed: Bool = true) -> FavoriteMeal {
        let meal = Meal(date: .now, name: name, kcal: 600, protein: 40, carbs: 70, fat: 15, origin: origin)
        meal.confirmed = confirmed
        return FavoriteMeal(from: meal)
    }

    // MARK: Schalter

    func testOnlyStage2WithNewSurface() {
        XCTAssertTrue(SurfaceStyle.isStage2(defaults: defaults(stage2: true)))
        XCTAssertFalse(SurfaceStyle.isStage2(defaults: defaults(stage2: false)))
        XCTAssertTrue(Z2SavedCards.isOn(defaults: defaults(stage2: true)))
        XCTAssertFalse(Z2SavedCards.isOn(defaults: defaults(stage2: false)))
        let old = UserDefaults(suiteName: "z2gp0108-old-" + UUID().uuidString)!
        old.set(false, forKey: NewSurface.defaultsKey)
        old.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(Z2SavedCards.isOn(defaults: old, fallback: false))
    }

    // MARK: Werte aus den vorhandenen Daten

    func testMealValuesComeFromSavedData() {
        let v = Z2SavedCards.values(favorite())
        XCTAssertEqual(v.kcal, Units.energyText(600))
        XCTAssertEqual(v.protein, "40 g")
        XCTAssertEqual(v.carbs, "70 g")
        XCTAssertEqual(v.fat, "15 g")
    }

    func testEstimateShowsApproxSignNotCa() {
        let v = Z2SavedCards.values(favorite(origin: .photo, confirmed: false))
        for text in [v.kcal, v.protein, v.carbs, v.fat] {
            XCTAssertTrue(text.hasPrefix("≈"), text)
            XCTAssertEqual(NewSurfaceWording.approxCount(text), 0, text)
        }
    }

    func testFoodValuesArePer100() {
        let food = OwnFood(name: "Haferflocken", per100: Nutrients(kcal: 370, protein: 13, carbs: 59, fat: 7))
        let v = Z2SavedCards.values(food)
        XCTAssertEqual(v.kcal, Units.energyText(370))
        XCTAssertEqual(v.protein, "13 g")
        XCTAssertEqual(v.carbs, "59 g")
        XCTAssertEqual(v.fat, "7 g")
    }

    func testSpokenValuesListEverything() {
        let v = Z2SavedCards.values(favorite())
        let spoken = v.spoken(proteinLabel: "Eiweiß", carbsLabel: "Kohlenhydrate", fatLabel: "Fett")
        for part in [v.kcal, "Eiweiß 40 g", "Kohlenhydrate 70 g", "Fett 15 g"] { XCTAssertTrue(spoken.contains(part), spoken) }
    }

    // MARK: Schutzfall

    func testProtectionAndFewNumbersShowNoValues() {
        for gate in GateState.allCombinations where gate.protection || gate.fewNumbersChosen {
            XCTAssertFalse(Z2SavedCards.showsValues(gate), "\(gate)")
        }
        XCTAssertTrue(Z2SavedCards.showsValues(GateState()))
    }

    // MARK: Aufbau

    func testSectionsSkipEmptyOnes() {
        XCTAssertEqual(Z2SavedCards.sections(mealCount: 0, foodCount: 0), [])
        XCTAssertEqual(Z2SavedCards.sections(mealCount: 2, foodCount: 0), [.meal])
        XCTAssertEqual(Z2SavedCards.sections(mealCount: 0, foodCount: 1), [.food])
        XCTAssertEqual(Z2SavedCards.sections(mealCount: 1, foodCount: 1), [.meal, .food])
    }

    func testEditOnlyForOwnFoodsAndTapSizeIs44() {
        XCTAssertTrue(Z2SavedCards.Kind.food.canEdit)
        XCTAssertFalse(Z2SavedCards.Kind.meal.canEdit)
        XCTAssertGreaterThanOrEqual(Z2SavedCards.minTap, 44)
        _ = Z2SavedCardsView.self
    }

    // MARK: Löschen und Rückgängig in der einen Leiste

    func testDeleteIsUndoneInTheOneBar() throws {
        let ctx = try context()
        let fav = favorite()
        let food = OwnFood(name: "Haferflocken", per100: Nutrients(kcal: 370, protein: 13, carbs: 59, fat: 7))
        ctx.insert(fav)
        ctx.insert(food)
        try ctx.save()
        let bar = UndoBar()
        UndoBar.deleteLater([fav], text: T(Z2SavedCards.Kind.meal.removedKey), in: ctx, bar: bar)
        XCTAssertEqual(bar.pending?.kind, .deleted)
        XCTAssertTrue(bar.hides(fav))
        XCTAssertEqual(try ctx.fetch(FetchDescriptor<FavoriteMeal>()).count, 1, "gelöscht wird erst nach der Frist")
        bar.undo(in: ctx)
        XCTAssertFalse(bar.hides(fav))
        XCTAssertEqual(try ctx.fetch(FetchDescriptor<FavoriteMeal>()).count, 1)
        UndoBar.deleteLater([food], text: T(Z2SavedCards.Kind.food.removedKey), in: ctx, bar: bar)
        XCTAssertTrue(bar.hides(food))
        bar.commitPending()
        XCTAssertEqual(try ctx.fetch(FetchDescriptor<OwnFood>()).count, 0)
    }

    // MARK: Texte DE + EN

    func testTextsExistInBothLanguagesWithoutCa() throws {
        let keys = ["s2.ns.saved.meals", "s2.ns.saved.foods", "s2.ns.saved.per100", "s2.ns.saved.chooseHint",
                    "s2.ns.saved.edit.a11y", "s2.ns.saved.delete.a11y",
                    Z2SavedCards.Kind.meal.removedKey, Z2SavedCards.Kind.food.removedKey]
        for language in ["de", "en"] {
            let t = try table(language)
            for key in keys {
                let text = try XCTUnwrap(t[key], "\(language): \(key)")
                XCTAssertFalse(text.isEmpty)
                XCTAssertEqual(NewSurfaceWording.approxCount(text), 0, key)
            }
        }
    }
}
