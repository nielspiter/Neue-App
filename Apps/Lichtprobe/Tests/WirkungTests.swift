import XCTest
import CoreImage
import CoreImage.CIFilterBuiltins
import ImageIO
import UIKit
import UniformTypeIdentifiers
@testable import Lichtprobe

/// Wendet Korrekturen wirklich auf Bilder an und misst danach noch einmal. Am 20.12.2026 fiel auf, dass „gerade richten“
/// und „wärmer“ verkehrt herum wirkten; reine Regel-Tests hatten das nicht gesehen.
final class WirkungTests: XCTestCase {
    private let labor = Bildwerk.labor

    private func flaeche(_ r: Double, _ g: Double, _ b: Double) -> CIImage {
        CIImage(color: CIColor(red: r, green: g, blue: b)).cropped(to: CGRect(x: 0, y: 0, width: 640, height: 480))
    }

    /// Gezeichnetes Meer, dessen Horizont nach rechts steigt (`hub` Pixel auf 1200).
    private func meer(hub: CGFloat) -> CIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let groesse = CGSize(width: 1200, height: 900)
        let bild = UIGraphicsImageRenderer(size: groesse, format: format).image { ctx in
            UIColor(red: 0.55, green: 0.66, blue: 0.78, alpha: 1).setFill()
            ctx.cgContext.fill(CGRect(origin: .zero, size: groesse))
            let meer = UIBezierPath()
            meer.move(to: CGPoint(x: 0, y: 500 + hub / 2))
            meer.addLine(to: CGPoint(x: 1200, y: 500 - hub / 2))
            meer.addLine(to: CGPoint(x: 1200, y: 900))
            meer.addLine(to: CGPoint(x: 0, y: 900))
            meer.close()
            UIColor(red: 0.27, green: 0.37, blue: 0.47, alpha: 1).setFill()
            meer.fill()
            // Wellen: Wasser ist unruhiger als der Himmel, wie auf echten Fotos.
            ctx.cgContext.saveGState()
            meer.addClip()
            UIColor(red: 0.34, green: 0.45, blue: 0.55, alpha: 1).setFill()
            for i in 0..<400 {
                ctx.cgContext.fill(CGRect(x: CGFloat(i * 197 % 1200), y: 510 + CGFloat(i * 89 % 385), width: 34, height: 3))
            }
            ctx.cgContext.restoreGState()
            UIColor(red: 0.86, green: 0.85, blue: 0.78, alpha: 1).setFill()
            ctx.cgContext.fillEllipse(in: CGRect(x: 820, y: 150, width: 110, height: 110))
            UIColor(red: 0.12, green: 0.14, blue: 0.17, alpha: 1).setFill()
            ctx.cgContext.fill(CGRect(x: 360, y: 300, width: 90, height: 330))
        }
        return CIImage(image: bild)!
    }

    /// Mittlere lineare Helligkeit eines Ausschnitts, unabhängig von der Messung der App.
    private func hell(_ bild: CIImage, in rect: CGRect) -> Double {
        let f = CIFilter.areaAverage()
        f.inputImage = bild
        f.extent = rect
        var px = [Float](repeating: 0, count: 4)
        labor.context.render(f.outputImage!, toBitmap: &px, rowBytes: 16, bounds: CGRect(x: 0, y: 0, width: 1, height: 1),
                             format: .RGBAf, colorSpace: CGColorSpace(name: CGColorSpace.linearSRGB))
        return 0.2126 * Double(px[0]) + 0.7152 * Double(px[1]) + 0.0722 * Double(px[2])
    }

    /// Steigung der Himmel-Meer-Grenze im Bild, unabhängig von der Messung der App (Grad, positiv = steigt nach rechts).
    private func kanteGrad(_ bild: CIImage) -> Double {
        func grenze(_ x: CGFloat) -> Double {
            var letzte = 1.0
            for y in stride(from: bild.extent.height - 220, to: 100, by: -1) {
                let h = hell(bild, in: CGRect(x: x, y: y, width: 4, height: 1))
                if h < 0.2 && letzte >= 0.2 { return Double(y) }
                letzte = h
            }
            return .nan
        }
        return atan2(grenze(1100) - grenze(100), 1000) * 180 / .pi
    }

    private func fotos(_ ordner: String) throws -> [URL] {
        let pfad = try XCTUnwrap(Bundle(for: Self.self).url(forResource: ordner, withExtension: nil))
        return (FileManager.default.enumerator(at: pfad, includingPropertiesForKeys: nil)?.compactMap { $0 as? URL }
            .filter { $0.pathExtension == "jpg" } ?? []).sorted { $0.path < $1.path }
    }
    /// 29 Alltagsfotos der Projekte (Teil des Eichsatzes).
    private func eichsatz() throws -> [URL] { try fotos("beispielfotos") }
    /// 27 Handyfotos, die beim Eichen der Regeln nicht benutzt wurden (docs/messung.md).
    private func pruefsatz() throws -> [URL] { try fotos("Pruefsatz") }

    /// Dasselbe Foto anders belichtet, wie es die Kamera als 8-Bit-Datei speichert (Zeichnung über Weiß ist verloren).
    private func belichtet(_ bild: CIImage, _ ev: Double) throws -> CIImage {
        let f = CIFilter.exposureAdjust()
        f.inputImage = bild
        f.ev = Float(ev)
        return CIImage(cgImage: try XCTUnwrap(labor.context.createCGImage(try XCTUnwrap(f.outputImage), from: bild.extent.integral,
                                                                           format: .RGBA8, colorSpace: CGColorSpace(name: CGColorSpace.sRGB))))
    }

    /// Mittlerer Abstand zweier Bilder in Bildwerten (0 = gleich).
    private func abstand(_ a: Raster, _ b: Raster) -> Double {
        guard a.werte.count == b.werte.count, !a.werte.isEmpty else { return 1 }
        var summe = 0.0
        for i in a.werte.indices {
            let d = Double(a.werte[i]) - Double(b.werte[i])
            summe += d * d
        }
        return (summe / Double(a.werte.count)).squareRoot()
    }

    private func arten(_ bild: CIImage) -> Set<BefundArt> { Set(BefundRegeln.befunde(aus: labor.messen(bild)).map(\.art)) }

    // MARK: Nach dem Richten ist der Befund weg (Fehler 5 der Nachprüfung), je Befundart

    private func pruefeWeg(_ bild: CIImage, _ art: BefundArt, _ text: String = "", file: StaticString = #filePath, line: UInt = #line) {
        let befunde = BefundRegeln.befunde(aus: labor.messen(bild))
        XCTAssertTrue(befunde.contains { $0.art == art }, "\(text) nicht erkannt: \(befunde)", file: file, line: line)
        let danach = BefundRegeln.befunde(aus: labor.messen(labor.anwenden(Korrektur.vorschlag(fuer: befunde), auf: bild)))
        XCTAssertFalse(danach.contains { $0.art == art }, "\(text) steht nach dem Richten wieder da: \(danach)", file: file, line: line)
        XCTAssertFalse(danach.contains { $0.reparierbar }, "\(text) neuer Befund durch das Richten: \(danach)", file: file, line: line)
    }

    func testWegHorizontUndDunkel() {
        pruefeWeg(Bildwerk.beispiel("meer"), .horizont)
        pruefeWeg(Bildwerk.beispiel("meer"), .dunkel)
        pruefeWeg(Bildwerk.beispiel("strand"), .horizont)
        pruefeWeg(Bildwerk.beispiel("brandung"), .horizont)
    }

    func testWegHell() { pruefeWeg(Bildwerk.beispiel("hell"), .hell) }

    /// Blau/Rot 1,2 und 0,8 auf einer grauen Fläche und an einem echten Foto.
    func testWegFarbe() {
        for (v, art) in [(1.2, BefundArt.zuBlau), (1.35, .zuBlau), (0.8, .zuWarm), (0.72, .zuWarm)] {
            pruefeWeg(flaeche(0.7, 0.7 * (1 + v) / 2, 0.7 * v), art, "Stich \(v)")
        }
        pruefeWeg(Bildwerk.beispiel("kuehl"), .zuBlau)
    }

    /// Gesicht drei Stufen im Schatten vor hellem Himmel (gemalt, das Gesicht wird vorgegeben) und an einem echten Gesicht (erkannt).
    func testWegGesichtImSchatten() throws {
        let grund = flaeche(0.8, 0.85, 0.95)
        let rahmen = CGRect(x: 220, y: 140, width: 200, height: 220)
        let tief = 0.3 / 8 // normale Haut 0,3 linear, drei Stufen dunkler
        let wert = Double(Raster.bildwert(Float(tief)))
        let bild = flaeche(wert, wert, wert).cropped(to: rahmen).composited(over: grund)
        let relativ = CGRect(x: rahmen.minX / 640, y: rahmen.minY / 480, width: rahmen.width / 640, height: rahmen.height / 480)
        let vorher = try XCTUnwrap(Labor.gesicht(in: relativ, labor.raster(bild)))
        let stufen = try XCTUnwrap(vorher.imSchatten, "\(vorher)")
        let danach = labor.anwenden(Korrektur(schatten: stufen), auf: bild)
        let nachher = try XCTUnwrap(Labor.gesicht(in: relativ, labor.raster(danach)))
        XCTAssertNil(nachher.imSchatten, "\(nachher)")
        XCTAssertEqual(stufen, 1.5)
        XCTAssertGreaterThan(nachher.helligkeit, vorher.helligkeit * 2, "deutlich heller")
        XCTAssertLessThan(nachher.helligkeit, vorher.helligkeit * 3.2, "aber nicht mehr als rund 1½ Stufen")
        XCTAssertEqual(nachher.umgebung, vorher.umgebung, accuracy: 0.02, "der Himmel bleibt")

        let person = Bildwerk.beispiel("portraet")
        print("GESICHT \(String(describing: labor.messen(person).gesicht))")
        XCTAssertNotNil(labor.gesichtRahmen(person), "Gesicht erkannt")
        pruefeWeg(person, .gesichtImSchatten)
    }

    /// Vorschlag an der früheren Montage, nur noch im Testpaket (Prüfer 25.12.): graugrüne Stirn, heller Saum um Telefon und Arm.
    func testPersonImSchattenBekommtWarmeHautOhneSaum() throws {
        let foto = try XCTUnwrap(CIImage(contentsOf: XCTUnwrap(Bundle(for: Self.self).url(forResource: "gegenlicht-montage", withExtension: "jpg"))))
        let danach = labor.anwenden(Korrektur(schatten: 1.5), auf: foto)
        let a = labor.raster(foto, kante: 576), n = labor.raster(danach, kante: 576)
        /// Mittlere lineare Farbe eines Quadrats (Bildpunkte von oben links bei 576 × 576).
        func farbe(_ r: Raster, _ x: Int, _ y: Int, _ halb: Int = 4) -> (r: Double, g: Double, b: Double) {
            var s = (r: 0.0, g: 0.0, b: 0.0), zahl = 0.0
            for yy in (y - halb)...(y + halb) {
                for xx in (x - halb)...(x + halb) {
                    let i = (yy * r.breite + xx) * 3
                    s.r += Double(Raster.linear(r.werte[i])); s.g += Double(Raster.linear(r.werte[i + 1])); s.b += Double(Raster.linear(r.werte[i + 2]))
                    zahl += 1
                }
            }
            return (r: s.r / zahl, g: s.g / zahl, b: s.b / zahl)
        }
        let stirnVorher = farbe(a, 410, 130), stirn = farbe(n, 410, 130), wange = farbe(n, 370, 210)
        XCTAssertGreaterThan(stirn.r / stirn.g, stirnVorher.r / stirnVorher.g + 0.08, "Stirn wärmer")
        XCTAssertEqual(stirn.r / stirn.g, wange.r / wange.g, accuracy: 0.2, "Stirn und Wange haben denselben Ton")
        XCTAssertGreaterThan(stirn.g, stirnVorher.g * 2)
        XCTAssertLessThan(stirn.g, stirnVorher.g * 3.7)
        // Telefon ist grau und bleibt grau.
        let telefon = farbe(n, 130, 300)
        XCTAssertEqual(telefon.r / telefon.g, 1, accuracy: 0.05)
        // Kein Saum: Der helle Himmel ändert sich kaum.
        let himmelVorher = farbe(a, 40, 200, 6), himmel = farbe(n, 40, 200, 6)
        XCTAssertEqual(himmel.g / himmelVorher.g, 1, accuracy: 0.1)
    }

    /// Dasselbe am heutigen Beispielfoto (Frau vor hellem Fenster): Haut heller im selben Ton, Fenster unverändert.
    func testPortraetBeispielWirdNatuerlichHeller() {
        let foto = Bildwerk.beispiel("portraet")
        let a = labor.raster(foto, kante: 576), n = labor.raster(labor.anwenden(Korrektur(schatten: 1.5), auf: foto), kante: 576)
        /// Mittleres lineares Rot und Grün eines Quadrats (Bildpunkte von oben links bei 432 × 576).
        func farbe(_ r: Raster, _ x: Int, _ y: Int) -> (r: Double, g: Double) {
            var rot = 0.0, gruen = 0.0
            for yy in (y - 4)...(y + 4) {
                for xx in (x - 4)...(x + 4) {
                    let i = (yy * r.breite + xx) * 3
                    rot += Double(Raster.linear(r.werte[i]))
                    gruen += Double(Raster.linear(r.werte[i + 1]))
                }
            }
            return (r: rot / 81, g: gruen / 81)
        }
        for (name, x, y) in [("Stirn", 170, 120), ("Wange", 150, 200), ("Hals", 180, 360)] {
            let vorher = farbe(a, x, y), nachher = farbe(n, x, y)
            XCTAssertGreaterThan(nachher.g, vorher.g * 2.3, name)
            XCTAssertLessThan(nachher.g, vorher.g * 4, name)
            XCTAssertEqual(nachher.r / nachher.g, vorher.r / vorher.g, accuracy: 0.35, "\(name) behält ihren Ton")
        }
        XCTAssertEqual(farbe(n, 400, 300).g / farbe(a, 400, 300).g, 1, accuracy: 0.1, "das Fenster bleibt")
    }

    /// Die Karte liegt richtig herum auf dem Foto: Dunkel oben wird heller, hell unten bleibt.
    func testSchattenkarteLiegtRichtigHerum() {
        let oben = CGRect(x: 0, y: 240, width: 640, height: 240)
        let bild = flaeche(0.12, 0.12, 0.12).cropped(to: oben).composited(over: flaeche(0.8, 0.8, 0.8))
        let danach = labor.anwenden(Korrektur(schatten: 1.5), auf: bild)
        let hoch = CGRect(x: 100, y: 330, width: 200, height: 100), tief = CGRect(x: 100, y: 50, width: 200, height: 100)
        XCTAssertGreaterThan(hell(danach, in: hoch), hell(bild, in: hoch) * 1.8)
        XCTAssertEqual(hell(danach, in: tief), hell(bild, in: tief), accuracy: 0.02)
    }

    func testAusgebranntesBeispielSagtEsEhrlich() throws {
        let b = try XCTUnwrap(BefundRegeln.befunde(aus: labor.messen(Bildwerk.beispiel("hell"))).first { $0.art == .hell })
        XCTAssertTrue(b.ausgebrannt)
    }

    func testUnscharfBleibtEhrlichStehen() {
        let bild = weich(Bildwerk.beispiel("katze"), 5)
        XCTAssertTrue(arten(bild).contains(.unscharf))
        XCTAssertEqual(Korrektur.vorschlag(fuer: [Befund(art: .unscharf, wert: 2)]), Korrektur(), "kein Reparatur-Versprechen")
    }

    // MARK: Licht: keine Fehlalarme, echte Fehler finden, danach näher am Original

    /// Abnahme der Nachprüfung: höchstens 3 von 29 guten Fotos mit Licht-Befund, weißes Blatt und Nachtbild ohne. Gemessen am Rechner: 0.
    func testGuteFotosBleibenInRuhe() throws {
        for (name, dateien) in [("Eichsatz", try eichsatz()), ("Prüfsatz", try pruefsatz())] {
            var falsch: [String] = []
            for datei in dateien {
                try autoreleasepool {
                    let licht = LichtMass(labor.raster(try XCTUnwrap(CIImage(contentsOf: datei))))
                    if licht.zuDunkel != nil || licht.zuHell != nil { falsch.append("\(datei.lastPathComponent) \(licht)") }
                }
            }
            print("LICHT \(name): \(falsch.count) Fehlalarme von \(dateien.count) \(falsch)")
            XCTAssertGreaterThanOrEqual(dateien.count, 25)
            XCTAssertLessThanOrEqual(falsch.count, 1, "\(name): \(falsch)")
            for motiv in ["demo-rechnen", "demo-aufsatz", "demo-oats", "demo-barsch", "castle-night"] {
                XCTAssertFalse(falsch.contains { $0.contains(motiv) }, "\(motiv) ist absichtlich hell oder dunkel")
            }
        }
    }

    func testZuDunkleUndZuHelleFotosWerdenBesser() throws {
        for (name, dateien) in [("Eichsatz", try eichsatz()), ("Prüfsatz", try pruefsatz())] {
            for (ev, mindestens) in [(-2.0, 0.8), (2.0, 0.5)] {
                var erkannt = 0, naeher = 0, nochmal: [String] = [], verkehrt: [String] = []
                for datei in dateien {
                    try autoreleasepool {
                        let original = Bildwerk.verkleinert(try XCTUnwrap(CIImage(contentsOf: datei)), kante: 640)
                        let falsch = try belichtet(original, ev)
                        let licht = LichtMass(labor.raster(falsch))
                        if (ev < 0 ? licht.zuHell : licht.zuDunkel) != nil { verkehrt.append(datei.lastPathComponent) }
                        guard let stufen = ev < 0 ? licht.zuDunkel : licht.zuHell else { return }
                        erkannt += 1
                        let gerichtet = labor.anwenden(Korrektur(belichtung: ev < 0 ? stufen : -stufen), auf: falsch)
                        let o = labor.raster(original, kante: 256), v = labor.raster(falsch, kante: 256), n = labor.raster(gerichtet, kante: 256)
                        if abstand(o, n) < abstand(o, v) { naeher += 1 }
                        let danach = LichtMass(labor.raster(gerichtet))
                        if danach.zuDunkel != nil || danach.zuHell != nil { nochmal.append(datei.lastPathComponent) }
                    }
                }
                print("LICHT \(name) \(ev) Stufen: erkannt \(erkannt)/\(dateien.count), näher am Original \(naeher)/\(erkannt), danach noch Befund \(nochmal), falsche Richtung \(verkehrt)")
                XCTAssertGreaterThanOrEqual(Double(erkannt), mindestens * Double(dateien.count), "\(name) \(ev)")
                XCTAssertGreaterThanOrEqual(Double(naeher), 0.95 * Double(erkannt), "\(name) \(ev)")
                XCTAssertLessThanOrEqual(nochmal.count, 1, "\(name) \(ev): \(nochmal)")
                XCTAssertEqual(verkehrt, [], "\(name) \(ev)")
            }
        }
    }

    func testDunklerLaesstWeissWeiss() {
        let weiss = labor.raster(labor.anwenden(Korrektur(belichtung: -2), auf: flaeche(1, 1, 1))).werte
        XCTAssertGreaterThan(weiss.min() ?? 0, 0.98)
        let grau = labor.raster(labor.anwenden(Korrektur(belichtung: -1), auf: flaeche(0.3, 0.3, 0.3))).werte
        XCTAssertLessThan(grau.max() ?? 1, 0.25)
    }

    /// Dunkler: Reihenfolge der Helligkeiten bleibt, Tiefen sinken weniger als Mitten, Gelb wird nicht wie Weiß behandelt.
    func testDunklerOhneHarteTiefen() {
        for stufen in [-0.5, -1, -2, -3] {
            var letzter = 0.0
            for i in 1...200 {
                let h = Double(i) / 200, y = h * Labor.belichtungsFaktor(h, stufen)
                XCTAssertGreaterThan(y, letzter, "\(stufen) bei \(h)")
                letzter = y
            }
            XCTAssertEqual(letzter, 1, accuracy: 0.001)
        }
        XCTAssertGreaterThan(Labor.belichtungsFaktor(0.01, -2), 0.4, "Fugen werden nicht schwarz")
        let gelb = labor.raster(labor.anwenden(Korrektur(belichtung: -2), auf: flaeche(1, 1, 0))).werte
        XCTAssertLessThan(gelb.max() ?? 1, 0.9, "ausgelaufenes Gelb bleibt nicht grell")
    }

    func testHellerLaesstLichterNichtAuslaufen() {
        for wert in [0.5, 0.6, 0.7] {
            let r = labor.raster(labor.anwenden(Korrektur(belichtung: 2), auf: flaeche(wert, wert, wert))).werte
            XCTAssertLessThan(r.max() ?? 1, 0.9999, "\(wert) läuft aus")
        }
    }

    /// Blauer Himmel bleibt auch auf dem fünften Streifen (+4) blau und kippt nicht ins Grünliche; bis zum Vorschlag (+2) ändert sich nichts.
    func testHimmelBleibtBeimAufhellenBlau() {
        let himmel = flaeche(37.0 / 255, 85.0 / 255, 123.0 / 255)
        func farbe(_ stufen: Double) -> [Double] { labor.raster(labor.anwenden(Korrektur(belichtung: stufen), auf: himmel)).werte.prefix(3).map { Double($0) } }
        let stark = farbe(4)
        XCTAssertGreaterThan(stark[2], 0.98)
        XCTAssertLessThan(stark[1], 0.88, "Grün holt Blau nicht ein: \(stark)")
        XCTAssertGreaterThan(stark[1], farbe(2)[1], "aber heller als beim Vorschlag")
        let linear = Double(Raster.linear(Float(85.0 / 255))) * 4
        XCTAssertEqual(farbe(2)[1], Double(Raster.bildwert(Float(linear))), accuracy: 0.02)
    }

    func testSchattenWerdenHellerHimmelBleibt() {
        let dunkel = flaeche(0.12, 0.12, 0.12).cropped(to: CGRect(x: 0, y: 0, width: 320, height: 480))
        let bild = dunkel.composited(over: flaeche(0.8, 0.8, 0.8))
        let danach = labor.anwenden(Korrektur(schatten: 1.5), auf: bild)
        let links = CGRect(x: 60, y: 100, width: 120, height: 200), rechts = CGRect(x: 460, y: 100, width: 120, height: 200)
        XCTAssertGreaterThan(hell(danach, in: links), hell(bild, in: links) * 1.8)
        XCTAssertEqual(hell(danach, in: rechts), hell(bild, in: rechts), accuracy: 0.02)
    }

    // MARK: Horizont

    func testHorizontWirdGerade() throws {
        for neigung in [2.4, -3.3, 5.0] {
            let bild = labor.anwenden(Korrektur(drehungGrad: neigung), auf: meer(hub: 0))
            let vorher = kanteGrad(bild)
            XCTAssertEqual(vorher, neigung, accuracy: 0.3, "Testbild")
            let m = labor.messen(bild)
            XCTAssertEqual(m.horizont?.grad ?? 0, vorher, accuracy: 0.3, "Vorzeichen und Betrag der Messung")
            let k = Korrektur.vorschlag(fuer: BefundRegeln.befunde(aus: m), mitFarbe: false)
            let gerichtet = labor.anwenden(Korrektur(drehungGrad: k.drehungGrad), auf: bild)
            XCTAssertLessThan(abs(kanteGrad(gerichtet)), 0.4, "nach dem Richten muss das Meer waagrecht sein (vorher \(vorher)°)")
        }
    }

    func testGeraderHorizontIstKeinBefund() {
        let m = labor.messen(meer(hub: 0))
        XCTAssertEqual(m.horizont?.grad ?? 9, 0, accuracy: 0.2, "erkannt und gerade")
        XCTAssertFalse(BefundRegeln.befunde(aus: m).contains { $0.art == .horizont })
    }

    /// Meer und Strand absichtlich, Brandung von Natur aus schief.
    func testHorizontAmEchtenFoto() throws {
        for (name, soll) in [("meer", 2.5), ("strand", 4.0), ("brandung", 4.3)] {
            let foto = Bildwerk.beispiel(name)
            let vorher = try XCTUnwrap(Horizont.suchen(labor.raster(foto)), "\(name): Horizont gefunden")
            XCTAssertEqual(vorher.grad, soll, accuracy: 0.4, name)
            let nachher = try XCTUnwrap(Horizont.suchen(labor.raster(labor.anwenden(Korrektur(drehungGrad: -vorher.grad), auf: foto))), name)
            XCTAssertLessThan(abs(nachher.grad), 0.4, "\(name): vorher \(vorher.grad)°, nachher \(nachher.grad)°")
        }
    }

    /// Abnahme der Nachprüfung: höchstens 1 falscher Horizont (vorher 5 von 29). Teller, Tiere, Hefte und Kleidung haben keinen.
    func testKaumFalscherHorizontAnEchtenFotos() throws {
        for (name, dateien) in [("Eichsatz", try eichsatz()), ("Prüfsatz", try pruefsatz())] {
            var gemeldet: [String] = []
            for datei in dateien {
                try autoreleasepool {
                    guard let h = Horizont.suchen(labor.raster(try XCTUnwrap(CIImage(contentsOf: datei)))) else { return }
                    print("HORIZONT \(datei.lastPathComponent) \(String(format: "%.2f", h.grad))°")
                    if abs(h.grad) >= BefundRegeln.horizontAbGrad, abs(h.grad) <= BefundRegeln.horizontBisGrad {
                        gemeldet.append("\(datei.lastPathComponent) \(String(format: "%.1f", h.grad))")
                    }
                }
            }
            print("HORIZONT \(name): gemeldet \(gemeldet.count) von \(dateien.count) \(gemeldet)")
            XCTAssertLessThanOrEqual(gemeldet.count, 1, "\(name): \(gemeldet)")
        }
    }

    // MARK: Farbe

    func testWaermerMachtWaermer() {
        func blauRot(_ b: CIImage) -> Double { FarbMass(labor.raster(b)).blauRot }
        let kuehl = flaeche(0.5, 0.55, 0.62)
        XCTAssertLessThan(blauRot(labor.anwenden(Korrektur(waerme: 20), auf: kuehl)), blauRot(kuehl) - 0.15)
        let warm = flaeche(0.62, 0.57, 0.52)
        XCTAssertGreaterThan(blauRot(labor.anwenden(Korrektur(waerme: -16), auf: warm)), blauRot(warm) + 0.1)
    }

    func testBlauerHimmelIstKeinFarbstich() {
        let himmel = FarbMass(labor.raster(flaeche(0.35, 0.55, 0.85)))
        XCTAssertNil(himmel.stich, "kräftiges Blau ist ein Motiv, kein Stich")
        XCTAssertFalse(himmel.messbar)
        XCTAssertNotNil(FarbMass(labor.raster(flaeche(0.5, 0.55, 0.62))).stich, "graue Fläche mit Blaustich")
    }

    // MARK: Schärfe (P3)

    private func weich(_ bild: CIImage, _ sigma: Double) -> CIImage {
        bild.clampedToExtent().applyingGaussianBlur(sigma: sigma).cropped(to: bild.extent)
    }

    func testBeispielbilderScharfUndUnscharf() {
        for bild in [meer(hub: 50), Bildwerk.beispiel("brandung")] {
            XCTAssertFalse(BefundRegeln.befunde(aus: labor.messen(bild)).contains { $0.art == .unscharf }, "scharf")
            XCTAssertTrue(BefundRegeln.befunde(aus: labor.messen(weich(bild, 6))).contains { $0.art == .unscharf }, "Weichzeichner 6")
        }
    }

    /// Eichung: gemeinfreie Fotos aus qa/beispielfotos, je scharf und weichgezeichnet. Höchstens 10 % Fehler je Gruppe.
    func testSchaerfeAnEchtenFotos() throws {
        let dateien = try eichsatz()
        XCTAssertGreaterThanOrEqual(dateien.count, 20)
        var fehlalarm: [String] = [], uebersehen: [String] = []
        for datei in dateien {
            autoreleasepool {
                guard let bild = CIImage(contentsOf: datei) else { return XCTFail(datei.lastPathComponent) }
                let sigma = Double(max(bild.extent.width, bild.extent.height)) * 0.002
                if (labor.kantenbreite(bild) ?? 0) > Schaerfe.unscharfAb { fehlalarm.append(datei.lastPathComponent) }
                if (labor.kantenbreite(weich(bild, sigma)) ?? 0) <= Schaerfe.unscharfAb { uebersehen.append(datei.lastPathComponent) }
            }
        }
        print("Schärfe-Eichung: \(dateien.count) Fotos, Fehlalarm \(fehlalarm), übersehen \(uebersehen)")
        XCTAssertLessThanOrEqual(fehlalarm.count * 10, dateien.count, "Fehlalarm: \(fehlalarm)")
        XCTAssertLessThanOrEqual(uebersehen.count * 10, dateien.count, "übersehen: \(uebersehen)")
    }

    /// Kleine Bilder (z. B. aus Nachrichten): Bis 21.12. galt jedes Bild unter etwa 600 px als unscharf.
    func testSchaerfeAnKleinenBildern() throws {
        var fehlalarm: [String] = [], uebersehen: [String] = []
        let dateien = try eichsatz()
        for datei in dateien {
            autoreleasepool {
                guard let gross = CIImage(contentsOf: datei) else { return XCTFail(datei.lastPathComponent) }
                let bild = Bildwerk.verkleinert(gross, kante: 400)
                if (labor.kantenbreite(bild) ?? 0) > Schaerfe.unscharfAb { fehlalarm.append(datei.lastPathComponent) }
                if (labor.kantenbreite(weich(bild, 2)) ?? 0) <= Schaerfe.unscharfAb { uebersehen.append(datei.lastPathComponent) }
            }
        }
        XCTAssertLessThanOrEqual(fehlalarm.count * 10, dateien.count, "Fehlalarm: \(fehlalarm)")
        XCTAssertLessThanOrEqual(uebersehen.count * 10, dateien.count, "übersehen: \(uebersehen)")
    }

    // MARK: Serie (P4, P5)

    func testSerieLaesstFarbeOhneSchalter() throws {
        let blau = flaeche(0.5, 0.55, 0.62)
        let ohne = try XCTUnwrap(SerienBild.pruefen(blau, mitFarbe: false))
        XCTAssertTrue(ohne.befunde.contains { $0.art == .zuBlau })
        XCTAssertEqual(ohne.korrektur.waerme, 0)
        XCTAssertGreaterThan(try XCTUnwrap(SerienBild.pruefen(blau, mitFarbe: true)).korrektur.waerme, 0)
    }

    func testUnscharfesSerienBildLaesstSichTrotzdemSichern() throws {
        var bild = try XCTUnwrap(SerienBild.pruefen(weich(Bildwerk.beispiel("katze"), 6), mitFarbe: false))
        XCTAssertEqual(bild.lage, .ansehen)
        bild.entscheidung = .weglassen
        XCTAssertEqual(bild.lage, .weggelassen)
        bild.entscheidung = .sichern
        XCTAssertEqual(bild.lage, .belassen, "ohne Änderung entsteht keine zweite, gleiche Kopie in Fotos")
        bild.neueKorrektur(Korrektur(belichtung: 1))
        XCTAssertEqual(bild.lage, .gerichtet, "zählt jetzt zu „N sichern“")
        XCTAssertNotNil(Bildwerk.datei(bild.korrektur, original: Bildwerk.beispiel(), quelle: nil))
        bild.gesichert = true
        XCTAssertEqual(bild.lage, .gesichert, "wird nicht doppelt gesichert")
    }

    // MARK: Fertige Datei (P6)

    /// Testfoto mit Aufnahmezeit, Ort und gedrehter Ausrichtung.
    private func fotoDaten(_ typ: UTType, raum: CFString) throws -> Data {
        let cg = try XCTUnwrap(labor.context.createCGImage(Bildwerk.beispiel("brandung"), from: CGRect(x: 0, y: 0, width: 1200, height: 900),
                                                           format: .RGBA8, colorSpace: CGColorSpace(name: raum)))
        let puffer = NSMutableData()
        let ziel = try XCTUnwrap(CGImageDestinationCreateWithData(puffer, typ.identifier as CFString, 1, nil))
        let exif: [CFString: Any] = [kCGImagePropertyExifDateTimeOriginal: "2026:07:14 18:30:00",
                                     kCGImagePropertyExifOffsetTimeOriginal: "+02:00"]
        let gps: [CFString: Any] = [kCGImagePropertyGPSLatitude: 48.2, kCGImagePropertyGPSLatitudeRef: "N",
                                    kCGImagePropertyGPSLongitude: 16.37, kCGImagePropertyGPSLongitudeRef: "E"]
        let angaben: [CFString: Any] = [kCGImagePropertyOrientation: 6, kCGImagePropertyExifDictionary: exif, kCGImagePropertyGPSDictionary: gps]
        CGImageDestinationAddImage(ziel, cg, angaben as CFDictionary)
        XCTAssertTrue(CGImageDestinationFinalize(ziel))
        return puffer as Data
    }

    func testKopieBehaeltDatumOrtUndFarbraum() throws {
        let quelle = try fotoDaten(.jpeg, raum: CGColorSpace.displayP3)
        let original = try XCTUnwrap(Bildwerk.bild(aus: quelle))
        XCTAssertEqual(original.extent.size, CGSize(width: 900, height: 1200), "Hochformat durch die Ausrichtung")
        let datei = try XCTUnwrap(Bildwerk.datei(Korrektur(belichtung: 1), original: original, quelle: quelle))
        XCTAssertEqual(datei.endung, "jpg")
        XCTAssertEqual(datei.aufnahme, ISO8601DateFormatter().date(from: "2026-07-14T18:30:00+02:00"))
        XCTAssertEqual(try XCTUnwrap(datei.breitengrad), 48.2, accuracy: 0.001)
        XCTAssertEqual(try XCTUnwrap(datei.laengengrad), 16.37, accuracy: 0.001)

        let neu = try XCTUnwrap(CGImageSourceCreateWithData(datei.daten as CFData, nil))
        let angaben = try XCTUnwrap(CGImageSourceCopyPropertiesAtIndex(neu, 0, nil) as? [String: Any])
        XCTAssertEqual(Bildwerk.aufnahmeDatum(angaben), datei.aufnahme, "Aufnahmezeit steht in der Datei")
        XCTAssertNotNil(Bildwerk.ortsangabe(angaben), "Ort steht in der Datei")
        XCTAssertEqual(angaben[kCGImagePropertyPixelWidth as String] as? Int, 900, "volle Auflösung")
        XCTAssertEqual(angaben[kCGImagePropertyPixelHeight as String] as? Int, 1200)
        XCTAssertEqual(angaben[kCGImagePropertyOrientation as String] as? Int ?? 1, 1, "nicht doppelt gedreht")
        // Auf deutschem System schreibt iOS den Namen mit geschütztem Leerzeichen.
        let profil = (angaben[kCGImagePropertyProfileName as String] as? String)?.replacingOccurrences(of: "\u{00A0}", with: " ")
        XCTAssertEqual(profil, "Display P3", "weiter Farbraum bleibt")
    }

    func testHeicBleibtHeic() throws {
        guard (CGImageDestinationCopyTypeIdentifiers() as? [String])?.contains(UTType.heic.identifier) == true else {
            return XCTAssertEqual(Bildwerk.datei(Korrektur(), original: Bildwerk.beispiel(), quelle: nil)?.endung, "jpg")
        }
        let quelle = try fotoDaten(.heic, raum: CGColorSpace.displayP3)
        let datei = try XCTUnwrap(Bildwerk.datei(Korrektur(belichtung: 0.5), original: try XCTUnwrap(Bildwerk.bild(aus: quelle)), quelle: quelle))
        XCTAssertEqual(datei.endung, "heic")
        XCTAssertNotNil(datei.aufnahme)
    }

    // MARK: HDR (Fehler 3 der Nachprüfung)

    /// Zwei echte iPhone-Fotos mit HDR-Zusatzbild (13 Pro: Stärke nur in Apple-Feldern; 17 Pro: Stärke im Zusatzbild).
    /// Der Simulator kann das HDR des 17-Pro-Fotos schon im Original nicht lesen. Dann prüft der Test, dass die App den Verlust nennt,
    /// und meldet sich am Ende als übersprungen: Das Erhalten selbst lässt sich dort nicht prüfen, nur auf einem echten iPhone.
    func testHdrBleibtErhalten() throws {
        var unlesbar: [String] = []
        for name in ["iphone13pro-hdr", "iphone17pro-hdr"] {
            let ordner = try XCTUnwrap(Bundle(for: Self.self).url(forResource: "Pruefsatz", withExtension: nil))
            let quelle = try Data(contentsOf: ordner.appendingPathComponent("\(name).heic"))
            let original = try XCTUnwrap(Bildwerk.bild(aus: quelle), name)
            if #available(iOS 18.0, *), try XCTUnwrap(CIImage(data: quelle, options: [.expandToHDR: true]), name).contentHeadroom <= 1 {
                XCTAssertEqual(Bildwerk.verluste(quelle, istLive: false).filter { $0 == .hdr }, [.hdr], "\(name): die App nennt den Verlust")
                unlesbar.append(name)
                continue
            }
            XCTAssertEqual(Bildwerk.verluste(quelle, istLive: false).filter { $0 == .hdr }, [], name)
            let vorher = hoechste(quelle)
            if let src = CGImageSourceCreateWithData(quelle as CFData, nil) {
                var arten = [kCGImageAuxiliaryDataTypeHDRGainMap]
                if #available(iOS 18.0, *) { arten.append(kCGImageAuxiliaryDataTypeISOGainMap) }
                for art in arten {
                    let info = CGImageSourceCopyAuxiliaryDataInfoAtIndex(src, 0, art) as? [CFString: Any]
                    print("HDR-ART \(name) \(art): \(String(describing: info?[kCGImageAuxiliaryDataInfoDataDescription]))".replacingOccurrences(of: "\n", with: " "))
                }
            }
            XCTAssertGreaterThan(vorher, 1.02, "\(name): das Original leuchtet heller als Weiß")
            for k in [Korrektur(belichtung: 0.5), Korrektur(drehungGrad: 3)] {
                let datei = try XCTUnwrap(Bildwerk.datei(k, original: original, quelle: quelle), name)
                let src = try XCTUnwrap(CGImageSourceCreateWithData(datei.daten as CFData, nil))
                var arten = [kCGImageAuxiliaryDataTypeHDRGainMap]
                if #available(iOS 18.0, *) { arten.append(kCGImageAuxiliaryDataTypeISOGainMap) }
                XCTAssertTrue(arten.contains { CGImageSourceCopyAuxiliaryDataInfoAtIndex(src, 0, $0) != nil }, "\(name): HDR-Zusatzbild ist in der Kopie")
                print("HDR \(name) \(datei.endung): Original \(vorher), Kopie \(hoechste(datei.daten))")
                XCTAssertGreaterThan(hoechste(datei.daten), 1.02, "\(name): die Kopie leuchtet auch")
                // Beim bloßen Drehen darf sich die Leuchtkraft nicht ändern (sonst würde das Zusatzbild falsch gelesen).
                if k.belichtung == 0 { XCTAssertEqual(hoechste(datei.daten) / vorher, 1, accuracy: 0.12, name) }
            }
        }
        try XCTSkipIf(!unlesbar.isEmpty, "Dieses Gerät kann das HDR des Originals nicht lesen, Erhalt nicht geprüft: \(unlesbar.joined(separator: ", "))")
    }

    /// Hellster Punkt mit HDR (1 = Weiß ohne HDR).
    private func hoechste(_ daten: Data) -> Double {
        guard let bild = CIImage(data: daten, options: [.expandToHDR: true]) else { return 0 }
        let f = CIFilter.areaMaximum()
        f.inputImage = Bildwerk.verkleinert(bild, kante: 512)
        f.extent = f.inputImage!.extent
        var px = [Float](repeating: 0, count: 4)
        labor.context.render(f.outputImage!, toBitmap: &px, rowBytes: 16, bounds: CGRect(x: 0, y: 0, width: 1, height: 1),
                             format: .RGBAf, colorSpace: CGColorSpace(name: CGColorSpace.extendedLinearSRGB))
        return Double(px.prefix(3).max() ?? 0)
    }

    func testVerlusteWerdenGenannt() {
        XCTAssertEqual(Bildwerk.verluste(nil, istLive: true), [.live])
        XCTAssertEqual(Bildwerk.verluste(nil, istLive: false), [])
        for v in Bildwerk.Verlust.allCases { XCTAssertNotEqual(T("verlust.\(v.rawValue)"), "verlust.\(v.rawValue)") }
    }

    // MARK: Teilen (Fehler 4 der Nachprüfung)

    @MainActor
    func testGeteilteDateiOhneOrtUndDanachWeg() async throws {
        let quelle = try fotoDaten(.jpeg, raum: CGColorSpace.sRGB)
        let p = Pruefung()
        let geladen = await p.laden { quelle }
        XCTAssertTrue(geladen)
        await p.richten()
        let fertig = await p.teilDatei()
        let url = try XCTUnwrap(fertig)
        let src = try XCTUnwrap(CGImageSourceCreateWithURL(url as CFURL, nil))
        let angaben = try XCTUnwrap(CGImageSourceCopyPropertiesAtIndex(src, 0, nil) as? [String: Any])
        XCTAssertNil(angaben[kCGImagePropertyGPSDictionary as String], "kein Aufnahmeort")
        XCTAssertNotNil(Bildwerk.aufnahmeDatum(angaben), "Aufnahmezeit bleibt")
        XCTAssertFalse(String(decoding: try Data(contentsOf: url), as: UTF8.self).contains("GPSLatitude"), "auch nicht im XMP-Teil")
        let gesichert = await p.datei()
        XCTAssertNotNil(gesichert?.breitengrad, "die eigene Kopie in Fotos behält den Ort")

        Bildwerk.teilenAufraeumen()
        XCTAssertFalse(FileManager.default.fileExists(atPath: url.path))
        XCTAssertFalse(FileManager.default.fileExists(atPath: Bildwerk.teilOrdner.path))
    }

    func testNieMehrAlsEineTeilDatei() throws {
        _ = Bildwerk.teilDatei(Data([1]), endung: "jpg")
        _ = Bildwerk.teilDatei(Data([2]), endung: "heic")
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: Bildwerk.teilOrdner.path).count, 1)
        Bildwerk.teilenAufraeumen()
    }

    // MARK: Laden (P7)

    @MainActor
    func testLadefehlerWirdGemeldetUndZerstoertNichts() async throws {
        let p = Pruefung()
        let quelle = try fotoDaten(.jpeg, raum: CGColorSpace.sRGB)
        let gut = await p.laden { quelle }
        XCTAssertTrue(gut)
        XCTAssertTrue(p.hatFoto)
        XCTAssertFalse(p.arbeitet)
        let zeit = p.zeit

        let ohneNetz = await p.laden { throw URLError(.notConnectedToInternet) }
        XCTAssertFalse(ohneNetz)
        XCTAssertTrue(p.ladefehler)
        XCTAssertFalse(p.arbeitet)
        XCTAssertEqual(p.zeit, zeit, "das bisherige Foto bleibt stehen")

        let kaputt = await p.laden { Data([1, 2, 3]) }
        XCTAssertFalse(kaputt)
        XCTAssertTrue(p.ladefehler)
    }

    @MainActor
    func testAllesRichtenBisZurFertigenDatei() async throws {
        let p = Pruefung()
        await p.beispielLaden()
        XCTAssertTrue(p.istBeispiel)
        await p.richten()
        XCTAssertNotNil(p.gerichtet)
        let ergebnis = await p.datei()
        let datei = try XCTUnwrap(ergebnis)
        let bild = try XCTUnwrap(CIImage(data: datei.daten))
        let vorlage = Bildwerk.beispiel(AppRecipe.beispielFoto)
        XCTAssertEqual(bild.extent.size, vorlage.extent.size)
        XCTAssertGreaterThan(LichtMass(labor.raster(bild)).median, LichtMass(labor.raster(vorlage)).median * 2)
        let eintrag = await p.abzug()
        XCTAssertEqual(eintrag?.korrektur, p.korrektur)
        p.zumBefund()
        XCTAssertNil(p.gerichtet)
        XCTAssertTrue(p.hatFoto)
        p.schliessen()
        XCTAssertFalse(p.hatFoto)
        XCTAssertTrue(p.befunde.isEmpty)
    }

    /// Die fertigen Bilder im Paket versprechen nichts, was die App nicht selbst so rechnet.
    func testFertigeBeispieleZeigenWasDieAppRechnet() throws {
        func raster(_ bild: UIImage) throws -> Raster {
            labor.raster(CIImage(cgImage: try XCTUnwrap(bild.cgImage)), kante: 480).verkleinert(auf: 48)
        }
        // Bezahlseite und leeres Archiv.
        XCTAssertEqual(Bildwerk.fertigePaare.count, 3)
        for b in Bildwerk.bezahlBeispiele {
            let fertig = try XCTUnwrap(Bildwerk.fertigesPaar(b.name), b.name)
            let gerechnet = try XCTUnwrap(Bildwerk.beispielPaar(b.name, licht: b.licht, kante: 1200), b.name)
            XCTAssertLessThan(abstand(try raster(fertig.vorher), try raster(gerechnet.vorher)), 0.06, "\(b.name) vorher")
            XCTAssertLessThan(abstand(try raster(fertig.nachher), try raster(gerechnet.nachher)), 0.06, "\(b.name) nachher")
        }
        // Start: Jedes Fünftel zeigt genau seine Fassung, vom Original bis gerichtet.
        let reihen: [(streifen: [UIImage], vorlage: CIImage)] = [
            (streifen: Bildwerk.startStreifen, vorlage: Bildwerk.beispiel(AppRecipe.beispielFoto))
        ]
        for (streifen, vorlage) in reihen {
            XCTAssertEqual(streifen.count, 5)
            let bild = CIImage(cgImage: try XCTUnwrap(streifen.first?.cgImage)), e = vorlage.extent
            XCTAssertEqual(bild.extent.size, e.size)
            let k = Korrektur.vorschlag(fuer: BefundRegeln.befunde(aus: labor.messen(vorlage)), mitFarbe: false)
            XCTAssertNotEqual(k, Korrektur())
            for i in 0..<5 {
                let feld = CGRect(x: e.width * CGFloat(i) / 5 + 20, y: 0, width: e.width / 5 - 40, height: e.height)
                XCTAssertEqual(hell(bild, in: feld), hell(labor.anwenden(k.anteil(Double(i) / 4), auf: vorlage), in: feld), accuracy: i == 0 ? 0.02 : 0.05, "Streifen \(i + 1)")
            }
        }
    }

    /// Serie vor der Auswahl: Jedes Feld ist das genannte Beispielfoto in der genannten Helligkeit, jede Spalte heller als die davor.
    func testSerienRasterZeigtDieBeispiele() throws {
        let bild = CIImage(cgImage: try XCTUnwrap(Bildwerk.serienBild?.cgImage)), felder = Bildwerk.serienRaster
        XCTAssertEqual(felder.count, 20)
        let b = bild.extent.width / 5, h = bild.extent.height / 4
        for (i, f) in felder.enumerated() {
            let spalte = i % Bildwerk.rasterSpalten, zeile = i / Bildwerk.rasterSpalten
            XCTAssertEqual(f.name == "meer" ? -2 : f.licht, -2 + Double(spalte) / 2, "Feld \(i)")
            let foto = Bildwerk.beispiel(f.name, licht: f.licht, kante: 1200), e = foto.extent
            let breite = e.width * CGFloat(f.breite), hoehe = breite * 4 / 3
            let oben = e.maxY - e.height * CGFloat(f.y)
            let ausschnitt = CGRect(x: e.minX + e.width * CGFloat(f.x), y: oben - hoehe, width: breite, height: hoehe)
            let feld = CGRect(x: b * CGFloat(spalte), y: bild.extent.height - h * CGFloat(zeile + 1), width: b, height: h)
            XCTAssertEqual(hell(bild, in: feld), hell(foto, in: ausschnitt), accuracy: 0.03, "\(f.name), Feld \(i)")
        }
    }

    /// Die mitgelieferten Beispiele, die absichtlich abgedunkelt gezeigt werden, melden genau das.
    func testAbgedunkelteBeispiele() {
        for name in ["markt", "wanderung", "kueche", "hund", "strasse", "rose"] {
            let bild = Bildwerk.beispiel(name, licht: -2, kante: 1000)
            XCTAssertTrue(arten(bild).contains(.dunkel), name)
            XCTAssertFalse(arten(bild).contains(.horizont), name)
        }
    }
}
