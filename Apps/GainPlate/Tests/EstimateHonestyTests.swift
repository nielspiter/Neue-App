import XCTest
import PhotoCore
import SwiftData
@testable import GainPlate

/// Nach dem Modell-Vergleich (G-15 bleibt offen, 30.11.2026): ehrlichere Anzeige statt teurerer KI.
/// - Menge nicht sichtbar → „niedrig“ mit genau einer Rückfrage (auch nach der Tellergröße).
/// - Eiweiß mit eigener Stufe und Spanne, nie sicherer als die Kalorien.
/// - Spannen-Faktoren bleiben unverändert (kein Schönrechnen an den Testtellern).
/// - Weitere Foto-Arten gehen über die zentrale Premium-Prüfung; Vorher-Nachher folgt der Schutzprüfung.
final class EstimateHonestyTests: XCTestCase {
    private func plate(_ confidence: String, uncertainty: String? = "none", amountVisible: Bool? = nil,
                       protein: String? = nil, kcal: Double = 750, proteinG: Double = 50) -> MealAnalysis {
        let item = MealItem(name: "Eintopf", grams: 400, kcal: kcal, protein: proteinG, carbs: 60, fat: 30)
        return MealAnalysis(isFood: true, mealName: "Eintopf", items: [item],
                            total: Nutrients(kcal: kcal, protein: proteinG, carbs: 60, fat: 30),
                            confidence: confidence, gainTip: "", note: "", hiddenFat: "possible",
                            mainUncertainty: uncertainty, proteinConfidence: protein, amountVisible: amountVisible)
    }

    // MARK: Spannen-Faktoren bleiben, wie sie sind

    func testRangeFactorsAreUnchanged() {
        XCTAssertEqual(MealEstimate.factors(confidence: .high).low, 0.85)
        XCTAssertEqual(MealEstimate.factors(confidence: .high).high, 1.2)
        XCTAssertEqual(MealEstimate.factors(confidence: .medium).low, 0.77)
        XCTAssertEqual(MealEstimate.factors(confidence: .medium).high, 1.23)
        XCTAssertEqual(MealEstimate.factors(confidence: .low).low, 0.65)
        XCTAssertEqual(MealEstimate.factors(confidence: .low).high, 1.4)
        XCTAssertEqual(MealEstimate.proteinFactors(confidence: .high).low, 0.8)
        XCTAssertEqual(MealEstimate.proteinFactors(confidence: .high).high, 1.25)
        XCTAssertEqual(MealEstimate.proteinFactors(confidence: .medium).low, 0.68)
        XCTAssertEqual(MealEstimate.proteinFactors(confidence: .medium).high, 1.22)
        XCTAssertEqual(MealEstimate.proteinFactors(confidence: .low).low, 0.6)
        XCTAssertEqual(MealEstimate.proteinFactors(confidence: .low).high, 1.4)
    }

    // MARK: Menge nicht sichtbar: genau eine Rückfrage

    func testHiddenAmountAlwaysGetsExactlyOneQuestion() {
        XCTAssertEqual(PlateQuestion.pick(for: plate("low", uncertainty: "plate", amountVisible: false)), .plate)
        XCTAssertEqual(PlateQuestion.pick(for: plate("low", uncertainty: "fat", amountVisible: false)), .fat)
        XCTAssertEqual(PlateQuestion.pick(for: plate("low", uncertainty: "none", amountVisible: false)), .portion)
        // Ältere Vermittler-Fassung (Stufe noch „mittel“), Menge aber nicht sichtbar: trotzdem eine Frage.
        XCTAssertEqual(PlateQuestion.pick(for: plate("medium", uncertainty: "none", amountVisible: false)), .portion)
        // Sichtbare Menge und „mittel“ ohne Frage: keine.
        XCTAssertEqual(PlateQuestion.pick(for: plate("medium", uncertainty: "none", amountVisible: true)), .none)
        // „hoch“ bekommt nie eine Frage.
        XCTAssertEqual(PlateQuestion.pick(for: plate("high", uncertainty: "plate", amountVisible: true)), .none)
    }

