import Foundation
import CoreImage
import CoreImage.CIFilterBuiltins
import Vision

/// Messwerte eines Bildes, alles auf dem Gerät ermittelt (Vision + Core Image). Nichts verlässt das Handy.
struct Messung: Equatable, Sendable {
    /// Mittlere Helligkeit 0…1 (Luma, gewichtet).
    var helligkeit: Double
    /// Horizont-Neigung in Grad (positiv = gegen den Uhrzeigersinn gekippt), nil = kein Horizont gefunden.
    var horizontGrad: Double?
    /// Mittlere Helligkeit des größten Gesichts 0…1, nil = kein Gesicht.
    var gesichtHelligkeit: Double?
    /// Verhältnis Blau zu Rot im Mittel (1 = neutral, > 1 = zu blau, < 1 = zu gelb/rot).
    var blauRot: Double
    /// Kantenstärke 0…1 als Maß der Schärfe (klein = unscharf).
    var schaerfe: Double
    /// Lage des größten Gesichts (0…1, Ursprung unten links wie bei Vision) für die Fettstift-Markierung.
    var gesichtRahmen: CGRect? = nil
}

enum BefundArt: String, CaseIterable, Codable, Sendable {
    case horizont, dunkel, hell, gesichtImSchatten, zuBlau, zuWarm, unscharf

    /// Farbstich ist Geschmack: wird nie ungefragt gerichtet.
    var istFarbe: Bool { self == .zuBlau || self == .zuWarm }
}

/// Ein Befund: was nicht stimmt, wie stark, und ob die App es reparieren kann.
struct Befund: Identifiable, Equatable, Sendable {
    var art: BefundArt
    /// Stärke in der Einheit der Art: Grad (horizont), Blendenstufen (dunkel/hell/gesichtImSchatten), Kelvin (Farbe), 0…1 (unscharf).
    var wert: Double
    var reparierbar: Bool { art != .unscharf }
    var id: BefundArt { art }
}

/// Feste Regeln: aus Messwerten werden Befunde. Reine Logik, ohne Vision, damit sie getestet werden kann.
enum BefundRegeln {
    static let zielHelligkeit = 0.46
    static let horizontAbGrad = 0.8
    static let horizontBisGrad = 12.0
    static let stufenAb = 0.4
    static let farbeAb = 0.08
    static let unscharfUnter = 0.035

    static func befunde(aus m: Messung) -> [Befund] {
        var liste: [Befund] = []
        if let g = m.horizontGrad, abs(g) >= horizontAbGrad, abs(g) <= horizontBisGrad {
            liste.append(Befund(art: .horizont, wert: runde(g, 0.1)))
        }
        let stufen = log2(zielHelligkeit / max(m.helligkeit, 0.01))
        if stufen >= stufenAb { liste.append(Befund(art: .dunkel, wert: runde(stufen, 0.5))) }
        if stufen <= -stufenAb { liste.append(Befund(art: .hell, wert: runde(-stufen, 0.5))) }
        if let gesicht = m.gesichtHelligkeit {
            let gStufen = log2(zielHelligkeit / max(gesicht, 0.01)) - max(stufen, 0)
            if gStufen >= stufenAb { liste.append(Befund(art: .gesichtImSchatten, wert: runde(gStufen, 0.5))) }
        }
        let abweichung = m.blauRot - 1
        if abweichung >= farbeAb { liste.append(Befund(art: .zuBlau, wert: kelvin(abweichung))) }
        if abweichung <= -farbeAb { liste.append(Befund(art: .zuWarm, wert: kelvin(-abweichung))) }
        if m.schaerfe < unscharfUnter { liste.append(Befund(art: .unscharf, wert: m.schaerfe)) }
        return liste.sorted { gewicht($0) > gewicht($1) }
    }

    /// Reihenfolge nach Schwere: was am stärksten auffällt, steht oben.
    static func gewicht(_ b: Befund) -> Double {
        switch b.art {
        case .horizont: return abs(b.wert) / 2
        case .dunkel, .hell, .gesichtImSchatten: return b.wert * 1.2
        case .zuBlau, .zuWarm: return b.wert / 1000
        case .unscharf: return 0.5
        }
    }

    static func kelvin(_ abweichung: Double) -> Double { runde(min(abweichung, 0.5) * 3000, 100) }
    static func runde(_ x: Double, _ raster: Double) -> Double { (x / raster).rounded() * raster }
}

/// Eine Korrektur, wie sie der Probestreifen einstellt. Alle Werte 0 = Original.
struct Korrektur: Equatable, Codable, Sendable {
    var drehungGrad: Double = 0
    var belichtung: Double = 0      // Blendenstufen
    var schatten: Double = 0        // 0…1 Aufhellen der Schatten
    var waerme: Double = 0          // Kelvin, positiv = wärmer

    /// Vorschlag zu den Befunden. `mitFarbe: false` lässt den Farbstich unangetastet
    /// („Alles richten“ ändert keinen Geschmack ungefragt; Farbe nur über den Probestreifen).
    static func vorschlag(fuer befunde: [Befund], mitFarbe: Bool = true) -> Korrektur {
        var k = Korrektur()
        for b in befunde where mitFarbe || !b.art.istFarbe {
            switch b.art {
            case .horizont: k.drehungGrad = -b.wert
            case .dunkel: k.belichtung = b.wert
            case .hell: k.belichtung = -b.wert
            case .gesichtImSchatten: k.schatten = min(1, b.wert / 2)
            case .zuBlau: k.waerme = b.wert
            case .zuWarm: k.waerme = -b.wert
            case .unscharf: break
            }
        }
        return k
    }

