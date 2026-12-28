import XCTest
import SwiftData
import CoreImage
import CoreImage.CIFilterBuiltins
import ImageIO
@testable import Lichtprobe

/// Von Hand: Kontrast, Sättigung und Wärme ohne Befund, und Zuschneiden. Alles an wirklich gerechneten Bildern gemessen.
final class VonHandTests: XCTestCase {
    private let labor = Bildwerk.labor

    private func flaeche(_ r: Double, _ g: Double, _ b: Double, _ groesse: CGSize = CGSize(width: 320, height: 240)) -> CIImage {
        CIImage(color: CIColor(red: r, green: g, blue: b)).cropped(to: CGRect(origin: .zero, size: groesse))
    }

    /// Mittlere Bildwerte (0…1) nach der Korrektur.
    private func farbe(_ bild: CIImage, _ k: Korrektur) -> [Double] {
        let f = CIFilter.areaAverage()
        f.inputImage = labor.anwenden(k, auf: bild)
        f.extent = bild.extent
        var px = [Float](repeating: 0, count: 4)
        labor.context.render(f.outputImage!, toBitmap: &px, rowBytes: 16, bounds: CGRect(x: 0, y: 0, width: 1, height: 1),
                             format: .RGBAf, colorSpace: CGColorSpace(name: CGColorSpace.sRGB))
        return px.prefix(3).map(Double.init)
    }

    // MARK: FM2 Kontrast, Sättigung, Wärme

    func testJedeStufeWirktInDieRichtigeRichtung() {
        let dunkel = flaeche(0.25, 0.25, 0.25), hell = flaeche(0.75, 0.75, 0.75), bunt = flaeche(0.65, 0.45, 0.35)
        let messungen: [(BefundArt, (Korrektur) -> Double)] = [
            (.kontrast, { self.farbe(hell, $0)[1] - self.farbe(dunkel, $0)[1] }),
            (.saettigung, { let f = self.farbe(bunt, $0); return f[0] - f[2] }),
            (.zuBlau, { let f = self.farbe(bunt, $0); return f[0] / f[2] })
        ]
        for (art, messen) in messungen {
            let werte = Korrektur.probestreifen(art, vorschlag: 0).map(messen)
            for i in 1..<5 { XCTAssertGreaterThan(werte[i], werte[i - 1] + 0.005, "\(art) Stufe \(i): \(werte)") }
        }
    }

    func testNullIstUnveraendert() {
        for art in [BefundArt.kontrast, .saettigung, .zuBlau] {
            XCTAssertEqual(Korrektur().mit(art, 0), Korrektur(), "\(art)")
            XCTAssertEqual(Korrektur.probestreifen(art, vorschlag: 0)[2], Korrektur(), "\(art)")
        }
        let bunt = flaeche(0.65, 0.45, 0.35)
        for (a, b) in zip(farbe(bunt, Korrektur()), [0.65, 0.45, 0.35]) { XCTAssertEqual(a, b, accuracy: 0.01) }
    }

    func testSchwarzUndWeissBleibenStehen() {
        for prozent in [-50.0, 50] {
            XCTAssertEqual(farbe(flaeche(1, 1, 1), Korrektur(kontrast: prozent))[1], 1, accuracy: 0.01)
            XCTAssertEqual(farbe(flaeche(0, 0, 0), Korrektur(kontrast: prozent))[1], 0, accuracy: 0.01)
        }
        let grau = farbe(flaeche(0.65, 0.45, 0.35), Korrektur(saettigung: -100))
        XCTAssertEqual(grau[0], grau[2], accuracy: 0.01, "ganz links ist schwarzweiß")
    }

    func testWerteStehenInWortenDa() {
        XCTAssertEqual(BefundText.einstellung(20, .kontrast), "20\u{00A0}% " + T("regler.mehr"))
        XCTAssertEqual(BefundText.einstellung(-30, .saettigung), "30\u{00A0}% " + T("regler.weniger"))
        XCTAssertEqual(BefundText.streifen(0, art: .kontrast, vorschlag: 0), T("streifen.viel.weniger"))
        XCTAssertEqual(BefundText.streifen(3, art: .saettigung, vorschlag: 0), T("streifen.etwas.mehr"))
        XCTAssertEqual(BefundText.mass(Korrektur(kontrast: 20)), T("punkt.kontrast") + "\u{00A0}+20\u{00A0}%")
    }

