import XCTest
@testable import GainPlate

/// Durchklick des Inhabers am 4.12.2026: Tagebuch-Tag, zuletzt benutzter Eintragen-Weg, Wasser ohne „ca.“.
final class OwnerClickthroughFixTests: XCTestCase {
    private var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .current
        return c
    }

    private func date(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 12) -> Date {
        calendar.date(from: DateComponents(year: y, month: m, day: d, hour: h)) ?? .distantPast
    }

    func testDiaryJumpsToTodayOnlyWhenTheDayChanged() {
        XCTAssertTrue(DiaryDayRollover.shouldJump(openedToday: date(2026, 11, 27), now: date(2026, 12, 4), calendar: calendar))
        XCTAssertTrue(DiaryDayRollover.shouldJump(openedToday: date(2026, 12, 3, 23), now: date(2026, 12, 4, 0), calendar: calendar))
        XCTAssertFalse(DiaryDayRollover.shouldJump(openedToday: date(2026, 12, 4, 0), now: date(2026, 12, 4, 20), calendar: calendar))
    }

    func testPlusOpensOnLastUsedWay() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "gain.test.lasttab"))
        defaults.removePersistentDomain(forName: "gain.test.lasttab")
        XCTAssertNil(LogTab.lastUsed(defaults))
        LogTab.remember(.ai, defaults)
        XCTAssertEqual(LogTab.lastUsed(defaults), .ai)
        LogTab.remember(.library, defaults)
        XCTAssertEqual(LogTab.lastUsed(defaults), .library)
        defaults.removePersistentDomain(forName: "gain.test.lasttab")
    }

    func testWaterAmountHasNoApproximation() {
        for lang in ["de", "en"] {
            let path = Bundle(for: PlanStore.self).path(forResource: lang, ofType: "lproj") ?? ""
            let text = Bundle(path: path)?.localizedString(forKey: "alltag.water.ml", value: nil, table: nil) ?? ""
            XCTAssertEqual(text, "%d ml", lang)
        }
    }

    func testEmptySearchMessageNamesTheQuery() {
        XCTAssertTrue(T("food.empty.query", "Rotkoh").contains("Rotkoh"))
    }
}
