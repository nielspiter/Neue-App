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
        XCTAssertEqual(plan.kloetze.map(\.schrift), [.rechts, .auf, .auf])
        XCTAssertEqual(plan.kanten, [40, 100, 150, 300, 400, 600])
    }

    /// Das Stück reicht nie über den Anfang des nächsten Klotzes („sehr gut“ beginnt bei 300 €) und nie über den Rand.
    func testPieceNeverCoversTheNextStart() throws {
        let narrow = plan(stufe("damaged", 5, 45), stufe("used", 95, 330), stufe("very_good", 300, 600))
        for plan in [try XCTUnwrap(Klotzplan.von(try demo())), try XCTUnwrap(narrow)] {
            for (index, klotz) in plan.kloetze.enumerated() {
                let platz = klotz.stueckplatz
                let next: CGFloat = index < 2 ? plan.kloetze[index + 1].von : 1
                XCTAssertGreaterThanOrEqual(platz.mitte - platz.breite / 2, -0.001, klotz.id)
                XCTAssertLessThanOrEqual(platz.mitte + platz.breite / 2, next + 0.001, klotz.id)
                XCTAssertGreaterThanOrEqual(platz.breite, 0.15, klotz.id)
            }
        }
    }

    func testNameStandsOnOrBesideItsBlock() {
        XCTAssertEqual(Klotzplan.schriftort(breite: 0.5, rechts: 0), .auf)
        XCTAssertEqual(Klotzplan.schriftort(breite: 0.1, rechts: 0.8), .rechts)
        XCTAssertEqual(Klotzplan.schriftort(breite: 0.25, rechts: 0), .auf)
        XCTAssertNil(Klotzplan.schriftort(breite: 0.1, rechts: 0.1))
    }

    func testFallsBackToTheShelf() throws {
        let low = stufe("damaged", 40, 100), mid = stufe("used", 150, 400), top = stufe("very_good", 300, 600)
        XCTAssertNotNil(plan(low, mid, top))
        XCTAssertNil(Klotzplan(stufen: [mid], skala: Preisskala(ende: 600, currency: "EUR")), "nur ein Zustand")
        XCTAssertNil(plan(stufe("damaged", 10, 20), mid, top), "zu schmal")
        XCTAssertNil(plan(low, mid, stufe("very_good", 200, 600)), "überlappt stark")
        XCTAssertNil(plan(low, stufe("used", 150, 400), stufe("very_good", 500, 590)), "kein Platz für Name und Spanne")
        XCTAssertNil(plan(stufe("damaged", 5, 45), stufe("used", 60, 300), top), "kein Platz für das Stück")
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

    /// Alle Klötze sind gleich hoch und verdecken sich nicht; jede Reihe ist groß genug zum Tippen und das Stück groß genug zum Erkennen.
    func testRowsAreEqualAndTappable() {
        for schirm in [667, 812, 852, 912, 956] as [CGFloat] {
            for schrift in [1, 1.6] as [CGFloat] {
                let masse = Klotzmasse(bildschirm: schirm, schrift: schrift)
                XCTAssertGreaterThanOrEqual(masse.reihe, 44)
                XCTAssertGreaterThan(masse.reihe, masse.vorn + masse.tiefe)
                XCTAssertEqual(masse.stand(2) - masse.stand(1), masse.reihe, accuracy: 0.001)
                XCTAssertGreaterThanOrEqual(masse.stueck(2), 74.9, "\(schirm)")
                XCTAssertGreaterThan(masse.stueck(0), masse.stueck(2))
            }
        }
        XCTAssertLessThanOrEqual(Klotzmasse(bildschirm: 667).szene, 210, "„So verkaufen“ soll ins erste Bild")
    }

    private func betrag(_ wert: CGFloat, _ breite: CGFloat) -> Kantenorte.Betrag { Kantenorte.Betrag(ort: wert / 600, breite: breite) }

    /// „gebraucht“: 150 € und 400 € stehen genau unter ihren Kanten, die übrigen nur, wo Platz ist.
    func testChosenEdgesComeFirst() throws {
        let leise = [betrag(600, 36), betrag(40, 16), betrag(100, 24), betrag(300, 24), betrag(0, 8)]
        let orte = Kantenorte(klein: betrag(150, 42), gross: betrag(400, 42), spanne: 84, leise: leise, breite: 335)
        XCTAssertEqual(orte.fett.count, 2)
        XCTAssertEqual(orte.fett[0] + 21, 335 * 0.25, accuracy: 0.01)
        XCTAssertEqual(orte.fett[1] + 21, 335 * 400.0 / 600, accuracy: 0.01)
        XCTAssertEqual(try XCTUnwrap(orte.leise[0]), 299, accuracy: 0.01)
        XCTAssertNil(orte.leise[2], "100 stünde an 150 €")
        XCTAssertNotNil(orte.leise[3])
        var belegt: [ClosedRange<CGFloat>] = orte.fett.map { $0...($0 + 42) }
        for (index, start) in orte.leise.enumerated() {
            guard let start else { continue }
            belegt.append(start...(start + leise[index].breite))
        }
        belegt.sort { $0.lowerBound < $1.lowerBound }
        for index in belegt.indices.dropFirst() {
            XCTAssertGreaterThanOrEqual(belegt[index].lowerBound, belegt[index - 1].upperBound + Kantenorte.luft - 0.01)
        }
    }

    /// „stark beschädigt“, 40 bis 100 €: zu schmal für zwei Beträge, also einer mitten darunter.
    func testNarrowRangeGetsOneAmount() {
        let orte = Kantenorte(klein: betrag(40, 34), gross: betrag(100, 42), spanne: 70, leise: [betrag(600, 36)], breite: 335)
        XCTAssertEqual(orte.fett.count, 1)
        XCTAssertEqual(orte.fett[0] + 35, 335 * 70.0 / 600, accuracy: 0.01)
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
