import SwiftUI
import XCTest
@testable import Boerse

/// Neue Gestaltung des Depots (`LookVariant.bold`): der Schalter, die Flächen, Positionen ohne Kaufpreis, verborgene Beträge und der alte Stand.
final class FlaechenTests: XCTestCase {
    private func papier(_ isin: String, wert: Double, bezahlt: Double?, stand: Date = .now) -> PositionsDaten {
        PositionsDaten(isin: isin, name: "Papier " + isin, art: .aktie, stueck: 1, einstand: bezahlt ?? 0, kurs: wert, kursStand: stand,
                       einstandBekannt: bezahlt != nil)
    }

    private func tag(_ jahr: Int, _ monat: Int, _ tag: Int, _ stunde: Int = 12) throws -> Date {
        try XCTUnwrap(Calendar.app.date(from: DateComponents(year: jahr, month: monat, day: tag, hour: stunde)))
    }

    func testNeueGestaltungNurInTestversionen() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: true, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("", testBuild: true), .classic, "voreingestellt bleibt Bisher")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertTrue(DepotEinstellung.alleKeys.contains(LookVariant.storageKey), "„Alle Daten löschen“ nimmt die Wahl mit")
    }

    /// Breite mal Höhe ist überall derselbe Betrag je Punkt: Die Fläche ist wirklich der Wert heute.
    func testFlaecheIstDerWertHeute() throws {
        let f = Depotflaeche([papier("A", wert: 900, bezahlt: 600), papier("B", wert: 500, bezahlt: 500), papier("C", wert: 300, bezahlt: 400)], namen: [:])
        XCTAssertEqual(f.saeulen.map(\.lage), [.mehr, .gleich, .weniger])
        let felder = f.felder(breite: 306, hoehe: 150)
        XCTAssertEqual(felder.count, 3)
        let jeEuro: [CGFloat] = zip(felder, f.saeulen).map { feld, saeule in
            let hoehe: CGFloat = feld.grund.height + (feld.mehr?.height ?? 0)
            return feld.grund.width * hoehe / CGFloat(saeule.wert)
        }
        for wert in jeEuro { XCTAssertEqual(wert, jeEuro[0], accuracy: 0.001) }
        // Die höchste Säule reicht bis oben, die Linie liegt bei zwei Dritteln.
        XCTAssertEqual(try XCTUnwrap(felder[0].mehr).minY, 0, accuracy: 0.01)
        XCTAssertEqual(f.linie(hoehe: 150), 50, accuracy: 0.01)
        XCTAssertEqual(try XCTUnwrap(felder[2].fehlt).minY, 50, accuracy: 0.01)
        XCTAssertNil(felder[0].fehlt)
        XCTAssertNil(felder[2].mehr)
        XCTAssertEqual(felder[2].rechts, 306, accuracy: 0.01, "füllt die Breite")
    }

    /// Alles im Minus: Die Linie „bezahlt“ liegt ganz oben, nichts ragt darüber.
    func testAllesUnterDemKaufpreis() {
        let f = Depotflaeche([papier("A", wert: 80, bezahlt: 100), papier("B", wert: 60, bezahlt: 90)], namen: [:])
        XCTAssertEqual(f.linie(hoehe: 200), 0)
        XCTAssertFalse(f.enthaelt(.mehr))
        XCTAssertTrue(f.felder(breite: 300, hoehe: 200).allSatisfy { $0.mehr == nil && $0.fehlt != nil })
    }

    /// Ohne Kaufpreis gibt es weder Gewinn noch Verlust, auch wenn ein Kaufbeleg fehlt.
    func testOhneKaufpreisNieEinGewinn() {
        let f = Depotflaeche([papier("A", wert: 900, bezahlt: 600), papier("b", wert: 500, bezahlt: nil), papier("C", wert: 400, bezahlt: 100)], namen: [:], ohne: ["C"])
        XCTAssertEqual(f.saeulen.map(\.lage), [.mehr, .ohneKaufpreis, .ohneKaufpreis])
        let felder = f.felder(breite: 300, hoehe: 150)
        for feld in felder.dropFirst() {
            XCTAssertNil(feld.mehr)
            XCTAssertNil(feld.fehlt)
            XCTAssertEqual(feld.grund.minY, f.linie(hoehe: 150), accuracy: 0.01)
        }
        XCTAssertNil(Depotflaeche.bezahlt(papier("D", wert: 5, bezahlt: 0), ohne: []), "ein Kaufpreis von 0 ist keiner")
    }

    func testAbDerSechstenPositionEinRest() {
        let zwoelf: [PositionsDaten] = (0..<12).map { papier("P\($0)", wert: Double(1200 - $0 * 90), bezahlt: 500) }
        let f = Depotflaeche(zwoelf, namen: [:], rest: "7 weitere")
        XCTAssertEqual(f.saeulen.map(\.id), [0, 1, 2, 3, 4, 5])
        XCTAssertEqual(f.saeulen.last?.name, "7 weitere")
        XCTAssertEqual(f.saeulen.last?.bezahlt, 3500)
        XCTAssertEqual(f.saeulen.reduce(0) { $0 + $1.wert }, zwoelf.reduce(0) { $0 + $1.wert }, accuracy: 0.001)
        // Fehlt im Rest ein Kaufpreis, behauptet der Rest nichts.
        var luecke = zwoelf
        luecke[8].einstandBekannt = false
        XCTAssertEqual(Depotflaeche(luecke, namen: [:]).saeulen.last?.lage, .ohneKaufpreis)
    }

    func testEineEinzelnePosition() {
        XCTAssertFalse(Depotflaeche([], namen: [:]).lohnt)
        XCTAssertFalse(Depotflaeche([papier("A", wert: 630.5, bezahlt: 632)], namen: [:]).lohnt, "gleich nach dem Kauf: nur die Gebühr")
        XCTAssertFalse(Depotflaeche([papier("A", wert: 630, bezahlt: nil)], namen: [:]).lohnt)
        XCTAssertTrue(Depotflaeche([papier("A", wert: 700, bezahlt: 632)], namen: [:]).lohnt)
        XCTAssertFalse(Depotflaeche([papier("A", wert: 0, bezahlt: 632)], namen: [:]).lohnt, "ohne Kurs keine Fläche")
        XCTAssertTrue(Depotflaeche([], namen: [:]).felder(breite: 300, hoehe: 100).isEmpty)
    }

    /// Jede Säule hat eine eigene Nummer, auch wenn sie nur ein Strich ist: Keine zwei berühren sich, alle bleiben im Bild.
    func testNummernUnterJederSaeule() {
        let winzig: [PositionsDaten] = [papier("A", wert: 90_000, bezahlt: 80_000)] + (1..<9).map { papier("P\($0)", wert: Double(90 - $0), bezahlt: 50) }
        let f = Depotflaeche(winzig, namen: [:], rest: "4 weitere")
        let felder = f.felder(breite: 280, hoehe: 112)
        let mitten = Depotflaeche.nummernLagen(felder, breite: 280)
        XCTAssertEqual(mitten.count, 6)
        for (a, b) in zip(mitten, mitten.dropFirst()) { XCTAssertGreaterThanOrEqual(b - a, Depotflaeche.nummernBreite - 0.001) }
        XCTAssertLessThanOrEqual(mitten.last ?? 999, 280 - Depotflaeche.nummernBreite / 2 + 0.001)
        XCTAssertGreaterThanOrEqual(mitten.first ?? -1, Depotflaeche.nummernBreite / 2)
        XCTAssertEqual((0...5).map { Depotflaeche.nummer($0) }, ["1", "2", "3", "4", "5", "+"])
        XCTAssertTrue(Depotflaeche.nummernLagen([], breite: 280).isEmpty)
        // Breite Säulen: genau in der Mitte.
        let breit = Depotflaeche([papier("A", wert: 600, bezahlt: 500), papier("B", wert: 500, bezahlt: 500)], namen: [:]).felder(breite: 303, hoehe: 112)
        XCTAssertEqual(Depotflaeche.nummernLagen(breit, breite: 303), breit.map(\.grund.midX))
    }

    /// Erträge je Monat: wahre Verhältnisse auch neben einem Ausreißer, und der Betrag über der höchsten Säule bleibt im Bild.
    func testJahresSaeulenOhneMindesthoehe() {
        XCTAssertEqual(JahresSaeulen.saeule(365.4, groesster: 365.4, hoehe: 84), 84, accuracy: 0.001)
        XCTAssertEqual(JahresSaeulen.saeule(16.8, groesster: 365.4, hoehe: 84), 84 * 16.8 / 365.4, accuracy: 0.001)
        XCTAssertEqual(JahresSaeulen.saeule(0, groesster: 365.4, hoehe: 84), 0)
        XCTAssertEqual(JahresSaeulen.betragLinks(mitte: 14, weite: 60, breite: 335), 0)
        XCTAssertEqual(JahresSaeulen.betragLinks(mitte: 180, weite: 60, breite: 335), 150)
        XCTAssertEqual(JahresSaeulen.betragLinks(mitte: 321, weite: 60, breite: 335), 275)
    }

    /// Verborgene Beträge: alle gleich hoch, kein Mehr, kein Fehlen, keine Kaufpreise in der Breite.
    func testVerborgeneBetraegeVerratenNichts() {
        let a = Depotflaeche([papier("A", wert: 600, bezahlt: 100), papier("B", wert: 300, bezahlt: 900)], namen: [:])
        let b = Depotflaeche([papier("A", wert: 6000, bezahlt: 5000), papier("B", wert: 3000, bezahlt: nil)], namen: [:])
        let felder = a.felder(breite: 303, hoehe: 150, verborgen: true)
        XCTAssertEqual(felder, b.felder(breite: 303, hoehe: 150, verborgen: true), "nur der Anteil zählt")
        for feld in felder {
            XCTAssertEqual(feld.grund.height, 150)
            XCTAssertNil(feld.mehr)
            XCTAssertNil(feld.fehlt)
        }
        XCTAssertEqual(felder[0].grund.width, 200, accuracy: 0.01)
    }

    /// Jede Säule ist zu sehen und mit dem Finger zu treffen, auch die kleinste.
    func testSchmaleSaeulenSindZuTreffen() throws {
        let f = Depotflaeche([papier("A", wert: 90_000, bezahlt: 80_000), papier("B", wert: 200, bezahlt: 200), papier("C", wert: 9000, bezahlt: 9000)], namen: [:])
        let felder = f.felder(breite: 300, hoehe: 150)
        XCTAssertGreaterThan(try XCTUnwrap(felder.map(\.grund.width).min()), 3)
        for feld in felder { XCTAssertEqual(Depotflaeche.treffer(felder, x: feld.grund.midX), feld.id) }
        XCTAssertEqual(Depotflaeche.treffer(felder, x: felder[1].grund.midX - 10), 1, "knapp daneben zählt noch")
        XCTAssertEqual(Depotflaeche.treffer(felder, x: 5), 0)
        XCTAssertEqual(Depotflaeche.treffer(felder, x: 340), 2, "rechts neben der letzten Säule")
        XCTAssertNil(Depotflaeche.treffer([], x: 5))
    }

    @MainActor
    func testKurzesWortNurWoEsPasst() {
        XCTAssertEqual(Flaechenblatt.kurzwort("Vanguard FTSE All-World", breite: 120), "Vanguard")
        XCTAssertNil(Flaechenblatt.kurzwort("Vanguard FTSE All-World", breite: 30))
        XCTAssertNil(Flaechenblatt.kurzwort("", breite: 120))
    }

    func testAlterStand() throws {
        let jetzt = try tag(2026, 12, 23, 9)
        XCTAssertEqual(Depotflaeche.zuAlt(try tag(2026, 9, 30, 23), jetzt: jetzt), 84, "ganze Tage, die Uhrzeit zählt nicht")
        XCTAssertNil(Depotflaeche.zuAlt(try tag(2026, 12, 18), jetzt: jetzt))
        XCTAssertNil(Depotflaeche.zuAlt(try tag(2026, 10, 25), jetzt: jetzt), "59 Tage")
        XCTAssertEqual(Depotflaeche.zuAlt(try tag(2026, 10, 24), jetzt: jetzt), 60)
        XCTAssertNil(Depotflaeche.zuAlt(nil, jetzt: jetzt))
        XCTAssertNil(Depotflaeche.zuAlt(try tag(2027, 5, 1), jetzt: jetzt), "Uhr verstellt")
    }
}