    func testOpenOrSkippedPlateQuestionShowsLowAndAnswerFreesMedium() {
        let open = MealEstimate.tier(.medium, mixedDish: false, question: .plate, state: .open)
        let skipped = MealEstimate.tier(.medium, mixedDish: false, question: .plate, state: .skipped)
        let answered = MealEstimate.tier(.medium, mixedDish: false, question: .plate, state: .answered)
        XCTAssertEqual(open, .low)
        XCTAssertEqual(skipped, .low)
        XCTAssertEqual(answered, .medium)
        // „niedrig“ der KI bleibt auch nach der Antwort „niedrig“.
        XCTAssertEqual(MealEstimate.tier(.low, mixedDish: false, question: .plate, state: .answered), .low)
    }

    func testPlateSizeAnswerUsesThePortionSteps() {
        XCTAssertEqual(PlateSizeAnswer.small.scale, PortionAnswer.small.scale)
        XCTAssertEqual(PlateSizeAnswer.normal.scale, 1)
        XCTAssertEqual(PlateSizeAnswer.large.scale, PortionAnswer.large.scale)
        for answer in PlateSizeAnswer.allCases {
            XCTAssertFalse(answer.title.isEmpty)
            XCTAssertFalse(answer.subtitle.isEmpty)
            XCTAssertFalse(answer.title.hasPrefix("est6."), answer.rawValue)
        }
    }

