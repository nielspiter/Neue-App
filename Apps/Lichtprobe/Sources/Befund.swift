import Foundation
import CoreImage
import CoreImage.CIFilterBuiltins
import Vision
import Accelerate

/// Messwerte eines Bildes, alles auf dem Gerät ermittelt (Vision + Core Image). Nichts verlässt das Handy.
struct Messung: Equatable, Sendable {
    /// Mittlere Helligkeit 0…1 in linearem Licht (0,18 = mittleres Grau). Linear, weil auch die Belichtung linear wirkt:
    /// eine Blendenstufe verdoppelt genau diesen Wert.
    var helligkeit: Double
    /// Horizont-Neigung in Grad (positiv = steigt nach rechts, also gegen den Uhrzeigersinn gekippt), nil = kein Horizont gefunden.
    var horizontGrad: Double?
    /// Mittlere Helligkeit des größten Gesichts 0…1 in linearem Licht, nil = kein Gesicht.
    var gesichtHelligkeit: Double?
    /// Verhältnis Blau zu Rot auf den fast grauen Flächen (1 = neutral, > 1 = kühl, < 1 = warm).
    /// Kräftige Farben (Himmel, Wald) zählen nicht; ohne graue Flächen steht hier 1.
    var blauRot: Double
    /// Breite der schärfsten Kanten (Tausendstel der langen Bildkante, groß = unscharf), nil = keine Kanten im Bild.
    var kantenbreite: Double?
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
    /// Stärke in der Einheit der Art: Grad (horizont), Blendenstufen (dunkel/hell/gesichtImSchatten), Kelvin (Farbe), Kantenbreite (unscharf).
    var wert: Double
    var reparierbar: Bool { art != .unscharf }
    var id: BefundArt { art }
}

/// Feste Regeln: aus Messwerten werden Befunde. Reine Logik, ohne Vision, damit sie getestet werden kann.
enum BefundRegeln {
    /// Mittleres Grau in linearem Licht (entspricht 0,46 in Bildwerten).
    static let zielHelligkeit = 0.18
    static let horizontAbGrad = 0.8
    static let horizontBisGrad = 12.0
    /// Ab dieser Abweichung in Blendenstufen gilt ein Bild als zu dunkel oder zu hell.
    static let stufenAb = 0.8
    /// Beim Gesicht erst deutlich später: Dunkle Haut ist kein Belichtungsfehler.
    static let gesichtStufenAb = 1.5
    static let farbeAb = 0.1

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
            if gStufen >= gesichtStufenAb { liste.append(Befund(art: .gesichtImSchatten, wert: runde(gStufen, 0.5))) }
        }
        let abweichung = m.blauRot - 1
        if abweichung >= farbeAb { liste.append(Befund(art: .zuBlau, wert: kelvin(abweichung))) }
        if abweichung <= -farbeAb { liste.append(Befund(art: .zuWarm, wert: kelvin(-abweichung))) }
        if let breite = m.kantenbreite, breite > Schaerfe.unscharfAb { liste.append(Befund(art: .unscharf, wert: breite)) }
        return liste.sorted { gewicht($0) > gewicht($1) }
    }

    /// Reihenfolge nach Schwere: was am stärksten auffällt, steht oben.
    static func gewicht(_ b: Befund) -> Double {
        switch b.art {
        case .horizont: return abs(b.wert) / 2
        case .dunkel, .hell, .gesichtImSchatten: return b.wert * 1.2
        case .zuBlau, .zuWarm: return 0.1 // Farbe ist Geschmack und steht deshalb immer unten.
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
            case .gesichtImSchatten: k.schatten = min(1, b.wert / 3)
            case .zuBlau: k.waerme = b.wert
            case .zuWarm: k.waerme = -b.wert
            case .unscharf: break
            }
        }
        return k
    }

    /// Fünf Stufen für den Probestreifen um den Vorschlag einer Art: −1, −½, Vorschlag, +½, +1 (in Stufen der Art).
    static func probestreifen(_ basis: Korrektur, art: BefundArt) -> [Korrektur] {
        [-1, -0.5, 0, 0.5, 1].map { basis.verschoben(art, um: $0) }
    }

    /// Dieselbe Korrektur, bei einer Art um `s` Stufen verändert (Grad, Blenden, Viertel Schatten, 400 Kelvin).
    func verschoben(_ art: BefundArt, um s: Double) -> Korrektur {
        var k = self
        switch art {
        case .horizont: k.drehungGrad += s
        case .dunkel, .hell: k.belichtung += s
        case .gesichtImSchatten: k.schatten = min(1, max(0, schatten + s / 4))
        case .zuBlau, .zuWarm: k.waerme += s * 400
        case .unscharf: break
        }
        return k
    }
}

