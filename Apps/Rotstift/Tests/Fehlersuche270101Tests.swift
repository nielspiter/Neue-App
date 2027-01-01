import UserNotifications
import XCTest
@testable import Rotstift

/// Fehlersuche 1.1.2027.
@MainActor
final class Fehlersuche270101Tests: XCTestCase {
    /// Die Erinnerung zum Wiederholen kommt auch, während die App offen ist.
    func testReminderShowsWhileTheAppIsOpen() {
        XCTAssertTrue(UNUserNotificationCenter.current().delegate is OpenAppReminders)
    }

    /// Am siebten Tag vormittags wiederholt: Um 17 Uhr kommt keine Aufforderung mehr.
    func testRepeatedWorkIsNotRemindedAgain() throws {
        let analysis = try JSONDecoder().decode(CorrectionAnalysis.self, from: Data(#"{"is_schoolwork": true}"#.utf8))
        let work = Correction(analysis: analysis, photo: nil, learner: .hare)
        var cancelled: [String] = []
        FollowUp.dropRepeatReminder(for: work) { cancelled += $0 }
        XCTAssertEqual(cancelled, [])
        work.repeatedAt = .now
        FollowUp.dropRepeatReminder(for: work) { cancelled += $0 }
        XCTAssertEqual(cancelled, [FollowUp.repeatReminderID(for: work)])
    }

    /// 1. Januar, 0:30 Uhr in Berlin: Der Dateiname nannte den 31. Dezember.
    func testFileNameUsesTheLocalDay() throws {
        let berlin = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = berlin
        let date = try XCTUnwrap(calendar.date(from: DateComponents(year: 2027, month: 1, day: 1, hour: 0, minute: 30)))
        XCTAssertEqual(CorrectionSheet.fileDay(date, timeZone: berlin), "2027-01-01")
    }
}
