import Foundation
import CoreImage
import CoreImage.CIFilterBuiltins
import Vision
import Accelerate

/// Messwerte eines Bildes, alles auf dem Gerät ermittelt. Nichts verlässt das Handy.
struct Messung: Equatable, Sendable {
    var licht: LichtMass
    var farbe: FarbMass
    /// nil = kein Horizont erkannt.
    var horizont: Horizont? = nil
    var gesicht: Gesicht? = nil
    /// Breite der schärfsten Kanten (Tausendstel der langen Bildkante, groß = unscharf), nil = keine Kanten im Bild.
    var kantenbreite: Double? = nil

    /// Größtes Gesicht im Bild.
    struct Gesicht: Equatable, Sendable {
        /// Lage (0…1, Ursprung unten links wie bei Vision).
        var rahmen: CGRect
        /// Mittlere Helligkeit des Gesichts, linear 0…1.
        var helligkeit: Double
        /// So hell ist das hellste Viertel des übrigen Bildes mindestens, linear. (Nicht die Mitte: Haare und Kleidung sind im Gegenlicht auch dunkel.)
        var umgebung: Double

        /// Gegenlicht: Gesicht dunkel UND Umgebung deutlich hell. Dunkle Haut allein ist kein Fehler.
        /// Ergebnis: So viele Stufen heller, höchstens 1½. Mehr holt aus dem Schatten nur Flecken und falsche Farben.
        var imSchatten: Double? {
            guard helligkeit <= 0.07, umgebung >= 0.35 else { return nil }
            return min(1.5, max(1, LichtMass.halbe(log2(0.18 / max(helligkeit, 0.001)))))
        }
    }
}

enum BefundArt: String, CaseIterable, Codable, Sendable {
    case horizont, dunkel, hell, gesichtImSchatten, zuBlau, zuWarm, unscharf
    /// Nur zum Einstellen von Hand, nie ein Befund.
    case kontrast, saettigung

    /// Farbstich ist Geschmack: wird nie ungefragt gerichtet.
    var istFarbe: Bool { self == .zuBlau || self == .zuWarm }
    var istLicht: Bool { self == .dunkel || self == .hell || self == .gesichtImSchatten }
    /// Werte in Prozent statt in Stufen oder Grad.
    var inProzent: Bool { istFarbe || self == .kontrast || self == .saettigung }
}

/// Ein Befund: was nicht stimmt, wie stark, und ob die App es reparieren kann.
struct Befund: Identifiable, Equatable, Sendable {
    var art: BefundArt
    /// Stärke in der Einheit der Art: Grad (horizont), Blendenstufen (dunkel/hell/gesichtImSchatten), Prozent Blau/Rot (Farbe), Kantenbreite (unscharf).
    var wert: Double
    /// Nur bei „zu hell“: Ein großer Teil ist reines Weiß. Dort ist nichts mehr zu holen, und das sagt die App.
    var ausgebrannt = false
    var reparierbar: Bool { art != .unscharf }
    var id: BefundArt { art }
}

/// Feste Regeln: aus Messwerten werden Befunde. Reine Logik, damit sie getestet werden kann.
enum BefundRegeln {
    static let horizontAbGrad = 1.0
    static let horizontBisGrad = 12.0
    /// Ab hier dreht die Serie nicht mehr ungesehen, sondern bittet um einen Blick.
    static let horizontAnsehenAb = 3.0

