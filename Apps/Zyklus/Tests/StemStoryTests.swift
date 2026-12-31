import PhotoCore
import XCTest
@testable import Zyklus

/// Neue Gestaltung (`LookVariant.bold`): pausierte Vorausschau und lange keine Periode.
@MainActor
final class StemStoryTests: XCTestCase {
    private func d(_ m: Int, _ day: Int) -> Date {
        CycleMath.calendar.date(from: DateComponents(year: 2026, month: m, day: day))!
    }

    func testNewLookOnlyInTestBuilds() {
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic)
    }

    /// Der Rat zur Ärztin steht immer da, solange ein Test eingetragen ist: erst als Überschrift, später im Text.
    func testPausedAlwaysAsksToConfirmTheTest() {
        let fresh = StemStory.paused(today: d(12, 25), test: d(12, 11), period: d(11, 10))
        XCTAssertEqual(fresh.title, T("pause.title"))
        XCTAssertNil(fresh.text)
        XCTAssertEqual(fresh.rows.map(\.sign), [.paused, .today, .entry, .period])
        let later = StemStory.paused(today: d(12, 26), test: d(12, 11), period: d(11, 10))
        XCTAssertEqual(later.title, T("paused.title"))
        XCTAssertEqual(later.text, T("pause.remind"))
    }

    func testPausedWithoutTestClaimsNone() {
        let story = StemStory.paused(today: d(12, 25), test: nil, period: nil)
        XCTAssertEqual(story.title, T("paused.title"))
        XCTAssertNil(story.text)
        XCTAssertEqual(story.rows.map(\.sign), [.paused, .today])
    }

    /// Das Neuere steht weiter oben.
    func testPausedOrdersByDay() {
        let story = StemStory.paused(today: d(12, 25), test: d(11, 1), period: d(12, 20))
        XCTAssertEqual(story.rows.map(\.sign), [.paused, .today, .period, .entry])
    }

    func testOverdueStartsAfterTwoWeeksAndEndsWithTheDoctor() {
        let start = d(9, 1), periods = [PeriodSpan(start: d(9, 1), length: 5)]
        func story(_ day: Date) -> StemStory? {
            StemStory.overdue(CycleMath.forecast(periods: periods, today: day), period: start)
        }
        XCTAssertNil(story(d(9, 20)))
        XCTAssertNil(story(d(10, 5)), "wenige Tage überfällig: bisherige Seite")
        XCTAssertEqual(story(d(10, 20))?.title, T("late.title"))
        XCTAssertEqual(story(d(10, 20))?.rows.map(\.sign), [.today, .estimated, .period])
        XCTAssertEqual(story(d(12, 5))?.text, T("today.late.doctor"))
        XCTAssertNil(StemStory.overdue(CycleMath.forecast(periods: [], today: d(12, 5)), period: nil))
    }

    func testDemoCasesShowTheStates() {
        func story(_ example: DemoData.Case) -> StemStory? {
            let spans = Diary.periodSpans(DemoData.samples(example, today: d(12, 25)))
            return StemStory.overdue(CycleMath.forecast(periods: spans, today: d(12, 25)), period: spans.last?.start)
        }
        XCTAssertEqual(story(.missed)?.title, T("late.title"))
        XCTAssertEqual(story(.ceased)?.title, T("late.doctor.title"))
        XCTAssertNil(story(.late))
        XCTAssertEqual(StemStory.lastTest(DemoData.samples(.paused, today: d(12, 25)).map(\.value)), d(12, 23))
    }
}
