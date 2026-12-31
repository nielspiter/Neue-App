import XCTest
import CoreGraphics
import PhotoCore
@testable import Pulsbuch

/// Neue Gestaltung des Verlaufs: wo die Körper enden, was gezählt wird und was in Worten dasteht.
@MainActor
final class BoldHistoryTests: XCTestCase {
    private let calendar = Calendar.current
    private let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)

    private func date(_ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute)) ?? .distantPast
    }

    private func value(_ day: Int, _ hour: Int, _ systolic: Int, _ diastolic: Int) -> ReadingValue {
        ReadingValue(date: date(day, hour), systolic: systolic, diastolic: diastolic, pulse: 69)
    }

    private func days(_ values: [ReadingValue]) -> [HistoryDay] { HistoryDay.days(values, calendar: calendar) }

    // MARK: Körper und Linien

    /// Der Fehler des Entwurfs: 129/82 liegt im Ziel und darf über keine Linie hinaus.
    func testInTargetLiesBetweenTheLines() {
        for width: CGFloat in [320, 375, 402, 440, 700] {
            let scale = BoldHistoryScale(width: width)
            for (upper, lower) in [(129, 82), (134, 84), (90, 50), (110, 84), (134, 55)] {
                let ends = scale.ends(Average(systolic: upper, diastolic: lower), target: target)
                XCTAssertGreaterThan(ends.left, scale.upper, "\(upper)/\(lower) bei \(width)")
                XCTAssertLessThan(ends.right, scale.lower, "\(upper)/\(lower) bei \(width)")
                XCTAssertEqual(ends.leftOver, 0)
                XCTAssertEqual(ends.rightOver, 0)
                XCTAssertLessThan(ends.left, scale.upper + BoldHistoryScale.inset, "Die Zahl steht noch im Körper")
                XCTAssertGreaterThan(ends.right, scale.lower - BoldHistoryScale.inset)
            }
        }
    }

    func testOnlyTheMissedEndSticksOut() {
        let scale = BoldHistoryScale(width: 402)
        let upper = scale.ends(Average(systolic: 140, diastolic: 80), target: target)
        XCTAssertLessThan(upper.left, scale.upper)
        XCTAssertEqual(upper.leftOver, scale.upper - upper.left, accuracy: 0.001)
        XCTAssertLessThan(upper.right, scale.lower)
        XCTAssertEqual(upper.rightOver, 0)
        let lower = scale.ends(Average(systolic: 130, diastolic: 88), target: target)
        XCTAssertGreaterThan(lower.left, scale.upper)
        XCTAssertEqual(lower.leftOver, 0)
        XCTAssertEqual(lower.rightOver, lower.right - scale.lower, accuracy: 0.001)
        XCTAssertGreaterThan(lower.rightOver, 0)
    }

    /// Genau auf der Grenze ist nicht im Ziel und zu sehen; ungerundet knapp darunter bleibt im Ziel.
    func testTheLimitItself() {
        let scale = BoldHistoryScale(width: 402)
        let on = scale.ends(Average(systolic: 135, diastolic: 85), target: target)
        XCTAssertEqual(on.leftOver, BoldHistoryScale.leastOver)
        XCTAssertEqual(on.rightOver, BoldHistoryScale.leastOver)
        let below = scale.ends(Average(exactSystolic: 134.9, exactDiastolic: 84.9, pulse: 0, count: 2), target: target)
        XCTAssertGreaterThan(below.left, scale.upper)
        XCTAssertLessThan(below.right, scale.lower)
    }

    func testVeryHighValuesStayOnTheScreen() {
        for width: CGFloat in [320, 375, 440] {
            let scale = BoldHistoryScale(width: width)
            let ends = scale.ends(Average(systolic: 300, diastolic: 200), target: target)
            XCTAssertGreaterThanOrEqual(ends.left, Praxis.gutter + BoldHistoryScale.dayWidth, "Das Datum bleibt frei")
            XCTAssertLessThan(ends.right, width - 24, "Der Pfeil bleibt frei")
            let less = scale.ends(Average(systolic: 150, diastolic: 95), target: target)
            XCTAssertLessThan(ends.left, less.left, "Höher ragt weiter hinaus")
            XCTAssertGreaterThan(ends.right, less.right)
        }
    }

    func testWithoutTargetNothingSticksOut() {
        let scale = BoldHistoryScale(width: 402)
        let highest = HistoryDay.highest(days([value(9, 7, 150, 80), value(10, 7, 120, 95)]))
        XCTAssertEqual(highest.exactSystolic, 150)
        XCTAssertEqual(highest.exactDiastolic, 95)
        for mean in [Average(systolic: 150, diastolic: 80), Average(systolic: 120, diastolic: 95)] {
            let ends = scale.ends(mean, highest: highest)
            XCTAssertGreaterThan(ends.left, scale.upper)
            XCTAssertLessThan(ends.right, scale.lower)
            XCTAssertEqual(ends.leftOver + ends.rightOver, 0)
        }
    }

    // MARK: Zählung und Worte

    func testCountsEachPartOfTheDay() {
        let list = days([value(10, 7, 133, 84), value(9, 7, 140, 88), value(9, 19, 129, 82), value(9, 13, 130, 80)])
        let count = BoldHistoryCount(list, target: target)
        XCTAssertEqual(count.hits, 3)
        XCTAssertEqual(count.total, 4)
        XCTAssertEqual(count.misses, [BoldHistoryCount.Miss(day: calendar.startOfDay(for: date(9, 7)), part: .morning)])
    }

    /// Eine sehr hohe Messung zählt nie als im Ziel, auch wenn das Mittel darunter liegt.
    func testVeryHighReadingNeverCounts() {
        let list = days([value(10, 7, 182, 84), value(10, 8, 110, 70), value(10, 9, 110, 70)])
        XCTAssertEqual(BoldHistoryCount(list, target: target).hits, 0)
    }

    func testMissesInWords() throws {
        let now = date(10, 9, 41)
        XCTAssertNil(BoldHistoryCount(days([value(10, 7, 133, 84)]), target: target).text(now: now, calendar: calendar))
        let one = BoldHistoryCount(days([value(9, 7, 140, 88)]), target: target)
        let words = try XCTUnwrap(one.text(now: now, calendar: calendar))
        XCTAssertEqual(words, T("history.misses", T("history.on.morning", date(9, 7).weekdayShort)))
        let old = BoldHistoryCount(days([ReadingValue(date: date(1, 7), systolic: 140, diastolic: 88, pulse: 70)]), target: target)
        XCTAssertEqual(old.text(now: now, calendar: calendar), T("history.misses", "1"), "Der Wochentag allein wäre nicht eindeutig")
        let many = BoldHistoryCount(days((6...9).map { value($0, 7, 140, 88) }), target: target)
        XCTAssertEqual(many.text(now: now, calendar: calendar), T("history.misses", "4"))
    }

    func testNamesStandOnceAtTheTop() {
        let list = days([value(10, 7, 133, 84), value(9, 7, 140, 88), value(9, 19, 129, 82), value(8, 19, 129, 82)])
        let named = HistoryDay.named(list)
        XCTAssertEqual(named[.morning], calendar.startOfDay(for: date(10, 7)))
        XCTAssertEqual(named[.evening], calendar.startOfDay(for: date(9, 19)))
        XCTAssertNil(named[.night])
    }
}
