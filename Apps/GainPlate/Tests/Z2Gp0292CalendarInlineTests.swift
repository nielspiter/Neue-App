import XCTest
@testable import GainPlate

/// GP-0292 (Soll-Video 9.12.2026, Paket 2): Kalender klappt auf „Heute“ an Ort und Stelle auf, Woche → Monat → Jahr →
/// wieder zu. Kein eigenes Fenster mehr; der Kalender ist derselbe (`Z2CalendarPanel`), Regeln aus `Z2CalendarZoom`.
final class Z2Gp0292CalendarInlineTests: XCTestCase {

    func testButtonCyclesWeekMonthYearAndBack() {
        XCTAssertEqual(Z2CalendarZoom.nextInline(.week), .month)
        XCTAssertEqual(Z2CalendarZoom.nextInline(.month), .year)
        XCTAssertEqual(Z2CalendarZoom.nextInline(.year), .week)
    }

    func testOnlyMonthAndYearAreExpanded() {
        XCTAssertFalse(Z2CalendarZoom.isExpanded(.week))
        XCTAssertTrue(Z2CalendarZoom.isExpanded(.month))
        XCTAssertTrue(Z2CalendarZoom.isExpanded(.year))
    }

    func testYearViewCountsDaysWithEntries() {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Europe/Berlin")!
        let march = cal.date(from: DateComponents(year: 2026, month: 3, day: 1))!
        let dates = [
            cal.date(from: DateComponents(year: 2026, month: 3, day: 2, hour: 8))!,
            cal.date(from: DateComponents(year: 2026, month: 3, day: 2, hour: 19))!,
            cal.date(from: DateComponents(year: 2026, month: 3, day: 9, hour: 12))!,
            cal.date(from: DateComponents(year: 2026, month: 4, day: 1, hour: 12))!,
        ]
        // Zwei Einträge am selben Tag zählen als ein Tag; April zählt im März nicht.
        XCTAssertEqual(Z2MonthDots.daysWithEntries(dates: dates, month: march, calendar: cal).count, 2)
    }

    func testNewTextsExistInBothLanguages() {
        for key in ["gp292.year.days", "gp292.expand", "gp292.expand.hint", "gp292.collapse"] {
            XCTAssertNotEqual(T(key), key, key)
        }
    }
}