/// Misst ein Bild und wendet Korrekturen an. Läuft vollständig auf dem Gerät.
struct Labor: @unchecked Sendable {
    let context = CIContext(options: [.cacheIntermediates: false])

    /// `lage`: Horizont und Gesicht aus einer früheren Messung desselben Motivs übernehmen, statt die
    /// (im Simulator langsame) Bilderkennung erneut zu starten – nur für die Beispielserie der Bildschirmfotos.
    func messen(_ bild: CIImage, lage: Messung? = nil) -> Messung {
        let klein = Bildwerk.verkleinert(bild, kante: 768)
        let e = klein.extent
        var rahmen = lage?.gesichtRahmen
        var grad = lage?.horizontGrad
        if lage == nil {
            let gesichter = VNDetectFaceRectanglesRequest()
            try? VNImageRequestHandler(ciImage: klein, options: [:]).perform([gesichter])
            rahmen = gesichter.results?.max(by: { $0.boundingBox.width < $1.boundingBox.width })?.boundingBox
            grad = horizont(klein)
        }
        let gesicht = rahmen.map { f in
            leuchtdichte(klein, in: CGRect(x: e.minX + f.minX * e.width, y: e.minY + f.minY * e.height,
                                           width: f.width * e.width, height: f.height * e.height))
        }
        return Messung(helligkeit: leuchtdichte(klein, in: e), horizontGrad: grad, gesichtHelligkeit: gesicht,
                       blauRot: farbVerhaeltnis(klein), kantenbreite: kantenbreite(bild), gesichtRahmen: rahmen)
    }

    /// Horizont-Neigung mit Gegenprobe. Eine einzelne Messung schwankt um gut ein Grad und bleibt bei kleinen Neigungen oft stumm
    /// (Protokoll 22.12.2026). Darum wird das Bild siebenmal um bekannte Winkel gedreht gemessen und nur gewertet, worin sich die Mehrheit
    /// einig ist. Weil jede Probe die Drehrichtung mitprüft, kann „gerade richten“ ein Bild nicht mehr schiefer machen.
    func horizont(_ bild: CIImage) -> Double? { Self.einig(horizontStimmen(bild)) }

    /// Je Probe die Neigung, die das ungedrehte Bild danach hätte.
    func horizontStimmen(_ bild: CIImage) -> [Stimme] {
        let klein = Bildwerk.verkleinert(bild, kante: 768)
        return [-6, -4.5, -3, 0, 3, 4.5, 6].compactMap { probe -> Stimme? in
            // Vision meldet den Winkel im Uhrzeigersinn; hier gilt gegen den Uhrzeigersinn als positiv.
            horizontWinkel(probe == 0 ? klein : gedreht(klein, grad: probe)).map { Stimme(probe: probe, grad: -$0 - probe) }
        }
    }

    struct Stimme: Equatable, Sendable {
        /// Um so viel Grad war das Bild für diese Messung gedreht.
        var probe: Double
        var grad: Double
    }

