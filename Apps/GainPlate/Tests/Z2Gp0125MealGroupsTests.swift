import XCTest
@testable import GainPlate

/// GP-0125 (D287): Mahlzeiten auf „Heute“ in Stufe 2 (Logik außerhalb der Oberfläche).
final class Z2Gp0125MealGroupsTests: XCTestCase {
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC") ?? .current
        return c
    }

    private func date(day: Int = 6, hour: Int) -> Date {
        cal.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour)) ?? Date()
    }

    private func meal(hour: Int, kcal: Double = 400) -> Meal {
        Meal(date: date(hour: hour), name: "Reis", kcal: kcal, protein: 10, confidence: "manual")
    }

    func testAllFourRowsAlwaysInOrder() {
        let empty = Z2MealGroups.rows(of: [], calendar: cal)
        XCTAssertEqual(empty.map(\.kind), [.breakfast, .lunch, .dinner, .snack])
        XCTAssertTrue(empty.allSatisfy { $0.meals.isEmpty })
        let some = Z2MealGroups.rows(of: [meal(hour: 8), meal(hour: 20, kcal: 700)], calendar: cal)
        XCTAssertEqual(some.map(\.kind), [.breakfast, .lunch, .dinner, .snack])
        XCTAssertEqual(some.map { $0.meals.count }, [1, 0, 1, 0])
        XCTAssertEqual(some[2].totalKcal, 700)
    }

    func testSumOnlyWithEntriesAndNumbers() {
        let rows = Z2MealGroups.rows(of: [meal(hour: 8)], calendar: cal)
        XCTAssertTrue(Z2MealGroups.showsSum(rows[0], showsNumbers: true))
        XCTAssertFalse(Z2MealGroups.showsSum(rows[0], showsNumbers: false), "Schutzfall und zahlenarm: keine Summe")
        XCTAssertFalse(Z2MealGroups.showsSum(rows[1], showsNumbers: true), "leere Mahlzeit: keine Summe")
    }

    func testPlusNotOnFutureDays() {
        let now = date(hour: 12)
        XCTAssertTrue(Z2MealGroups.showsPlus(day: now, now: now, calendar: cal))
        XCTAssertTrue(Z2MealGroups.showsPlus(day: date(day: 3, hour: 9), now: now, calendar: cal))
        XCTAssertFalse(Z2MealGroups.showsPlus(day: date(day: 7, hour: 9), now: now, calendar: cal))
    }

    func testSlotMappingStandardSlots() {
        let std = MealSlots.standard
        XCTAssertEqual(Z2MealGroups.slotID(for: .breakfast, in: std), "breakfast")
        XCTAssertEqual(Z2MealGroups.slotID(for: .lunch, in: std), "lunch")
        XCTAssertEqual(Z2MealGroups.slotID(for: .snack, in: std), "afternoon")
        XCTAssertEqual(Z2MealGroups.slotID(for: .dinner, in: std), "dinner")
    }

    func testAddTargetKeepsDay() {
        let day = date(hour: 0)
        let target = Z2MealGroups.addTarget(for: .lunch, day: day, slots: MealSlots.standard)
        XCTAssertEqual(target.day, day)
        XCTAssertEqual(target.slotID, "lunch")
    }

    func testStage2OnlyThroughSurfaceStyle() throws {
        let suite = "gp0125-\(UUID().uuidString)"
        let d = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { d.removePersistentDomain(forName: suite) }
        XCTAssertEqual(Z2MealGroups.isStage2(defaults: d),
                       NewSurface.isOn(defaults: d) && SurfaceStyle.isStage2(defaults: d))
    }

    func testTextsExistInBothLanguages() {
        for key in [Z2MealGroups.emptyCountKey, Z2MealGroups.addA11yKey] {
            XCTAssertNotEqual(T(key), key, "Text fehlt: \(key)")
        }
    }
}
