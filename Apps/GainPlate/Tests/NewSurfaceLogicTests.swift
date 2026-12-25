import XCTest
@testable import GainPlate

/// D151, D152: kleine Rechenregeln der neuen Oberfläche.
final class NewSurfaceLogicTests: XCTestCase {
    private var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Vienna")!
        return c
    }

    private func date(_ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    // D151: Reiter der Suche bleiben stabil (Texte hängen an den Namen).
    func testSearchTabsAndKeys() {
        XCTAssertEqual(NewSearchTab.allCases.map(\.rawValue), ["all", "dishes", "foods", "saved"])
        for tab in NewSearchTab.allCases {
            XCTAssertEqual(tab.titleKey, "ns.search.tab.\(tab.rawValue)")
            XCTAssertEqual(tab.id, tab.rawValue)
        }
    }

    // D151: Ist eine Wiegung zum Rückgängigmachen ausgeblendet, rechnet die Änderung mit der nächsten sichtbaren.
    func testWeightDeltaSkipsHiddenEntry() {
        let all: [Double] = [80.0, 80.4, 81.0]
        let shown: [Double] = all.enumerated().filter { $0.offset != 1 }.map(\.element)
        XCTAssertEqual(WeightLogLogic.delta(at: 0, in: shown), -1.0)
        XCTAssertNil(WeightLogLogic.delta(at: 1, in: shown))
        XCTAssertNil(WeightLogLogic.delta(at: 0, in: []))
    }

    // D152: kurz nach Mitternacht kommt zuerst das Mittagessen desselben Tages.
    func testNextMealAfterMidnightIsLunchToday() {
        let next = ReminderTimes.nextMeal(lunch: 13 * 60, dinner: 19 * 60 + 30, now: date(6, 0, 5), calendar: calendar)
        XCTAssertEqual(next, date(6, 13))
    }

    // D152: nach dem Abendessen kommt das Mittagessen des nächsten Tages.
    func testNextMealAfterDinnerIsLunchTomorrow() {
        let next = ReminderTimes.nextMeal(lunch: 13 * 60, dinner: 19 * 60 + 30, now: date(6, 21), calendar: calendar)
        XCTAssertEqual(next, date(7, 13))
    }

    // D152: zwischen Mittag und Abend kommt das Abendessen; genau zur Uhrzeit zählt schon die nächste.
    func testNextMealBetweenAndExactlyAtLunch() {
        XCTAssertEqual(ReminderTimes.nextMeal(lunch: 13 * 60, dinner: 19 * 60 + 30, now: date(6, 15), calendar: calendar),
                       date(6, 19, 30))
        XCTAssertEqual(ReminderTimes.nextMeal(lunch: 13 * 60, dinner: 19 * 60 + 30, now: date(6, 13), calendar: calendar),
                       date(6, 19, 30))
    }
}
