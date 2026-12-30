import XCTest
@testable import Restitu

/// Fehlersuche 30.12.2026: gregorianische Daten, fremde Ziffern, Eingabe über den Reiterwechsel hinweg.
@MainActor
final class GrundfehlerTests: XCTestCase {
    func testDatesStayGregorianOnAnIslamicCalendarDevice() {
        let day = Calendar(identifier: .gregorian).date(from: DateComponents(year: 2027, month: 1, day: 7, hour: 12))!
        let text = day.text(.dateTime.day().month(.wide).year(), device: Calendar(identifier: .islamicUmmAlQura))
        XCTAssertTrue(text.contains("2027"), text)
    }

    func testArabicDigitsDoNotTurnAPriceIntoZero() {
        let de = Locale(identifier: "de")
        XCTAssertEqual(AmountField.parse("٨٩٫٩٠", locale: de), 89.9, accuracy: 0.001)
        XCTAssertEqual(AmountField.parse("۸۹,۹۰ €", locale: de), 89.9, accuracy: 0.001)
        XCTAssertEqual(DurationField.total(hours: "٣", minutes: "٤٠"), 220)
    }

    func testTheCheckKeepsItsInputPerModeOfTransport() {
        let nav = AppNav()
        nav.check.from = "FRA"; nav.check.to = "LIS"
        nav.tab = .files
        nav.tab = .check
        XCTAssertEqual(nav.check.from, "FRA")
        nav.selectCheckMode(.rail)
        XCTAssertEqual(nav.check.mode, .rail)
        XCTAssertEqual(nav.check.from, "", "Ein Flughafen darf nicht in die Zugfahrt wandern")
        nav.selectCheckMode(.flight)
        XCTAssertEqual(nav.check.to, "LIS")
    }
}