    /// Fünf Stufen für den Probestreifen um den Vorschlag einer Art: −1, −½, Vorschlag, +½, +1 (in Stufen der Art).
    static func probestreifen(_ basis: Korrektur, art: BefundArt) -> [Korrektur] {
        let schritte: [Double] = [-1, -0.5, 0, 0.5, 1]
        return schritte.map { s in
            var k = basis
            switch art {
            case .horizont: k.drehungGrad = basis.drehungGrad + s
            case .dunkel, .hell: k.belichtung = basis.belichtung + s
            case .gesichtImSchatten: k.schatten = min(1, max(0, basis.schatten + s / 4))
            case .zuBlau, .zuWarm: k.waerme = basis.waerme + s * 400
            case .unscharf: break
            }
            return k
        }
    }
}

/// Misst ein Bild und wendet Korrekturen an. Läuft vollständig auf dem Gerät.
struct Labor {
    let context = CIContext(options: [.cacheIntermediates: false])

    /// `lage`: Horizont und Gesicht aus einer früheren Messung desselben Motivs übernehmen, statt die
    /// (im Simulator langsame) Bilderkennung erneut zu starten – nur für die Beispielserie der Bildschirmfotos.
    func messen(_ bild: CIImage, lage: Messung? = nil) -> Messung {
        let klein = bild.transformed(by: .init(scaleX: skala(bild), y: skala(bild)))
        let mittel = durchschnitt(klein, in: klein.extent)
        let luma = 0.2126 * mittel.r + 0.7152 * mittel.g + 0.0722 * mittel.b
        var gesicht: Double?
        var rahmen: CGRect?
        var grad: Double?
        if let lage {
            grad = lage.horizontGrad
            rahmen = lage.gesichtRahmen
            if let f = rahmen {
                let e = klein.extent
                let r = CGRect(x: e.minX + f.minX * e.width, y: e.minY + f.minY * e.height,
                               width: f.width * e.width, height: f.height * e.height)
                let g = durchschnitt(klein, in: r)
                gesicht = 0.2126 * g.r + 0.7152 * g.g + 0.0722 * g.b
            }
        } else {
            let gesichter = VNDetectFaceRectanglesRequest()
            let horizont = VNDetectHorizonRequest()
            let handler = VNImageRequestHandler(ciImage: klein, options: [:])
            try? handler.perform([gesichter, horizont])
            if let f = gesichter.results?.max(by: { $0.boundingBox.width < $1.boundingBox.width }) {
                let e = klein.extent
                let r = CGRect(x: e.minX + f.boundingBox.minX * e.width, y: e.minY + f.boundingBox.minY * e.height,
                               width: f.boundingBox.width * e.width, height: f.boundingBox.height * e.height)
                let g = durchschnitt(klein, in: r)
                gesicht = 0.2126 * g.r + 0.7152 * g.g + 0.0722 * g.b
                rahmen = f.boundingBox
            }
            grad = horizont.results?.first.map { Double($0.angle) * 180 / .pi }
        }
        let kanten = CIFilter.edges()
        kanten.inputImage = klein
        kanten.intensity = 1
        let k = kanten.outputImage.map { durchschnitt($0, in: klein.extent) } ?? (r: 0, g: 0, b: 0)
        return Messung(helligkeit: luma, horizontGrad: grad, gesichtHelligkeit: gesicht,
                       blauRot: mittel.b / max(mittel.r, 0.01), schaerfe: (k.r + k.g + k.b) / 3,
                       gesichtRahmen: rahmen)
    }

    func anwenden(_ k: Korrektur, auf bild: CIImage) -> CIImage {
        var out = bild
        if k.drehungGrad != 0 {
            let f = CIFilter.straighten()
            f.inputImage = out
            f.angle = Float(k.drehungGrad * .pi / 180)
            out = f.outputImage?.cropped(to: bild.extent) ?? out
        }
        if k.belichtung != 0 {
            let f = CIFilter.exposureAdjust()
            f.inputImage = out
            f.ev = Float(k.belichtung)
            out = f.outputImage ?? out
        }
        if k.schatten != 0 {
            let f = CIFilter.highlightShadowAdjust()
            f.inputImage = out
            f.shadowAmount = Float(k.schatten)
            f.highlightAmount = 1
            out = f.outputImage ?? out
        }
        if k.waerme != 0 {
            let f = CIFilter.temperatureAndTint()
            f.inputImage = out
            f.neutral = CIVector(x: 6500, y: 0)
            f.targetNeutral = CIVector(x: 6500 + k.waerme, y: 0)
            out = f.outputImage ?? out
        }
        return out.cropped(to: bild.extent)
    }

    private func skala(_ bild: CIImage) -> CGFloat {
        let lang = max(bild.extent.width, bild.extent.height)
        return lang > 768 ? 768 / lang : 1
    }

    private func durchschnitt(_ bild: CIImage, in rect: CGRect) -> (r: Double, g: Double, b: Double) {
        let f = CIFilter.areaAverage()
        f.inputImage = bild
        f.extent = rect
        guard let out = f.outputImage else { return (r: 0, g: 0, b: 0) }
        var px = [Float](repeating: 0, count: 4)
        context.render(out, toBitmap: &px, rowBytes: 16, bounds: CGRect(x: 0, y: 0, width: 1, height: 1),
                       format: .RGBAf, colorSpace: CGColorSpace(name: CGColorSpace.sRGB))
        return (Double(px[0]), Double(px[1]), Double(px[2]))
    }
}
