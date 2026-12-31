import XCTest
import CoreGraphics
import PhotoCore
@testable import Pulsbuch

/// Neue Gestaltung: „Heute“ nach einem sehr hohen Wert und das Ziel aus der Praxis.
@MainActor
final class BoldStatesTests: XCTestCase {
    private let calendar = Calendar.current

    private func date(_ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute)) ?? .distantPast
    }

    private func value(_ date: Date, _ systolic: Int = 184, _ diastolic: Int = 100) -> ReadingValue {
        ReadingValue(date: date, systolic: systolic, diastolic: diastolic, pulse: 88)
    }

    // MARK: Sehr hoher Wert

    func testWaitFillsWithTime() throws {
        let high = value(date(10, 9, 40))
        func share(_ now: Date) -> Double? { VeryHighSteps.share(high, all: [high], now: now, calendar: calendar) }
        XCTAssertEqual(try XCTUnwrap(share(date(10, 9, 40))), 0, accuracy: 0.001)
        XCTAssertEqual(try XCTUnwrap(share(date(10, 9, 55))), 0.5, accuracy: 0.001)
        XCTAssertEqual(try XCTUnwrap(share(date(10, 14))), 1, accuracy: 0.001, "Am selben Tag bleibt der Balken voll")
        XCTAssertNil(share(date(10, 9, 30)), "Liegt in der Zukunft")
        XCTAssertNil(share(date(11, 8)), "Am nächsten Tag sagt die Uhrzeit nichts mehr")
    }

    func testWaitCrossesMidnight() throws {
        let high = value(date(10, 23, 50))
        let share = VeryHighSteps.share(high, all: [high], now: date(11, 0, 5), calendar: calendar)
        XCTAssertEqual(try XCTUnwrap(share), 0.5, accuracy: 0.001)
        XCTAssertNil(VeryHighSteps.share(high, all: [high], now: date(11, 0, 30), calendar: calendar))
    }

    func testWaitEndsWithTheRepeat() {
        let high = value(date(10, 9, 40))
        let soon = value(date(10, 9, 42), 170, 95)
        let later = value(date(10, 10, 12), 150, 90)
        XCTAssertNotNil(VeryHighSteps.share(high, all: [soon, high], now: date(10, 9, 45), calendar: calendar))
        XCTAssertNil(VeryHighSteps.share(high, all: [later, soon, high], now: date(10, 10, 15), calendar: calendar))
    }

    func testOnlyTheAffectedNumberIsMarked() {
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        let now = date(10, 9)
        XCTAssertEqual(VeryHighSteps.check(value(now, 184, 100), target: target), TargetCheck(isUpperOver: true, isLowerOver: true))
        XCTAssertEqual(VeryHighSteps.check(value(now, 184, 80), target: target), TargetCheck(isUpperOver: true, isLowerOver: false))
        XCTAssertEqual(VeryHighSteps.check(value(now, 184, 100), target: nil), TargetCheck(isUpperOver: true, isLowerOver: false))
        XCTAssertEqual(VeryHighSteps.check(value(now, 170, 112), target: nil), TargetCheck(isUpperOver: false, isLowerOver: true))
    }

    /// Die Schritte sagen in jeder Sprache genau das, was der bisherige Hinweis sagt: Es fehlt höchstens das „und“ zwischen den ersten zwei.
    func testStepsSayTheSameAsTheNotice() throws {
        let joints: Set<String> = ["und", "et", "en", "i"]
        for code in LanguageChoice.codes {
            let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"))
            let bundle = try XCTUnwrap(Bundle(path: path))
            func words(_ keys: [String]) -> Set<String> {
                let text = keys.map { bundle.localizedString(forKey: $0, value: nil, table: nil) }.joined(separator: " ")
                return Set(text.lowercased().components(separatedBy: CharacterSet.alphanumerics.inverted).filter { !$0.isEmpty })
            }
            let notice = words(["veryhigh.text"])
            let steps = words(["veryhigh.step.1", "veryhigh.step.2", "veryhigh.step.3", "veryhigh.pregnancy"])
            XCTAssertTrue(steps.subtracting(notice).isEmpty, "\(code): \(steps.subtracting(notice))")
            XCTAssertTrue(notice.subtracting(steps).subtracting(joints).isEmpty, "\(code): \(notice.subtracting(steps))")
        }
    }

    // MARK: Ziel aus der Praxis

    /// Die eigene Seite gibt es nur, wo sich nichts bestätigen lässt.
    func testPracticePageOnlyForTargetsThatAreNeverCompared() {
        XCTAssertFalse(BoldPracticePage.isNeeded(nil))
        XCTAssertFalse(BoldPracticePage.isNeeded(TargetRange(systolicBelow: 130, diastolicBelow: 80)))
        XCTAssertFalse(BoldPracticePage.isNeeded(TargetRange(systolicBelow: 135, diastolicBelow: 85)))
        XCTAssertFalse(BoldPracticePage.isNeeded(TargetRange(systolicBelow: 140, diastolicBelow: 85)), "Lässt sich bestätigen")
        for target in [TargetRange(systolicBelow: 140, diastolicBelow: 90), TargetRange(systolicBelow: 150, diastolicBelow: 80)] {
            XCTAssertTrue(BoldPracticePage.isNeeded(target))
            XCTAssertNil(target.confirmed(true).compared, "Damit wird nie verglichen")
        }
    }

    func testTheLowerLimitLiesLower() {
        XCTAssertTrue(GoalStep.edges(own: 140, limit: 135, drop: 20) == (0, 20))
        XCTAssertTrue(GoalStep.edges(own: 80, limit: 85, drop: 20) == (20, 0))
        XCTAssertTrue(GoalStep.edges(own: 85, limit: 85, drop: 20) == (0, 0))
    }
}
