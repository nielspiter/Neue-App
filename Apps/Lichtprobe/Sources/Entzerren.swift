import Foundation
import CoreImage
import CoreImage.CIFilterBuiltins
import Vision

/// Die vier Ecken von dem, was gerade werden soll (Bild an der Wand, Blatt, Schild), als Anteil (0…1) ab der oberen linken Ecke.
struct Viereck: Equatable, Codable, Sendable {
    var obenLinks: CGPoint
    var obenRechts: CGPoint
    var untenRechts: CGPoint
    var untenLinks: CGPoint

    /// Wenn nichts erkannt wird: ein Rahmen etwas innerhalb des Fotos, damit jeder Punkt gut zu greifen ist.
    static let anfang = Viereck(obenLinks: CGPoint(x: 0.1, y: 0.1), obenRechts: CGPoint(x: 0.9, y: 0.1),
                                untenRechts: CGPoint(x: 0.9, y: 0.9), untenLinks: CGPoint(x: 0.1, y: 0.9))

    /// Reihenfolge: oben links, oben rechts, unten rechts, unten links.
    var ecken: [CGPoint] { [obenLinks, obenRechts, untenRechts, untenLinks] }

    /// Nichts zu tun: Alle vier Punkte liegen auf den Ecken des Fotos.
    var istGanz: Bool {
        let ganz = [CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 0), CGPoint(x: 1, y: 1), CGPoint(x: 0, y: 1)]
        return zip(ecken, ganz).allSatisfy { abs($0.x - $1.x) < 0.002 && abs($0.y - $1.y) < 0.002 }
    }

    /// Nach außen gewölbt, nicht überkreuzt und nicht zu schmal. Sonst käme beim Richten Unsinn heraus.
    var gueltig: Bool {
        let e = ecken
        return (0..<4).allSatisfy { i in
            let a = e[i], b = e[(i + 1) % 4], c = e[(i + 2) % 4]
            let quer: CGFloat = (b.x - a.x) * (c.y - b.y)
            let laengs: CGFloat = (b.y - a.y) * (c.x - b.x)
            return quer - laengs > 0.002
        }
    }

    /// Eine Ecke (0 bis 3) an eine neue Stelle. Sie bleibt im Foto; würde das Viereck unbrauchbar, bleibt alles stehen.
    func verschoben(_ ecke: Int, nach p: CGPoint) -> Viereck {
        let punkt = CGPoint(x: min(1, max(0, p.x)), y: min(1, max(0, p.y)))
        var neu = self
        switch ecke {
        case 0: neu.obenLinks = punkt
        case 1: neu.obenRechts = punkt
        case 2: neu.untenRechts = punkt
        case 3: neu.untenLinks = punkt
        default: return self
        }
        return neu.gueltig ? neu : self
    }
}

extension Korrektur {
    /// Neue Ecken (oder keine). Ein alter Zuschnitt passt danach nicht mehr, und das Viereck richtet die Neigung gleich mit.
    func mitViereck(_ neu: Viereck?) -> Korrektur {
        let wert = neu.flatMap { $0.istGanz ? nil : $0 }
        guard wert != viereck else { return self }
        var k = self
        k.viereck = wert
        k.ausschnitt = nil
        if wert != nil { k.drehungGrad = 0 }
        return k
    }

    var ohneViereck: Korrektur {
        var k = self
        k.viereck = nil
        return k
    }
}

extension Labor {
    /// Zieht das Viereck zu einem Rechteck gerade. Das Ergebnis beginnt wieder bei (0, 0).
    func entzerrt(_ bild: CIImage, _ v: Viereck) -> CIImage {
        let e = bild.extent
        func stelle(_ p: CGPoint) -> CGPoint { CGPoint(x: e.minX + p.x * e.width, y: e.minY + (1 - p.y) * e.height) }
        let f = CIFilter.perspectiveCorrection()
        f.inputImage = bild
        f.topLeft = stelle(v.obenLinks)
        f.topRight = stelle(v.obenRechts)
        f.bottomRight = stelle(v.untenRechts)
        f.bottomLeft = stelle(v.untenLinks)
        guard let aus = f.outputImage else { return bild }
        let r = aus.extent
        guard r.width >= 1, r.height >= 1 else { return bild }
        return aus.transformed(by: CGAffineTransform(translationX: -r.minX, y: -r.minY))
            .cropped(to: CGRect(x: 0, y: 0, width: r.width.rounded(.down), height: r.height.rounded(.down)))
    }

    /// Das größte Viereck im Foto; nil = keines erkannt. Scheitert Vision, rechnet es noch einmal nur auf dem Prozessor.
    func viereckSuchen(_ bild: CIImage) -> Viereck? {
        let klein = Bildwerk.verkleinert(bild, kante: 1024)
        for nurProzessor in [false, true] {
            let anfrage = VNDetectRectanglesRequest()
            anfrage.maximumObservations = 8
            anfrage.minimumSize = 0.2
            anfrage.minimumAspectRatio = 0.2
            anfrage.maximumAspectRatio = 1
            anfrage.quadratureTolerance = 35
            anfrage.minimumConfidence = 0.6
            if nurProzessor { Self.aufProzessor(anfrage) }
            guard (try? VNImageRequestHandler(ciImage: klein, options: [:]).perform([anfrage])) != nil else { continue }
            let funde: [Viereck] = (anfrage.results ?? []).map { o in
                // Vision zählt von unten, wir von oben.
                Viereck(obenLinks: CGPoint(x: o.topLeft.x, y: 1 - o.topLeft.y), obenRechts: CGPoint(x: o.topRight.x, y: 1 - o.topRight.y),
                        untenRechts: CGPoint(x: o.bottomRight.x, y: 1 - o.bottomRight.y), untenLinks: CGPoint(x: o.bottomLeft.x, y: 1 - o.bottomLeft.y))
            }
            return funde.filter(\.gueltig).max { Self.flaeche($0) < Self.flaeche($1) }
        }
        return nil
    }

    static func flaeche(_ v: Viereck) -> CGFloat {
        let e = v.ecken
        var summe: CGFloat = 0
        for i in 0..<4 { summe += e[i].x * e[(i + 1) % 4].y - e[(i + 1) % 4].x * e[i].y }
        return abs(summe) / 2
    }
}
