import CoreGraphics
import PhotoCore
import SwiftUI
import XCTest
@testable import Lichtprobe

/// Neuer Befund (`LookVariant.bold`): Das gerichtete Foto steht zuerst da, das Original liegt klein darin.
final class ErgebnisZuerstTests: XCTestCase {
    private struct Geraet { let breite: CGFloat, ganz: CGFloat, uhr: CGFloat }
    private let geraete = [Geraet(breite: 375, ganz: 667, uhr: 20), Geraet(breite: 393, ganz: 852, uhr: 59), Geraet(breite: 440, ganz: 956, uhr: 62)]
    private let formen: [CGSize] = [(900, 1200), (1200, 900), (1200, 800), (1000, 1000), (900, 1600), (1600, 900), (3000, 1000), (1170, 2532)]
        .map { (w: Int, h: Int) in CGSize(width: w, height: h) }

    private func platz(_ form: CGSize, _ g: Geraet, gross: Bool = false, inhalt: CGFloat = 270) -> FotoPlatz {
        FotoMass.platzErgebnis(form, breite: g.breite, ganz: g.ganz, uhr: g.uhr, gross: gross, inhalt: inhalt)
    }

    func testNurWoDasErgebnisEtwasZeigt() {
        XCTAssertTrue(BefundSeite.ergebnisZuerst(neu: true, fertig: false, geaendert: false, richtbar: true))
        XCTAssertTrue(BefundSeite.ergebnisZuerst(neu: true, fertig: true, geaendert: true, richtbar: false), "von Hand geändert")
        XCTAssertFalse(BefundSeite.ergebnisZuerst(neu: true, fertig: false, geaendert: false, richtbar: false), "alles gut, unscharf, Farbe")
        XCTAssertFalse(BefundSeite.ergebnisZuerst(neu: true, fertig: true, geaendert: false, richtbar: true), "ganz auf Original")
        XCTAssertFalse(BefundSeite.ergebnisZuerst(neu: false, fertig: true, geaendert: true, richtbar: true), "Bisher bleibt")
    }

    /// Nie beschnitten, immer im Bild, und darunter bleibt der verlangte Platz.
    func testFotoStehtGanzDa() {
        for g in geraete {
            for form in formen {
                for gross in [false, true] {
                    let p = platz(form, g, gross: gross)
                    XCTAssertEqual(p.flaeche.width / p.flaeche.height, form.width / form.height, accuracy: 0.01, "\(form) \(g)")
                    XCTAssertLessThanOrEqual(p.flaeche.width, g.breite + 0.01)
                    XCTAssertLessThanOrEqual(p.unten, g.ganz * 0.63 + 0.01, "\(form) \(g)")
                    if !gross { XCTAssertLessThanOrEqual(p.unten, g.ganz - 270 + 0.01, "\(form) \(g)") }
                    if p.rechts { XCTAssertGreaterThanOrEqual(g.breite - p.flaeche.width, FotoMass.spalte - 0.01, "neben dem Zurück-Knopf") }
                }
            }
        }
    }

    func testHochformatRandlosUndAufDemKleinenIPhoneRechts() {
        let hoch = CGSize(width: 900, height: 1200)
        XCTAssertTrue(platz(hoch, geraete[1]).randlos)
        XCTAssertEqual(platz(hoch, geraete[1]).flaeche.width, 393, accuracy: 0.01)
        let klein = platz(hoch, geraete[0])
        XCTAssertTrue(klein.rechts)
        XCTAssertGreaterThan(klein.flaeche.width, 270, "deutlich größer als bisher (239)")
        XCTAssertTrue(platz(CGSize(width: 1200, height: 900), geraete[0]).randlos)
    }

    /// Mehr Hinweise machen das Foto kleiner, statt selbst unter den Knopf zu rutschen.
    func testHinweiseGehenVor() {
        let hoch = CGSize(width: 900, height: 1200)
        for g in geraete {
            XCTAssertLessThan(platz(hoch, g, inhalt: 400).unten, platz(hoch, g, inhalt: 270).unten)
            XCTAssertGreaterThanOrEqual(platz(hoch, g, inhalt: 5000).unten, g.ganz * 0.35, "bleibt erkennbar, dann rollt die Seite")
        }
    }