    static func befunde(aus m: Messung) -> [Befund] {
        var liste: [Befund] = []
        if let g = m.horizont?.grad, abs(g) >= horizontAbGrad, abs(g) <= horizontBisGrad {
            liste.append(Befund(art: .horizont, wert: (g * 10).rounded() / 10))
        }
        if let stufen = m.licht.zuDunkel { liste.append(Befund(art: .dunkel, wert: stufen)) }
        if let stufen = m.licht.zuHell { liste.append(Befund(art: .hell, wert: stufen, ausgebrannt: m.licht.weiss >= LichtMass.ausgebranntAb)) }
        // Ist das ganze Foto zu dunkel, hilft zuerst das; das Gesicht wird dabei mit heller.
        if m.licht.zuDunkel == nil, let stufen = m.gesicht?.imSchatten { liste.append(Befund(art: .gesichtImSchatten, wert: stufen)) }
        if let stich = m.farbe.stich {
            liste.append(Befund(art: stich > 1 ? .zuBlau : .zuWarm, wert: abs(stich - 1) * 100))
        }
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
        case .kontrast, .saettigung: return 0
        }
    }

    /// Was sich von Hand einstellen lässt, auch ohne Befund: Helligkeit, Horizont, Kontrast, Sättigung und Wärme.
    /// Ein schiefer Horizont wird oft nicht erkannt (docs/messung.md); dann dreht der Nutzer selbst.
    static func einstellbar(_ befunde: [Befund]) -> [BefundArt] {
        var liste = befunde.filter(\.reparierbar).map(\.art)
        if !liste.contains(where: \.istLicht) { liste.append(.dunkel) }
        if !liste.contains(.horizont) { liste.append(.horizont) }
        liste += [.kontrast, .saettigung]
        if !liste.contains(where: \.istFarbe) { liste.append(.zuBlau) }
        return liste.sorted { reihe($0) < reihe($1) }
    }

    /// Womit das Einstellen beginnt: mit der gefundenen Sache, sonst mit der Helligkeit.
    static func zuerst(_ befunde: [Befund]) -> BefundArt {
        befunde.filter(\.reparierbar).map(\.art).min { reihe($0) < reihe($1) } ?? .dunkel
    }

    /// Licht zuerst, Farbe zuletzt.
    private static func reihe(_ art: BefundArt) -> Int {
        switch art {
        case .dunkel, .hell: return 0
        case .gesichtImSchatten: return 1
        case .horizont: return 2
        case .kontrast: return 3
        case .saettigung: return 4
        case .zuBlau, .zuWarm: return 5
        case .unscharf: return 6
        }
    }

    enum Pruefpunkt: String, CaseIterable { case horizont, licht, farbe, schaerfe }

    /// Was sich an diesem Foto nicht beurteilen ließ. Darüber sagt die App nichts, statt „in Ordnung“ zu behaupten.
    static func nichtBeurteilt(_ m: Messung) -> [Pruefpunkt] {
        Pruefpunkt.allCases.filter { punkt in
            switch punkt {
            case .horizont: return m.horizont.map { abs($0.grad) > horizontBisGrad } ?? true
            case .licht: return false
            case .farbe: return !m.farbe.messbar
            case .schaerfe: return m.kantenbreite == nil
            }
        }
    }
}

/// Eine Korrektur, wie sie der Probestreifen einstellt. Alle Werte 0 = Original.
struct Korrektur: Equatable, Codable, Sendable {
    var drehungGrad: Double = 0
    /// Blendenstufen. Heller: Lichter laufen weich aus. Dunkler: Weiß bleibt Weiß.
    var belichtung: Double = 0
    /// Aufhellen der Schatten in Blendenstufen (0…3).
    var schatten: Double = 0
    /// Ausgleich des Verhältnisses Blau/Rot in Prozent, positiv = wärmer.
    var waerme: Double = 0
    /// Prozent, positiv = mehr. Schwarz bleibt Schwarz, Weiß bleibt Weiß.
    var kontrast: Double = 0
    /// Prozent, positiv = kräftiger, −100 = schwarzweiß.
    var saettigung: Double = 0
    /// Was nach dem Drehen vom Foto bleibt; nil = das ganze Foto.
    var ausschnitt: Ausschnitt?
    /// Schräg fotografiert: diese vier Ecken werden zum Rechteck, vor allem anderen; nil = nichts.
    var viereck: Viereck? = nil

    enum CodingKeys: String, CodingKey { case drehungGrad, belichtung, schatten, waerme, kontrast, saettigung, ausschnitt, viereck }

