import XCTest
import PhotoCore
@testable import Fundwert

/// Neue Gestaltung (`LookVariant.bold`): der Schalter und die Klötze im Ergebnis.
@MainActor
final class KlotzplanTests: XCTestCase {
    private func demo() throws -> AntiqueAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoFind", withExtension: "json"))
        return try JSONDecoder().decode(AntiqueAnalysis.self, from: Data(contentsOf: url))
    }

    private func stufe(_ id: String, _ low: Double, _ high: Double, _ currency: String = "EUR") -> Brettstufe {
        Brettstufe(id: id, titel: id, wert: PriceEstimate(low: low, typical: (low + high) / 2, high: high, currency: currency))
    }

    private func plan(_ a: Brettstufe, _ b: Brettstufe, _ c: Brettstufe, ende: Double = 600) -> Klotzplan? {
        Klotzplan(stufen: [a, b, c], skala: Preisskala(ende: ende, currency: "EUR"))
    }

    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
        XCTAssertTrue(Loeschen.ownKeys.contains(LookVariant.storageKey))
    }

    /// Jeder Klotz liegt genau über seiner Spanne, das Stück im Teil, den kein anderer Zustand hat.
    func testBlocksCoverTheirRange() throws {
        let plan = try XCTUnwrap(Klotzplan.von(try demo()))
        XCTAssertEqual(plan.kloetze.map(\.id), Valuation.stages)
        XCTAssertEqual(plan.skala.ende, 600)
        let used = plan.kloetze[1], good = plan.kloetze[2]
        XCTAssertEqual(used.von, 0.25, accuracy: 0.001)
        XCTAssertEqual(used.bis, 400.0 / 600, accuracy: 0.001)
        XCTAssertEqual(used.frei.upperBound, good.von, accuracy: 0.001)
        XCTAssertEqual(good.von, 0.5, accuracy: 0.001)
        XCTAssertLessThan(used.mitte, good.von, "300 € bleibt frei")
    }

    func testFallsBackToTheShelf() throws {
        let low = stufe("damaged", 40, 100), mid = stufe("used", 150, 400), top = stufe("very_good", 300, 600)
        XCTAssertNotNil(plan(low, mid, top))
        XCTAssertNil(Klotzplan(stufen: [mid], skala: Preisskala(ende: 600, currency: "EUR")), "nur ein Zustand")
        XCTAssertNil(plan(stufe("damaged", 10, 20), mid, top), "zu schmal")
        XCTAssertNil(plan(low, mid, stufe("very_good", 200, 600)), "überlappt stark")
        XCTAssertNil(plan(low, mid, stufe("very_good", 100, 300)), "sehr gut unter gebraucht")
        XCTAssertNil(plan(low, mid, stufe("very_good", 300, 600, "USD")), "andere Währung")
        XCTAssertNil(plan(stufe("damaged", 0, 0), mid, top), "ohne Betrag")
        var unclear = try demo()
        unclear.valueConfidence = "low"
        XCTAssertNil(Klotzplan.von(unclear))
        var missing = try demo()
        missing.valueByCondition = nil
        XCTAssertNil(Klotzplan.von(missing))
    }

    /// Die Höhe zeigt nur die Reihenfolge: gleiche Stufen, unabhängig vom Betrag, und der nächste Klotz schaut immer hervor.
    func testHeightIsOnlyTheOrder() {
        for schirm in [667, 812, 852, 912, 956] as [CGFloat] {
            let masse = Klotzmasse(szene: Klotzmasse.szene(bildschirm: schirm))
            let eins = masse.hoehe(1) - masse.hoehe(0), zwei = masse.hoehe(2) - masse.hoehe(1)
            XCTAssertEqual(eins, zwei, accuracy: 0.001)
            XCTAssertGreaterThan(eins, masse.tiefe)
            XCTAssertGreaterThan(masse.stueck, 75, "\(schirm)")
            XCTAssertLessThanOrEqual(masse.stand(2) + masse.stueck, masse.szene + 0.001)
        }
    }

    func testTapFindsTheBlock() throws {
        let plan = try XCTUnwrap(Klotzplan.von(try demo()))
        let masse = Klotzmasse(szene: 262)
        XCTAssertEqual(plan.treffer(0.1, hoehe: 5, masse: masse), "damaged")
        XCTAssertEqual(plan.treffer(0.3, hoehe: 20, masse: masse), "used")
        XCTAssertEqual(plan.treffer(0.6, hoehe: 20, masse: masse), "used", "vorn liegt der niedrigere")
        XCTAssertEqual(plan.treffer(0.6, hoehe: 84, masse: masse), "very_good", "darüber schaut der höhere hervor")
        XCTAssertEqual(plan.treffer(0.9, hoehe: 20, masse: masse), "very_good")
        XCTAssertEqual(plan.treffer(0.02, hoehe: 200, masse: masse), "damaged", "daneben zählt der nächste")
    }

    func testFootFitsTheBlock() {
        XCTAssertEqual(StueckAufBrett.faktor(fuss: 50, platz: 80), 1)
        XCTAssertEqual(StueckAufBrett.faktor(fuss: 100, platz: 80), 0.8, accuracy: 0.001)
        XCTAssertEqual(StueckAufBrett.faktor(fuss: 400, platz: 40), 0.4, accuracy: 0.001)
    }

    /// Die Zeit bleibt eine Vermutung; für einen anderen Zustand steht da, wofür der Preis gilt.
    func testPeriodStaysAGuess() throws {
        let analysis = try demo()
        XCTAssertEqual(Valuation.zustandszeile(analysis, stage: "used"), T("inv.result.period", analysis.period.label))
        XCTAssertTrue(Valuation.zustandszeile(analysis, stage: "damaged").contains(T("vitrine.damaged")))
    }
}
