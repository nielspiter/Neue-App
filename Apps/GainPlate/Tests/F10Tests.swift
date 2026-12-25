import XCTest
import SwiftData
@testable import GainPlate

/// F10 und Entscheidungen des Inhabers vom 2.12.2026: Gericht aus Link, Strichcode-Werte lokal berichtigen,
/// Wasser und Schritte (Ziele aus), Widgets gratis, Apple Health schreibt ab Werk nicht.
final class F10Tests: XCTestCase {
    private let suite = "F10Tests"
    private var defaults: UserDefaults!

    override func setUp() {
        super.setUp()
        defaults = UserDefaults(suiteName: suite)
        defaults.removePersistentDomain(forName: suite)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suite)
        super.tearDown()
    }

    // MARK: Gericht aus Link

    func testRecipeLinkFindsTheAddressAndDropsQueryAndFragment() throws {
        let text = "Spaghetti Carbonara https://www.example.org/rezepte/spaghetti-carbonara?utm_source=app&uid=42#kommentare"
        let url = try XCTUnwrap(RecipeLink.url(in: text))
        XCTAssertEqual(url.host, "www.example.org")
        let message = try XCTUnwrap(RecipeLink.message(from: text))
        XCTAssertEqual(message, "Spaghetti Carbonara https://www.example.org/rezepte/spaghetti-carbonara")
        XCTAssertFalse(message.contains("utm_source"))
        XCTAssertFalse(message.contains("uid"))
        XCTAssertLessThanOrEqual(message.count, RecipeLink.maxLength)
    }

    func testRecipeLinkNeedsAWebAddress() {
        XCTAssertNil(RecipeLink.url(in: "Nudeln mit Pesto"))
        XCTAssertNil(RecipeLink.url(in: "ftp://example.org/datei"))
        XCTAssertNil(RecipeLink.url(in: "https://localhost/rezept"))
        XCTAssertNil(RecipeLink.message(from: "kein Link"))
        XCTAssertEqual(RecipeLink.message(from: "https://example.org/chili"), "https://example.org/chili")
    }

    func testRecipeLinkSendsOnlyKindAndTextMarker() {
        // Datenblatt: keine Tageswerte, kein Gewicht, kein Ziel; nur die Art und `input = text`.
        XCTAssertEqual(RecipeLink.analysisContext(), ["scan_kind": "recipe_link", "input": "text"])
        XCTAssertFalse(PhotoMode.allCases.map(\.rawValue).contains(RecipeLink.kind))
    }

    func testDataStatementsNameTheLinkAndLocalCorrections() {
        for key in GainPrivacy.keysNamingLink {
            XCTAssertTrue(T(key).lowercased().contains("link"), key)
        }
        for key in GainPrivacy.keysLocalCorrection {
            let text = T(key).lowercased()
            XCTAssertTrue(text.contains("nicht gesendet") || text.contains("not sent"), key)
        }
    }

    // MARK: Strichcode-Werte berichtigen

    private func product() -> FoodProduct {
        FoodProduct(id: "4006381333931", name: "Müsli", brand: "Hof", kcal100: 40, protein100: 9, carbs100: 60, fat100: 7,
                    servingGrams: 50)
    }

    func testCorrectionOnlyForRealBarcodes() {
        XCTAssertTrue(ProductCorrections.canCorrect(product()))
        let label = FoodProduct(id: "label-1", name: "Etikett", brand: "", kcal100: 100, protein100: 1, carbs100: 1, fat100: 1,
                                servingGrams: nil)
        XCTAssertFalse(ProductCorrections.canCorrect(label))
    }

    func testCorrectionValuesMustBePossible() {
        XCTAssertTrue(ProductCorrections.isPlausible(Nutrients(kcal: 380, protein: 9, carbs: 60, fat: 7)))
        XCTAssertFalse(ProductCorrections.isPlausible(Nutrients(kcal: -1, protein: 9, carbs: 60, fat: 7)))
        XCTAssertFalse(ProductCorrections.isPlausible(Nutrients(kcal: 950, protein: 0, carbs: 0, fat: 100)))
        XCTAssertFalse(ProductCorrections.isPlausible(Nutrients(kcal: 400, protein: 50, carbs: 50, fat: 20)))
    }

    func testCorrectionAppliesAndResetsWithoutNetwork() {
        let original = product()
        let fixed = ProductCorrections.apply(Nutrients(kcal: 380, protein: 9, carbs: 60, fat: 7), to: original)
        XCTAssertEqual(fixed.kcal100, 380)
        XCTAssertTrue(fixed.isUserCorrected)
        XCTAssertFalse(original.isUserCorrected)
        XCTAssertEqual(fixed.id, original.id)
        XCTAssertEqual(fixed.servingGrams, 50)
        // Eintrag rechnet mit den eigenen Werten.
        XCTAssertEqual(fixed.amount(grams: 50).kcal, 190)
        // Zweimal berichtigt: die Werte der Datenbank bleiben die ursprünglichen.
        let again = ProductCorrections.apply(Nutrients(kcal: 370, protein: 9, carbs: 60, fat: 7), to: fixed)
        XCTAssertEqual(again.databaseValues, [40, 9, 60, 7])
        let back = ProductCorrections.restored(again)
        XCTAssertEqual(back.kcal100, 40)
        XCTAssertFalse(back.isUserCorrected)
    }

    @MainActor
    func testStoredCorrectionIsUsedOnTheNextScanOfTheSameCode() throws {
        let container = try ModelContainer(for: Schema(GainPlateStore.modelTypes),
                                           configurations: [ModelConfiguration("f10", isStoredInMemoryOnly: true)])
        let context = container.mainContext
        ProductCorrections.save(Nutrients(kcal: 380, protein: 9, carbs: 60, fat: 7), code: "4006381333931", context: context)
        ProductCorrections.save(Nutrients(kcal: 375, protein: 9, carbs: 60, fat: 7), code: "4006381333931", context: context)
        let stored = try context.fetch(FetchDescriptor<ProductCorrection>())
        XCTAssertEqual(stored.count, 1, "eine Berichtigung je Code")
        let scanned = ProductCorrections.apply(stored: stored, to: product())
        XCTAssertEqual(scanned.kcal100, 375)
        XCTAssertTrue(scanned.isUserCorrected)
        // Anderer Code: unverändert.
        let other = FoodProduct(id: "4000000000006", name: "Milch", brand: "", kcal100: 64, protein100: 3.4, carbs100: 4.8,
                                fat100: 3.5, servingGrams: nil)
        XCTAssertFalse(ProductCorrections.apply(stored: stored, to: other).isUserCorrected)
        ProductCorrections.reset(code: "4006381333931", context: context)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<ProductCorrection>()), 0)
    }

    // MARK: Wasser und Schritte

    func testWaterAndStepGoalsAreOffByDefault() {
        XCTAssertFalse(EverydaySettings.waterOn)
        XCTAssertFalse(EverydaySettings.waterGoalOn)
        XCTAssertFalse(EverydaySettings.stepGoalOn)
        XCTAssertFalse(ProtectionDefaults.bool(EverydaySettings.waterOnKey, default: EverydaySettings.waterOn, defaults: defaults))
        XCTAssertFalse(EverydayRules.showsWaterGoal(stored: EverydaySettings.waterGoalOn, .normal))
        XCTAssertFalse(EverydayRules.showsStepGoal(stored: EverydaySettings.stepGoalOn, .normal))
    }

    func testNoGoalsInTheProtectionCase() {
        XCTAssertTrue(EverydayRules.showsWaterGoal(stored: true, .normal))
        XCTAssertTrue(EverydayRules.showsStepGoal(stored: true, .normal))
        XCTAssertFalse(EverydayRules.showsWaterGoal(stored: true, .protectionCase))
        XCTAssertFalse(EverydayRules.showsStepGoal(stored: true, .protectionCase))
        XCTAssertFalse(EverydayRules.mayOfferWaterGoal(.protectionCase))
        XCTAssertFalse(EverydayRules.mayOfferStepGoal(.protectionCase))
        // Wenig Appetit: kein Trinkziel (V3).
        XCTAssertFalse(EverydayRules.showsWaterGoal(stored: true, .littleAppetiteOnly))
        XCTAssertFalse(EverydayRules.mayOfferWaterGoal(.littleAppetiteOnly))
        // Zahlenarm: keine Ziel-Zahlen.
        XCTAssertFalse(EverydayRules.showsStepGoal(stored: true, .fewNumbersOnly))
    }

    func testWaterAndManualStepsAreStoredPerDay() {
        var log = EverydayLog(defaults: defaults)
        log.calendar = Calendar(identifier: .gregorian)
        let day = Date(timeIntervalSince1970: 1_800_000_000)
        let next = day.addingTimeInterval(86_400)
        log.addGlass(1, on: day)
        log.addGlass(1, on: day)
        log.addGlass(-1, on: day)
        log.addGlass(1, on: next)
        XCTAssertEqual(log.glasses(on: day), 1)
        XCTAssertEqual(log.glasses(on: next), 1)
        log.addGlass(-5, on: day)
        XCTAssertEqual(log.glasses(on: day), 0)
        log.setManualSteps(6500, on: day)
        log.setManualSteps(500_000, on: next)
        XCTAssertEqual(log.manualSteps(on: day), 6500)
        XCTAssertEqual(log.manualSteps(on: next), EverydaySettings.maxSteps)
        let history = log.manualHistory(days: 7, now: next)
        XCTAssertEqual(history.count, 7)
        XCTAssertEqual(history.last?.value, Double(EverydaySettings.maxSteps))
        XCTAssertEqual(EverydayRules.milliliters(glasses: 3, glassMl: 250), 750)
        // Unter „gain.“: kommt mit der Sicherung mit.
        XCTAssertTrue(EverydaySettings.allKeys.allSatisfy { BackupSettings.includes($0) })
    }

    // MARK: Widgets gratis, Apple Health schreibt ab Werk nicht

    func testWidgetsAreNotAPremiumFeature() {
        XCTAssertFalse(PremiumFeature.allCases.map(\.rawValue).contains("extraWidgets"))
        XCTAssertNil(PremiumFeature(rawValue: "extraWidgets"))
    }

    func testAppleHealthWritingIsOffByDefault() {
        let fresh = UserDefaults(suiteName: suite)!
        XCTAssertFalse(fresh.bool(forKey: HealthSettings.writeNutrition))
        XCTAssertFalse(fresh.bool(forKey: HealthSettings.writeWeight))
    }
}