    /// Mitte der größten Gruppe, die höchstens ein Grad auseinanderliegt. Es braucht mindestens vier Stimmen, zwei Drittel aller Stimmen
    /// und Zustimmung aus beiden Drehrichtungen. Sonst kein Befund: Teller, Tiere und Kleidung haben keinen Horizont.
    static func einig(_ stimmen: [Stimme]) -> Double? {
        let s = stimmen.sorted { $0.grad < $1.grad }
        var beste: ArraySlice<Stimme> = []
        for i in s.indices {
            let gruppe = s[i...].prefix { $0.grad - s[i].grad <= 1 }
            if gruppe.count > beste.count { beste = gruppe }
        }
        guard beste.count >= 4, beste.count * 3 >= s.count * 2,
              beste.contains(where: { $0.probe < 0 }), beste.contains(where: { $0.probe > 0 }) else { return nil }
        return beste[beste.startIndex + beste.count / 2].grad
    }

    func horizontWinkel(_ bild: CIImage) -> Double? {
        let anfrage = VNDetectHorizonRequest()
        try? VNImageRequestHandler(ciImage: bild, options: [:]).perform([anfrage])
        return anfrage.results?.first.map { Double($0.angle) * 180 / .pi }
    }

    /// Dreht gegen den Uhrzeigersinn (positiv) und schneidet so zu, dass keine leeren Ecken bleiben.
    private func gedreht(_ bild: CIImage, grad: Double) -> CIImage {
        let f = CIFilter.straighten()
        f.inputImage = bild
        f.angle = Float(grad * .pi / 180)
        return f.outputImage?.cropped(to: bild.extent) ?? bild
    }

    func anwenden(_ k: Korrektur, auf bild: CIImage) -> CIImage {
        var out = bild
        if k.drehungGrad != 0 { out = gedreht(out, grad: k.drehungGrad) }
        if k.belichtung != 0 {
            let f = CIFilter.exposureAdjust()
            f.inputImage = out
            f.ev = Float(k.belichtung)
            out = f.outputImage ?? out
        }
        if k.schatten != 0 {
            out = schattenAufgehellt(out, k.schatten)
        }
        if k.waerme != 0 {
            // `neutral` ist die Farbe des Lichts im Foto, `targetNeutral` das Ziel: kühles Licht (hohe Kelvin) wird neutral, das Bild also wärmer.
            let f = CIFilter.temperatureAndTint()
            f.inputImage = out
            f.neutral = CIVector(x: min(12_000, max(3_000, 6500 + k.waerme)), y: 0)
            f.targetNeutral = CIVector(x: 6500, y: 0)
            out = f.outputImage ?? out
        }
        return out.cropped(to: bild.extent)
    }

    /// Hellt nur dunkle Bereiche auf (bis anderthalb Blenden); ab hellem Mittelgrau bleibt alles, wie es war.
    /// Eigene Maske statt `highlightShadowAdjust`, weil der Filter auch den Himmel deutlich heller machte (gemessen 22.12.2026).
    private func schattenAufgehellt(_ bild: CIImage, _ staerke: Double) -> CIImage {
        let zug = CIFilter.colorMatrix()
        zug.inputImage = bild
        let v = CIVector(x: -0.2126 * 2, y: -0.7152 * 2, z: -0.0722 * 2, w: 0)
        zug.rVector = v
        zug.gVector = v
        zug.bVector = v
        zug.aVector = CIVector(x: 0, y: 0, z: 0, w: 1)
        zug.biasVector = CIVector(x: 1, y: 1, z: 1, w: 0)
        let klemme = CIFilter.colorClamp()
        klemme.inputImage = zug.outputImage
        let hell = CIFilter.exposureAdjust()
        hell.inputImage = bild
        hell.ev = Float(1.5 * staerke)
        let mischer = CIFilter.blendWithMask()
        mischer.inputImage = hell.outputImage
        mischer.backgroundImage = bild
        // Weiche Maske: Kanten im Gesicht bleiben erhalten, Übergänge ohne sichtbaren Rand.
        mischer.maskImage = klemme.outputImage?.clampedToExtent()
            .applyingGaussianBlur(sigma: max(bild.extent.width, bild.extent.height) * 0.008).cropped(to: bild.extent)
        return mischer.outputImage ?? bild
    }

