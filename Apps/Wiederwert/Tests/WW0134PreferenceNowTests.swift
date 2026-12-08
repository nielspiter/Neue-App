import XCTest
@testable import Wiederwert

/// WW-0134: Die Preis-Vorliebe aus der ersten Börsen-Einrichtung gilt sofort für den noch vorgewählten Preis.
final class WW0134PreferenceNowTests: XCTestCase {
    private func demo() throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        return try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
    }

    func testVorgewaehltWirdNeuGewaehlt() throws {
        let analysis = try demo()
        let middle = try XCTUnwrap(ResultPreselect.price(decision: nil, analysis: analysis, showPrice: true, surfaceOn: true))
        let lower = ResultPreselect.reapplied(middle, preselected: true, analysis: analysis, showPrice: true, surfaceOn: true,
                                              preference: .lower)
        XCTAssertEqual(lower?.askingPrice, PricePreference.lower.applied(to: middle.askingPrice))
    }

    func testEigeneWahlBleibt() throws {
        let analysis = try demo()
        let own = PriceDecision(askingPrice: 12, origin: .own)
        XCTAssertEqual(ResultPreselect.reapplied(own, preselected: false, analysis: analysis, showPrice: true, surfaceOn: true,
                                                 preference: .higher), own)
    }

    func testKeinStillesWeitergebenBeiAenderung() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/ItemResultView.swift")
        let text = try String(contentsOf: url, encoding: .utf8)
        let start = try XCTUnwrap(text.range(of: "ResultPreselect.reapplied(decision"))
        let block = text[start.upperBound...].prefix(500)
        XCTAssertTrue(block.contains("scrollToPriceTick += 1"))
        XCTAssertTrue(block.contains("} else {\n                handOverOrPreview()"), "nur ohne Änderung weiter")
    }
}
