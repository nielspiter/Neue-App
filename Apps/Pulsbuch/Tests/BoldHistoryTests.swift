import XCTest
import CoreGraphics
import PhotoCore
@testable import Pulsbuch

/// Neue Gestaltung des Verlaufs: wo die Linien enden, wie hoch die Zeilen sind, was gezählt wird und was in Worten dasteht.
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

    // MARK: Linien und Zeilen

    /// Im Ziel endet eine Linie vor dem Strich, sonst dahinter, jede für sich.
    func testLinesEndOnTheRightSideOfTheGoal() {
        for (upper, lower) in [(129, 82), (134, 84), (90, 50)] {
            let track = BoldHistoryTrack(Average(systolic: upper, diastolic: lower), target: target)
            XCTAssertLessThan(track.upper, BoldHistoryTrack.upperGoal)
            XCTAssertLessThan(track.lower, BoldHistoryTrack.lowerGoal)
            XCTAssertGreaterThan(min(track.upper, track.lower), 0)
        }
        let mixed = BoldHistoryTrack(Average(systolic: 140, diastolic: 80), target: target)
        XCTAssertGreaterThan(mixed.upper, BoldHistoryTrack.upperGoal)
        XCTAssertLessThan(mixed.lower, BoldHistoryTrack.lowerGoal)
    }

    /// Genau auf der Grenze ist nicht im Ziel; ungerundet knapp darunter bleibt im Ziel.
    func testTheLimitItself() {
        let on = BoldHistoryTrack(Average(systolic: 135, diastolic: 85), target: target)
        XCTAssertEqual(on.upper, BoldHistoryTrack.upperGoal + BoldHistoryTrack.least, accuracy: 0.001)
        XCTAssertEqual(on.lower, BoldHistoryTrack.lowerGoal + BoldHistoryTrack.least, accuracy: 0.001)
        let below = BoldHistoryTrack(Average(exactSystolic: 134.9, exactDiastolic: 84.9, pulse: 0, count: 2), target: target)
        XCTAssertLessThan(below.upper, BoldHistoryTrack.upperGoal)
        XCTAssertLessThan(below.lower, BoldHistoryTrack.lowerGoal)
    }

    /// Auch sehr hohe Werte bleiben in ihrer Spalte, und höher ragt weiter hinaus.
    func testVeryHighValuesStayInTheirColumn() {
        let most = BoldHistoryTrack(Average(systolic: 300, diastolic: 200), target: target)
        let less = BoldHistoryTrack(Average(systolic: 150, diastolic: 95), target: target)
        XCTAssertLessThan(most.upper, BoldHistoryTrack.lowerStart)
        XCTAssertLessThanOrEqual(BoldHistoryTrack.lowerStart + most.lower, BoldHistoryTrack.width)
        XCTAssertGreaterThan(most.upper, less.upper)
        XCTAssertGreaterThan(most.lower, less.lower)
        for width: CGFloat in [320, 375, 402, 440] {
            for isFew in [true, false] {
                let table = BoldHistoryTable(width: width, isFew: isFew, isLow: false)
                XCTAssertLessThanOrEqual(BoldHistoryTrack.width * table.number / 25, table.room + 0.01)
            }
        }
    }

    /// Unten steht nie eine halbe Zeile.
    func testOnlyWholeRowsFit() {
        for room: CGFloat in stride(from: 100, through: 700, by: 13) {
            for days in [3, 7, 30] {
                let height = BoldHistoryTable.rowHeight(room: room, days: days, least: 46)
                XCTAssertGreaterThanOrEqual(height, 46)
                XCTAssertLessThanOrEqual(height, BoldHistoryTable.most)
                if CGFloat(days) * height > room + 0.01 {
                    let seen = room / height
                    XCTAssertEqual(seen, seen.rounded(), accuracy: 0.001, "\(days) Tage, Platz \(room)")
                }
            }
        }
        XCTAssertEqual(BoldHistoryTable.rowHeight(room: 0, days: 7, least: 46), 54, "Vor dem ersten Messen")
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
}
