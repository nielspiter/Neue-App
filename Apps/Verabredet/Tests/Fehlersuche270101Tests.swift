import UserNotifications
import XCTest
@testable import Verabredet

/// Fehlersuche 1.1.2027.
@MainActor
final class Fehlersuche270101Tests: XCTestCase {
    /// Die Rückmelde-Erinnerung kommt auch, während die App offen ist.
    func testReminderShowsWhileTheAppIsOpen() {
        XCTAssertTrue(UNUserNotificationCenter.current().delegate is OpenAppReminders)
    }

    /// „09.30 - 11.00“ galt als Rufnummer, und der Plan ließ sich nicht veröffentlichen.
    func testTimeRangeWithDotsIsNoPhoneNumber() {
        for text in ["Brunch 09.30 - 11.00 Uhr", "Frühstück von 08.30-10.00", "Kaffee, 9.00-10.30."] {
            XCTAssertNil(TextGuard.problem(in: text), text)
        }
        for text in ["06.76.12.34.56", "0664 12.34-12.34", "+43 01.23-12.34", "01.23-12.34 567"] {
            XCTAssertEqual(TextGuard.problem(in: text), .contact, text)
        }
    }
}
