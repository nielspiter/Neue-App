import XCTest
@testable import GainPlate

/// DA-Z2-0016: Gesundheitswert je Mahlzeit. Regel, Randfälle, fehlende Werte (keine Zahl statt einer erfundenen),
/// Unabhängigkeit von der Menge (G-A6), Zugang nur Stufe 2, nie im Schutzfall oder zahlenarm, Texte DE und EN.
final class Z2Da0016MealScoreTests: XCTestCase {
    private typealias Input = Z2MealScore.Input

    private func suite() throws -> UserDefaults {
        try XCTUnwrap(UserDefaults(suiteName: "test.z2MealScore.\(UUID().uuidString)"))
    }

    private func value(_ input: Input) -> Int? { Z2MealScore.score(input)?.value }

    // MARK: Regel

    func testTypicalMeals() {
        // Hähnchen mit Gemüse und Reis: viel Eiweiß (ca. 36 %), wenig Fett (ca. 23 %) -> 5 + 3 + 1.
        XCTAssertEqual(value(Input(kcal: 500, protein: 45, carbs: 50, fat: 13)), 9)
        // Kiwi aus dem Foto: wenig Eiweiß, kaum Fett -> 5 + 0 + 1 (Obst wird nicht bestraft).
        XCTAssertEqual(value(Input(kcal: 46, protein: 0.8, carbs: 10, fat: 0.4)), 6)
        // Pommes aus dem Foto: wenig Eiweiß, ca. 45 % Fett -> 5.
        XCTAssertEqual(value(Input(kcal: 400, protein: 5, carbs: 50, fat: 20)), 5)
        // Speck: ca. 15 % Eiweiß, über 55 % Fett -> 5 + 1 - 1.
        XCTAssertEqual(value(Input(kcal: 540, protein: 20, carbs: 1, fat: 50)), 5)
        // Limo mit bekanntem Zucker und ohne Ballaststoffe: 5 + 0 + 1 - 1 - 2.
        XCTAssertEqual(value(Input(kcal: 105, protein: 0, carbs: 26, fat: 0, fiber: 0, sugars: 26)), 3)
    }

    func testPointSteps() {
        XCTAssertEqual(Z2MealScore.proteinPoints(share: 0.30), 3)
        XCTAssertEqual(Z2MealScore.proteinPoints(share: 0.2999), 2)
        XCTAssertEqual(Z2MealScore.proteinPoints(share: 0.20), 2)
        XCTAssertEqual(Z2MealScore.proteinPoints(share: 0.12), 1)
        XCTAssertEqual(Z2MealScore.proteinPoints(share: 0.1199), 0)
        XCTAssertEqual(Z2MealScore.proteinPoints(share: 0), 0)
        XCTAssertEqual(Z2MealScore.fatPoints(share: 0.35), 1)
        XCTAssertEqual(Z2MealScore.fatPoints(share: 0.36), 0)
        XCTAssertEqual(Z2MealScore.fatPoints(share: 0.55), 0)
        XCTAssertEqual(Z2MealScore.fatPoints(share: 0.56), -1)
        XCTAssertEqual(Z2MealScore.fiberPoints(perHundredKcal: 1.5), 2)
        XCTAssertEqual(Z2MealScore.fiberPoints(perHundredKcal: 0.8), 1)
        XCTAssertEqual(Z2MealScore.fiberPoints(perHundredKcal: 0.5), 0)
        XCTAssertEqual(Z2MealScore.fiberPoints(perHundredKcal: 0.29), -1)
        XCTAssertEqual(Z2MealScore.sugarPoints(share: 0.12), 0)
        XCTAssertEqual(Z2MealScore.sugarPoints(share: 0.13), -1)
        XCTAssertEqual(Z2MealScore.sugarPoints(share: 0.26), -2)
        XCTAssertEqual(Z2MealScore.saturatedPoints(share: 0.12), 0)
        XCTAssertEqual(Z2MealScore.saturatedPoints(share: 0.13), -1)
    }

