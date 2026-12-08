import XCTest
@testable import Wiederwert

/// DA-Z2-0017: Geld-Ziel wirklich je Monat. Fester Zeitpunkt und feste Zeitzone (Europe/Berlin), nie `Date()`.
final class DAZ20017MonthGoalTests: XCTestCase {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return calendar
    }

    private func day(_ month: Int, _ day: Int, hour: Int = 12) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: hour))!
    }

    func testNurLaufenderMonatZaehlt() {
        let entries: [Selling.SaleEntry] = [
            (true, day(12, 3), 40, 0),
            (true, day(11, 28), 100, 0),  // Vormonat zählt nicht
            (false, day(12, 4), 25, 0),   // nicht verkauft
            (true, nil, 15, 0),           // ohne Datum: keinem Monat zuzuordnen
        ]
        XCTAssertEqual(MonthEarnings.earned(entries: entries, now: day(12, 7), calendar: calendar), 40)
    }

    func testMonatswechselInBerlin() {
        // 30.11. 23:30 Berlin verkauft; am 1.12. 00:30 Berlin zählt er nicht mehr (in UTC wäre noch der 30.11.).
        let entries: [Selling.SaleEntry] = [(true, day(11, 30, hour: 23), 60, 0)]
        XCTAssertEqual(MonthEarnings.earned(entries: entries, now: day(11, 30, hour: 23), calendar: calendar), 60)
        XCTAssertEqual(MonthEarnings.earned(entries: entries, now: day(12, 1, hour: 0), calendar: calendar), 0)
    }

    func testFortschrittUndKeinZiel() {
        XCTAssertEqual(MonthEarnings.progress(earned: 50, goal: 100), 0.5)
        XCTAssertEqual(MonthEarnings.progress(earned: 300, goal: 100), 1)
        XCTAssertEqual(MonthEarnings.progress(earned: 50, goal: 0), 0, "kein Ziel: kein Fortschritt, kein Absturz")
    }

    func testTexteZweisprachig() throws {
        for lang in ["de", "en"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"), lang)
            let bundle = try XCTUnwrap(Bundle(path: path), lang)
            for key in ["earn.earned.month", "earn.goal.month.left", "earn.goal.month.done"] {
                XCTAssertNotEqual(bundle.localizedString(forKey: key, value: "__fehlt__", table: nil), "__fehlt__", "\(key) \(lang)")
            }
        }
    }
}
