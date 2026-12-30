import XCTest
import CoreImage
import SwiftData
@testable import Lichtprobe

/// Spitzenplan 30.12.2026: nichts geht still verloren, Daten bleiben gregorianisch.
final class SpitzenTests: XCTestCase {
    /// Wiederöffnen nach App-Ende: Das Ergebnis kommt erst, wenn die Seite schon steht. Dann müssen Linie und Griff verschwinden.
    func testWiederGeoeffnetesErgebnisStehtRuhig() {
        XCTAssertTrue(BefundSeite.ruheNachholen(fertig: true, still: false, rechnet: false))
        XCTAssertFalse(BefundSeite.ruheNachholen(fertig: true, still: false, rechnet: true), "beim Richten läuft die Linie selbst")
        XCTAssertFalse(BefundSeite.ruheNachholen(fertig: true, still: true, rechnet: false))
        XCTAssertFalse(BefundSeite.ruheNachholen(fertig: false, still: false, rechnet: false))
    }

    @MainActor
    func testZurueckBehaeltDieEigeneEinstellung() async {
        let p = Pruefung()
        await p.beispielLaden()
        var eigene = p.korrektur
        eigene.ausschnitt = Ausschnitt(x: 0.1, y: 0.1, breite: 0.5, hoehe: 0.5)
        p.uebernehmen(eigene)
        p.zumBefund()
        XCTAssertEqual(p.verworfen, eigene, "der Zuschnitt lässt sich zurückholen")
        XCTAssertNil(p.korrektur.ausschnitt)
        p.uebernehmen(eigene)
        XCTAssertNil(p.verworfen)
        p.uebernehmen(Korrektur.vorschlag(fuer: p.befunde, mitFarbe: false))
        p.zumBefund()
        XCTAssertNil(p.verworfen, "der Vorschlag selbst ist nichts Eigenes")
    }

    @MainActor
    func testGeloeschtesKommtUnveraendertZurueck() throws {
        let ort = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).store")
        let lager = try ModelContainer(for: Abzug.self, configurations: ModelConfiguration(url: ort))
        let datum = Date(timeIntervalSince1970: 1_700_000_000)
        let abzug = Abzug(datum: datum, vorher: Data([1]), nachher: Data([2]), punkte: ["horizont"], korrektur: Korrektur(drehungGrad: 2))
        lager.mainContext.insert(abzug)
        let kopie = AbzugKopie(abzug)
        lager.mainContext.delete(abzug)
        try lager.mainContext.save()
        lager.mainContext.insert(kopie.eintrag())
        let zurueck = try XCTUnwrap(try lager.mainContext.fetch(FetchDescriptor<Abzug>()).first)
        XCTAssertEqual(zurueck.datum, datum)
        XCTAssertEqual(zurueck.vorher, Data([1]))
        XCTAssertEqual(zurueck.nachher, Data([2]))
        XCTAssertEqual(zurueck.punkte, ["horizont"])
        XCTAssertEqual(zurueck.korrektur, Korrektur(drehungGrad: 2))
    }

    func testDatumsAnzeigeIstImmerGregorianisch() {
        var stil = Date.FormatStyle(date: .long, time: .omitted)
        stil.calendar = Calendar(identifier: .islamicUmmAlQura)
        XCTAssertEqual(AppSprache.datumsStil(stil).calendar.identifier, .gregorian)
    }
}