    func testNewFieldsDecodeAndOlderAnswersStayReadable() throws {
        let json = """
        {"is_food":true,"meal_name":"Suppe","items":[],"total":{"kcal":400,"protein_g":20,"carbs_g":40,"fat_g":15},
         "confidence":"low","gain_tip":"","note":"","main_uncertainty":"plate","protein_confidence":"low","amount_visible":false}
        """
        let a = try JSONDecoder().decode(MealAnalysis.self, from: Data(json.utf8))
        XCTAssertEqual(a.mainUncertainty, "plate")
        XCTAssertEqual(a.proteinConfidence, "low")
        XCTAssertEqual(a.amountVisible, false)
        let old = try JSONDecoder().decode(MealAnalysis.self, from: Data(#"{"is_food":true,"confidence":"medium"}"#.utf8))
        XCTAssertNil(old.proteinConfidence)
        XCTAssertNil(old.amountVisible)
        XCTAssertNil(MealEstimate.proteinConfidence(of: old))
    }

    // MARK: Eiweiß mit eigener Stufe

    func testProteinLevelIsNeverAboveCalories() {
        XCTAssertEqual(MealEstimate.proteinTier(kcalTier: .medium, own: .high), .medium)
        XCTAssertEqual(MealEstimate.proteinTier(kcalTier: .high, own: .low), .low)
        XCTAssertEqual(MealEstimate.proteinTier(kcalTier: .medium, own: nil), .medium)
    }

    func testWithoutOwnProteinLevelEverythingStaysAsBefore() {
        let before = MealEstimate.plateSpan(kcal: 750, protein: 50, confidence: .medium, mixedDish: false)
        XCTAssertEqual(before.proteinShown, before.shown)
        let p = MealEstimate.proteinRange(protein: 50, confidence: .medium, mixedDish: false)
        XCTAssertEqual(before.proteinLow, p.low)
        XCTAssertEqual(before.proteinHigh, p.high)
    }

    func testLowerProteinLevelUsesTheUnchangedFactorsOfThatLevel() {
        let s = MealEstimate.plateSpan(kcal: 750, protein: 50, confidence: .medium, mixedDish: false, proteinConfidence: .low)
        XCTAssertEqual(s.shown, .medium, "Die Kalorien behalten ihre Stufe")
        XCTAssertEqual(s.proteinShown, .low)
        let low = MealEstimate.proteinRange(protein: 50, confidence: .low, mixedDish: false)
        XCTAssertEqual(s.proteinLow, low.low)
        XCTAssertEqual(s.proteinHigh, low.high)
        // Kalorien unverändert gegenüber der Rechnung ohne eigene Eiweiß-Stufe.
        let plain = MealEstimate.plateSpan(kcal: 750, protein: 50, confidence: .medium, mixedDish: false)
        XCTAssertEqual(s.low, plain.low)
        XCTAssertEqual(s.high, plain.high)
        // Über die Antwort der KI.
        let viaAnalysis = MealEstimate.plateSpan(for: plate("medium", protein: "low"))
        XCTAssertEqual(viaAnalysis.proteinShown, .low)
        XCTAssertEqual(viaAnalysis.shown, .medium)
    }

    func testDiaryEntryKeepsItsOwnProteinLevel() {
        let meal = Meal(name: "Eintopf", kcal: 750, protein: 50, confidence: "medium", origin: .photo,
                        kcalLow: 580, kcalHigh: 920, proteinLow: 30, proteinHigh: 70)
        XCTAssertEqual(meal.proteinLevel, .medium, "Ältere Einträge: Stufe der Kalorien")
        meal.proteinConfidence = "low"
        XCTAssertEqual(meal.proteinLevel, .low)
        meal.proteinConfidence = "high"
        XCTAssertEqual(meal.proteinLevel, .medium, "Nie sicherer als die Kalorien")
        meal.proteinConfidence = "low"
        XCTAssertEqual(MealSnapshot(meal).makeMeal().proteinConfidence, "low", "Rückgängig bringt die Stufe zurück")
        XCTAssertEqual(meal.repeated().proteinConfidence, "low")
        XCTAssertEqual(MealRecord(meal).model().proteinConfidence, "low", "Sicherung bringt die Stufe mit")
        XCTAssertEqual(FavoriteMeal(from: meal).booking().proteinConfidence, "low")
    }

    func testConfirmedPicksStoreTheirProteinLevel() {
        var picks = PhotoPicks.make(from: plate("medium", protein: "low"))
        picks[0].confirmed = true
        let meals = PhotoPicks.meals(picks, from: plate("medium", protein: "low"), date: .now)
        XCTAssertEqual(meals.first?.proteinConfidence, "low")
        XCTAssertEqual(meals.first?.confidence, "medium")
    }

    // MARK: Weitere Foto-Arten über die zentrale Premium-Prüfung

    func testPhotoModesNameTheirPremiumFeature() {
        XCTAssertEqual(PhotoMode.menu.premiumFeature, .menuPhoto)
        XCTAssertEqual(PhotoMode.recipe.premiumFeature, .recipeFromPhoto)
        XCTAssertEqual(PhotoMode.products.premiumFeature, .photoEstimate)
        for mode in PhotoMode.allCases {
            XCTAssertTrue(mode.premiumFeature.callsAI, mode.rawValue)
        }
    }

    func testPaywallNamesTheMenuPhotoNowThatItExists() {
        let texts: [String] = Recipe.paywall().benefits.map(\.text)
        XCTAssertTrue(texts.contains(T("pay5.b.menu")))
    }

    // MARK: Schutzprüfung beim Vorher-Nachher-Bild

    func testBeforeAfterWeightOnlyWhenNumbersAreShown() {
        XCTAssertTrue(BeforeAfter.showsWeight(.normal))
        XCTAssertTrue(BeforeAfter.showsWeight(.littleAppetiteOnly))
        XCTAssertFalse(BeforeAfter.showsWeight(.fewNumbersOnly), "Zahlenarm: kein Gewicht im Bild")
        XCTAssertFalse(BeforeAfter.showsWeight(.protectionCase))
        XCTAssertFalse(BeforeAfter.allowed(.protectionCase))
        for state in GateState.allCombinations where state.protection {
            XCTAssertFalse(BeforeAfter.allowed(state))
            XCTAssertFalse(BeforeAfter.showsWeight(state))
        }
    }
}

/// Kein Genauigkeits-Versprechen: Ergebnis, Hilfe, Bezahlseite und App-Store-Texte nennen eine Schätzung mit Spanne,
/// nie „genau“, „präzise“ oder „exakt“ (EN: accurate, precise, exact).
final class EstimateWordingTests: XCTestCase {
    /// Texte rund um Schätzung, Hilfe und Bezahlseite.
    static let prefixes: [String] = [
        "result.", "q.portion", "q.open", "q.skipped", "q.welcome", "fat.", "scan.", "share.", "detail.", "origin.",
        "protein.", "kcal.", "help", "pay5.", "paywall.", "est6.", "dec5.mode.", "text.check", "boost.", "kern.consent",
        "one.", "widgets.", "today.", "diary.", "nextcard."
    ]

    /// Weitere Versprechen, die eine Schätzung nicht halten kann (Messlatte Nr. 38a): „zählt deine Kalorien“ und
    /// Prozentangaben zur Treffsicherheit (z. B. „90 %“).
    static let promises: NSRegularExpression = {
        let pattern = #"(zählt deine kalorien|counts your calories|\d\s?%+|\bprozent\b|\bpercent\b)"#
        // swiftlint:disable:next force_try
        return try! NSRegularExpression(pattern: pattern, options: [.caseInsensitive])
    }()

    static func promiseHits(_ text: String) -> [String] {
        let range = NSRange(text.startIndex..., in: text)
        return promises.matches(in: text, range: range).compactMap { match in
            Range(match.range, in: text).map { String(text[$0]) }
        }
    }

    static let forbidden: NSRegularExpression = {
        let pattern = #"\b(genau\w*|präzis\w*|exakt\w*|accura\w*|precis\w*|exact\w*)\b"#
        // swiftlint:disable:next force_try
        return try! NSRegularExpression(pattern: pattern, options: [.caseInsensitive])
    }()

    static func hits(_ text: String) -> [String] {
        let range = NSRange(text.startIndex..., in: text)
        return forbidden.matches(in: text, range: range).compactMap { match in
            Range(match.range, in: text).map { String(text[$0]) }
        }
    }

    func testPatternFindsPromisesButNotHonestWords() {
        XCTAssertFalse(Self.hits("Genaue Kalorien").isEmpty)
        XCTAssertFalse(Self.hits("präzise Werte").isEmpty)
        XCTAssertFalse(Self.hits("exakt 500 kcal").isEmpty)
        XCTAssertFalse(Self.hits("accurate calories").isEmpty)
        XCTAssertFalse(Self.hits("Precise numbers").isEmpty)
        XCTAssertTrue(Self.hits("ohne Foto ungenauer").isEmpty)
        XCTAssertTrue(Self.hits("Schätzung mit Spanne").isEmpty)
        XCTAssertFalse(Self.promiseHits("GainPlate zählt deine Kalorien").isEmpty)
        XCTAssertFalse(Self.promiseHits("90 % treffsicher").isEmpty)
        XCTAssertFalse(Self.promiseHits("counts your calories").isEmpty)
        XCTAssertTrue(Self.promiseHits("Kann um etwa ein Viertel bis ein Drittel abweichen.").isEmpty)
        XCTAssertTrue(Self.promiseHits("%1$@ kcal").isEmpty, "Platzhalter sind keine Prozentangabe")
    }

    private func table(_ language: String) throws -> [String: String] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                subdirectory: nil, localization: language), language)
        let dict = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
        return dict
    }

    func testEstimateStringsMakeNoAccuracyPromise() throws {
        for language in ["de", "en"] {
            let strings = try table(language)
            XCTAssertFalse(strings.isEmpty, language)
            for (key, value) in strings where Self.prefixes.contains(where: { key.hasPrefix($0) }) {
                XCTAssertEqual(Self.hits(value), [], "\(language): \(key)")
                XCTAssertEqual(Self.promiseHits(value), [], "\(language): \(key)")
            }
        }
    }

    func testAppStoreTextsMakeNoAccuracyPromise() throws {
        // STORE.md liegt neben dem Ordner `Tests`; nur die Store-Texte (Deutsch, English), nicht die Regeln darüber.
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("STORE.md")
        let text = try String(contentsOf: url, encoding: .utf8)
        let afterGerman = try XCTUnwrap(text.components(separatedBy: "## Deutsch").dropFirst().first)
        let storeTexts = try XCTUnwrap(afterGerman.components(separatedBy: "## Datenschutz-Angaben").first)
        XCTAssertTrue(storeTexts.contains("## English"))
        XCTAssertEqual(Self.hits(storeTexts), [])
    }
}

