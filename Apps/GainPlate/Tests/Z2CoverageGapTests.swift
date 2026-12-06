import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// DA-0029: Lücken der Stufe-2-Logik, die nur indirekt getestet waren (`dayDistance`, `restoreAmount`,
/// `restoreValues`) plus Mitternachts-Randfälle der Tageszeit-Gruppen. Keine Zustandsschlüssel nötig.
@MainActor
final class Z2CoverageGapTests: XCTestCase {
    private var containers: [ModelContainer] = []

    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }

    private func date(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 0, _ min: Int = 0) -> Date {
        cal.date(from: DateComponents(year: y, month: m, day: d, hour: h, minute: min))!
    }

    private func context() throws -> ModelContext {
        let schema = Schema(GainPlateStore.modelTypes)
        let made = try ModelContainer(for: schema, configurations: [ModelConfiguration(UUID().uuidString, isStoredInMemoryOnly: true)])
        containers.append(made)
        return made.mainContext
    }

    // MARK: WeightWeekCurve.dayDistance

    func testDayDistanceSameDayIsZero() {
        XCTAssertEqual(WeightWeekCurve.dayDistance(date(2026, 12, 6, 0, 1), date(2026, 12, 6, 23, 59), calendar: cal), 0)
    }

    func testDayDistanceAcrossMidnightIsOneDay() {
        XCTAssertEqual(WeightWeekCurve.dayDistance(date(2026, 12, 6, 23, 59), date(2026, 12, 7, 0, 1), calendar: cal), 1)
    }

    func testDayDistanceIsNegativeWhenReversedAndSpansYearEnd() {
        XCTAssertEqual(WeightWeekCurve.dayDistance(date(2026, 12, 30), date(2027, 1, 2), calendar: cal), 3)
        XCTAssertEqual(WeightWeekCurve.dayDistance(date(2027, 1, 2), date(2026, 12, 30), calendar: cal), -3)
    }

    // MARK: restoreAmount / restoreValues

    func testRestoreAmountBringsBackAmountAndValuesButKeepsIdAndDate() throws {
        let ctx = try context()
        let meal = Meal(date: date(2026, 12, 6, 12), name: "Reis", kcal: 300, protein: 6, carbs: 60, fat: 1)
        meal.amount = 100
        meal.unit = "g"
        meal.servedShare = 1
        ctx.insert(meal)
        let before = MealSnapshot(meal)
        let id = meal.id
        let when = meal.date

        meal.name = "Reis doppelt"
        meal.kcal = 600
        meal.protein = 12
        meal.amount = 200
        meal.servedShare = 2
        meal.date = date(2026, 12, 7, 8)

        before.restoreAmount(into: meal)
        XCTAssertEqual(meal.name, "Reis")
        XCTAssertEqual(meal.kcal, 300)
        XCTAssertEqual(meal.protein, 6)
        XCTAssertEqual(meal.amount, 100)
        XCTAssertEqual(meal.unit, "g")
        XCTAssertEqual(meal.servedShare, 1)
        XCTAssertEqual(meal.id, id)
        // Zeit bleibt, „wie sie ist“ (nicht Teil des Zurücksetzens der Menge).
        XCTAssertNotEqual(meal.date, when)
    }

    func testRestoreValuesAlsoRestoresConfirmedAndConfidence() throws {
        let ctx = try context()
        let meal = Meal(date: date(2026, 12, 6, 12), name: "Suppe", kcal: 200, protein: 8, carbs: 20, fat: 5)
        meal.confirmed = false
        meal.confidence = "estimate"
        meal.proteinConfidence = "low"
        ctx.insert(meal)
        let before = MealSnapshot(meal)

        meal.kcal = 250
        meal.confirmed = true
        meal.confidence = "manual"
        meal.proteinConfidence = ""

        before.restoreValues(into: meal)
        XCTAssertEqual(meal.kcal, 200)
        XCTAssertFalse(meal.confirmed)
        XCTAssertEqual(meal.confidence, "estimate")
        XCTAssertEqual(meal.proteinConfidence, "low")
    }

    // MARK: TodayTimeGroups Mitternacht und leere Tage

    func testNoMealsGiveNoGroups() {
        XCTAssertTrue(TodayTimeGroups.groups(of: [], calendar: cal).isEmpty)
    }

    func testMidnightAndLastMinuteFallIntoSnackGroup() {
        XCTAssertEqual(TodayTimeGroups.kind(for: date(2026, 12, 6, 0, 0), calendar: cal), .snack)
        XCTAssertEqual(TodayTimeGroups.kind(for: date(2026, 12, 6, 23, 59), calendar: cal), .snack)
        XCTAssertEqual(TodayTimeGroups.kind(forHour: 0), .snack)
    }
}
