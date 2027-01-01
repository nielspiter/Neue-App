import XCTest
import UserNotifications
@testable import Zeilenweise

final class OpenAppRemindersTests: XCTestCase {
    /// Auch bei offener App kommt die Erinnerung vor dem Ende der Probezeit an.
    func testReminderShowsWhileTheAppIsOpen() {
        OpenAppReminders.start()
        XCTAssertTrue(UNUserNotificationCenter.current().delegate === OpenAppReminders.shared)
        XCTAssertTrue(OpenAppReminders.options(id: "core.trial").contains(.banner))
    }
}
