import XCTest
@testable import Wiederwert

/// WW-0147 (Messlatte A7): Zum Preis aus der Orientierung stehen Spanne und Sicherheitsstufe mit Grund.
final class WW0147PriceRangeLineTests: XCTestCase {
    private func demo() throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        return try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
    }

    func testNurFuerOrientierungsPreise() throws {
        let analysis = try demo()
        XCTAssertNotNil(PriceStep.rangeLine(analysis, origin: .chosen, preselected: false))
        XCTAssertNotNil(PriceStep.rangeLine(analysis, origin: .own, preselected: true), "vorgewählt zählt als Orientierung")
        XCTAssertNil(PriceStep.rangeLine(analysis, origin: .own, preselected: false), "eigener Preis: keine Spanne daneben")
        XCTAssertNil(PriceStep.rangeLine(analysis, origin: .lastSale, preselected: false))
    }

    func testEnthaeltSpanneStufeUndGrund() throws {
        let analysis = try demo()
        let line = try XCTUnwrap(PriceStep.rangeLine(analysis, origin: .chosen, preselected: false))
        XCTAssertTrue(line.contains(try XCTUnwrap(Selling.orientationRangeText(analysis))), line)
        let (level, reason) = Selling.priceConfidence(of: analysis)
        XCTAssertTrue(line.contains(level.title), line)
        XCTAssertTrue(line.contains(reason), line)
    }

    func testOhneSpanneKeinSatz() throws {
        var analysis = try demo()
        analysis.price.high = 0
        analysis.price.low = 0
        analysis.price.typical = 0
        XCTAssertNil(PriceStep.rangeLine(analysis, origin: .chosen, preselected: true))
    }
}
