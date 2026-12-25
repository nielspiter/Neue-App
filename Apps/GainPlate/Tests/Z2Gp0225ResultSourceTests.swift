import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0225 (MESSLATTE A13): Das Foto-Ergebnis nennt bei „geschätzt“ Quelle (KI-Dienst) und Stand (Datum der Auswertung).
final class Z2Gp0225ResultSourceTests: XCTestCase {

    func testSourceIsTheServiceNameOrNothing() {
        XCTAssertEqual(Z2ResultSource.source(service: "OpenAI"), "OpenAI")
        XCTAssertNil(Z2ResultSource.source(service: "  "))
        XCTAssertEqual(Z2ResultSource.source(), AIService.fromInfoPlist().name)
    }

    func testNoteNamesEstimatedSourceAndDate() {
        let date = Date(timeIntervalSince1970: 1_800_000_000)
        let note = SourceNote(.estimated, source: "OpenAI", asOf: date)
        XCTAssertTrue(note.text.contains("OpenAI"))
        XCTAssertTrue(note.text.contains(date.formatted(date: .numeric, time: .omitted)))
        XCTAssertTrue(note.text.hasPrefix(SourceNote(.estimated).text), "„geschätzt“ bleibt vorne")
    }

    func testResultViewPassesSourceAndDate() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/MealResultView.swift")
        let code = try String(contentsOf: url, encoding: .utf8)
        XCTAssertTrue(code.contains("SourceNote(.estimated, source: Z2ResultSource.source(), asOf: analyzedAt)"))
        XCTAssertFalse(code.contains("SourceNote(.estimated)\n"))
    }
}
