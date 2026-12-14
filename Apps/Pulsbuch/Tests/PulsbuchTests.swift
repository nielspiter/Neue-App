import XCTest
@testable import Pulsbuch

final class PulsbuchTests: XCTestCase {
    private var calendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = .current
        return c
    }()

    private func date(_ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    private func r(_ day: Int, _ hour: Int, _ s: Int, _ d: Int, _ p: Int = 70, tags: Set<ReadingTag> = []) -> ReadingValue {
        ReadingValue(date: date(day, hour), systolic: s, diastolic: d, pulse: p, tags: tags)
    }

    func testPlausibility() {
        XCTAssertEqual(Insights.check(systolic: 132, diastolic: 84, pulse: 68), .ok)
        XCTAssertEqual(Insights.check(systolic: nil, diastolic: 84, pulse: 68), .missing)
        XCTAssertEqual(Insights.check(systolic: 84, diastolic: 132, pulse: 68), .implausible)
        XCTAssertEqual(Insights.check(systolic: 400, diastolic: 84, pulse: 68), .implausible)
        XCTAssertEqual(Insights.check(systolic: 132, diastolic: 84, pulse: 10), .implausible)
    }

    func testAverageRounds() {
        let avg = Insights.average([r(14, 7, 130, 80, 70), r(14, 19, 133, 85, 71)])
        XCTAssertEqual(avg, Average(systolic: 132, diastolic: 83, pulse: 71, count: 2))
        XCTAssertNil(Insights.average([]))
    }

    func testDaypart() {
        XCTAssertEqual(Daypart(date: date(14, 7), calendar: calendar), .morning)
        XCTAssertEqual(Daypart(date: date(14, 13), calendar: calendar), .daytime)
        XCTAssertEqual(Daypart(date: date(14, 19), calendar: calendar), .evening)
        XCTAssertEqual(Daypart(date: date(14, 2), calendar: calendar), .night)
    }

    func testMorningEveningLast7Days() {
        let readings = [r(14, 7, 130, 80), r(13, 7, 134, 86), r(14, 19, 120, 78), r(1, 7, 180, 110)]
        let me = Insights.morningEvening(readings, days: 7, now: date(14, 22), calendar: calendar)
        XCTAssertEqual(me.morning?.text, "132/83")
        XCTAssertEqual(me.morning?.count, 2)
        XCTAssertEqual(me.evening?.text, "120/78")
    }

    func testFilterByTag() {
        let readings = [r(14, 7, 130, 80, tags: [.medication]), r(14, 19, 120, 78)]
        let only = Insights.filter(readings, period: .week, tag: .medication, now: date(14, 22), calendar: calendar)
        XCTAssertEqual(only.count, 1)
    }

    func testTargetRange() {
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        XCTAssertTrue(target.contains(r(14, 7, 132, 84)))
        XCTAssertFalse(target.contains(r(14, 7, 135, 80)))
        XCTAssertFalse(target.contains(r(14, 7, 120, 85)))
        XCTAssertEqual(Insights.shareInTarget([r(14, 7, 132, 84), r(14, 19, 141, 89)], target: target), 0.5)
        XCTAssertNil(Insights.shareInTarget([r(14, 7, 132, 84)], target: nil))
    }

    func testVeryHighIsOnlyFlag() {
        XCTAssertTrue(Insights.isVeryHigh(r(14, 7, 182, 95)))
        XCTAssertTrue(Insights.isVeryHigh(r(14, 7, 150, 121)))
        XCTAssertFalse(Insights.isVeryHigh(r(14, 7, 150, 95)))
    }

    func testTagToggleKeepsOnePerGroup() {
        var tags: Set<ReadingTag> = [.leftArm, .sitting]
        tags = ReadingTag.toggle(.rightArm, in: tags)
        XCTAssertEqual(tags, [.rightArm, .sitting])
        tags = ReadingTag.toggle(.medication, in: tags)
        XCTAssertTrue(tags.contains(.medication))
        XCTAssertEqual(ReadingTag.decode(ReadingTag.encode(tags)), tags)
    }

    func testCSV() {
        let csv = Insights.csv([r(14, 7, 132, 84, 68)], calendar: calendar)
        let lines = csv.split(separator: "\n")
        XCTAssertEqual(lines.count, 2)
        XCTAssertTrue(lines[1].hasPrefix("2026-12-14;07:00;132;84;68;"))
    }

    func testPulsePressureAndMAP() {
        let v = r(14, 7, 132, 84)
        XCTAssertEqual(v.pulsePressure, 48)
        XCTAssertEqual(v.meanArterialPressure, 100, accuracy: 0.01)
    }

    @MainActor
    func testAutoAdvance() {
        XCTAssertFalse(EntryView.isComplete("13", field: .systolic))
        XCTAssertTrue(EntryView.isComplete("132", field: .systolic))
        XCTAssertTrue(EntryView.isComplete("95", field: .systolic))
        XCTAssertFalse(EntryView.isComplete("29", field: .systolic))
        XCTAssertTrue(EntryView.isComplete("84", field: .diastolic))
        XCTAssertFalse(EntryView.isComplete("12", field: .diastolic))
    }

    func testReminderNext() {
        let plan = ReminderPlan()
        let next = plan.next(after: date(14, 12), calendar: calendar)
        XCTAssertEqual(next?.daypart, .evening)
        XCTAssertNil(ReminderPlan(morningOn: false, eveningOn: false).next(after: date(14, 12), calendar: calendar))
    }
}
