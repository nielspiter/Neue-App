import CoreGraphics
import Foundation
import ImageIO

/// Winziger Abdruck eines Fotos, um dieselbe Aufnahme desselben Stücks wiederzuerkennen. Gerechnet wird nur auf dem iPhone.
///
/// Streng eingestellt: Lieber ein Stück nicht wiedererkennen als ein fremdes dafür halten. Gleiche Aufnahme, leicht verschoben, näher oder
/// bei anderem Licht: ja. Von der anderen Seite oder an einem anderen Ort fotografiert: nein.
struct Bildabdruck: Sendable {
    private static let seite = 32
    /// So weit darf das Stück verschoben sein (in Punkten des Abdrucks, je Richtung etwa ein Zehntel des Bilds).
    private static let weg = 3
    static let mindestens = 0.91
    static let hoechstensFarbe = 0.075

    /// Das ganze Bild und zwei engere Ausschnitte (für ein näher aufgenommenes Foto), je Punkt Rot, Grün, Blau von 0 bis 1.
    private let stufen: [[Double]]

    init?(jpeg: Data) {
        let klein: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true, kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: 320
        ]
        guard let quelle = CGImageSourceCreateWithData(jpeg as CFData, nil),
              let bild = CGImageSourceCreateThumbnailAtIndex(quelle, 0, klein as CFDictionary) else { return nil }
        self.init(bild)
    }

    init?(_ bild: CGImage) {
        var stufen: [[Double]] = []
        for rand in [0, 0.05, 0.1] {
            guard let punkte = Self.punkte(bild, rand: rand) else { return nil }
            stufen.append(punkte)
        }
        self.stufen = stufen
    }

    /// Zeigt das andere Foto sehr wahrscheinlich dasselbe Stück?
    func passt(zu anderes: Bildabdruck) -> Bool {
        let paare = [(0, 0), (0, 1), (0, 2), (1, 0), (2, 0)]
        let ergebnisse = paare.map { Self.vergleiche(stufen[$0.0], anderes.stufen[$0.1]) }
        guard let beste = ergebnisse.max(by: { $0.form < $1.form }) else { return false }
        return beste.form >= Self.mindestens && beste.farbe <= Self.hoechstensFarbe
    }

    private static func punkte(_ bild: CGImage, rand: Double) -> [Double]? {
        let breite = Double(bild.width), hoehe = Double(bild.height)
        let ausschnitt = CGRect(x: (breite * rand).rounded(), y: (hoehe * rand).rounded(),
                                width: (breite * (1 - 2 * rand)).rounded(), height: (hoehe * (1 - 2 * rand)).rounded())
        guard let teil = rand > 0 ? bild.cropping(to: ausschnitt) : bild else { return nil }
        var bytes = [UInt8](repeating: 0, count: seite * seite * 4)
        let gezeichnet = bytes.withUnsafeMutableBytes { speicher -> Bool in
            guard let blatt = CGContext(data: speicher.baseAddress, width: seite, height: seite, bitsPerComponent: 8, bytesPerRow: seite * 4,
                                        space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { return false }
            blatt.interpolationQuality = .high
            blatt.draw(teil, in: CGRect(x: 0, y: 0, width: seite, height: seite))
            return true
        }
        guard gezeichnet else { return nil }
        var werte: [Double] = []
        werte.reserveCapacity(seite * seite * 3)
        for index in 0..<(seite * seite) {
            for kanal in 0..<3 { werte.append(Double(bytes[index * 4 + kanal]) / 255) }
        }
        return werte
    }

    /// `form`: Übereinstimmung von Hell und Dunkel bei der besten Verschiebung (1 = gleich, unabhängig vom Licht).
    /// `farbe`: wie weit die Farben an den verschiedensten Stellen auseinanderliegen, ohne den gemeinsamen Farbstich.
    private static func vergleiche(_ a: [Double], _ b: [Double]) -> (form: Double, farbe: Double) {
        let hellA = helligkeit(a), hellB = helligkeit(b)
        var beste = (form: -1.0, dx: 0, dy: 0)
        for dx in -weg...weg {
            for dy in -weg...weg {
                let form = aehnlichkeit(hellA, hellB, dx: dx, dy: dy)
                if form > beste.form { beste = (form, dx, dy) }
            }
        }
        // Farbe je Punkt ohne seine Helligkeit, damit nur der Farbton zählt.
        var unterschiede: [[Double]] = [[], [], []]
        ueberlappung(dx: beste.dx, dy: beste.dy) { i, j in
            for kanal in 0..<3 { 
                let links: Double = a[i * 3 + kanal] - hellA[i]
                let rechts: Double = b[j * 3 + kanal] - hellB[j]
                unterschiede[kanal].append(links - rechts)
            }
        }
        let anzahl = unterschiede[0].count
        guard anzahl > 0 else { return (beste.form, 1) }
        let stich = unterschiede.map { $0.reduce(0, +) / Double(anzahl) }
        var weiteste: [Double] = []
        for stelle in 0..<anzahl {
            var groesste: Double = 0
            for kanal in 0..<3 {
                let abstand: Double = abs(unterschiede[kanal][stelle] - stich[kanal])
                groesste = max(groesste, abstand)
            }
            weiteste.append(groesste)
        }
        weiteste.sort()
        return (beste.form, weiteste[min(anzahl - 1, anzahl * 95 / 100)])
    }

    private static func helligkeit(_ werte: [Double]) -> [Double] {
        var ergebnis: [Double] = []
        let felder: Int = seite * seite
        ergebnis.reserveCapacity(felder)
        for feld in 0..<felder {
            let rot: Double = 0.299 * werte[feld * 3]
            let gruen: Double = 0.587 * werte[feld * 3 + 1]
            let blau: Double = 0.114 * werte[feld * 3 + 2]
            ergebnis.append(rot + gruen + blau)
        }
        return ergebnis
    }

    private static func ueberlappung(dx: Int, dy: Int, _ jeder: (Int, Int) -> Void) {
        for y in max(0, dy)..<(seite + min(0, dy)) {
            for x in max(0, dx)..<(seite + min(0, dx)) { jeder(y * seite + x, (y - dy) * seite + x - dx) }
        }
    }

    private static func aehnlichkeit(_ a: [Double], _ b: [Double], dx: Int, dy: Int) -> Double {
        var anzahl = 0.0, summeA = 0.0, summeB = 0.0, aa = 0.0, bb = 0.0, ab = 0.0
        ueberlappung(dx: dx, dy: dy) { i, j in
            anzahl += 1
            summeA += a[i]
            summeB += b[j]
            aa += a[i] * a[i]
            bb += b[j] * b[j]
            ab += a[i] * b[j]
        }
        let streuungA = aa - summeA * summeA / anzahl, streuungB = bb - summeB * summeB / anzahl
        // Eine leere, einfarbige Fläche sieht wie jede andere aus: keine Aussage.
        guard streuungA > 0.05, streuungB > 0.05 else { return -1 }
        return (ab - summeA * summeB / anzahl) / (streuungA * streuungB).squareRoot()
    }
}