/// Entscheidung Niels 2.12.2026: eine Zahl mit Circa-Hinweis statt einer Spanne. Gegenprüfung G-15 Fassung d:
/// Rundung ab 300 kcal auf 50, darunter auf 25, Eiweiß auf 5 g; Hinweis „geschätzt, nicht gewogen, ein Viertel bis ein
/// Drittel“ auf dem Ergebnis; Faktoren bleiben (siehe `testRangeFactorsAreUnchanged`).
final class ApproxDisplayTests: XCTestCase {
    func testKcalRoundsTo50From300And25Below() {
        XCTAssertEqual(ApproxDisplay.kcal(648), 650)
        XCTAssertEqual(ApproxDisplay.kcal(624), 600)
        XCTAssertEqual(ApproxDisplay.kcal(626), 650)
        XCTAssertEqual(ApproxDisplay.kcal(300), 300)
        XCTAssertEqual(ApproxDisplay.kcal(299), 300)
        XCTAssertEqual(ApproxDisplay.kcal(280), 275)
        XCTAssertEqual(ApproxDisplay.kcal(140), 150)
        XCTAssertEqual(ApproxDisplay.kcal(112), 100)
        XCTAssertEqual(ApproxDisplay.kcal(0), 0)
        XCTAssertEqual(ApproxDisplay.kcal(-40), 0)
    }