    func testAlwaysBetweenOneAndTen() {
        let best = Input(kcal: 300, protein: 40, carbs: 25, fat: 4, fiber: 12, sugars: 1, saturatedFat: 0.5)
        XCTAssertEqual(value(best), 10, "5 + 3 + 1 + 2 = 11 wird auf 10 begrenzt")
        let worst = Input(kcal: 600, protein: 1, carbs: 40, fat: 48, fiber: 0, sugars: 40, saturatedFat: 30)
        XCTAssertEqual(value(worst), 1, "5 - 1 - 1 - 2 - 1 = 0 wird auf 1 begrenzt")
        for p in stride(from: 0.0, through: 60, by: 7.5) {
            for c in stride(from: 0.0, through: 90, by: 15) {
                for f in stride(from: 0.0, through: 50, by: 10) {
                    for fiber: Double? in [nil, 0, 8] {
                        for sugars: Double? in [nil, 0, 40] {
                            guard let v = value(Input(kcal: 400, protein: p, carbs: c, fat: f, fiber: fiber, sugars: sugars,
                                                      saturatedFat: f / 3)) else { continue }
                            XCTAssertTrue((Z2MealScore.lowest...Z2MealScore.highest).contains(v), "\(p) \(c) \(f)")
                        }
                    }
                }
            }
        }
    }

    // MARK: Fehlende und ungültige Werte: keine Zahl

    func testMissingOrInvalidValuesGiveNoNumber() {
        XCTAssertNil(Z2MealScore.score(Input(kcal: 0, protein: 0, carbs: 0, fat: 0)), "leerer Eintrag")
        XCTAssertNil(Z2MealScore.score(Input(kcal: 350, protein: 0, carbs: 0, fat: 0)), "nur Kalorien, keine Nährwerte")
        XCTAssertNil(Z2MealScore.score(Input(kcal: 0, protein: 20, carbs: 30, fat: 10)), "Kalorien fehlen")
        XCTAssertNil(Z2MealScore.score(Input(kcal: 5, protein: 0.5, carbs: 1, fat: 0.2)), "sehr kleine Menge")
        XCTAssertNil(Z2MealScore.score(Input(kcal: 300, protein: -5, carbs: 30, fat: 10)), "negativ")
        XCTAssertNil(Z2MealScore.score(Input(kcal: .nan, protein: 20, carbs: 30, fat: 10)), "keine Zahl")
        XCTAssertNil(Z2MealScore.score(Input(kcal: .infinity, protein: 20, carbs: 30, fat: 10)), "unendlich")
    }

    func testUnknownDetailsAreIgnoredNotGuessed() throws {
        let plain = Input(kcal: 500, protein: 25, carbs: 60, fat: 15)
        let r = try XCTUnwrap(Z2MealScore.score(plain))
        XCTAssertFalse(r.usesDetails)
        var broken = plain
        broken.fiber = -1
        broken.sugars = .nan
        broken.saturatedFat = .infinity
        XCTAssertEqual(Z2MealScore.score(broken), r, "ungültige Zusatzwerte zählen wie unbekannt")
        var known = plain
        known.fiber = 0
        XCTAssertEqual(Z2MealScore.score(known)?.usesDetails, true, "0 g ist ein bekannter Wert")
        XCTAssertEqual(Z2MealScore.basisKey(r), "z2.mealscore.basis.macros")
    }

    // MARK: G-A6: kein Lob für wenig Essen

    func testAmountNeverChangesTheScore() {
        let meals: [Input] = [
            Input(kcal: 500, protein: 45, carbs: 50, fat: 13),
            Input(kcal: 400, protein: 5, carbs: 50, fat: 20, fiber: 3, sugars: 2),
            Input(kcal: 650, protein: 30, carbs: 70, fat: 28, fiber: 9, sugars: 12, saturatedFat: 10),
        ]
        for meal in meals {
            let full = value(meal)
            XCTAssertNotNil(full)
            for factor in [0.5, 0.75, 1.5, 2, 3] {
                let scaled = Input(kcal: meal.kcal * factor, protein: meal.protein * factor, carbs: meal.carbs * factor,
                                   fat: meal.fat * factor, fiber: meal.fiber.map { $0 * factor },
                                   sugars: meal.sugars.map { $0 * factor },
                                   saturatedFat: meal.saturatedFat.map { $0 * factor })
                XCTAssertEqual(value(scaled), full, "Menge × \(factor) darf den Wert nicht ändern")
            }
        }
    }

