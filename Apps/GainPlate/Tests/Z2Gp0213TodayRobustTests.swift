import XCTest
@testable import GainPlate

/// GP-0213 (Prüfung Robustheit/Barrierefreiheit 8.12.): Wisch-Seite bleibt gültig, Schließen-Knöpfe auf „Heute“ haben
/// 44-pt-Tippflächen, „heute“ in der Wochenkarte wird auch gesprochen.
final class Z2Gp0213TodayRobustTests: XCTestCase {
    private var sources: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Sources")
    }

    func testClampedPage() {
        XCTAssertEqual(Z2TodayRobust.clampedPage(2, count: 2), 1)
        XCTAssertEqual(Z2TodayRobust.clampedPage(-1, count: 3), 0)
        XCTAssertEqual(Z2TodayRobust.clampedPage(1, count: 3), 1)
        XCTAssertEqual(Z2TodayRobust.clampedPage(5, count: 0), 0)
        XCTAssertEqual(Z2TodayRobust.minTap, 44)
    }

    func testPagesReactWhenTheThirdPageDisappears() throws {
        let text = try String(contentsOf: sources.appendingPathComponent("Views/NewTodayPages.swift"), encoding: .utf8)
        XCTAssertTrue(text.contains("onChange(of: showsThird)"))
        XCTAssertTrue(text.contains("Z2TodayRobust.clampedPage(page, count: count) + 1"))
    }

    func testCloseButtonsOnTodayHaveA44ptTarget() throws {
        let text = try String(contentsOf: sources.appendingPathComponent("Views/NewTodayView.swift"), encoding: .utf8)
        let lines = text.components(separatedBy: "\n")
        var found = 0
        for (i, line) in lines.enumerated() where line.contains("Image(systemName: \"xmark\")") {
            let window = lines[i..<min(i + 8, lines.count)].joined(separator: "\n")
            guard window.contains("frame(width: 32, height: 32)") else { continue }
            found += 1
            XCTAssertTrue(window.contains("minWidth: Z2TodayRobust.minTap, minHeight: Z2TodayRobust.minTap"), "Zeile \(i + 1)")
            XCTAssertTrue(window.contains(".contentShape(Rectangle())"), "Zeile \(i + 1)")
        }
        XCTAssertEqual(found, 2)
    }

    func testTodayIsSpokenInTheWeekLine() {
        let date = Date(timeIntervalSince1970: 1_800_000_000)
        let today = NewProgressSummary.DayBar(date: date, eaten: 2100, target: 2800, hasEntries: true, isToday: true)
        var other = today
        other.isToday = false
        XCTAssertTrue(NewProgressSummary.a11yDayLine(today, weekday: "Montag").contains(T("gp213.week.today", "Montag")))
        XCTAssertNotEqual(NewProgressSummary.a11yDayLine(today, weekday: "Montag"),
                          NewProgressSummary.a11yDayLine(other, weekday: "Montag"))
        var empty = today
        empty.hasEntries = false
        XCTAssertTrue(NewProgressSummary.a11yDayLine(empty, weekday: "Montag").contains(T("gp213.week.today", "Montag")))
    }
}
