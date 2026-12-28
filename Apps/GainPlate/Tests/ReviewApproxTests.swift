import XCTest
import PhotoCore
import PhotoCoreShared
import SwiftData
@testable import GainPlate

/// Nachsehen 2.12.2026 (SOLL.md, „Circa-Anzeige, Schutz, fünf Aufgaben“): die sieben kleinen Punkte zur Circa-Zahl,
/// Widget und Schutzfall an Einträgen, und die Reste früherer Bildschirmfotos.
final class ReviewApproxTests: XCTestCase {
    private var container: ModelContainer?

    @MainActor
    private func context() throws -> ModelContext {
        let made = try ModelContainer(for: Meal.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        container = made
        return made.mainContext
    }

    private static func photoMeal(confidence: String) -> Meal {
        Meal(name: "Hähnchen", kcal: 648, protein: 52, carbs: 41, fat: 27, confidence: confidence, origin: .photo,
             kcalLow: 500, kcalHigh: 800, proteinLow: 39, proteinHigh: 65)
    }

    private static let levelWords: [String] = ["Recht sicher", "Mittel sicher", "Mittlere Sicherheit", "Medium confidence",
                                               "Fairly sure", "Quite sure", "Hohe Sicherheit", "High confidence"]

    // MARK: 1. Keine Sicherheitsstufe an reinen Schätzungen

    @MainActor
    func testEstimateOriginHasNoConfidenceLevelExceptVeryRough() throws {
        let ctx = try context()
        let medium: Meal = Self.photoMeal(confidence: "medium")
        let high: Meal = Self.photoMeal(confidence: "high")
        let low: Meal = Self.photoMeal(confidence: "low")
        let text = Meal(name: "Eintopf", kcal: 500, protein: 20, confidence: "medium", origin: .text, kcalLow: 380, kcalHigh: 620)
        [medium, high, low, text].forEach { ctx.insert($0) }

        for meal in [medium, high, text] {
            XCTAssertNil(meal.estimateLevelNote)
            for word in [Confidence.high.title, Confidence.medium.title] {
                XCTAssertFalse(meal.originShort.contains(word), meal.originShort)
                XCTAssertFalse(meal.originText.contains(word), meal.originText)
            }
        }
        XCTAssertEqual(medium.originShort, Meal.ValueOrigin.photoEstimate.short)
        XCTAssertEqual(medium.originText, T("gp2.origin.photo"))
        XCTAssertEqual(text.originText, T("gp2.origin.text"))
        // Fotos ohne Zusatz (Inhaber 28.12.2026: eine klare Zahl); aus einer Beschreibung bleibt „Sehr grobe Schätzung“.
        XCTAssertNil(low.estimateLevelNote)
        XCTAssertEqual(low.originShort, Meal.ValueOrigin.photoEstimate.short)
        XCTAssertEqual(low.originText, T("gp2.origin.photo"))
        text.confidence = "low"
        XCTAssertEqual(text.originShort, T("origin.short.withLevel", Meal.ValueOrigin.textEstimate.short, T("one.rough")))
        XCTAssertEqual(text.originText, T("origin.text", T("one.rough")))
        // Bestätigt: keine Schätzung, kein Zusatz.
        medium.confirmed = true
        XCTAssertNil(medium.estimateLevelNote)
    }

    @MainActor
    func testProteinRoughLineOnlyWhenProteinIsRougherThanKcal() throws {
        let ctx = try context()
        let photo: Meal = Self.photoMeal(confidence: "medium")
        photo.proteinConfidence = "low"
        ctx.insert(photo)
        XCTAssertFalse(photo.proteinVeryRoughAlone, "Foto: eine klare Zahl ohne Zusatz (Inhaber 28.12.2026)")
        let meal = Meal(name: "Eintopf", kcal: 500, protein: 20, confidence: "medium", origin: .text, kcalLow: 380, kcalHigh: 620,
                        proteinLow: 14, proteinHigh: 26)
        ctx.insert(meal)
        XCTAssertFalse(meal.proteinVeryRoughAlone)
        meal.proteinConfidence = "low"
        XCTAssertTrue(meal.proteinVeryRoughAlone)
        let rough = Meal(name: "Eintopf", kcal: 500, protein: 20, confidence: "low", origin: .text, kcalLow: 380, kcalHigh: 620,
                         proteinLow: 14, proteinHigh: 26)
        rough.proteinConfidence = "low"
        ctx.insert(rough)
        XCTAssertFalse(rough.proteinVeryRoughAlone, "Kalorien schon „sehr grob“: keine zweite Zeile")
    }

    func testWelcomeShowsRoundedApproxNumbersWithoutLevel() {
        let line: String = WelcomeExample.line
        let detail: String = WelcomeExample.detail
        XCTAssertTrue(line.contains(ApproxDisplay.kcalText(620)), line)
        XCTAssertTrue(detail.contains(T("one.g", 40.0.whole)), detail)
        XCTAssertFalse(detail.contains("38"), detail)
        XCTAssertFalse(line.contains("–"), "keine Spanne: \(line)")
        for word in Self.levelWords {
            XCTAssertFalse(line.contains(word), line)
            XCTAssertFalse(detail.contains(word), detail)
        }
    }

    // MARK: 2. Zähler der Erfassungsleiste

    func testCounterShowsApproxWhenTheDayHasEstimates() {
        let withEstimates: String = ApproxDisplay.counterText(eaten: 1_620, target: 3_210, estimate: true)
        XCTAssertEqual(withEstimates, T("log.counter", T("one.ca", 1_600.0.whole), 3_210.0.whole))
        let fixed: String = ApproxDisplay.counterText(eaten: 1_620, target: 3_210, estimate: false)
        XCTAssertEqual(fixed, T("log.counter", 1_620.0.whole, 3_210.0.whole))
        XCTAssertTrue(ApproxDisplay.counterA11y(eaten: 1_460, target: 2_960, estimate: true).contains(T("one.ca", 1_450.0.whole)))
    }

    // MARK: 3. Einzelansicht „Werte“

    func testDetailFieldsAreRoundedForEstimatesAndTapAloneConfirmsNothing() {
        XCTAssertEqual(ApproxDisplay.fieldValue(648, estimate: true, isKcal: true), 650)
        XCTAssertEqual(ApproxDisplay.fieldValue(41, estimate: true, isKcal: false), 40)
        XCTAssertEqual(ApproxDisplay.fieldValue(648, estimate: false, isKcal: true), 648)
        // Der gezeigte gerundete Wert zurückgeschrieben ist keine Änderung; eine andere Zahl schon.
        XCTAssertFalse(ApproxDisplay.fieldChanged(650, shown: 650))
        XCTAssertTrue(ApproxDisplay.fieldChanged(600, shown: 650))
    }

    // MARK: 4. Menge einer Schätzung

    func testEstimateAmountRoundsTo10GramsAndRoundedStartIsNoChange() {
        XCTAssertEqual(ApproxDisplay.amount(167.5), 170)
        XCTAssertEqual(ApproxDisplay.amount(251.3), 250)
        XCTAssertEqual(ApproxDisplay.amount(-4), 0)
        XCTAssertEqual(ApproxDisplay.amountField(167.5, estimate: true), 170)
        XCTAssertEqual(ApproxDisplay.amountField(167.54, estimate: false), 167.5)
        XCTAssertFalse(ApproxDisplay.amountChanged(entered: 170, current: 167.5, estimate: true))
        XCTAssertTrue(ApproxDisplay.amountChanged(entered: 200, current: 167.5, estimate: true))
        XCTAssertTrue(ApproxDisplay.amountChanged(entered: 170, current: 167.5, estimate: false))
        XCTAssertFalse(ApproxDisplay.amountChanged(entered: 0, current: 167.5, estimate: true))
    }

    // MARK: 5. Fett-Antworten mit Einheit

    func testFatAnswersCarryUnitAndApprox() {
        let little: String = ApproxDisplay.fatExtraText(HiddenFat.little.extraKcal)
        let lot: String = ApproxDisplay.fatExtraText(HiddenFat.lot.extraKcal)
        XCTAssertEqual(little, T("gp2.fat.extra", 45.0.whole))
        XCTAssertEqual(lot, T("gp2.fat.extra", 90.0.whole))
        for text in [little, lot, ApproxDisplay.fatExtraText(0)] {
            XCTAssertTrue(text.hasSuffix("kcal"), text)
        }
        XCTAssertTrue(little.hasPrefix(T("gp2.ca")), little)
    }

    // MARK: 6. Export gerundet wie in der App

    @MainActor
    func testExportRoundsLikeTheAppAndMarksCarbsAndFat() throws {
        let ctx = try context()
        let photo: Meal = Self.photoMeal(confidence: "medium")
        ctx.insert(photo)
        let csv: String = DiaryExport.make(meals: [photo], weights: []).csv
        let row: [String] = csv.split(separator: "\n")[1].split(separator: ";", omittingEmptySubsequences: false).map(String.init)
        XCTAssertEqual(row[3], T("one.ca", "650"), "648 → ca. 650 wie in der App")
        XCTAssertEqual(row[7], T("one.ca", "50"))
        XCTAssertEqual(row[10], T("one.ca", "40"), "Kohlenhydrate einer Schätzung mit „ca.“")
        XCTAssertEqual(row[11], T("one.ca", "25"), "Fett einer Schätzung mit „ca.“")
        XCTAssertEqual(Array(row[4...5]), ["500", "800"], "von/bis bleiben als Daten")

        let daily: String = DiaryExport.daily(meals: [photo], weights: []).csv
        let day: [String] = daily.split(separator: "\n")[1].split(separator: ";", omittingEmptySubsequences: false).map(String.init)
        XCTAssertEqual(day[1], T("one.ca", "650"))
        XCTAssertEqual(day[7], T("one.ca", "40"))
        XCTAssertEqual(day[8], T("one.ca", "25"))

        let fixed = Meal(name: "Skyr", kcal: 263, protein: 24, carbs: 11, fat: 3, origin: .package)
        ctx.insert(fixed)
        let fixedRow: [String] = DiaryExport.make(meals: [fixed], weights: []).csv.split(separator: "\n")[1]
            .split(separator: ";", omittingEmptySubsequences: false).map(String.init)
        XCTAssertEqual(fixedRow[3], "263", "feste Werte ungerundet, ohne „ca.“")
        XCTAssertEqual(fixedRow[10], "11")
    }

    // MARK: 8. Widget: „ca.“ und Schutzfall

    func testWidgetNumbersCarryApproxAndAreRoundedLikeTheApp() {
        let estimated = GainWidgetValues(target: 3_100, eaten: 2_112, low: 1_800, high: 2_400, hasEstimates: true,
                                         protein: 108, proteinTarget: 150, proteinLow: 85, proteinHigh: 135)
        XCTAssertEqual(estimated.eatenShown, ApproxShown(value: 2_100, approx: true))
        XCTAssertEqual(estimated.remainingShown, ApproxShown(value: ApproxDisplay.kcal(988), approx: true))
        XCTAssertEqual(estimated.proteinEatenShown, ApproxShown(value: 110, approx: true))
        let fixed = GainWidgetValues(target: 3_100, eaten: 2_112, low: 2_112, high: 2_112, hasEstimates: false,
                                     protein: 108, proteinTarget: 150, proteinLow: 108, proteinHigh: 108)
        XCTAssertEqual(fixed.eatenShown, ApproxShown(value: 2_112, approx: false))
        XCTAssertEqual(fixed.remainingShown, ApproxShown(value: 988, approx: false))
        XCTAssertEqual(fixed.proteinEatenShown, ApproxShown(value: 108, approx: false))
    }

    func testWidgetIsFilteredInTheProtectionCase() {
        let gate: GateState = .protectionCase
        // Startbildschirm ohne Zahlen, Sperrbildschirm ohne Zahlen auch nach eigener Wahl, Widget ruhig (nur gegessen).
        XCTAssertFalse(ProtectionGate.showsNumbers(.homeWidget, gate))
        XCTAssertFalse(ProtectionGate.lockScreenNumbers(stored: true, gate))
        XCTAssertTrue(CareRules.widgetCalm(state: .protection))
        // Was die App ablegt, liest das Widget so zurück (gleiche Merker wie `ProtectionRefresh.apply`).
        let group: String = "test.gainplate.review.\(UUID().uuidString)"
        let store = SharedSnapshot(appGroup: group)
        defer { UserDefaults().removePersistentDomain(forName: group) }
        GainWidget.writeCalm(gate.protection, to: store)
        GainWidget.writeNumbers(numberFree: !ProtectionGate.showsNumbers(.homeWidget, gate),
                                lockNumbers: ProtectionGate.lockScreenNumbers(stored: true, gate), to: store)
        XCTAssertTrue(GainWidget.readCalm(from: store))
        XCTAssertTrue(GainWidget.readNumberFree(from: store))
        XCTAssertFalse(GainWidget.readLockNumbers(from: store))
    }

    // MARK: Schutzfall an Einträgen (Abschnitt 2)

    func testEntryNumbersFollowTheProtectionMatrix() {
        XCTAssertTrue(EntryNumbers.inRows(.normal))
        XCTAssertTrue(EntryNumbers.inDetail(.normal))
        XCTAssertFalse(EntryNumbers.inRows(.fewNumbersOnly), "zahlenarm: keine Summen, kein Zähler")
        XCTAssertTrue(EntryNumbers.inDetail(.fewNumbersOnly), "zahlenarm: Werte auf Tippen")
        XCTAssertFalse(EntryNumbers.inRows(.protectionCase))
        XCTAssertFalse(EntryNumbers.inDetail(.protectionCase), "Schutzfall: Name und Menge, keine Werte")
        XCTAssertTrue(EntryNumbers.inRows(.littleAppetiteOnly))
    }

    // MARK: Bildschirmfotos: ein Tag für Aufgabe d, keine Reste aus Aufgabe e

    func testRestaurantSequenceUsesOneDayThatCanBePlannedAndEaten() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .current
        let start: Date = Date(timeIntervalSince1970: 1_796_000_000)
        for offset in 0..<7 {
            let now: Date = calendar.date(byAdding: .day, value: offset, to: start) ?? start
            let day: Date = TaskDays.restaurantDay(now: now, calendar: calendar)
            // Planbar: nicht vor heute (Editor beginnt heute). Abhakbar: kein künftiger Tag.
            XCTAssertGreaterThanOrEqual(day, calendar.startOfDay(for: now))
            XCTAssertFalse(DiaryPlanning.isFutureDay(day, now: now, calendar: calendar))
            XCTAssertEqual(TaskDays.daysAgo(day, now: now, calendar: calendar), 0)
        }
    }