    func testTextsPraiseNothingAndPromiseNothing() throws {
        for language in ["de", "en"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"), language)
            let bundle = try XCTUnwrap(Bundle(path: path), language)
            for key in Z2MealScore.allKeys {
                let text = bundle.localizedString(forKey: key, value: "__fehlt__", table: nil)
                XCTAssertNotEqual(text, "__fehlt__", "\(language) \(key)")
                XCTAssertLessThanOrEqual(text.count, 90, "\(language) \(key)")
                let lower = text.lowercased()
                for word in ["super", "toll", "perfekt", "great", "perfect", "well done", "gut gemacht", "!",
                             "heilt", "heilen", "cure", "garant", "guarant", "verspr", "promise", "ca."] {
                    XCTAssertFalse(lower.contains(word), "\(language) \(key): \(word)")
                }
            }
        }
    }

    // MARK: Eintrag

    func testMealInputUsesKnownDetailsAndSkipsDaySums() throws {
        let meal = Meal(name: "Haferbrei", kcal: 350, protein: 12, carbs: 55, fat: 8, origin: .own)
        XCTAssertEqual(Z2MealScore.input(meal)?.fiber, nil, "ohne Angabe unbekannt")
        meal.micros = ["fiber": 8, "sugars": 6, "saturated-fat": 1.5]
        let input = try XCTUnwrap(Z2MealScore.input(meal))
        XCTAssertEqual(input.fiber, 8)
        XCTAssertEqual(input.sugars, 6)
        XCTAssertEqual(input.saturatedFat, 1.5)
        XCTAssertEqual(Z2MealScore.score(input)?.usesDetails, true)
        let sum = Meal(name: "Tag", kcal: 2000, protein: 90, carbs: 250, fat: 70, origin: .own)
        sum.isDaySummary = true
        XCTAssertNil(Z2MealScore.input(sum), "Tages-Summe ist keine Mahlzeit")
    }

    func testPhotoInputHasOnlyMainValues() {
        let input = Z2MealScore.input(Nutrients(kcal: 500, protein: 30, carbs: 50, fat: 18))
        XCTAssertNil(input.fiber)
        XCTAssertNil(input.sugars)
        XCTAssertNil(input.saturatedFat)
        XCTAssertEqual(Z2MealScore.score(input)?.usesDetails, false)
    }

    // MARK: Zugang und Schutz

    func testOnlyStage2OfNewSurface() throws {
        let d = try suite()
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(Z2MealScore.isAvailable(.photoResult, gate: .normal, defaults: d, fallback: false), "Stufe 1")
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertTrue(Z2MealScore.isAvailable(.photoResult, gate: .normal, defaults: d, fallback: false), "Stufe 2")
        XCTAssertTrue(Z2MealScore.isAvailable(.entryValues, gate: .normal, defaults: d, fallback: false))
        d.set(false, forKey: NewSurface.defaultsKey)
        XCTAssertFalse(Z2MealScore.isAvailable(.photoResult, gate: .normal, defaults: d, fallback: false), "alte Oberfläche")
    }

    func testNeverInProtectionOrFewNumbers() throws {
        let d = try suite()
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        for output in [GatedOutput.photoResult, .entryValues] {
            for state in GateState.allCombinations {
                let shown = Z2MealScore.isAvailable(output, gate: state, defaults: d, fallback: false)
                if state.protection || state.fewNumbersChosen {
                    XCTAssertFalse(shown, "\(output) \(state.refreshKey)")
                } else {
                    XCTAssertTrue(shown, "\(output) \(state.refreshKey)")
                }
            }
        }
        // Schutzfall zusammen mit Pause oder Sperre: weiterhin nie.
        let locked = GateState(protection: true, paused: true, goalLocked: true)
        XCTAssertFalse(Z2MealScore.isAvailable(.entryValues, gate: locked, defaults: d, fallback: false))
    }

    func testExplainPageHasOwnLinesInBothLanguages() {
        XCTAssertEqual(Z2MealScore.explainKeys.count, 10)
        XCTAssertEqual(Set(Z2MealScore.allKeys).count, Z2MealScore.allKeys.count)
        XCTAssertTrue(Z2MealScore.allKeys.allSatisfy { $0.hasPrefix("z2.mealscore.") })
    }
}