    func testProteinRoundsTo5Grams() {
        XCTAssertEqual(ApproxDisplay.protein(38), 40)
        XCTAssertEqual(ApproxDisplay.protein(37), 35)
        XCTAssertEqual(ApproxDisplay.protein(2), 0)
        XCTAssertEqual(ApproxDisplay.protein(-3), 0)
    }

    func testResultTextIsOneApproxNumberWithoutRange() {
        let kcal: String = ApproxDisplay.kcalText(648)
        let protein: String = ApproxDisplay.proteinText(38)
        XCTAssertEqual(kcal, T("one.kcal", 650.0.whole))
        XCTAssertEqual(protein, T("one.protein", 40.0.whole))
        for text in [kcal, protein] {
            XCTAssertFalse(text.contains("–"), "keine Spanne: \(text)")
            XCTAssertFalse(text.contains("≈"), text)
        }
        XCTAssertTrue(T("one.kcal", "650").hasPrefix("ca.") || T("one.kcal", "650").hasPrefix("approx."))
    }

    func testFixedValuesStayWithoutApprox() {
        XCTAssertEqual(ApproxDisplay.kcalText(643, estimate: false), Units.energyText(643))
        XCTAssertEqual(ApproxDisplay.gramsText(37, estimate: false), "37 g")
        XCTAssertEqual(ApproxDisplay.gramsText(37, estimate: true), T("one.g", 35.0.whole))
    }

    @MainActor
    func testPhotoMealShowsCaButConfirmedMealDoesNot() throws {
        let container = try ModelContainer(for: Meal.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let ctx = container.mainContext
        let photo = Meal(name: "Pasta", kcal: 740, protein: 38, confidence: "medium", origin: .photo,
                         kcalLow: 570, kcalHigh: 910, proteinLow: 26, proteinHigh: 46)
        let package = Meal(name: "Skyr", kcal: 260, protein: 24, confidence: "high", origin: .package)
        ctx.insert(photo); ctx.insert(package)
        XCTAssertEqual(photo.kcalText, T("one.kcal", 750.0.whole))
        XCTAssertEqual(photo.proteinText, T("one.g", 40.0.whole))
        XCTAssertEqual(package.kcalText, Units.energyText(260))
        // Spanne bleibt gespeichert (keine Datenänderung), nur die Anzeige ist eine Zahl.
        XCTAssertEqual(photo.kcalSpan.low, 570)
        XCTAssertEqual(photo.kcalSpan.high, 910)
        // Tagessumme mit einer Schätzung: „ca.“; ohne: feste Zahl.
        XCTAssertEqual([photo, package].kcalTotalText, T("one.kcal", 1000.0.whole))
        XCTAssertEqual([package].kcalTotalText, Units.energyText(260))
        // Bestätigt: ohne „ca.“.
        photo.confirmed = true
        XCTAssertEqual(photo.kcalText, Units.energyText(740))
        XCTAssertEqual([photo, package].kcalTotalText, Units.energyText(1000))
    }

    func testResultHintNamesPhotoNotWeighedAndQuarterToThird() {
        let de: [String: String] = Self.table("de")
        let en: [String: String] = Self.table("en")
        let hintDE: String = de["one.hint"] ?? ""
        let hintEN: String = en["one.hint"] ?? ""
        XCTAssertTrue(hintDE.contains("Foto") && hintDE.contains("nicht gewogen") && hintDE.contains("Viertel")
                      && hintDE.contains("Drittel"), hintDE)
        XCTAssertTrue(hintEN.contains("photo") && hintEN.contains("not weighed") && hintEN.contains("quarter")
                      && hintEN.contains("third"), hintEN)
        XCTAssertEqual(de["one.rough"], "Sehr grobe Schätzung")
        XCTAssertEqual(en["one.rough"], "Very rough estimate")
    }

    func testVeryRoughOnlyAtLowLevel() {
        XCTAssertTrue(ApproxDisplay.isVeryRough(.low))
        XCTAssertFalse(ApproxDisplay.isVeryRough(.medium))
        XCTAssertFalse(ApproxDisplay.isVeryRough(.high))
    }

    private static func table(_ language: String) -> [String: String] {
        guard let url = Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                        subdirectory: nil, localization: language),
              let dict = NSDictionary(contentsOf: url) as? [String: String] else { return [:] }
        return dict
    }
}