    /// Das kleine Original zeigt das ganze Bild, liegt auf der Höhe des Fotos und unter dem Zurück-Knopf.
    func testKleinesOriginalLiegtImBild() throws {
        for g in geraete {
            for form in formen {
                for inhalt in [270, 420] as [CGFloat] {
                    let p = platz(form, g, inhalt: inhalt)
                    let r = try XCTUnwrap(FotoMass.kleinesOriginal(form, platz: p, breite: g.breite, uhr: g.uhr))
                    XCTAssertEqual(r.width / r.height, form.width / form.height, accuracy: 0.01)
                    XCTAssertEqual(r.minX, 20)
                    XCTAssertGreaterThanOrEqual(r.minY, 0, "\(form) \(g)")
                    XCTAssertLessThan(r.maxY, p.flaeche.height)
                    XCTAssertGreaterThanOrEqual(p.oben + r.minY, g.uhr + 46, "nicht unter dem Zurück-Knopf: \(form) \(g)")
                }
            }
        }
        let flach = CGSize(width: 4000, height: 800)
        XCTAssertNil(FotoMass.kleinesOriginal(flach, platz: platz(flach, geraete[1]), breite: 393, uhr: 59), "zu flach: ein Satz statt des Bildes")
        XCTAssertFalse(FotoMass.zeigtKlein(.zero))
    }

    func testKleinesOriginalVerdecktKeinGesicht() throws {
        let form = CGSize(width: 900, height: 1200), g = geraete[1], p = platz(form, g)
        let links = CGRect(x: 0.05, y: 0.1, width: 0.25, height: 0.2), oben = CGRect(x: 0.1, y: 0.7, width: 0.25, height: 0.2)
        let r = try XCTUnwrap(FotoMass.kleinesOriginal(form, platz: p, breite: g.breite, uhr: g.uhr, gesicht: links))
        XCTAssertEqual(r.maxX, 373, accuracy: 0.01)
        let s = try XCTUnwrap(FotoMass.kleinesOriginal(form, platz: p, breite: g.breite, uhr: g.uhr, gesicht: oben))
        XCTAssertEqual(s.minX, 20)
    }

    /// „Vorher …“ nennt nur, was jetzt wirklich gerichtet ist.
    func testVorherBehauptetNichts() {
        let dunkel = Befund(art: .dunkel, wert: 2), schief = Befund(art: .horizont, wert: 2.5), person = Befund(art: .gesichtImSchatten, wert: 1.5)
        let beide = Korrektur.vorschlag(fuer: [dunkel, schief])
        XCTAssertEqual(BefundText.vorher([dunkel, schief], korrektur: beide), T("vorher.dunkel.horizont"))
        XCTAssertEqual(BefundText.vorher([dunkel, schief], korrektur: Korrektur(belichtung: 2)), T("vorher.dunkel"))
        XCTAssertEqual(BefundText.vorher([schief], korrektur: Korrektur(drehungGrad: -2.5)), T("vorher.horizont"))
        XCTAssertEqual(BefundText.vorher([person], korrektur: Korrektur(schatten: 1.5)), T("vorher.gesichtImSchatten"))
        XCTAssertNil(BefundText.vorher([dunkel], korrektur: Korrektur(kontrast: 20)))
        for art in ["dunkel", "hell", "gesichtImSchatten"] {
            for schluessel in ["vorher.\(art)", "vorher.\(art).horizont"] { XCTAssertNotEqual(T(schluessel), schluessel) }
        }
    }

    /// Der Vorschlag steht nur da; gesichert ist nichts, und das Original ist unberührt.
    @MainActor
    func testVorschlagZeigenSichertNichts() async {
        let p = Pruefung()
        await p.beispielLaden()
        let original = p.original, vorschau = p.vorschauBild
        p.vorschlagZeigen()
        XCTAssertNotNil(p.gerichtet)
        XCTAssertTrue(p.gerichtet === p.vorschlagBild)
        XCTAssertTrue(p.istVorschlag)
        XCTAssertFalse(p.gesichert)
        XCTAssertNil(p.eintrag)
        XCTAssertTrue(p.original === original)
        XCTAssertTrue(p.vorschauBild === vorschau)
    }

    /// Zurück von einer eigenen Einstellung: Der Vorschlag steht wieder da, die eigene lässt sich zurückholen.
    @MainActor
    func testZurueckBehaeltDieEigeneEinstellung() async {
        let p = Pruefung()
        await p.beispielLaden()
        p.vorschlagZeigen()
        let eigene = Korrektur(belichtung: 1)
        p.uebernehmen(eigene)
        await p.richten()
        XCTAssertFalse(p.istVorschlag)
        p.zumBefund()
        p.vorschlagZeigen()
        XCTAssertTrue(p.istVorschlag)
        XCTAssertNotNil(p.gerichtet)
        XCTAssertEqual(p.verworfen, eigene)
    }

    /// Ohne etwas zu richten entsteht kein Ergebnis.
    @MainActor
    func testAllesGutZeigtKeinErgebnis() async {
        let p = Pruefung()
        await p.beispielLaden(Bildwerk.beispiel("see"))
        p.vorschlagZeigen()
        XCTAssertNil(p.gerichtet)
    }
}