    /// Vorschlag zu den Befunden. `mitFarbe: false` lässt den Farbstich unangetastet
    /// („Alles richten“ ändert keinen Geschmack ungefragt; Farbe nur über den Probestreifen).
    static func vorschlag(fuer befunde: [Befund], mitFarbe: Bool = true) -> Korrektur {
        var k = Korrektur()
        for b in befunde where mitFarbe || !b.art.istFarbe {
            switch b.art {
            case .horizont: k.drehungGrad = -b.wert
            case .dunkel: k.belichtung = b.wert
            case .hell: k.belichtung = -b.wert
            case .gesichtImSchatten: k.schatten = b.wert
            case .zuBlau: k.waerme = b.wert
            case .zuWarm: k.waerme = -b.wert
            case .unscharf, .kontrast, .saettigung: break
            }
        }
        return k
    }

    /// Die einzige Sache, die der Hauptknopf richtet: Ihre fünf Stufen stehen gleich unter dem Befund. Farbe zählt nicht, sie ist Geschmack.
    static func einzige(_ befunde: [Befund]) -> Befund? {
        let liste = befunde.filter { $0.reparierbar && !$0.art.istFarbe }
        return liste.count == 1 ? liste[0] : nil
    }

    /// Was unter dem Befund gerade gewählt ist: der Vorschlag, bei nur einer Sache deren angetippte Stufe (0 bis 4, 2 = Vorschlag).
    /// `aus`: Was in der Liste abgeschaltet ist, bleibt, wie es ist.
    static func gewaehlt(_ befunde: [Befund], stufe: Int, aus: Set<BefundArt> = []) -> Korrektur {
        let k = vorschlag(fuer: befunde.filter { !aus.contains($0.art) }, mitFarbe: false)
        guard let art = einzige(befunde)?.art else { return k }
        let werte = stufenWerte(art, vorschlag: k.wert(art))
        return werte.indices.contains(stufe) ? k.mit(art, werte[stufe]) : k
    }

    /// Fünf Stufen für die Streifen einer Sache. Streifen 1 = Original, 3 = Vorschlag, 5 = doppelt so viel.
    /// Ohne Vorschlag (0) liegt das Original in der Mitte, daneben je eine halbe und eine ganze Stufe.
    static func stufenWerte(_ art: BefundArt, vorschlag v: Double) -> [Double] {
        if v == 0 { return [-1, -0.5, 0, 0.5, 1].map { $0 * einheit(art) } }
        return [0, 0.5, 1, 1.5, 2].map { begrenzt(art, $0 * v) }
    }

    /// Die fünf Fassungen dazu. Jede ändert nur diese eine Sache, darum ist Streifen 1 wirklich das Original.
    static func probestreifen(_ art: BefundArt, vorschlag v: Double) -> [Korrektur] {
        stufenWerte(art, vorschlag: v).map { Korrektur().mit(art, $0) }
    }

    /// Ein ganzer Schritt: 1 Blende, 4 Grad, 12 Prozent Blau/Rot, 20 Prozent Kontrast, 30 Prozent Sättigung. Beim Drehen steht links, was nach links dreht (Plus).
    static func einheit(_ art: BefundArt) -> Double {
        switch art {
        case .horizont: return -4
        case .zuBlau, .zuWarm: return 12
        case .kontrast: return 20
        case .saettigung: return 30
        case .dunkel, .hell, .gesichtImSchatten, .unscharf: return 1
        }
    }

    /// So weit reicht der Schieber: immer vom Original aus in beide Richtungen, damit sich auch ein falscher Vorschlag umkehren lässt.
    /// Nur Schatten lassen sich allein aufhellen.
    static func reichweite(_ art: BefundArt, vorschlag v: Double) -> ClosedRange<Double> {
        let ende: Double
        switch art {
        case .horizont: ende = ReglerMass.winkelEnde(2 * abs(v))
        case .zuBlau, .zuWarm: ende = max(24, 2 * abs(v)).rounded(.up)
        case .kontrast: ende = 50
        case .saettigung: ende = 100
        case .dunkel, .hell, .gesichtImSchatten, .unscharf: ende = max(2, 2 * abs(v))
        }
        return begrenzt(art, -ende)...begrenzt(art, ende)
    }

