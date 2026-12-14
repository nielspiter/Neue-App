import XCTest
@testable import Zyklus

final class CycleMathTests: XCTestCase {
    private let cal = CycleMath.calendar

    private func d(_ y: Int, _ m: Int, _ day: Int) -> Date {
        cal.date(from: DateComponents(year: y, month: m, day: day))!
    }

    func testSpansJoinConsecutiveDaysAndBridgeOneGap() {
        let days: Set<Date> = [d(2026, 11, 1), d(2026, 11, 2), d(2026, 11, 4), d(2026, 11, 29), d(2026, 11, 30)]
        let spans = CycleMath.spans(fromDays: days)
        XCTAssertEqual(spans.count, 2)
        XCTAssertEqual(spans[0], PeriodSpan(start: d(2026, 11, 1), length: 4))
        XCTAssertEqual(spans[1], PeriodSpan(start: d(2026, 11, 29), length: 2))
    }

    func testCycleLengthsDropOutliers() {
        let p = [PeriodSpan(start: d(2026, 1, 1), length: 5), PeriodSpan(start: d(2026, 1, 29), length: 5),
                 PeriodSpan(start: d(2026, 2, 5), length: 2), PeriodSpan(start: d(2026, 3, 5), length: 5)]
        // 28 gültig, 7 zu kurz, 28 gültig
        XCTAssertEqual(CycleMath.cycleLengths(p), [28, 28])
    }

    func testForecastWithoutHistoryUsesQuestionnaire() {
        let p = [PeriodSpan(start: d(2026, 12, 1), length: 5)]
        let f = CycleMath.forecast(periods: p, today: d(2026, 12, 10), usualCycle: 30, usualPeriod: 5)
        XCTAssertFalse(f.basedOnHistory)
        XCTAssertEqual(f.cycleDay, 10)
        XCTAssertNil(f.periodDay)
        XCTAssertEqual(f.nextStart, d(2026, 12, 31))
        XCTAssertEqual(f.ovulation, d(2026, 12, 17))
        XCTAssertEqual(f.fertile, d(2026, 12, 12)...d(2026, 12, 18))
        XCTAssertEqual(f.phase, .follicular)
        XCTAssertEqual(f.daysUntilNext(from: d(2026, 12, 10)), 21)
    }

    func testForecastAveragesLastCycles() {
        let p = [PeriodSpan(start: d(2026, 9, 25), length: 6), PeriodSpan(start: d(2026, 10, 25), length: 5),
                 PeriodSpan(start: d(2026, 11, 23), length: 5)]
        let f = CycleMath.forecast(periods: p, today: d(2026, 12, 14))
        // 30 und 29 → 29,5 → 30 (gerundet)
        XCTAssertEqual(f.cycleLength, 30)
        XCTAssertTrue(f.basedOnHistory)
        XCTAssertEqual(f.cycleDay, 22)
        XCTAssertEqual(f.nextStart, d(2026, 12, 23))
        XCTAssertNil(f.nextRange)
        XCTAssertEqual(f.phase, .luteal)
    }

    func testPeriodDayAndPhase() {
        let p = [PeriodSpan(start: d(2026, 12, 12), length: 5)]
        let f = CycleMath.forecast(periods: p, today: d(2026, 12, 13))
        XCTAssertEqual(f.periodDay, 2)
        XCTAssertEqual(f.phase, .period)
    }

    func testLatePeriod() {
        let p = [PeriodSpan(start: d(2026, 10, 1), length: 5), PeriodSpan(start: d(2026, 10, 29), length: 5)]
        let f = CycleMath.forecast(periods: p, today: d(2026, 11, 29))
        XCTAssertEqual(f.nextStart, d(2026, 11, 26))
        XCTAssertEqual(f.lateDays, 3)
        XCTAssertEqual(f.phase, .late)
        XCTAssertEqual(f.daysUntilNext(from: d(2026, 11, 29)), -3)
    }

    func testIrregularCyclesGiveRange() {
        let p = [PeriodSpan(start: d(2026, 6, 1), length: 5), PeriodSpan(start: d(2026, 6, 25), length: 5),
                 PeriodSpan(start: d(2026, 7, 31), length: 5)]
        // 24 und 36 Tage → Spanne
        let f = CycleMath.forecast(periods: p, today: d(2026, 8, 10))
        XCTAssertEqual(f.nextRange, d(2026, 8, 24)...d(2026, 9, 5))
        XCTAssertTrue(CycleMath.stats(p).isIrregular)
    }

    func testStats() {
        let p = [PeriodSpan(start: d(2026, 9, 25), length: 6), PeriodSpan(start: d(2026, 10, 25), length: 4),
                 PeriodSpan(start: d(2026, 11, 23), length: 5)]
        let s = CycleMath.stats(p)
        XCTAssertEqual(s.cycleLengths, [30, 29])
        XCTAssertEqual(s.averagePeriod, 5)
        XCTAssertEqual(s.spread, 1)
        XCTAssertFalse(s.isIrregular)
    }

    func testProjectedCalendarDays() {
        let p = [PeriodSpan(start: d(2026, 12, 1), length: 5)]
        // Periodenlänge kommt aus der eingetragenen Periode (5 Tage), nicht aus dem Fragebogen (4).
        let r = CycleMath.projected(periods: p, today: d(2026, 12, 2), usualCycle: 28, usualPeriod: 4, cycles: 2)
        XCTAssertTrue(r.period.contains(d(2026, 12, 29)))
        XCTAssertTrue(r.period.contains(d(2027, 1, 2)))
        XCTAssertFalse(r.period.contains(d(2027, 1, 3)))
        XCTAssertTrue(r.ovulation.contains(d(2026, 12, 15)))
        XCTAssertEqual(r.fertile.count, 14)
    }
}

final class SymptomTests: XCTestCase {
    func testToggleRemovesOpposite() {
        var s: Set<Symptom> = [.lhNegative, .cramps]
        s = Symptom.toggle(.lhPositive, in: s)
        XCTAssertEqual(s, [.lhPositive, .cramps])
        s = Symptom.toggle(.lhPositive, in: s)
        XCTAssertEqual(s, [.cramps])
    }

    func testExclusiveGroup() {
        var s: Set<Symptom> = [.sticky]
        s = Symptom.toggle(.eggWhite, in: s)
        XCTAssertEqual(s, [.eggWhite])
    }

    func testEncodeDecodeRoundTrip() {
        let s: Set<Symptom> = [.cramps, .tired, .pillTaken]
        XCTAssertEqual(Symptom.decode(Symptom.encode(s)), s)
        XCTAssertEqual(Symptom.decode("cramps,unknown"), [.cramps])
    }

    func testEveryGroupHasSymptoms() {
        for g in SymptomGroup.allCases { XCTAssertFalse(g.symptoms.isEmpty, g.rawValue) }
    }
}