    // MARK: Alte Einträge

    func testAlteEintraegeLadenWeiter() throws {
        let alt = Data(#"{"drehungGrad":-2.4,"belichtung":1,"schatten":0,"waerme":0}"#.utf8)
        XCTAssertEqual(try JSONDecoder().decode(Korrektur.self, from: alt), Korrektur(drehungGrad: -2.4, belichtung: 1))
        var neu = Korrektur(kontrast: 20, saettigung: -30)
        neu.ausschnitt = Ausschnitt(x: 0.1, y: 0.2, breite: 0.5, hoehe: 0.6)
        XCTAssertEqual(try JSONDecoder().decode(Korrektur.self, from: JSONEncoder().encode(neu)), neu)
    }

    // MARK: FM1 Zuschneiden

    private func zugeschnitten(_ form: ZuschnittForm, _ groesse: CGSize) throws -> Korrektur {
        var k = Korrektur()
        k.ausschnitt = Ausschnitt.groesster(try XCTUnwrap(form.verhaeltnis(groesse)), bild: groesse)
        return k
    }

    private func masse(_ daten: Data) throws -> [Int] {
        let src = try XCTUnwrap(CGImageSourceCreateWithData(daten as CFData, nil))
        let bild = try XCTUnwrap(CGImageSourceCreateImageAtIndex(src, 0, nil))
        return [bild.width, bild.height]
    }

    func testGesicherteDateiHatDasFormat() throws {
        let groesse = CGSize(width: 4000, height: 3000), bild = flaeche(0.4, 0.5, 0.6, groesse)
        let faelle: [(ZuschnittForm, [Int])] = [(.quadrat, [3000, 3000]), (.hoch45, [2400, 3000]), (.hoch916, [1688, 3000]), (.original, [4000, 3000])]
        for (form, soll) in faelle {
            let datei = try XCTUnwrap(Bildwerk.datei(try zugeschnitten(form, groesse), original: bild, quelle: nil))
            XCTAssertEqual(try masse(datei.daten), soll, "\(form)")
        }
        // Zusammen mit dem Drehen.
        var schief = try zugeschnitten(.quadrat, groesse)
        schief.drehungGrad = 3
        XCTAssertEqual(try masse(try XCTUnwrap(Bildwerk.datei(schief, original: bild, quelle: nil)).daten), [3000, 3000])
    }

    /// Oben links ist oben links, auch bei Core Image mit dem Ursprung unten.
    func testAusschnittLiegtAnDerRichtigenStelle() {
        let rot = flaeche(1, 0, 0, CGSize(width: 200, height: 100)).transformed(by: CGAffineTransform(translationX: 0, y: 100))
        let bild = rot.composited(over: flaeche(0, 0, 1, CGSize(width: 200, height: 200)))
        var k = Korrektur()
        k.ausschnitt = Ausschnitt(x: 0, y: 0, breite: 1, hoehe: 0.5)
        let oben = labor.anwenden(k, auf: bild)
        XCTAssertEqual(oben.extent, CGRect(x: 0, y: 0, width: 200, height: 100))
        XCTAssertGreaterThan(farbe(oben, Korrektur())[0], 0.95, "oben ist rot")
        XCTAssertLessThan(farbe(oben, Korrektur())[2], 0.05)
    }

    @MainActor
    func testRueckgaengigStelltDasOriginalHer() async throws {
        let foto = try XCTUnwrap(Bildwerk.jpeg(Bildwerk.beispiel("markt", licht: 0, kante: 1000))), p = Pruefung()
        let geladen = await p.laden { foto }
        XCTAssertTrue(geladen)
        let voll = try XCTUnwrap(p.vorschauBild?.size)
        var k = Korrektur()
        k.ausschnitt = Ausschnitt.groesster(1, bild: voll)
        p.uebernehmen(k)
        await p.richten()
        let klein = try XCTUnwrap(p.gerichtet?.size)
        XCTAssertEqual(klein.width, klein.height, accuracy: 1)
        XCTAssertEqual(BefundText.ergebnisSatz([], korrektur: k), T("jetzt.zugeschnitten"))

        p.uebernehmen(k.ohneAusschnitt)
        await p.richten()
        XCTAssertEqual(p.gerichtet?.size, voll)
        XCTAssertEqual(p.korrektur, Korrektur())
        XCTAssertEqual(p.quelle, foto, "die Originaldaten ändern sich nie")
        p.zumBefund()
        XCTAssertNil(p.korrektur.ausschnitt)
    }

    @MainActor
    func testArchivZeigtBeideFassungenGleichGross() async throws {
        let foto = try XCTUnwrap(Bildwerk.jpeg(Bildwerk.beispiel("markt", licht: 0, kante: 1000))), p = Pruefung()
        await p.laden { foto }
        var k = Korrektur(belichtung: 1)
        k.ausschnitt = Ausschnitt(x: 0.2, y: 0.1, breite: 0.5, hoehe: 0.5)
        let fertig = await p.archivEintrag(k)
        let eintrag = try XCTUnwrap(fertig)
        XCTAssertEqual(try masse(eintrag.vorher), try masse(eintrag.nachher))
        XCTAssertEqual(eintrag.korrektur, k)
        let streifen = Bildwerk.streifen(k, von: try XCTUnwrap(Bildwerk.bild(aus: eintrag.vorher)))
        XCTAssertEqual(Set(streifen.map(\.size.width)).count, 1, "nicht ein zweites Mal zugeschnitten")
    }

    func testSerieBleibtUnbeschnitten() throws {
        let foto = Bildwerk.beispiel("meer")
        for mitFarbe in [false, true] {
            let k = Korrektur.vorschlag(fuer: BefundRegeln.befunde(aus: labor.messen(foto)), mitFarbe: mitFarbe)
            XCTAssertNil(k.ausschnitt)
            XCTAssertEqual(labor.anwenden(k, auf: foto).extent, foto.extent)
        }
    }

    // MARK: Rahmen ziehen

    func testRahmenBleibtImFotoUndImFormat() throws {
        let bild = CGSize(width: 4000, height: 3000), q = Ausschnitt.anteilig(1, bild: bild)
        let start = Ausschnitt.groesster(1, bild: bild)
        XCTAssertEqual(start, Ausschnitt(x: 0.125, y: 0, breite: 0.75, hoehe: 1))
        let ecken: [Ausschnitt.Griff] = [[.links, .oben], [.rechts, .oben], [.links, .unten], [.rechts, .unten]]
        for griff in ecken + [Ausschnitt.Griff()] {
            for dx in [-0.9, -0.3, 0.2, 0.9] {
                for dy in [-0.9, 0.1, 0.9] {
                    let a = start.gezogen(griff, dx: dx, dy: dy, verhaeltnis: q)
                    XCTAssertEqual(a.breite / a.hoehe, q, accuracy: 0.0001, "bleibt quadratisch")
                    XCTAssertGreaterThanOrEqual(min(a.x, a.y), -0.0001)
                    XCTAssertLessThanOrEqual(max(a.x + a.breite, a.y + a.hoehe), 1.0001)
                    XCTAssertGreaterThanOrEqual(min(a.breite, a.hoehe), Ausschnitt.kleinste - 0.0001)
                }
            }
        }
        let frei = Ausschnitt.ganz.gezogen([.rechts], dx: -0.4, dy: 0.3, verhaeltnis: nil)
        XCTAssertEqual(frei.breite, 0.6, accuracy: 0.0001)
        XCTAssertEqual(frei.hoehe, 1, "eine Seite ändert nur diese Seite")
        XCTAssertTrue(Ausschnitt.ganz.istGanz)
        XCTAssertFalse(frei.istGanz)
    }

    func testGriffErkenntEckeSeiteUndMitte() {
        let r = CGRect(x: 50, y: 50, width: 200, height: 200)
        XCTAssertEqual(Ausschnitt.griff(bei: CGPoint(x: 52, y: 48), rahmen: r, seiten: false), [.links, .oben])
        XCTAssertEqual(Ausschnitt.griff(bei: CGPoint(x: 248, y: 150), rahmen: r, seiten: true), [.rechts])
        XCTAssertEqual(Ausschnitt.griff(bei: CGPoint(x: 248, y: 150), rahmen: r, seiten: false), [], "bei festem Format verschiebt die Seite")
        XCTAssertEqual(Ausschnitt.griff(bei: CGPoint(x: 150, y: 150), rahmen: r, seiten: true), [])
        XCTAssertNil(Ausschnitt.griff(bei: CGPoint(x: 5, y: 5), rahmen: r, seiten: true))
    }
}
