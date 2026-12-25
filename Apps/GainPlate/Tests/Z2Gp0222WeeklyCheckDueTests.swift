import XCTest
@testable import GainPlate

/// GP-0222 (Prüfung Robustheit 8.12., Befund 1): „Nächster Abgleich: heute“ und die Freigabe der Abgleich-Karte folgen
/// derselben Kalenderregel, auch ohne festen Wochentag (Werkseinstellung) und über die Zeitumstellung.
final class Z2Gp0222WeeklyCheckDueTests: XCTestCase {
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return c
    }
    private func date(_ y: Int, _ m: Int, _ d: Int, _ h: Int) -> Date {
        cal.date(from: DateComponents(year: y, month: m, day: d, hour: h))!
    }

    func testDueWhenShownAsTodayWithoutFixedWeekday() {
        let handled = date(2026, 12, 7, 21).timeIntervalSince1970
        let morning = date(2026, 12, 14, 8)
        let s = WeeklyCheckSettings()
        XCTAssertNil(s.weekday)
        XCTAssertEqual(s.daysUntilDue(lastHandled: handled, now: morning, calendar: cal), 0)
        XCTAssertTrue(s.isDue(lastHandled: handled, now: morning, calendar: cal), "angezeigt „heute“, also fällig")
        XCTAssertFalse(s.isDue(lastHandled: handled, now: date(2026, 12, 13, 23), calendar: cal), "Tag davor noch nicht")
    }

    func testAcrossDaylightSavingChange() {
        // Letzte Erledigung Sonntag 22.3.2026 20:00, Umstellung auf Sommerzeit am 29.3.2026.
        let handled = date(2026, 3, 22, 20).timeIntervalSince1970
        let s = WeeklyCheckSettings()
        XCTAssertTrue(s.isDue(lastHandled: handled, now: date(2026, 3, 29, 0).addingTimeInterval(60), calendar: cal))
        XCTAssertFalse(s.isDue(lastHandled: handled, now: date(2026, 3, 28, 23), calendar: cal))
    }

    func testNeverHandledIsDueAndDisplayAgrees() {
        let s = WeeklyCheckSettings()
        XCTAssertTrue(s.isDue(lastHandled: 0, now: date(2026, 12, 8, 12), calendar: cal))
        XCTAssertEqual(s.daysUntilDue(lastHandled: 0, now: date(2026, 12, 8, 12), calendar: cal), 0)
    }

    func testDisplayAndReleaseAgreeOverAWeek() {
        let handled = date(2026, 12, 7, 18).timeIntervalSince1970
        let s = WeeklyCheckSettings()
        for offsetHours in stride(from: 0, through: 8 * 24, by: 3) {
            let now = date(2026, 12, 7, 18).addingTimeInterval(Double(offsetHours) * 3600)
            let shownToday = s.daysUntilDue(lastHandled: handled, now: now, calendar: cal) == 0
            XCTAssertEqual(s.isDue(lastHandled: handled, now: now, calendar: cal), shownToday, "\(now)")
        }
    }
}
