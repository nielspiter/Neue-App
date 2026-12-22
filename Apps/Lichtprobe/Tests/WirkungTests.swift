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
            UIColor(red: 0.86, green: 0.85, blue: 0.78, alpha: 1).setFill()
            ctx.cgContext.fillEllipse(in: CGRect(x: 820, y: 150, width: 110, height: 110))
            UIColor(red: 0.12, green: 0.14, blue: 0.17, alpha: 1).setFill()
            ctx.cgContext.fill(CGRect(x: 360, y: 300, width: 90, height: 330))
        }
        return CIImage(image: bild)!
    }

    /// Steigung der Himmel-Meer-Grenze im Bild, unabhängig von Vision gemessen (Grad, positiv = steigt nach rechts).
    private func kanteGrad(_ bild: CIImage) -> Double {
        func grenze(_ x: CGFloat) -> Double {
            var letzte = 1.0
            for y in stride(from: bild.extent.height - 220, to: 100, by: -1) {
                let hell = labor.leuchtdichte(bild, in: CGRect(x: x, y: y, width: 4, height: 1))
                if hell < 0.2 && letzte >= 0.2 { return Double(y) }
                letzte = hell
            }
            return .nan
        }
        return atan2(grenze(1100) - grenze(100), 1000) * 180 / .pi
    }

    // MARK: Horizont (P1)

    func testHorizontWirdGerade() throws {
        for neigung in [2.4, -3.3, 5.0] {
            let bild = labor.anwenden(Korrektur(drehungGrad: neigung), auf: meer(hub: 0))
            let vorher = kanteGrad(bild)
            XCTAssertEqual(vorher, neigung, accuracy: 0.3, "Testbild")
            let m = labor.messen(bild)
            XCTAssertEqual(m.horizontGrad ?? 0, vorher, accuracy: 0.6, "Vorzeichen und Betrag der Messung")
            let k = Korrektur.vorschlag(fuer: BefundRegeln.befunde(aus: m), mitFarbe: false)
            let gerichtet = labor.anwenden(Korrektur(drehungGrad: k.drehungGrad), auf: bild)
            XCTAssertLessThan(abs(kanteGrad(gerichtet)), 0.8, "nach dem Richten muss das Meer waagrecht sein (vorher \(vorher)°)")
            XCTAssertLessThan(abs(labor.messen(gerichtet).horizontGrad ?? 0), 0.8)
        }
    }

    func testGeraderHorizontIstKeinBefund() {
        XCTAssertFalse(BefundRegeln.befunde(aus: labor.messen(meer(hub: 0))).contains { $0.art == .horizont })
    }

    /// Echtes Foto (Abend am Meer), der Horizont fällt nach rechts.
    func testHorizontAmEchtenFoto() throws {
        let foto = Bildwerk.beispiel()
        let vorher = try XCTUnwrap(labor.horizont(foto), "Horizont gefunden")
        XCTAssertLessThan(vorher, -1.5, "fällt nach rechts")
        let nachher = try XCTUnwrap(labor.horizont(labor.anwenden(Korrektur(drehungGrad: -vorher), auf: foto)))
        XCTAssertLessThan(abs(nachher), 0.8, "vorher \(vorher)°, nachher \(nachher)°")
    }

    func testHorizontNurMitMehrheit() {
        func einig(_ grad: [Double], _ proben: [Double] = [-6, -4.5, -3, 3, 4.5, 6]) -> Double? {
            Labor.einig(zip(proben, grad).map { Labor.Stimme(probe: $0, grad: $1) })
        }
        XCTAssertEqual(einig([2.25, 2.25, 2.38, 2.1, 0]) ?? 0, 2.25, accuracy: 0.01)
        XCTAssertNil(einig([2.25, 2.25, 2.38, 0, -0.25, -0.25]), "Gleichstand: lieber kein Befund")
        XCTAssertNil(einig([3, 3, 3]), "zu wenige Stimmen")
        XCTAssertNil(einig([3, 3, 3, 3], [-6, -4.5, -3, -1.5]), "nur eine Drehrichtung")
        XCTAssertNil(einig([]))
    }

    /// Fotos ohne Meer oder Straße dürfen kaum je „Horizont gekippt“ melden (Teller, Tiere, Kleidung).
    func testKaumFalscherHorizontAnEchtenFotos() throws {
        var gemeldet: [String] = []
        for datei in try testfotos() {
            guard let bild = CIImage(contentsOf: datei) else { continue }
            let stimmen = labor.horizontStimmen(bild)
            print("STIMMEN \(datei.lastPathComponent) " + stimmen.map { "\($0.probe):\(String(format: "%.2f", $0.grad))" }.joined(separator: " "))
            guard let grad = Labor.einig(stimmen) else { continue }
            if abs(grad) >= BefundRegeln.horizontAbGrad, abs(grad) <= BefundRegeln.horizontBisGrad {
                gemeldet.append("\(datei.lastPathComponent) \(String(format: "%.1f", grad))")
            }
        }
        print("Horizont gemeldet: \(gemeldet)")
        XCTAssertLessThanOrEqual(gemeldet.count, 6, "\(gemeldet)")
    }

    private func testfotos() throws -> [URL] {
        let ordner = try XCTUnwrap(Bundle(for: Self.self).url(forResource: "beispielfotos", withExtension: nil))
        return FileManager.default.enumerator(at: ordner, includingPropertiesForKeys: nil)?.compactMap { $0 as? URL }
            .filter { $0.pathExtension == "jpg" } ?? []
    }

    // MARK: Farbe (P1, P8)

    func testWaermerMachtWaermer() {
        let bild = flaeche(0.5, 0.55, 0.62)
        let vorher = labor.farbVerhaeltnis(bild)
        XCTAssertLessThan(labor.farbVerhaeltnis(labor.anwenden(Korrektur(waerme: 600), auf: bild)), vorher - 0.02)
        let warm = flaeche(0.62, 0.57, 0.52)
        XCTAssertGreaterThan(labor.farbVerhaeltnis(labor.anwenden(Korrektur(waerme: -600), auf: warm)), labor.farbVerhaeltnis(warm) + 0.02)
    }

    func testBlauerHimmelIstKeinFarbstich() {
        XCTAssertEqual(labor.farbVerhaeltnis(flaeche(0.35, 0.55, 0.85)), 1, "kräftiges Blau ist ein Motiv, kein Stich")
        XCTAssertGreaterThan(labor.farbVerhaeltnis(flaeche(0.5, 0.55, 0.62)), 1 + BefundRegeln.farbeAb, "graue Fläche mit Blaustich")
    }

    // MARK: Licht (P2)

    func testZuDunkelIstNachDemRichtenWeg() {
        for wert in [0.23, 0.3] { pruefeLicht(wert, art: .dunkel) }
    }

    func testZuHellIstNachDemRichtenWeg() {
        for wert in [0.7, 0.8] { pruefeLicht(wert, art: .hell) }
    }

    private func pruefeLicht(_ wert: Double, art: BefundArt) {
        let bild = flaeche(wert, wert, wert)
        let befunde = BefundRegeln.befunde(aus: labor.messen(bild))
        XCTAssertTrue(befunde.contains { $0.art == art }, "\(wert): \(befunde)")
        let danach = labor.anwenden(Korrektur.vorschlag(fuer: befunde), auf: bild)
        let rest = BefundRegeln.befunde(aus: labor.messen(danach))
        XCTAssertFalse(rest.contains { $0.art == .dunkel || $0.art == .hell }, "\(wert) danach: \(rest)")
    }

    func testSchattenWerdenHellerHimmelBleibt() {
        let dunkel = flaeche(0.12, 0.12, 0.12).cropped(to: CGRect(x: 0, y: 0, width: 320, height: 480))
        let bild = dunkel.composited(over: flaeche(0.8, 0.8, 0.8))
        let danach = labor.anwenden(Korrektur(schatten: 1), auf: bild)
        let links = CGRect(x: 60, y: 100, width: 120, height: 200), rechts = CGRect(x: 460, y: 100, width: 120, height: 200)
        XCTAssertGreaterThan(labor.leuchtdichte(danach, in: links), labor.leuchtdichte(bild, in: links) * 1.8)
        XCTAssertEqual(labor.leuchtdichte(danach, in: rechts), labor.leuchtdichte(bild, in: rechts), accuracy: 0.02)
    }

    // MARK: Schärfe (P3)

    private func weich(_ bild: CIImage, _ sigma: Double) -> CIImage {
        bild.clampedToExtent().applyingGaussianBlur(sigma: sigma).cropped(to: bild.extent)
    }

    func testBeispielbilderScharfUndUnscharf() {
        for bild in [meer(hub: 50), Bildwerk.beispiel()] {
            XCTAssertFalse(BefundRegeln.befunde(aus: labor.messen(bild)).contains { $0.art == .unscharf }, "scharf")
            XCTAssertTrue(BefundRegeln.befunde(aus: labor.messen(weich(bild, 6))).contains { $0.art == .unscharf }, "Weichzeichner 6")
        }
    }

    /// Eichung: gemeinfreie Fotos aus qa/beispielfotos, je scharf und weichgezeichnet. Höchstens 10 % Fehler je Gruppe.
    func testSchaerfeAnEchtenFotos() throws {
        let dateien = try testfotos()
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
        let dateien = try testfotos()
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
        let blau = flaeche(0.5, 0.55, 0.66)
        let ohne = try XCTUnwrap(SerienBild.pruefen(blau, mitFarbe: false))
        XCTAssertTrue(ohne.befunde.contains { $0.art == .zuBlau })
        XCTAssertEqual(ohne.korrektur.waerme, 0)
        XCTAssertGreaterThan(try XCTUnwrap(SerienBild.pruefen(blau, mitFarbe: true)).korrektur.waerme, 0)
    }

    func testUnscharfesSerienBildLaesstSichTrotzdemSichern() throws {
        var bild = try XCTUnwrap(SerienBild.pruefen(weich(Bildwerk.beispiel(), 6), mitFarbe: false))
        XCTAssertEqual(bild.lage, .ansehen)
        bild.entscheidung = .weglassen
        XCTAssertEqual(bild.lage, .weggelassen)
        bild.entscheidung = .sichern
        XCTAssertEqual(bild.lage, .gerichtet, "zählt jetzt zu „N sichern“")
        XCTAssertNotNil(Bildwerk.datei(bild.korrektur, original: Bildwerk.beispiel(), quelle: nil))
        bild.gesichert = true
        XCTAssertEqual(bild.lage, .gesichert, "wird nicht doppelt gesichert")
    }

    // MARK: Fertige Datei (P6)

    /// Testfoto mit Aufnahmezeit, Ort und gedrehter Ausrichtung.
    private func fotoDaten(_ typ: UTType, raum: CFString) throws -> Data {
        let cg = try XCTUnwrap(labor.context.createCGImage(Bildwerk.beispiel(), from: CGRect(x: 0, y: 0, width: 1200, height: 900),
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
        XCTAssertEqual(angaben[kCGImagePropertyProfileName as String] as? String, "Display P3", "weiter Farbraum bleibt")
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
        XCTAssertEqual(bild.extent.size, Bildwerk.beispiel().extent.size)
        XCTAssertGreaterThan(labor.messen(bild).helligkeit, labor.messen(Bildwerk.beispiel()).helligkeit * 1.4)
        let eintrag = await p.abzug()
        XCTAssertNotNil(eintrag)
    }
}
