import SwiftUI
import XCTest
@testable import Boerse

/// Neue Gestaltung des Depots (`LookVariant.bold`): der Schalter, die Kacheln mit ihren Namen, ganze Zeilen über der Menüleiste und der alte Stand.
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

    private func depot(_ werte: [Double], namen: [String] = []) -> Depotflaeche {
        let papiere: [PositionsDaten] = werte.enumerated().map { papier("P\($0.offset)", wert: $0.element, bezahlt: nil) }
        var je: [String: String] = [:]
        for (i, name) in namen.enumerated() { je["P\(i)"] = name }
        return Depotflaeche(papiere, namen: je, rest: "7 weitere")
    }

    private static let bilder: [CGSize] = [CGSize(width: 280, height: 150), CGSize(width: 335, height: 150), CGSize(width: 362, height: 240), CGSize(width: 400, height: 290)]

    /// Die Fläche jeder Kachel ist ihr Anteil am Wert heute, zusammen füllen sie das Bild, und keine liegt auf einer anderen.
    func testKachelnSindDieAnteile() {
        let f = depot([10_914, 6534, 5527.5, 2213, 2192])
        XCTAssertEqual(f.teile.reduce(0) { $0 + $1.anteil }, 100, accuracy: 0.001)
        for bild in Self.bilder { for streckung in [1, 1.6, 2.6] as [CGFloat] {
            let kacheln = f.kacheln(bild, streckung: streckung)
            XCTAssertEqual(kacheln.map(\.id), [0, 1, 2, 3, 4])
            XCTAssertEqual(kacheln.first?.feld.origin, .zero, "die größte links oben")
            for (teil, k) in zip(f.teile, kacheln) {
                XCTAssertTrue(k.feld.minX >= 0 && k.feld.minY >= 0 && k.feld.maxX <= bild.width + 0.01 && k.feld.maxY <= bild.height + 0.01, "\(bild) \(k)")
                // Die Fugen nehmen jeder Kachel einen Rand von 1,5.
                let soll: CGFloat = bild.width * bild.height * CGFloat(teil.anteil) / 100
                let mitRand: CGFloat = (k.feld.width + Depotflaeche.fuge) * (k.feld.height + Depotflaeche.fuge)
                XCTAssertLessThanOrEqual(k.feld.width * k.feld.height, soll + 0.5)
                XCTAssertGreaterThanOrEqual(mitRand, soll - 0.5)
            }
            for (i, a) in kacheln.enumerated() { for b in kacheln.dropFirst(i + 1) { XCTAssertFalse(a.feld.insetBy(dx: 0.5, dy: 0.5).intersects(b.feld), "\(bild)") } }
        } }
    }

    func testAbDerSechstenPositionEinRest() {
        let werte: [Double] = (0..<12).map { Double(1200 - $0 * 90) }
        let f = depot(werte)
        XCTAssertEqual(f.teile.map(\.id), [0, 1, 2, 3, 4, 5])
        XCTAssertEqual(f.teile.last?.name, "7 weitere")
        XCTAssertEqual(f.teile.reduce(0) { $0 + $1.wert }, werte.reduce(0, +), accuracy: 0.001)
    }

    func testEineEinzelnePosition() {
        XCTAssertFalse(depot([]).lohnt)
        XCTAssertFalse(depot([700]).lohnt, "eine Kachel sagt nichts")
        XCTAssertFalse(depot([700, 0]).lohnt, "ohne Kurs keine Kachel")
        XCTAssertTrue(depot([700, 300]).lohnt)
        XCTAssertTrue(depot([]).kacheln(CGSize(width: 300, height: 100)).isEmpty)
        XCTAssertNil(Depotflaeche.bezahlt(papier("D", wert: 5, bezahlt: 0), ohne: []), "ein Kaufpreis von 0 ist keiner")
        XCTAssertNil(Depotflaeche.bezahlt(papier("C", wert: 5, bezahlt: 4), ohne: ["C"]), "ein Kaufbeleg fehlt")
    }

    /// Jede Kachel trägt ihren Namen, ganz und lesbar, auf jedem iPhone, auch mit dem gemeinsamen Rest.
    @MainActor
    func testJedeKachelTraegtIhrenNamen() {
        let namen = ["Vanguard FTSE All-World", "iShares Core MSCI World", "Allianz SE", "Siemens AG", "Münchener Rück AG"]
        let fuenf = depot([10_914, 6534, 5527.5, 2213, 2192], namen: namen)
        let viele = depot([10_914, 6534, 5527.5, 2213, 2192, 2100, 1400, 1100, 900, 700, 600, 368.6], namen: namen)
        for bild in Self.bilder where bild.width > 300 {
            for (f, anzahl) in [(fuenf, 5), (viele, 6)] {
                let plan = Kachelplan.bester(f, bild)
                XCTAssertEqual(plan.schriften.count, anzahl, "\(bild) \(plan.schriften)")
                for schrift in plan.schriften.values { XCTAssertGreaterThanOrEqual(schrift.punkt, 11) }
            }
        }
        XCTAssertNil(Kachelschrift.passend("Vanguard FTSE All-World", CGSize(width: 30, height: 90)), "lieber nichts als ein halbes Wort")
        XCTAssertNil(Kachelschrift.passend("", CGSize(width: 120, height: 90)))
        XCTAssertEqual(Kachelschrift.passend("Vanguard FTSE All-World", CGSize(width: 90, height: 44))?.text, "Vanguard")
    }

    /// Auch die kleinste Position ist zu sehen und mit dem Finger zu treffen.
    func testKleineKachelnSindZuTreffen() {
        let kacheln = depot([90_000, 9000, 20]).kacheln(CGSize(width: 335, height: 150))
        XCTAssertEqual(kacheln.count, 3)
        for k in kacheln {
            XCTAssertGreaterThan(min(k.feld.width, k.feld.height), 14)
            XCTAssertEqual(Depotflaeche.treffer(kacheln, CGPoint(x: k.feld.midX, y: k.feld.midY)), k.id)
        }
        XCTAssertNil(Depotflaeche.treffer([], .zero))
    }

    /// Der erste Ausschnitt endet unter einer ganzen Zeile; das Bild wird dafür nur höher, nie niedriger.
    func testKeineZeileHalbUeberDerLeiste() {
        var lage = Kantenlage(oben: 100, unten: 340, grundhoehe: 240, zeilen: [400, 450, 500, 550])
        XCTAssertEqual(lage.zugabe(ausschnitt: 480), 30, "endet unter der zweiten Zeile")
        XCTAssertEqual(lage.zugabe(ausschnitt: 550), 0, "passt ganz")
        XCTAssertEqual(lage.zugabe(ausschnitt: 380), 0, "keine Zeile passt")
        // Dasselbe Ergebnis, wenn das Bild schon höher gezeichnet ist: Es schaukelt nicht.
        lage.unten += 30
        lage.zeilen = lage.zeilen.map { $0 + 30 }
        XCTAssertEqual(lage.zugabe(ausschnitt: 480), 30)
        XCTAssertEqual(Kantenlage(zeilen: [400, 900]).zugabe(ausschnitt: 480), 0, "Seite ohne Bild")
    }

    /// Über jeder Säule steht ihr Betrag, und keine zwei berühren sich.
    @MainActor
    func testBetraegeUeberDenSaeulen() {
        XCTAssertEqual(JahresSaeulen.wort(0.3, groesster: 200), "< 1")
        XCTAssertTrue(JahresSaeulen.wort(16.8, groesster: 365.4).contains("17"))
        for breite in [280, 335, 362] as [CGFloat] {
            let mitten: [CGFloat] = (0..<12).map { breite / 12 * (CGFloat($0) + 0.5) }
            let worte: [String] = Array(repeating: JahresSaeulen.wort(88, groesster: 88), count: 12)
            let punkt: CGFloat = JahresSaeulen.schrift(worte, mitten: mitten, breite: breite)
            XCTAssertGreaterThanOrEqual(punkt, 9)
            XCTAssertLessThanOrEqual(JahresSaeulen.weite(worte[0], punkt), breite / 12 + 2, "\(breite)")
        }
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
