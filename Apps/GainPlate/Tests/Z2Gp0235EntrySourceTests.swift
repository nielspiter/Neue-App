import XCTest
@testable import GainPlate

/// GP-0235: Gespeicherte KI-Schätzungen nennen den Dienst wie das Foto-Ergebnis; belegte Werte nicht.
final class Z2Gp0235EntrySourceTests: XCTestCase {
    func testEstimateNamesTheService() throws {
        let line = try XCTUnwrap(Z2EntrySource.line(isEstimate: true, service: "Beispiel-KI"))
        XCTAssertTrue(line.contains("Beispiel-KI"))
    }

    func testNoLineForFixedValuesOrWithoutService() {
        XCTAssertNil(Z2EntrySource.line(isEstimate: false, service: "Beispiel-KI"))
        XCTAssertNil(Z2EntrySource.line(isEstimate: true, service: nil))
        XCTAssertNil(Z2ResultSource.source(service: "  "))
    }

    func testDetailShowsTheLineAndTextsExist() throws {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let view = try String(contentsOf: app.appendingPathComponent("Sources/Views/DiaryView.swift"), encoding: .utf8)
        XCTAssertTrue(view.contains("Z2EntrySource.line(isEstimate: meal.isEstimate)"))
        for lang in ["de", "en"] {
            let text = try String(contentsOf: app.appendingPathComponent("Resources/\(lang).lproj/Localizable.strings"),
                                  encoding: .utf8)
            XCTAssertTrue(text.contains("\"gp235.entry.source\" = "), lang)
        }
    }
}