    /// Schieber und Winkelskala dazu, so herum wie die fünf Streifen: Was dort rechts liegt, liegt auch hier rechts.
    /// Beim Drehen liegt links immer, was nach links dreht (Plus). Licht in Zehntel-Stufen, Drehen in Zehntelgrad, Farbe in ganzen Prozent.
    static func regler(_ art: BefundArt, vorschlag v: Double) -> ReglerMass {
        let rechts = art == .horizont || v == 0 ? einheit(art) : v
        return ReglerMass(bereich: reichweite(art, vorschlag: v), richtung: rechts < 0 ? -1 : 1, schritt: art.inProzent ? 1 : 0.1,
                          vorschlag: v, fang: art == .horizont ? 0.2 : 0)
    }

    static func begrenzt(_ art: BefundArt, _ wert: Double) -> Double {
        switch art {
        case .gesichtImSchatten: return min(3, max(0, wert))
        case .zuBlau, .zuWarm: return min(60, max(-40, wert))
        case .kontrast: return min(50, max(-50, wert))
        case .saettigung: return min(100, max(-100, wert))
        case .horizont, .dunkel, .hell, .unscharf: return wert
        }
    }

    /// Wert dieser Sache in der Korrektur (Grad, Blenden, Prozent).
    func wert(_ art: BefundArt) -> Double {
        switch art {
        case .horizont: return drehungGrad
        case .dunkel, .hell: return belichtung
        case .gesichtImSchatten: return schatten
        case .zuBlau, .zuWarm: return waerme
        case .kontrast: return kontrast
        case .saettigung: return saettigung
        case .unscharf: return 0
        }
    }

    /// Dieselbe Korrektur mit einem anderen Wert für diese eine Sache.
    func mit(_ art: BefundArt, _ wert: Double) -> Korrektur {
        var k = self
        let w = Self.begrenzt(art, wert)
        switch art {
        case .horizont: k.drehungGrad = w
        case .dunkel, .hell: k.belichtung = w
        case .gesichtImSchatten: k.schatten = w
        case .zuBlau, .zuWarm: k.waerme = w
        case .kontrast: k.kontrast = w
        case .saettigung: k.saettigung = w
        case .unscharf: break
        }
        return k
    }

    /// Ein Teil der Korrektur (0 = Original, 1 = ganz), für die Streifen vom Fehler zum Ergebnis. Ohne Zuschnitt: Alle fünf sind gleich groß.
    func anteil(_ t: Double) -> Korrektur {
        Korrektur(drehungGrad: drehungGrad * t, belichtung: belichtung * t, schatten: schatten * t, waerme: waerme * t,
                  kontrast: kontrast * t, saettigung: saettigung * t)
    }

    /// Dieselbe Korrektur am ganzen Foto.
    var ohneAusschnitt: Korrektur {
        var k = self
        k.ausschnitt = nil
        return k
    }
}

extension Korrektur {
    /// Was es früher nicht gab, fehlt in alten Einträgen und heißt dort: nicht geändert.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init(drehungGrad: try c.decodeIfPresent(Double.self, forKey: .drehungGrad) ?? 0,
                  belichtung: try c.decodeIfPresent(Double.self, forKey: .belichtung) ?? 0,
                  schatten: try c.decodeIfPresent(Double.self, forKey: .schatten) ?? 0,
                  waerme: try c.decodeIfPresent(Double.self, forKey: .waerme) ?? 0,
                  kontrast: try c.decodeIfPresent(Double.self, forKey: .kontrast) ?? 0,
                  saettigung: try c.decodeIfPresent(Double.self, forKey: .saettigung) ?? 0,
                  ausschnitt: try c.decodeIfPresent(Ausschnitt.self, forKey: .ausschnitt),
                  viereck: try c.decodeIfPresent(Viereck.self, forKey: .viereck))
    }
}