    func testRestoreBannerAndRestaurantOnlyStayInTheirOwnShots() {
        XCTAssertFalse(TaskLeftovers.keepsRestoreNotice(taskShot: "b-bar", restoreShot: nil), "19c ohne Band")
        XCTAssertFalse(TaskLeftovers.keepsRestoreNotice(taskShot: nil, restoreShot: nil))
        XCTAssertTrue(TaskLeftovers.keepsRestoreNotice(taskShot: "e-today", restoreShot: nil))
        XCTAssertTrue(TaskLeftovers.keepsRestoreNotice(taskShot: nil, restoreShot: "done"))
        XCTAssertTrue(TaskLeftovers.keepsRestaurant(taskShot: "d-eat"))
        XCTAssertFalse(TaskLeftovers.keepsRestaurant(taskShot: "b-saved"))
        XCTAssertFalse(TaskLeftovers.keepsRestaurant(taskShot: nil))
    }

    // MARK: Prüfer 5.12.2026: auch Bestandteile gerundet

    func testItemKcalRoundedLikeMainNumber() {
        XCTAssertEqual(ApproxDisplay.itemKcalText(690), "700 kcal")
        XCTAssertEqual(ApproxDisplay.itemKcalText(60), "50 kcal")
        XCTAssertEqual(ApproxDisplay.itemKcalText(312), "300 kcal")
        XCTAssertFalse(ApproxDisplay.itemKcalText(690).contains("690"))
    }
}
