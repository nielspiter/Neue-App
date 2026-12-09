import XCTest
@testable import GainPlate

/// GP-0298 (Rückmeldung Niels 9.12., Teil 1): Kopf auf „Heute“ mit Wortmarke und Kalender-Symbol, Wochenleiste zuerst.
/// Das Symbol klappt Woche ↔ Monat; das Jahr (abschaltbar) erreicht man über die Überschrift des Monats.
final class Z2Gp0298TodayHeadTests: XCTestCase {

    private func defaults() -> UserDefaults {
        let suite = "gp298-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        d.removePersistentDomain(forName: suite)
        return d
    }

    func testSymbolTogglesWeekAndMonthOnly() {
        XCTAssertEqual(Z2CalendarZoom.toggled(.week), .month)
        XCTAssertEqual(Z2CalendarZoom.toggled(.month), .week)
        XCTAssertEqual(Z2CalendarZoom.toggled(.year), .week, "vom Jahr wieder zu")
    }

    func testHeaderTapOpensYearOnlyWhenSwitchedOn() {
        XCTAssertEqual(Z2CalendarZoom.headerTapped(.month, yearOn: true), .year)
        XCTAssertEqual(Z2CalendarZoom.headerTapped(.month, yearOn: false), .month)
        XCTAssertEqual(Z2CalendarZoom.headerTapped(.year, yearOn: true), .month)
        XCTAssertEqual(Z2CalendarZoom.headerTapped(.week, yearOn: true), .week)
    }

    func testYearSwitchDefaultsOnAndCanBeTurnedOff() {
        let d = defaults()
        XCTAssertFalse(Z2CalendarZoom.yearOn(defaults: d), "ab Werk aus")
        d.set(true, forKey: Z2CalendarZoom.yearKey)
        XCTAssertTrue(Z2CalendarZoom.yearOn(defaults: d))
    }

    func testTextsExist() {
        for key in ["gp298.calendar.hint", "gp298.dayLine.today", "gp298.header.hint"] {
            XCTAssertNotEqual(T(key), key, key)
        }
    }
}