/// Misst ein Bild und wendet Korrekturen an. Läuft vollständig auf dem Gerät.
struct Labor: @unchecked Sendable {
    let context = CIContext(options: [.cacheIntermediates: false])

    func messen(_ bild: CIImage) -> Messung {
        let r = raster(bild)
        return Messung(licht: LichtMass(r), farbe: FarbMass(r), horizont: Horizont.suchen(r), gesicht: gesicht(bild, r),
                       kantenbreite: kantenbreite(bild))
    }

    /// Verkleinerte Fassung (1024 Punkte) in Bildwerten; daraus wird alles außer der Schärfe gemessen.
    func raster(_ bild: CIImage, kante: CGFloat = 1024) -> Raster {
        let klein = Bildwerk.feinVerkleinert(bild, kante: kante), e = klein.extent
        let w = max(1, Int(e.width)), h = max(1, Int(e.height))
        var px = [Float](repeating: 0, count: w * h * 4)
        context.render(klein, toBitmap: &px, rowBytes: w * 16, bounds: CGRect(x: e.minX, y: e.minY, width: CGFloat(w), height: CGFloat(h)),
                       format: .RGBAf, colorSpace: CGColorSpace(name: CGColorSpace.sRGB))
        var werte = [Float](repeating: 0, count: w * h * 3)
        px.withUnsafeBufferPointer { q in
            werte.withUnsafeMutableBufferPointer { z in
                for i in 0..<(w * h) {
                    z[i * 3] = min(1, max(0, q[i * 4]))
                    z[i * 3 + 1] = min(1, max(0, q[i * 4 + 1]))
                    z[i * 3 + 2] = min(1, max(0, q[i * 4 + 2]))
                }
            }
        }
        return Raster(breite: w, hoehe: h, werte: werte)
    }

    // MARK: Gesicht

    private func gesicht(_ bild: CIImage, _ r: Raster) -> Messung.Gesicht? {
        gesichtRahmen(bild).flatMap { Self.gesicht(in: $0, r) }
    }

    /// Helligkeit des Gesichts und des übrigen Bildes. `rahmen` 0…1 mit Ursprung unten links.
    static func gesicht(in rahmen: CGRect, _ bild: Raster) -> Messung.Gesicht? {
        let r = bild.verkleinert(auf: 256), hell = r.leuchtdichten()
        var innen = 0.0, zahl = 0
        var aussen: [Float] = []
        for y in 0..<r.hoehe {
            for x in 0..<r.breite {
                let p = CGPoint(x: (Double(x) + 0.5) / Double(r.breite), y: 1 - (Double(y) + 0.5) / Double(r.hoehe))
                if rahmen.contains(p) { innen += Double(hell[y * r.breite + x]); zahl += 1 } else { aussen.append(hell[y * r.breite + x]) }
            }
        }
        guard zahl > 0 else { return nil }
        return Messung.Gesicht(rahmen: rahmen, helligkeit: innen / Double(zahl), umgebung: Raster.anteil(aussen, 0.75))
    }

    /// Größtes Gesicht mit Vision. Scheitert Vision (Simulatoren), rechnet es noch einmal nur auf dem Prozessor;
    /// erst wenn auch das nicht geht, sucht die ältere Erkennung von Core Image.
    func gesichtRahmen(_ bild: CIImage) -> CGRect? {
        let klein = Bildwerk.verkleinert(bild, kante: 768)
        for nurProzessor in [false, true] {
            let anfrage = VNDetectFaceRectanglesRequest()
            if nurProzessor { Self.aufProzessor(anfrage) }
            guard (try? VNImageRequestHandler(ciImage: klein, options: [:]).perform([anfrage])) != nil else { continue }
            return anfrage.results?.max(by: { $0.boundingBox.width < $1.boundingBox.width })?.boundingBox
        }
        let e = klein.extent
        let sucher = CIDetector(ofType: CIDetectorTypeFace, context: context, options: [CIDetectorAccuracy: CIDetectorAccuracyHigh])
        guard let f = sucher?.features(in: klein).max(by: { $0.bounds.width < $1.bounds.width })?.bounds else { return nil }
        return CGRect(x: (f.minX - e.minX) / e.width, y: (f.minY - e.minY) / e.height, width: f.width / e.width, height: f.height / e.height)
    }

