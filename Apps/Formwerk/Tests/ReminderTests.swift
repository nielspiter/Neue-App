import UserNotifications
import XCTest
import PhotoCore
@testable import Formwerk

/// Erinnerung an ein fälliges Foto: pünktlich um 9 Uhr und je Termin genau einmal, auch wenn die App täglich geöffnet wird (N11).
final class ReminderTests: XCTestCase {
    private let calendar = Calendar.current
    private var plan: BodyPlan { BodyPlan.make(from: OnboardingAnswers(values: ["sex": "male", "rhythm": "2"]), now: day(0)) }

    private func day(_ number: Int, hour: Int = 0) -> Date {
        let start = calendar.date(from: DateComponents(year: 2027, month: 5, day: 3)) ?? .distantPast
        let day = calendar.date(byAdding: .day, value: number, to: start) ?? start
        return calendar.date(bySettingHour: hour, minute: 0, second: 0, of: day) ?? day
    }

    /// Öffnet die App an jedem Tag zur selben Stunde und sammelt, wann iOS eine Mitteilung zeigt.
    private func delivered(opening hour: Int, from first: Int, to end: Int, last: Date) -> [Date] {
        var planned: CheckInReminder.Planned?
        var shown: [Date] = []
        for number in first...end {
            let now = day(number, hour: hour)
            // Was vor diesem Start fällig war, hat iOS schon gezeigt.
            if let at = planned?.at, at <= now, shown.last != at { shown.append(at) }
            if let next = CheckInReminder.next(plan: plan, last: last, planned: planned, now: now) { planned = next }
        }
        return shown
    }

    func testOverduePhotoIsRemindedAtTheNextNineOClock() {
        let last = day(-60)
        XCTAssertEqual(CheckInReminder.date(plan: plan, last: last, now: day(0, hour: 8)), day(0, hour: 9))
        XCTAssertEqual(CheckInReminder.date(plan: plan, last: last, now: day(0, hour: 10)), day(1, hour: 9))
    }

    func testDailyStartsNeitherDelayNorRepeatIt() {
        // Überfällig, die App wird jeden Tag geöffnet: genau eine Mitteilung.
        XCTAssertEqual(delivered(opening: 8, from: 0, to: 20, last: day(-60)), [day(0, hour: 9)])
        XCTAssertEqual(delivered(opening: 10, from: 0, to: 20, last: day(-60)), [day(1, hour: 9)])
        // Noch nicht fällig: am Termin um 9 Uhr, danach keine zweite.
        XCTAssertEqual(delivered(opening: 8, from: 1, to: 30, last: day(0, hour: 18)), [day(14, hour: 9)])
        XCTAssertEqual(delivered(opening: 10, from: 1, to: 30, last: day(0, hour: 18)), [day(14, hour: 9)])
    }

    /// Ohne eigenen Delegaten zeigt iOS bei offener App nichts, und eine zweite Erinnerung gibt es nicht.
    func testRemindersShowWhileTheAppIsOpen() {
        XCTAssertTrue(UNUserNotificationCenter.current().delegate is OpenAppReminders)
    }

    func testANewPhotoStartsANewReminder() {
        let old = CheckInReminder.Planned(due: calendar.startOfDay(for: day(14)), at: day(14, hour: 9))
        XCTAssertNil(CheckInReminder.next(plan: plan, last: day(0), planned: old, now: day(16)))
        XCTAssertEqual(CheckInReminder.next(plan: plan, last: day(15), planned: old, now: day(16))?.at, day(29, hour: 9))
    }
}
