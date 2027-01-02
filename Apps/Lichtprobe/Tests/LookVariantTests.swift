import CoreGraphics
import CoreImage
import SwiftUI
import XCTest
@testable import Lichtprobe

/// Neue Gestaltung des Starts (`LookVariant.bold`): der Schalter, der Vergleich mit dem Beispiel und die Wörter im Befund.
final class LookVariantTests: XCTestCase {
    func testNeueGestaltungNurInTestversionen() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: true, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("", testBuild: true), .classic, "voreingestellt bleibt Bisher")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
    }

    func testGrosseSchriftRollt() {
        XCTAssertFalse(VergleichStart.rollt(.large, niedrig: true))
        XCTAssertTrue(VergleichStart.rollt(.xLarge, niedrig: true))
        XCTAssertFalse(VergleichStart.rollt(.xLarge, niedrig: false))
        XCTAssertTrue(VergleichStart.rollt(.accessibility5, niedrig: false))
    }

    /// Was unter dem Beispiel sofort steht, ist auch das, was die App dort misst.
    func testBeispielSagtWasDieAppMisst() throws {
        let anfang = VergleichStart.Stand.anfang, gemessen = VergleichStart.Stand.gemessen()
        XCTAssertEqual(BefundText.satz(anfang.fehler), BefundText.satz(gemessen.fehler))
        XCTAssertEqual(anfang.ergebnis, gemessen.ergebnis)
        XCTAssertFalse(anfang.eigen, "trägt die Marke „Beispiel“")
        let vorher = try XCTUnwrap(anfang.vorher), nachher = try XCTUnwrap(anfang.nachher)
        XCTAssertTrue(VergleichFoto.gleicheForm(vorher.size, nachher.size), "sonst passen die Hälften nicht aneinander")
        XCTAssertTrue(VergleichFoto.gleicheForm(vorher.size, Bildwerk.beispiel(AppRecipe.beispielFotoNeu).extent.size), "sonst liegt die Horizontlinie falsch")
        let horizont = try XCTUnwrap(gemessen.horizont)
        XCTAssertGreaterThan(abs(horizont.grad), 1.5, "links muss die Linie sichtbar schief sein")
    }

    /// Das Beispiel der neuen Gestaltung ist dunkel, aber nicht grau: gleicher Befund wie bisher, tiefere Schatten. Nach dem Richten ist alles weg.
    func testNeuesBeispielIstDunkelAberNichtFlau() throws {
        func tiefe(_ bild: CIImage) -> Double { Raster.anteil(Bildwerk.labor.raster(bild).leuchtdichten(), 0.1) }
        let alt = Bildwerk.beispiel(AppRecipe.beispielFoto), neu = Bildwerk.beispiel(AppRecipe.beispielFotoNeu)
        let befunde: [Befund] = BefundRegeln.befunde(aus: Bildwerk.labor.messen(neu))
        XCTAssertEqual(Set(befunde.map(\.art)), [.horizont, .dunkel])
        XCTAssertLessThan(tiefe(neu), tiefe(alt) * 0.6)
        let gerichtet = Bildwerk.labor.anwenden(Korrektur.vorschlag(fuer: befunde, mitFarbe: false), auf: neu)
        XCTAssertFalse(BefundRegeln.befunde(aus: Bildwerk.labor.messen(gerichtet)).contains { $0.reparierbar })
        // Das fertige Paar zeigt, was die App rechnet.
        let fertig = try XCTUnwrap(Bildwerk.fertigesPaar(AppRecipe.beispielFotoNeu))
        let gerechnet = try XCTUnwrap(Bildwerk.beispielPaar(AppRecipe.beispielFotoNeu, licht: 0, kante: 1200))
        for (a, b) in [(fertig.vorher, gerechnet.vorher), (fertig.nachher, gerechnet.nachher)] {
            let links = CIImage(cgImage: try XCTUnwrap(a.cgImage)), rechts = CIImage(cgImage: try XCTUnwrap(b.cgImage))
            XCTAssertEqual(tiefe(links), tiefe(rechts), accuracy: 0.02)
            XCTAssertEqual(LichtMass(Bildwerk.labor.raster(links)).median, LichtMass(Bildwerk.labor.raster(rechts)).median, accuracy: 0.03)
        }
    }

    /// Unter dem Foto stehen zwei verschiedene Sätze; beim eigenen Foto nur der linke.
    func testUnterschriftSagtAlles() throws {
        var stand = VergleichStart.Stand.anfang
        let ergebnis = try XCTUnwrap(stand.ergebnis)
        XCTAssertFalse(stand.fehler.isEmpty)
        XCTAssertFalse(ergebnis.isEmpty)
        XCTAssertNotEqual(BefundText.satz(stand.fehler), ergebnis)
        stand.eigen = true
        XCTAssertNil(stand.ergebnis, "die Restneigung ist nicht gespeichert")
        XCTAssertFalse(BefundText.satz(stand.fehler).isEmpty)
    }

    /// Die Horizontlinie läuft an beiden Enden weich aus, sonst sieht sie aus wie ein Kratzer.
    func testHorizontlinieHatWeicheEnden() {
        let enden = VergleichFoto.weicheEnden
        XCTAssertEqual(enden.first?.deckung, 0)
        XCTAssertEqual(enden.last?.deckung, 0)
        XCTAssertEqual(enden.map(\.ort), enden.map(\.ort).sorted())
        XCTAssertEqual(enden.map(\.deckung).max(), 1)
    }

    /// „Schräg richten“ klang wie das Gegenteil von „Gerade drehen“.
    func testPerspektiveHeisstNichtWieGeradeDrehen() {
        for key in ["entzerren.knopf.neu", "entzerren.knopf.kurz"] {
            XCTAssertNotEqual(T(key), key)
            XCTAssertNotEqual(T(key), BefundText.handlung(.horizont))
        }
    }
}
