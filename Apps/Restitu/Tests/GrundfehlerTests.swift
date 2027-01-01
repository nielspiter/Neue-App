import XCTest
import UserNotifications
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

    func testUndoingAPaymentReturnsToTheRejectionAfterConciliation() {
        let start = Calendar.current.date(from: DateComponents(year: 2027, month: 1, day: 4, hour: 12))!
        func day(_ n: Int) -> Date { Calendar.current.date(byAdding: .day, value: n, to: start)! }
        let c = CaseFile(kind: .flight, counterparty: "Lufthansa")
        c.markSent(day(0)); c.markReminded(day(31)); c.markConciliation(day(62)); c.markRejected(day(120))
        c.markPaid(amount: 400, day(121))
        c.stepBack()
        XCTAssertEqual(c.stage, .rejected)
        c.stepBack()
        XCTAssertEqual(c.stage, .conciliation)
        // Kam die Absage vor der Schlichtung, geht es wie bisher zur Schlichtung zurück.
        let early = CaseFile(kind: .flight, counterparty: "Lufthansa")
        early.markSent(day(0)); early.markRejected(day(10)); early.markConciliation(day(12)); early.markPaid(amount: 400, day(90))
        early.stepBack()
        XCTAssertEqual(early.stage, .conciliation)
    }

    func testRemindersShowWhileTheAppIsOpen() {
        XCTAssertTrue(UNUserNotificationCenter.current().delegate === OpenAppReminders.shared)
    }
}