/// Ein Stück aus der Sammlung, das auf dem neuen Foto wahrscheinlich noch einmal zu sehen ist.
struct Bekannt: Equatable {
    var id: UUID
    var titel: String
    var wert: String

    /// Kandidat für den Bildvergleich; `Find` selbst darf den Hauptfaden nicht verlassen.
    struct Kandidat: Sendable {
        var id: UUID
        var foto: Data
    }

    /// Nur eigene Stücke derselben Art, deren Wert zur neuen Schätzung passt; das jüngste zuerst.
    @MainActor
    static func kandidaten(_ finds: [Find], fuer neu: AntiqueAnalysis) -> [Kandidat] {
        finds.filter { !$0.beispiel }.sorted { $0.createdAt > $1.createdAt }.compactMap { find in
            guard let alt = find.analysis, alt.object.category == neu.object.category, passtImWert(alt, neu), let foto = find.photo else { return nil }
            return Kandidat(id: find.id, foto: foto)
        }
    }

    private static func passtImWert(_ alt: AntiqueAnalysis, _ neu: AntiqueAnalysis) -> Bool {
        guard !alt.value.isZero, !neu.value.isZero else { return true }
        let a = alt.value.normalized, b = neu.value.normalized
        return a.currency != b.currency || (a.low <= b.high && b.low <= a.high)
    }

    static func suche(_ foto: Data, in kandidaten: [Kandidat]) -> UUID? {
        guard !kandidaten.isEmpty, let neu = Bildabdruck(jpeg: foto) else { return nil }
        return kandidaten.first { Bildabdruck(jpeg: $0.foto)?.passt(zu: neu) == true }?.id
    }
}
