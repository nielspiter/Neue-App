import UserNotifications
import XCTest
@testable import Entdeckerfuchs

/// Fehlersuche 1.1.2027.
@MainActor
final class Fehlersuche270101Tests: XCTestCase {
    /// Die zugesagte Erinnerung vor der ersten Abbuchung kommt auch bei offener App. Der Samstags-Tipp stört kein spielendes Kind.
    func testTrialReminderShowsWhileTheAppIsOpen() {
        XCTAssertTrue(UNUserNotificationCenter.current().delegate is OpenAppReminders)
        XCTAssertEqual(OpenAppReminders.options(for: TrialReminder.id), [.banner, .list, .sound])
        XCTAssertEqual(OpenAppReminders.options(for: WeekendReminder.id), [.list])
    }
}