    static func aufProzessor(_ anfrage: VNRequest) {
        for (stufe, geraete) in (try? anfrage.supportedComputeStageDevices) ?? [:] {
            for geraet in geraete {
                if case .cpu = geraet { anfrage.setComputeDevice(geraet, for: stufe) }
            }
        }
    }

    // MARK: Korrigieren

    /// Dreht gegen den Uhrzeigersinn (positiv) und schneidet so zu, dass keine leeren Ecken bleiben.
    func gedreht(_ bild: CIImage, grad: Double) -> CIImage {
        let f = CIFilter.straighten()
        f.inputImage = bild
        f.angle = Float(grad * .pi / 180)
        return f.outputImage?.cropped(to: bild.extent) ?? bild
    }

    /// Richtet ein Bild. Ohne Zuschnitt und Viereck bleibt seine Größe gleich.
    func anwenden(_ k: Korrektur, auf bild: CIImage) -> CIImage {
        var out = bild
        if let v = k.viereck { out = entzerrt(out, v) }
        let flaeche = out.extent
        if k.drehungGrad != 0 { out = gedreht(out, grad: k.drehungGrad) }
        if k.schatten != 0 { out = schattenAufgehellt(out, k.schatten) }
        if k.belichtung != 0 { out = belichtet(out, k.belichtung) }
        if k.waerme != 0 {
            let g = FarbMass.verstaerkung(1 + k.waerme / 100)
            let f = CIFilter.colorMatrix()
            f.inputImage = out
            f.rVector = CIVector(x: g.rot, y: 0, z: 0, w: 0)
            f.gVector = CIVector(x: 0, y: g.gruen, z: 0, w: 0)
            f.bVector = CIVector(x: 0, y: 0, z: g.blau, w: 0)
            f.aVector = CIVector(x: 0, y: 0, z: 0, w: 1)
            out = f.outputImage ?? out
        }
        if k.kontrast != 0 { out = kontrastiert(out, k.kontrast) }
        if k.saettigung != 0 { out = gesaettigt(out, k.saettigung) }
        return beschnitten(out.cropped(to: flaeche), k.ausschnitt)
    }

    /// Schneidet auf den Ausschnitt zu, auf ganze Bildpunkte: Es wird nichts neu gerechnet.
    func beschnitten(_ bild: CIImage, _ a: Ausschnitt?) -> CIImage {
        guard let a else { return bild }
        let r = a.punkte(in: bild.extent)
        return bild.cropped(to: r).transformed(by: CGAffineTransform(translationX: -r.minX, y: -r.minY))
    }

    /// Ausgangswert je Helligkeit für `prozent` Kontrast: Unter der Mitte wird es dunkler, darüber heller (bei Minus umgekehrt).
    /// Schwarz und Weiß bleiben stehen, darum läuft nichts aus; beim Senken werden Tiefen höchstens viermal heller (sonst käme nur Rauschen).
    static func kontrastFaktor(_ hell: Double, _ prozent: Double) -> Double {
        let mitte = 0.46, g = pow(2, prozent / 50)
        let v = min(1, max(0.002, Double(Raster.bildwert(Float(hell)))))
        let neu = v < mitte ? mitte * pow(v / mitte, g) : 1 - (1 - mitte) * pow((1 - v) / (1 - mitte), g)
        return min(4, Double(Raster.linear(Float(neu))) / Double(Raster.linear(Float(v))))
    }

    private func kontrastiert(_ bild: CIImage, _ prozent: Double) -> CIImage {
        var hell = helligkeitsBild(bild, CIVector(x: 0.2126, y: 0.7152, z: 0.0722, w: 0))
        if prozent > 0 { hell = mitStaerkstemKanal(hell, bild) }
        let groesster = (0..<256).map { Self.kontrastFaktor(Double(Raster.linear(Float($0) / 255)), prozent) }.max() ?? 1
        return verstaerkt(bild, nach: hell, hoechstens: max(0, log2(groesster))) { Self.kontrastFaktor($0, prozent) }
    }

