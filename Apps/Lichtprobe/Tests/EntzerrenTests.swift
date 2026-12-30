import XCTest
import CoreImage
import ImageIO
@testable import Lichtprobe

/// Schräg richten mit vier Ecken, und jede Zeile einzeln an und aus.
final class EntzerrenTests: XCTestCase {
    private let labor = Bildwerk.labor

    private func foto(_ b: CGFloat = 400, _ h: CGFloat = 300) -> CIImage {
        CIImage(color: CIColor(red: 0.4, green: 0.4, blue: 0.4)).cropped(to: CGRect(x: 0, y: 0, width: b, height: h))
    }

    private let schraeg = Viereck(obenLinks: CGPoint(x: 0.25, y: 0.2), obenRechts: CGPoint(x: 0.75, y: 0.3),
                                  untenRechts: CGPoint(x: 0.8, y: 0.8), untenLinks: CGPoint(x: 0.2, y: 0.75))

    func testErgebnisIstEinRechteckAbNull() {
        let aus = labor.anwenden(Korrektur(viereck: schraeg), auf: foto())
        XCTAssertEqual(aus.extent.origin, .zero)
        XCTAssertGreaterThan(aus.extent.width, 100)
        XCTAssertGreaterThan(aus.extent.height, 80)
        XCTAssertLessThan(aus.extent.width, 400)
        XCTAssertLessThan(aus.extent.height, 300)
    }

    func testOhneViereckBleibtDieGroesse() {
        XCTAssertEqual(labor.anwenden(Korrektur(belichtung: 1), auf: foto()).extent, foto().extent)
    }

    func testEckeBleibtImFotoUndVierecKreuztNie() {
        let v = Viereck.anfang
        XCTAssertEqual(v.verschoben(0, nach: CGPoint(x: -1, y: -1)).obenLinks, .zero)
        XCTAssertEqual(v.verschoben(0, nach: CGPoint(x: 0.95, y: 0.95)), v, "überkreuzt: bleibt stehen")
        XCTAssertEqual(v.verschoben(1, nach: CGPoint(x: 0.1, y: 0.1)), v, "auf eine andere Ecke: bleibt stehen")
        XCTAssertEqual(v.verschoben(7, nach: .zero), v)
        XCTAssertTrue(v.gueltig)
        XCTAssertTrue(schraeg.gueltig)
    }

    func testGanzesFotoIstKeineAenderung() {
        let ganz = Viereck(obenLinks: .zero, obenRechts: CGPoint(x: 1, y: 0), untenRechts: CGPoint(x: 1, y: 1), untenLinks: CGPoint(x: 0, y: 1))
        XCTAssertTrue(ganz.istGanz)
        XCTAssertEqual(Korrektur().mitViereck(ganz), Korrektur())
    }

    func testNeueEckenLoesenZuschnittUndDrehungAb() {
        let alt = Korrektur(drehungGrad: -2, belichtung: 1, ausschnitt: Ausschnitt(x: 0.1, y: 0.1, breite: 0.5, hoehe: 0.5))
        let neu = alt.mitViereck(schraeg)
        XCTAssertEqual(neu, Korrektur(belichtung: 1, viereck: schraeg))
        XCTAssertEqual(neu.mitViereck(schraeg), neu, "dieselben Ecken ändern nichts")
        XCTAssertNil(neu.mitViereck(nil).viereck)
    }

    func testSpeichernUndAlteEintraege() throws {
        let k = Korrektur(belichtung: 1, viereck: schraeg)
        XCTAssertEqual(try JSONDecoder().decode(Korrektur.self, from: JSONEncoder().encode(k)), k)
        let alt = Data("{\"belichtung\":1}".utf8)
        XCTAssertNil(try JSONDecoder().decode(Korrektur.self, from: alt).viereck)
    }

    func testErgebnisSagtWasGeschah() {
        XCTAssertEqual(BefundText.ergebnisSatz([], korrektur: Korrektur(viereck: schraeg)), T("jetzt.entzerrt"))
        XCTAssertEqual(BefundText.mass(Korrektur(viereck: schraeg)), T("entzerren.mass"))
    }

    func testJedeSacheEinzelnAbschaltbar() {
        let befunde = [Befund(art: .horizont, wert: 3), Befund(art: .dunkel, wert: 1)]
        XCTAssertEqual(Korrektur.gewaehlt(befunde, stufe: 2), Korrektur(drehungGrad: -3, belichtung: 1))
        XCTAssertEqual(Korrektur.gewaehlt(befunde, stufe: 2, aus: [.horizont]), Korrektur(belichtung: 1))
        XCTAssertEqual(Korrektur.gewaehlt(befunde, stufe: 2, aus: [.dunkel]), Korrektur(drehungGrad: -3))
        XCTAssertEqual(Korrektur.gewaehlt(befunde, stufe: 2, aus: [.horizont, .dunkel]), Korrektur())
    }

    func testAndereFormWirdErkannt() {
        XCTAssertTrue(VergleichFoto.gleicheForm(CGSize(width: 1200, height: 900), CGSize(width: 400, height: 300)))
        XCTAssertFalse(VergleichFoto.gleicheForm(CGSize(width: 1200, height: 900), CGSize(width: 900, height: 900)))
    }
}