    /// Mittlere Helligkeit eines Ausschnitts in linearem Licht.
    func leuchtdichte(_ bild: CIImage, in rect: CGRect) -> Double {
        let f = CIFilter.areaAverage()
        f.inputImage = bild
        f.extent = rect
        guard let out = f.outputImage else { return 0 }
        var px = [Float](repeating: 0, count: 4)
        context.render(out, toBitmap: &px, rowBytes: 16, bounds: CGRect(x: 0, y: 0, width: 1, height: 1),
                       format: .RGBAf, colorSpace: CGColorSpace(name: CGColorSpace.linearSRGB))
        return 0.2126 * Double(px[0]) + 0.7152 * Double(px[1]) + 0.0722 * Double(px[2])
    }

    /// Blau/Rot auf den fast grauen Flächen eines 96-Pixel-Bildes.
    func farbVerhaeltnis(_ bild: CIImage) -> Double {
        let mini = Bildwerk.verkleinert(bild, kante: 96)
        let b = max(1, Int(mini.extent.width)), h = max(1, Int(mini.extent.height))
        var px = [Float](repeating: 0, count: b * h * 4)
        context.render(mini, toBitmap: &px, rowBytes: b * 16,
                       bounds: CGRect(x: mini.extent.minX, y: mini.extent.minY, width: CGFloat(b), height: CGFloat(h)),
                       format: .RGBAf, colorSpace: CGColorSpace(name: CGColorSpace.sRGB))
        var rot = 0.0, blau = 0.0, zahl = 0
        for i in stride(from: 0, to: px.count, by: 4) {
            let hoch = max(px[i], px[i + 1], px[i + 2]), tief = min(px[i], px[i + 1], px[i + 2])
            guard hoch > 0.12, hoch < 0.98, (hoch - tief) / hoch < 0.25 else { continue }
            rot += Double(px[i]); blau += Double(px[i + 2]); zahl += 1
        }
        guard zahl * 12 >= b * h, rot > 0 else { return 1 }
        return blau / rot
    }

    /// Schärfe am Original, höchstens auf 2400 px verkleinert (bei 768 px wäre feines Verwackeln unsichtbar).
    func kantenbreite(_ bild: CIImage) -> Double? {
        let gross = Bildwerk.verkleinert(bild, kante: Schaerfe.messkante)
        let w = Int(gross.extent.width), h = Int(gross.extent.height)
        guard w > 32, h > 32 else { return nil }
        var px = [UInt8](repeating: 0, count: w * h * 4)
        context.render(gross, toBitmap: &px, rowBytes: w * 4,
                       bounds: CGRect(x: gross.extent.minX, y: gross.extent.minY, width: CGFloat(w), height: CGFloat(h)),
                       format: .RGBA8, colorSpace: CGColorSpace(name: CGColorSpace.sRGB))
        var grau = [Float](repeating: 0, count: w * h)
        var kanal = grau
        for (i, gewicht) in [Float(0.299), 0.587, 0.114].enumerated() {
            var g = gewicht / 255
            px.withUnsafeBufferPointer { vDSP_vfltu8($0.baseAddress! + i, 4, &kanal, 1, vDSP_Length(w * h)) }
            let teil = kanal
            grau.withUnsafeMutableBufferPointer { ziel in
                vDSP_vsma(teil, 1, &g, ziel.baseAddress!, 1, ziel.baseAddress!, 1, vDSP_Length(w * h))
            }
        }
        return Schaerfe.kantenbreite(grau, breite: w, hoehe: h)
    }
}
