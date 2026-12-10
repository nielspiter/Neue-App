import XCTest
@testable import GainPlate

/// GP-0315: „Ziel neu berechnen“ in zwei Schritten; Kapsel „Empfohlen“ / „An der Grenze“ und Hinweis an der harten
/// Untergrenze im Ergebnis.
final class Z2Gp0315RecalcStepsTests: XCTestCase {
    private let suggestion = Z2TargetRange.Offsets(lower: 130, upper: 380)

    func testBadge() {
        XCTAssertEqual(Z2Recalculate.badge(offsets: .init(lower: 130, upper: 380), suggestion: suggestion,
                                           hardLower: -1_000, upperWarning: false), .recommended)
        XCTAssertEqual(Z2Recalculate.badge(offsets: .init(lower: 135, upper: 375), suggestion: suggestion,
                                           hardLower: -1_000, upperWarning: false), .recommended, "Rundung auf 10")
        XCTAssertNil(Z2Recalculate.badge(offsets: .init(lower: 0, upper: 300), suggestion: suggestion,
                                         hardLower: -1_000, upperWarning: false))
        XCTAssertEqual(Z2Recalculate.badge(offsets: .init(lower: 0, upper: 700), suggestion: suggestion,
                                           hardLower: -1_000, upperWarning: true), .atLimit)
        XCTAssertEqual(Z2Recalculate.badge(offsets: .init(lower: -500, upper: 0), suggestion: suggestion,
                                           hardLower: -500, upperWarning: false), .atLimit)
    }

    func testAtHardLower() {
        XCTAssertTrue(Z2Recalculate.atHardLower(.init(lower: -500, upper: 0), hardLower: -500))
        XCTAssertFalse(Z2Recalculate.atHardLower(.init(lower: -400, upper: 0), hardLower: -500))
        XCTAssertFalse(Z2Recalculate.atHardLower(.init(lower: -1_000, upper: 0), hardLower: -1_000),
                       "ohne eigene Grenze (−1.000 ist der Rand der Strecke) kein Hinweis")
    }

    func testTwoStepsWired() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let source = try String(contentsOf: root.appendingPathComponent("Sources/Views/Z2RecalculateView.swift"), encoding: .utf8)
        XCTAssertTrue(source.contains("T(\"gp315.calculate\")"))
        XCTAssertTrue(source.contains("T(\"gp315.back\")"))
        XCTAssertTrue(source.contains("if showsResult, let preview {"))
    }
}

/// GP-0316: Monatsfeld mit Gesamtansage.
final class Z2Gp0316MonthSummaryTests: XCTestCase {
    func testSummaryCountsRatedDays() {
        let d = Date(timeIntervalSince1970: 1_765_000_000)
        let days: [Z2ProgressBoard.MonthDay] = [
            .init(date: d, eaten: 2_500, level: .core, position: .inside),
            .init(date: d, eaten: 3_500, level: .orange, position: .above),
            .init(date: d, eaten: nil, level: nil, position: nil),
            .init(date: d, eaten: 1_000, level: nil, position: nil),
        ]
        let s = Z2ProgressBoard.monthSummary(days)
        XCTAssertEqual(s.inside, 1)
        XCTAssertEqual(s.rated, 2, "Tage ohne Eintrag und der neutrale laufende Tag zählen nicht")
    }
}
