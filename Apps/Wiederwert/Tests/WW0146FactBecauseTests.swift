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

/// WW-0149: kein „weil“, das der eigenen Wahl oder der Stufe widerspricht.
final class WW0149FactBecauseFixTests: XCTestCase {
    private func demo() throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        return try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
    }

    func testOhneMarkeOhneFundstelle() throws {
        let analysis = try demo()
        XCTAssertNil(FactPick.because(.brand, analysis: analysis, value: FactPick.noneTitle(.brand)))
        XCTAssertNil(FactPick.because(.size, analysis: analysis, value: FactPick.noneTitle(.size)))
    }

    func testStarkGetragenOhneMaengelSatz() throws {
        var analysis = try demo()
        analysis.condition.flaws = []
        for grade in ["fair", "poor"] {
            analysis.condition.grade = grade
            XCTAssertNil(FactPick.because(.condition, analysis: analysis, value: FactPick.gradeTitle(grade)), grade)
        }
        analysis.condition.grade = "good"
        XCTAssertEqual(FactPick.because(.condition, analysis: analysis, value: FactPick.gradeTitle("good")), T("factpick.because.noFlaws"))
    }
}
