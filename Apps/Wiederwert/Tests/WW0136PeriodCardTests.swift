import XCTest
@testable import Wiederwert

/// WW-0136: Karte „Einnahmen nach Zeitraum“ – Titel als Überschrift, Betragszeilen bei größter Schrift untereinander.
final class WW0136PeriodCardTests: XCTestCase {
    func testUeberschriftUndUmbruch() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/EarningsPeriodCard.swift")
        let text = try String(contentsOf: url, encoding: .utf8)
        let title = try XCTUnwrap(text.range(of: "Text(T(\"earn.period.title\"))"))
        XCTAssertTrue(text[title.upperBound...].prefix(200).contains(".sectionHeader()"))
        XCTAssertTrue(text.contains("let large = LargeType.stacks(typeSize)"))
        XCTAssertTrue(text.contains("if !large { Spacer(minLength: 8) }"))
    }
}
