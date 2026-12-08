import XCTest
@testable import Wiederwert

/// WW-0146 (Messlatte A8): Jede Angabe in den Auswahlzeilen hat eine kurze Begründung („weil …“).
final class WW0146FactBecauseTests: XCTestCase {
    private func demo() throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        return try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
    }

    func testMarkeMitFundstelle() throws {
        let analysis = try demo()
        let line = try XCTUnwrap(FactPick.because(.brand, analysis: analysis, value: "Marke"))
        XCTAssertTrue(line.contains("Etikett im Nacken") || line.contains(analysis.evidence?.brand ?? "-"), line)
    }

    func testOhneWertOderFundstelleKeinSatz() throws {
        let analysis = try demo()
        XCTAssertNil(FactPick.because(.brand, analysis: analysis, value: nil), "nichts behauptet, nichts begründet")
        XCTAssertNil(FactPick.because(.size, analysis: analysis, value: "M"), "leere Fundstelle: kein erfundenes „weil“")
    }

    func testZustand() throws {
        var analysis = try demo()
        XCTAssertNil(FactPick.because(.condition, analysis: analysis, value: "sehr gut"), "Mängel stehen schon in der Zeile")
        analysis.condition.flaws = [" "]
        XCTAssertEqual(FactPick.because(.condition, analysis: analysis, value: "sehr gut"), T("factpick.because.noFlaws"))
    }

    func testTexte() {
        for key in ["factpick.because", "factpick.because.noFlaws"] { XCTAssertNotEqual(T(key), key, key) }
    }
}