    /// Entfernt oder verstärkt den Abstand jeder Farbe zu ihrem Grau. Grau bleibt Grau, die Helligkeit bleibt gleich.
    private func gesaettigt(_ bild: CIImage, _ prozent: Double) -> CIImage {
        let s = 1 + prozent / 100, r = 0.2126 * (1 - s), g = 0.7152 * (1 - s), b = 0.0722 * (1 - s)
        let f = CIFilter.colorMatrix()
        f.inputImage = bild
        f.rVector = CIVector(x: r + s, y: g, z: b, w: 0)
        f.gVector = CIVector(x: r, y: g + s, z: b, w: 0)
        f.bVector = CIVector(x: r, y: g, z: b + s, w: 0)
        f.aVector = CIVector(x: 0, y: 0, z: 0, w: 1)
        return f.outputImage ?? bild
    }

    /// Ausgangswert je Helligkeit für `stufen` Blenden. Heller: verdoppelt je Stufe, oberhalb von 0,8 weich auslaufend.
    /// Dunkler: Mitten sinken, Weiß bleibt Weiß (sonst würde ausgebranntes Weiß nur grau), Tiefen sinken nur gut halb so stark
    /// (sonst werden Fugen und Schatten zu harten schwarzen Strichen).
    static func belichtungsFaktor(_ hell: Double, _ stufen: Double) -> Double {
        guard stufen > 0 else {
            let t = min(1, max(0, (log2(max(hell, 0.0001)) - log2(0.02)) / (log2(0.25) - log2(0.02))))
            let mitte = t * t * (3 - 2 * t)
            let g = pow(2, stufen * 0.55) * (1 - mitte) + pow(2, stufen) * mitte
            return g / (1 - (1 - g) * hell)
        }
        let g = pow(2, stufen)
        let y = g * hell
        guard y > 0.8 else { return g }
        return g * (0.8 + 0.2 * (1 - exp(-(y - 0.8) / 0.2))) / y
    }

    private func belichtet(_ bild: CIImage, _ stufen: Double) -> CIImage {
        // Beim Abdunkeln zählen Rot und Blau mehr als fürs Auge: Ausgelaufenes Gelb gilt sonst als fast weiß und bliebe grell stehen.
        let anteile = stufen < 0 ? CIVector(x: 0.2, y: 0.62, z: 0.18, w: 0) : CIVector(x: 0.2126, y: 0.7152, z: 0.0722, w: 0)
        var hell = helligkeitsBild(bild, anteile)
        if stufen > 0 { hell = mitStaerkstemKanal(hell, bild) }
        return verstaerkt(bild, nach: hell, hoechstens: max(0, stufen)) { Self.belichtungsFaktor($0, stufen) }
    }

    /// Kräftige Farben zählen beim Aufhellen mindestens 70 % ihres stärksten Kanals. Sonst läuft im blauen Himmel erst Blau aus, Grün holt auf,
    /// und der Himmel kippt ins Grünliche. Grau, Haut und Wolken ändern sich dadurch nicht.
    private func mitStaerkstemKanal(_ hell: CIImage, _ bild: CIImage) -> CIImage {
        let kanal = CIFilter.maximumComponent()
        kanal.inputImage = bild
        guard let staerkster = kanal.outputImage else { return hell }
        let anteil = CIFilter.colorMatrix()
        anteil.inputImage = staerkster
        anteil.rVector = CIVector(x: 0.7, y: 0, z: 0, w: 0)
        anteil.gVector = CIVector(x: 0, y: 0.7, z: 0, w: 0)
        anteil.bVector = CIVector(x: 0, y: 0, z: 0.7, w: 0)
        anteil.aVector = CIVector(x: 0, y: 0, z: 0, w: 1)
        let groesserer = CIFilter.maximumCompositing()
        groesserer.inputImage = anteil.outputImage
        groesserer.backgroundImage = hell
        return groesserer.outputImage?.cropped(to: bild.extent) ?? hell
    }

