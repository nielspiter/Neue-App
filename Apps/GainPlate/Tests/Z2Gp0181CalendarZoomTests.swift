import XCTest
@testable import GainPlate

/// GP-0181 (GainPlate · Masterplan Nr. 1, E11): Kalender Woche ↔ Monat ↔ Jahr auf „Heute“. Fester Zeitpunkt und feste
/// Zeitzone; Stufe 2 nur über `SurfaceStyle.isStage2` (D237).
final class Z2Gp0181CalendarZoomTests: XCTestCase {
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Vienna")!
        c.locale = Locale(identifier: "de_DE")
        return Z2CalendarZoom.calendar(c)
    }
    /// Mittwoch, 13.01.2027, 12:00 Wien.
    private var today: Date { cal.date(from: DateComponents(year: 2027, month: 1, day: 13, hour: 12))! }
    private func day(_ y: Int, _ m: Int, _ d: Int) -> Date { cal.date(from: DateComponents(year: y, month: m, day: d))! }

    private func defaults(stage2: Bool, newSurface: Bool = true) -> UserDefaults {
        let d = UserDefaults(suiteName: "z2gp0181-" + UUID().uuidString)!
        d.set(newSurface, forKey: NewSurface.defaultsKey)
        d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey)
        return d
    }

    func testOnlyStage2OfNewSurface() {
        XCTAssertTrue(Z2CalendarZoom.isOn(defaults: defaults(stage2: true)))
        XCTAssertFalse(Z2CalendarZoom.isOn(defaults: defaults(stage2: false)))
        XCTAssertFalse(Z2CalendarZoom.isOn(defaults: defaults(stage2: true, newSurface: false)))
    }

    func testMondayFirst() {
        XCTAssertEqual(cal.firstWeekday, 2)
    }

    func testShiftWeekKeepsWeekdayAndNeverPassesToday() {
        XCTAssertEqual(Z2CalendarZoom.shiftWeek(day(2027, 1, 6), by: -1, today: today, calendar: cal), day(2026, 12, 30))
        XCTAssertEqual(Z2CalendarZoom.shiftWeek(day(2026, 12, 30), by: 1, today: today, calendar: cal), day(2027, 1, 6))
        // Vorwärts über heute hinaus landet auf heute.
        XCTAssertEqual(Z2CalendarZoom.shiftWeek(day(2027, 1, 10), by: 1, today: today, calendar: cal), day(2027, 1, 13))
    }

    func testShiftMonthAndYearClampToToday() {
        XCTAssertEqual(Z2CalendarZoom.shiftMonth(day(2027, 1, 13), by: -1, today: today, calendar: cal), day(2026, 12, 1))
        XCTAssertEqual(Z2CalendarZoom.shiftMonth(day(2027, 1, 13), by: 1, today: today, calendar: cal), day(2027, 1, 1))
        XCTAssertEqual(Z2CalendarZoom.shiftYear(day(2027, 1, 13), by: -1, today: today, calendar: cal), day(2026, 1, 1))
        XCTAssertEqual(Z2CalendarZoom.shiftYear(day(2026, 5, 1), by: 3, today: today, calendar: cal), day(2027, 1, 1))
    }

    func testCanGoForwardOnlyBeforeCurrentPeriod() {
        XCTAssertFalse(Z2CalendarZoom.canGoForward(today, zoom: .week, today: today, calendar: cal))
        XCTAssertFalse(Z2CalendarZoom.canGoForward(day(2027, 1, 11), zoom: .week, today: today, calendar: cal))
        XCTAssertTrue(Z2CalendarZoom.canGoForward(day(2027, 1, 4), zoom: .week, today: today, calendar: cal))
        XCTAssertTrue(Z2CalendarZoom.canGoForward(day(2027, 1, 3), zoom: .week, today: today, calendar: cal))
        XCTAssertTrue(Z2CalendarZoom.canGoForward(day(2026, 12, 31), zoom: .month, today: today, calendar: cal))
        XCTAssertFalse(Z2CalendarZoom.canGoForward(day(2027, 1, 2), zoom: .month, today: today, calendar: cal))
        XCTAssertTrue(Z2CalendarZoom.canGoForward(day(2026, 6, 1), zoom: .year, today: today, calendar: cal))
        XCTAssertFalse(Z2CalendarZoom.canGoForward(day(2027, 3, 1), zoom: .year, today: today, calendar: cal))
    }

    func testYearHasTwelveMonthsInOrder() {
        let months = Z2CalendarZoom.months(ofYear: day(2027, 6, 15), calendar: cal)
        XCTAssertEqual(months.count, 12)
        XCTAssertEqual(months.first, day(2027, 1, 1))
        XCTAssertEqual(months.last, day(2027, 12, 1))
    }

    func testFutureDaysNotSelectable() {
        XCTAssertTrue(Z2CalendarZoom.isSelectable(day(2027, 1, 13), today: today, calendar: cal))
        XCTAssertTrue(Z2CalendarZoom.isSelectable(day(2026, 3, 1), today: today, calendar: cal))
        XCTAssertFalse(Z2CalendarZoom.isSelectable(day(2027, 1, 14), today: today, calendar: cal))
    }

    func testSwipeDirection() {
        XCTAssertEqual(Z2CalendarZoom.swipeWeeks(translation: 80), -1)
        XCTAssertEqual(Z2CalendarZoom.swipeWeeks(translation: -80), 1)
        XCTAssertEqual(Z2CalendarZoom.swipeWeeks(translation: 10), 0)
    }

    func testTextsInBothLanguages() throws {
        for lang in ["de", "en"] {
            let bundle = Bundle(for: PlanStore.self)
            let path = try XCTUnwrap(bundle.path(forResource: lang, ofType: "lproj"))
            let table = try XCTUnwrap(Bundle(path: path))
            for key in Z2CalendarZoom.keys {
                XCTAssertNotEqual(table.localizedString(forKey: key, value: "__fehlt__", table: nil), "__fehlt__", "\(key) \(lang)")
            }
        }
    }
}
