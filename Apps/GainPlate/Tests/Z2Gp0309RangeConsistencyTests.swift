import XCTest
@testable import GainPlate

/// GP-0309: Mit Sollbereich widerspricht das Tagesblatt der Karte nicht (keine 95/115/105-Note), und der Bereich kommt
/// beim ersten Mal mit einer Erklärung.
final class Z2Gp0309RangeConsistencyTests: XCTestCase {
    func testDaySheetWordsAndSigns() {
        XCTAssertEqual(Z2DaySheetRange.wordKey(.below), "gp300.word.below")
        XCTAssertEqual(Z2DaySheetRange.wordKey(.inside), "gp300.word.inside")
        XCTAssertEqual(Z2DaySheetRange.wordKey(.above), "gp300.word.above")
        XCTAssertEqual(Set([Z2DaySheetRange.symbol(.below), Z2DaySheetRange.symbol(.inside), Z2DaySheetRange.symbol(.above)]).count, 3,
                       "drei verschiedene Zeichen, nicht nur Farbe")
    }

    func testWiring() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let sheet = try String(contentsOf: root.appendingPathComponent("Sources/Views/NewDaySheet.swift"), encoding: .utf8)
        XCTAssertTrue(sheet.contains("range == nil && NewDayScore.isShown"), "keine Tagesnote neben dem Sollbereich")
        let today = try String(contentsOf: root.appendingPathComponent("Sources/Views/NewTodayView.swift"), encoding: .utf8)
        XCTAssertTrue(today.contains("range: targetRange)"))
        XCTAssertTrue(today.contains("Z2RangeIntroCard"))
        XCTAssertEqual(Z2RangeIntro.seenKey, "gp.rangeIntroSeen")
    }
}

/// GP-0309: Wochen-Mitteilung zählt mit Sollbereich Tage im Bereich statt „Ziel erreicht“.
final class Z2Gp0309WeeklyReportTests: XCTestCase {
    func testReportUsesRangeDays() {
        var s = WeeklyDigest.Summary(loggedDays: 5, averageKcal: 2_500, hasEstimates: false, daysInTarget: 1,
                                     daysWithTarget: 5, budget: false, trendChangeKg: nil)
        XCTAssertTrue(WeeklyDigest.body(s, state: .normal).contains(T("p5.report.reached", 1, 5)))
        s.daysInRange = 3
        let text = WeeklyDigest.body(s, state: .normal)
        XCTAssertTrue(text.contains(T("gp309.report.inRange", 3, 5)))
        XCTAssertFalse(text.contains(T("p5.report.reached", 1, 5)))
    }
}

/// GP-0311: „ca.“ auf der Sollbereich-Karte nur an der großen Zahl „gegessen“ (höchstens einmal je Karte).
final class Z2Gp0311ApproxOnceTests: XCTestCase {
    func testRangeCardMarksOnlyEaten() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let source = try String(contentsOf: root.appendingPathComponent("Sources/Views/Z2RangeViews.swift"), encoding: .utf8)
        XCTAssertEqual(source.components(separatedBy: "approx: hasEstimates").count - 1, 1)
    }
}
