import XCTest
@testable import Verabredet

/// Überschrift mit Tag und Uhrzeit, Restzeit und der Block zur Sicherheit am Tag des Treffens.
final class TreffenTagTests: XCTestCase {
    private var calendar: Calendar {
        var cal = Calendar(identifier: .gregorian)
        cal.firstWeekday = 2
        cal.timeZone = TimeZone(identifier: "Europe/Vienna")!
        return cal
    }

    private func date(_ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: 2027, month: 1, day: day, hour: hour, minute: minute))!
    }

    /// Samstag, 30. Januar 2027, 11:00 in Wien.
    private func meeting(_ status: MeetingStatus = .agreed) -> Meeting {
        Meeting(id: UUID(), planID: UUID(), partnerID: SampleContent.mara, start: date(30, 11), status: status, cancelledAt: nil,
                extensionByMe: false, extensionByPartner: false, messages: [])
    }

    func testTheTitleNamesDayAndTime() {
        let m = meeting()
        let local = m.start.at(calendar)
        let before = MeetingText.titleWithTime(m, name: "Mara", now: date(28, 9, 41), calendar: calendar)
        XCTAssertTrue(before.contains(local.weekdayStart + " 11:00"), before)
        XCTAssertTrue(before.contains("\u{00A0}Mara"), before)

        let today = MeetingText.titleWithTime(m, name: "Mara", now: date(30, 9, 41), calendar: calendar)
        XCTAssertFalse(today.contains(local.weekdayStart), today)
        XCTAssertTrue(today.lowercased().hasPrefix(local.relativeDay(to: date(30, 9, 41)).lowercased() + " 11:00"), today)

        // Danach ist der Wochentag nicht mehr eindeutig: Dann steht das Datum da.
        let past = MeetingText.titleWithTime(m, name: "Mara", now: date(31, 9), calendar: calendar)
        XCTAssertTrue(past.contains(local.dayMonth + " 11:00"), past)
    }

    func testTheDayCountsInTheCityOfTheMeeting() {
        XCTAssertFalse(MeetingText.isMeetingDay(meeting(), now: date(29, 23, 59), calendar: calendar))
        XCTAssertTrue(MeetingText.isMeetingDay(meeting(), now: date(30, 0, 1), calendar: calendar))
        // Während des Treffens bleibt der Block oben, nach der Rückfrage nicht mehr.
        XCTAssertTrue(MeetingText.isMeetingDay(meeting(), now: date(30, 12), calendar: calendar))
        XCTAssertFalse(MeetingText.isMeetingDay(meeting(), now: date(30, 13, 1), calendar: calendar))
        XCTAssertFalse(MeetingText.isMeetingDay(meeting(.cancelled), now: date(30, 9), calendar: calendar))
    }

    func testTheRemainingTimeIsRoundedUpAndEndsAtTheStart() {
        let start = date(30, 11)
        XCTAssertEqual(MeetingText.remaining(until: start, now: date(30, 9, 41)), T("meeting.left", T("duration.hours", 1) + " " + T("duration.minutes", 19)))
        XCTAssertEqual(MeetingText.remaining(until: start, now: date(30, 9)), T("meeting.left", T("duration.hours", 2)))
        XCTAssertEqual(MeetingText.remaining(until: start, now: start.addingTimeInterval(-10)), T("meeting.left", T("duration.minutes", 1)))
        XCTAssertNil(MeetingText.remaining(until: start, now: start))
    }

    /// Woche: Tag, Uhrzeit und Vorschlag gehören zusammen.
    func testTheWeekNamesTheTimeWithTheDay() {
        let evening = date(28, 19, 30)
        let today = PlanText.dayTime(evening, now: date(28, 9, 41), calendar: calendar)
        XCTAssertTrue(today.hasSuffix(" 19:30"), today)
        XCTAssertEqual(String(today.prefix(1)), today.prefix(1).uppercased())
        XCTAssertEqual(PlanText.dayTime(date(29, 18), now: date(28, 9), calendar: calendar), date(29, 18).at(calendar).weekdayStart + " 18:00")
    }
}
