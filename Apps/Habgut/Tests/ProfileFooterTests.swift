import XCTest
@testable import Habgut

/// Paket HG-0007: Der Satz zur jährlichen Erinnerung steht in der Profil-Fußzeile genau einmal.
final class ProfileFooterTests: XCTestCase {
    private func count(of needle: String, in text: String) -> Int {
        text.components(separatedBy: needle).count - 1
    }

    func testReminderSentenceOnceInBothCases() {
        let reminder = T("profile.yearly.footer")
        XCTAssertFalse(reminder.isEmpty)
        for available in [true, false] {
            let text = ProfileFooter.text(lockAvailable: available)
            XCTAssertEqual(count(of: reminder, in: text), 1, "Fall lockAvailable=\(available)")
        }
    }

    func testLockTextsDoNotMentionReminder() {
        let reminder = T("profile.yearly.footer")
        XCTAssertEqual(count(of: reminder, in: T("profile.lock.unavailable")), 0)
        XCTAssertEqual(count(of: reminder, in: T("profile.safety.footer")), 0)
    }
}