    /// Hellt nur dunkle Bereiche auf und hält Haut warm (`Schattenkarte`).
    private func schattenAufgehellt(_ bild: CIImage, _ stufen: Double) -> CIImage {
        let r = raster(bild, kante: CGFloat(Schattenkarte.kante)), e = bild.extent
        let f = Schattenkarte.faktoren(r, stufen: stufen)
        // Die Karte bleibt unter 1; der größte Faktor steckt in einer eigenen Belichtung.
        let teiler = max(1, f.max() ?? 1)
        var px = [Float](repeating: 1, count: r.anzahl * 4)
        for i in 0..<r.anzahl {
            px[i * 4] = f[i * 3] / teiler
            px[i * 4 + 1] = f[i * 3 + 1] / teiler
            px[i * 4 + 2] = f[i * 3 + 2] / teiler
        }
        let daten = px.withUnsafeBufferPointer { Data(buffer: $0) }
        let klein = CIImage(bitmapData: daten, bytesPerRow: r.breite * 16, size: CGSize(width: r.breite, height: r.hoehe),
                            format: .RGBAf, colorSpace: CGColorSpace(name: CGColorSpace.linearSRGB))
        let gross = CGAffineTransform(scaleX: e.width / CGFloat(r.breite), y: e.height / CGFloat(r.hoehe))
            .concatenating(CGAffineTransform(translationX: e.minX, y: e.minY))
        let karte = klein.clampedToExtent().transformed(by: gross).cropped(to: e)
        return multipliziert(bild, karte, stufen: log2(Double(teiler)))
    }

    /// Graubild der linearen Helligkeit.
    private func helligkeitsBild(_ bild: CIImage, _ v: CIVector) -> CIImage {
        let f = CIFilter.colorMatrix()
        f.inputImage = bild
        f.rVector = v
        f.gVector = v
        f.bVector = v
        f.aVector = CIVector(x: 0, y: 0, z: 0, w: 1)
        return f.outputImage ?? bild
    }

    /// Multipliziert jeden Punkt mit `faktor(helligkeit)`; alle Farbkanäle gleich, damit Farbtöne bleiben.
    /// Die Kurve kann nur Werte bis 1 ausgeben, darum steckt der größte Faktor (2^hoechstens) in einer eigenen Belichtung.
    private func verstaerkt(_ bild: CIImage, nach helligkeit: CIImage, hoechstens: Double, faktor: (Double) -> Double) -> CIImage {
        let zahl = 256, teiler = pow(2, hoechstens)
        var kurve = [Float]()
        kurve.reserveCapacity(zahl * 3)
        for i in 0..<zahl {
            // Eingang und Ausgang der Kurve in Bildwerten: feiner in den Tiefen, wo es darauf ankommt.
            let hell = Double(Raster.linear(Float(i) / Float(zahl - 1)))
            let y = Raster.bildwert(Float(faktor(hell) / teiler))
            kurve += [y, y, y]
        }
        let f = CIFilter.colorCurves()
        f.inputImage = helligkeit
        f.curvesData = kurve.withUnsafeBufferPointer { Data(buffer: $0) }
        f.curvesDomain = CIVector(x: 0, y: 1)
        f.colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
        guard let karte = f.outputImage else { return bild }
        return multipliziert(bild, karte, stufen: hoechstens)
    }

    /// Foto mal Karte, danach `stufen` Blenden heller.
    private func multipliziert(_ bild: CIImage, _ karte: CIImage, stufen: Double) -> CIImage {
        let mal = CIFilter.multiplyCompositing()
        mal.inputImage = bild
        mal.backgroundImage = karte
        guard let out = mal.outputImage?.cropped(to: bild.extent) else { return bild }
        guard stufen > 0 else { return out }
        let heller = CIFilter.exposureAdjust()
        heller.inputImage = out
        heller.ev = Float(stufen)
        return heller.outputImage ?? out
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
