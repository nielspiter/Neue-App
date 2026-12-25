import XCTest
@testable import SchlafTagebuch

final class SchlafTagebuchTests: XCTestCase {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return calendar
    }

    private func date(_ day: Int, _ hour: Int, _ minute: Int) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    func testSleepDurationSubtractsLatencyAndNeverNegative() {
        let bed = date(13, 23, 10), wake = date(14, 6, 52)
        XCTAssertEqual(SleepMath.sleepDuration(bed: bed, wake: wake), 462 * 60)
        XCTAssertEqual(SleepMath.sleepDuration(bed: bed, wake: wake, latencyMinutes: 22), 440 * 60)
        XCTAssertEqual(SleepMath.sleepDuration(bed: wake, wake: bed), 0)
    }

    func testMinutesAfterEveningWrapsMidnight() {
        XCTAssertEqual(SleepMath.minutesAfterEvening(date(13, 23, 30), calendar: calendar), 330)
        XCTAssertEqual(SleepMath.minutesAfterEvening(date(14, 0, 30), calendar: calendar), 390)
        XCTAssertEqual(SleepMath.clockText(eveningMinutes: 390), "00:30")
        XCTAssertEqual(SleepMath.clockText(eveningMinutes: 327), "23:27")
    }

    func testBedtimeRegularity() {
        let nights = [date(10, 23, 0), date(11, 23, 30), date(13, 0, 0)].map { NightFacts(bedtime: $0, wakeTime: nil, feeling: 3) }
        let result = SleepMath.bedtimeRegularity(nights, calendar: calendar)
        XCTAssertEqual(result?.eveningMinutes, 330)
        XCTAssertEqual(result?.spread, 24)
    }

    func testNoteComparisonNeedsTwoNightsEach() {
        func night(_ feeling: Int, _ notes: Set<EveningNote>) -> NightFacts {
            NightFacts(bedtime: date(10, 23, 0), wakeTime: date(11, 7, 0), feeling: feeling, notes: notes)
        }
        let few = [night(2, [.coffee]), night(4, []), night(4, [])]
        XCTAssertNil(SleepMath.compare(few, note: .coffee))
        let enough = few + [night(3, [.coffee])]
        let result = SleepMath.compare(enough, note: .coffee)
        XCTAssertEqual(result?.withNote, 2.5)
        XCTAssertEqual(result?.withoutNote, 4)
        XCTAssertEqual(result?.nightsWith, 2)
        XCTAssertEqual(SleepMath.comparisons(enough).first?.note, .coffee)
    }

    func testAverageFeelingIgnoresOpenEntries() {
        let nights = [3, 0, 5].map { NightFacts(bedtime: date(10, 23, 0), wakeTime: nil, feeling: $0) }
        XCTAssertEqual(SleepMath.averageFeeling(nights), 4)
    }

    func testStreakCountsBackFromToday() {
        let wakes = [date(14, 7, 0), date(13, 7, 0), date(12, 7, 0), date(10, 7, 0)]
        XCTAssertEqual(SleepMath.streak(wakes, today: date(14, 20, 0), calendar: calendar), 3)
        XCTAssertEqual(SleepMath.streak(wakes, today: date(15, 6, 0), calendar: calendar), 3)
        XCTAssertEqual(SleepMath.streak([], today: date(15, 6, 0), calendar: calendar), 0)
    }

    func testNextAlarmIsTomorrowWhenTimePassed() {
        let evening = date(13, 22, 0)
        XCTAssertEqual(AlarmPlan.nextAlarm(hour: 7, minute: 0, after: evening, calendar: calendar), date(14, 7, 0))
        XCTAssertEqual(AlarmPlan.nextAlarm(hour: 23, minute: 30, after: evening, calendar: calendar), date(13, 23, 30))
    }

    func testVolumeRampsInsideWindow() {
        let alarm = date(14, 7, 0)
        XCTAssertEqual(AlarmPlan.volume(at: date(14, 6, 30), alarm: alarm, windowMinutes: 20), 0)
        XCTAssertEqual(AlarmPlan.volume(at: date(14, 6, 40), alarm: alarm, windowMinutes: 20), 0.05, accuracy: 0.001)
        XCTAssertEqual(AlarmPlan.volume(at: date(14, 6, 50), alarm: alarm, windowMinutes: 20), 0.525, accuracy: 0.001)
        XCTAssertEqual(AlarmPlan.volume(at: date(14, 7, 5), alarm: alarm, windowMinutes: 20), 1)
        XCTAssertEqual(AlarmPlan.volume(at: date(14, 7, 0), alarm: alarm, windowMinutes: 0), 1)
        XCTAssertFalse(AlarmPlan.isRinging(at: date(14, 6, 39), alarm: alarm, windowMinutes: 20))
        XCTAssertTrue(AlarmPlan.isRinging(at: date(14, 6, 40), alarm: alarm, windowMinutes: 20))
    }

    func testSleepPlanBedtime() {
        XCTAssertEqual(SleepPlan.bedtime(wakeMinutes: 420, needMinutes: 450), 1395) // 23:15 (7:00 − 7½ h − 15 min)
        XCTAssertEqual(SleepPlan.bedtime(wakeMinutes: 360, needMinutes: 540), 1245) // 20:45
        XCTAssertEqual(SleepPlan.reminder(bedtimeMinutes: 5), 1430)
    }

    func testDemoNightsAreConsistent() {
        XCTAssertEqual(DemoNights.week.count, 7)
        XCTAssertEqual(DemoNights.month.count, 30)
        XCTAssertEqual(DemoNights.month.filter { $0 == nil }.count, 2, "Zwei Tage ohne Eintrag")
        for sample in DemoNights.month.compactMap({ $0 }) {
            XCTAssertTrue((1...5).contains(sample.feeling))
            XCTAssertGreaterThan(sample.length, 300)
        }
        // Die Woche im Bild: 7 h 33 im Schnitt, nach frühen Nächten ging es besser.
        let nights = DemoNights.week.enumerated().compactMap { index, sample -> NightFacts? in
            guard let bed = DemoNights.bedtime(back: 6 - index, minute: sample.bed, now: date(26, 12, 0), calendar: calendar) else { return nil }
            return NightFacts(bedtime: bed, wakeTime: bed.addingTimeInterval(Double(sample.length) * 60), feeling: sample.feeling)
        }
        XCTAssertEqual(SleepMath.averageInBed(nights).map { Int(($0 / 60).rounded()) }, 453)
        XCTAssertEqual(TrendStatement.make(nights, calendar: calendar), .earlyBetter(7))
        XCTAssertEqual(nights.last?.bedtime, date(25, 23, 12))
    }

    func testProtocolRowsAreChronologicalAndLimited() {
        let nights = (1...20).map { day in
            NightFacts(bedtime: date(day, 23, 0), wakeTime: date(day, 23, 0).addingTimeInterval(8 * 3600), feeling: 4,
                       latencyMinutes: 10, wakeups: 1, notes: [.sport])
        }
        let rows = SleepProtocol.rows(nights.reversed())
        XCTAssertEqual(rows.count, SleepProtocol.nightsCount)
        XCTAssertEqual(rows.first?.count, 9)
        XCTAssertEqual(rows.first?[6], "1")
        XCTAssertEqual(rows.first?[7], "4/5")
        XCTAssertFalse(SleepProtocol.pdf(nights).isEmpty)
    }
}
