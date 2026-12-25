import Foundation

/// Kleine Bildfassung zum Messen: RGB in Bildwerten (sRGB, 0…1), zeilenweise von oben nach unten.
/// Alles hier ist reine Rechnung ohne Vision oder Core Image: gleiches Bild, gleiches Ergebnis, auch im Simulator.
struct Raster: Sendable {
    let breite: Int
    let hoehe: Int
    /// 3 Werte je Punkt.
    var werte: [Float]

    var anzahl: Int { breite * hoehe }

    static func linear(_ s: Float) -> Float { s <= 0.04045 ? s / 12.92 : pow((s + 0.055) / 1.055, 2.4) }
    static func bildwert(_ l: Float) -> Float {
        let x = min(1, max(0, l))
        return x <= 0.0031308 ? x * 12.92 : 1.055 * pow(x, 1 / 2.4) - 0.055
    }

    /// Verkleinert durch Mitteln (nie vergrößert), längste Kante höchstens `kante`.
    func verkleinert(auf kante: Int) -> Raster {
        let lang = max(breite, hoehe)
        guard lang > kante else { return self }
        let w = max(1, Int((Double(breite) * Double(kante) / Double(lang)).rounded()))
        let h = max(1, Int((Double(hoehe) * Double(kante) / Double(lang)).rounded()))
        var neu = [Float](repeating: 0, count: w * h * 3)
        werte.withUnsafeBufferPointer { q in
            neu.withUnsafeMutableBufferPointer { z in
                for y in 0..<h {
                    let y0 = y * hoehe / h, y1 = max(y0 + 1, (y + 1) * hoehe / h)
                    for x in 0..<w {
                        let x0 = x * breite / w, x1 = max(x0 + 1, (x + 1) * breite / w)
                        var r: Float = 0, g: Float = 0, b: Float = 0
                        for yy in y0..<y1 {
                            var i = (yy * breite + x0) * 3
                            for _ in x0..<x1 {
                                r += q[i]; g += q[i + 1]; b += q[i + 2]
                                i += 3
                            }
                        }
                        let n = Float((y1 - y0) * (x1 - x0)), j = (y * w + x) * 3
                        z[j] = r / n; z[j + 1] = g / n; z[j + 2] = b / n
                    }
                }
            }
        }
        return Raster(breite: w, hoehe: h, werte: neu)
    }

    /// Helligkeit je Punkt in linearem Licht.
    func leuchtdichten() -> [Float] {
        (0..<anzahl).map { i in
            0.2126 * Self.linear(werte[i * 3]) + 0.7152 * Self.linear(werte[i * 3 + 1]) + 0.0722 * Self.linear(werte[i * 3 + 2])
        }
    }

    /// Wert an der Stelle `anteil` (0…1) der sortierten Liste.
    static func anteil(_ liste: [Float], _ anteil: Double) -> Double {
        guard !liste.isEmpty else { return 0 }
        let s = liste.sorted()
        return Double(s[min(s.count - 1, Int(Double(s.count - 1) * anteil + 0.5))])
    }
}

// MARK: Licht

/// Verteilung der Helligkeiten. Nicht der Mittelwert entscheidet, sondern was fehlt: Einem zu dunkel belichteten Foto fehlen
/// die Lichter ganz (auch die hellste Stelle ist grau), einem zu hell belichteten sind Farben ausgelaufen. Weißes Papier,
/// Schnee, Nacht, Sonnenuntergang und dunkle Haut haben beides nicht und bleiben in Ruhe.
struct LichtMass: Equatable, Sendable {
    /// Hellste Stelle (99,5 % der Punkte liegen darunter), stärkster Farbkanal, linear 0…1.
    var lichter: Double
    /// Mittlerer Punkt der Helligkeiten, linear.
    var median: Double
    /// Anteil der Punkte, bei denen mindestens ein Farbkanal am Anschlag steht.
    var ausgefressen: Double
    /// Davon: Punkte, die nicht weiß sind. Hier ist Farbe verloren gegangen.
    var farbverlust: Double
    /// Mittlere Helligkeit der Punkte, die noch Zeichnung haben (ohne reines Weiß), linear.
    var zeichnung: Double

    /// Anteil reinen Weißes.
    var weiss: Double { max(0, ausgefressen - farbverlust) }
    /// Ab so viel reinem Weiß sagt die App, dass nur noch etwas zu retten ist.
    static let ausgebranntAb = 0.10

    /// Ein ausgewogenes Foto (für Tests und Beispiele).
    static let ausgewogen = LichtMass(lichter: 0.95, median: 0.18, ausgefressen: 0, farbverlust: 0, zeichnung: 0.18)

    init(lichter: Double, median: Double, ausgefressen: Double, farbverlust: Double, zeichnung: Double) {
        self.lichter = lichter
        self.median = median
        self.ausgefressen = ausgefressen
        self.farbverlust = farbverlust
        self.zeichnung = zeichnung
    }

    init(_ bild: Raster) {
        let r = bild.verkleinert(auf: 256), n = max(1, r.anzahl)
        let hell = r.leuchtdichten()
        var hoch: [Float] = [], rest: [Float] = []
        hoch.reserveCapacity(n)
        rest.reserveCapacity(n)
        var voll = 0, farbig = 0
        for i in 0..<r.anzahl {
            let a = r.werte[i * 3], b = r.werte[i * 3 + 1], c = r.werte[i * 3 + 2]
            let oben = Raster.linear(max(a, b, c)), weiss = Raster.linear(min(a, b, c)) > 0.93
            hoch.append(oben)
            if !weiss { rest.append(hell[i]) }
            if oben > 0.97 {
                voll += 1
                if !weiss { farbig += 1 }
            }
        }
        lichter = Raster.anteil(hoch, 0.995)
        median = Raster.anteil(hell, 0.5)
        ausgefressen = Double(voll) / Double(n)
        farbverlust = Double(farbig) / Double(n)
        zeichnung = rest.count * 50 >= n ? Raster.anteil(rest, 0.5) : 1
    }

    /// So viele Blendenstufen heller, bis die Lichter fast weiß sind; nil = nicht zu dunkel. Nie weiter: So läuft nichts aus.
    var zuDunkel: Double? {
        guard lichter < 0.30, median >= 0.003 else { return nil }
        return min(4, max(1, Self.halbe(log2(0.9 / lichter))))
    }

    /// So viele Stufen dunkler (höchstens 2); nil = nicht zu hell.
    var zuHell: Double? {
        guard farbverlust >= 0.08, ausgefressen >= 0.30, zeichnung >= 0.26 else { return nil }
        let m = min(zeichnung, 0.95)
        return min(2, max(0.5, Self.halbe(-log2(0.2 * (1 - m) / (m * 0.8)))))
    }

    static func halbe(_ x: Double) -> Double { (x * 2).rounded() / 2 }
}

// MARK: Farbe

/// Farbton der fast grauen Flächen. Kräftige Farben (Himmel, Wald) zählen nicht.
struct FarbMass: Equatable, Sendable {
    /// Blau geteilt durch Rot auf den fast grauen Flächen (1 = neutral, > 1 = kühl, < 1 = warm).
    var blauRot: Double
    /// Anteil dieser Flächen, der in dieselbe Richtung zeigt. Gibt es daneben neutrales Grau, ist es kein Stich.
    var einig: Double
    /// Gesamter Stich, den die Korrektur ausgleichen muss (in mehreren Durchgängen gemessen, weil starke Stiche die Grauflächen verbergen).
    var ausgleich: Double
    /// Genug fast graue Flächen gefunden?
    var messbar: Bool

    static let neutral = FarbMass(blauRot: 1, einig: 0, ausgleich: 1, messbar: true)

    init(blauRot: Double, einig: Double, ausgleich: Double, messbar: Bool) {
        self.blauRot = blauRot
        self.einig = einig
        self.ausgleich = ausgleich
        self.messbar = messbar
    }

    init(_ bild: Raster) {
        let r = bild.verkleinert(auf: 96)
        guard let erst = Self.verhaeltnis(r) else { self = FarbMass(blauRot: 1, einig: 0, ausgleich: 1, messbar: false); return }
        var summe = erst.wert
        for _ in 0..<3 {
            var probe = r
            let g = Self.verstaerkung(summe)
            for i in 0..<r.anzahl {
                probe.werte[i * 3] = Raster.bildwert(Raster.linear(r.werte[i * 3]) * Float(g.rot))
                probe.werte[i * 3 + 1] = Raster.bildwert(Raster.linear(r.werte[i * 3 + 1]) * Float(g.gruen))
                probe.werte[i * 3 + 2] = Raster.bildwert(Raster.linear(r.werte[i * 3 + 2]) * Float(g.blau))
            }
            summe *= Self.verhaeltnis(probe)?.wert ?? 1
        }
        self = FarbMass(blauRot: erst.wert, einig: erst.einig, ausgleich: min(1.6, max(0.6, summe)), messbar: true)
    }

    /// Kühl ab 15 %, warm erst ab 18 % (warmes Lampenlicht ist meist gewollt); neun Zehntel der Grauflächen müssen sich einig sein.
    var stich: Double? {
        guard einig >= 0.9, blauRot >= 1.15 || blauRot <= 0.82 else { return nil }
        return ausgleich
    }

    /// Verstärkung je Farbkanal in linearem Licht, die ein Blau/Rot-Verhältnis `v` auf 1 bringt, ohne die Helligkeit zu ändern.
    static func verstaerkung(_ v: Double) -> (rot: Double, gruen: Double, blau: Double) {
        let q = pow(v, 1.1), n = 0.2126 * q + 0.7152 + 0.0722 / q
        return (rot: q / n, gruen: 1 / n, blau: 1 / q / n)
    }

    private static func verhaeltnis(_ r: Raster) -> (wert: Double, einig: Double)? {
        var rot = 0.0, blau = 0.0, kuehl = 0, warm = 0, n = 0
        for i in 0..<r.anzahl {
            let a = r.werte[i * 3], b = r.werte[i * 3 + 1], c = r.werte[i * 3 + 2]
            let hoch = max(a, b, c), tief = min(a, b, c)
            guard hoch > 0.12, hoch < 0.98, (hoch - tief) / hoch < 0.3 else { continue }
            rot += Double(a); blau += Double(c); n += 1
            let q = c / max(a, 0.001)
            if q > 1.06 { kuehl += 1 } else if q < 0.94 { warm += 1 }
        }
        guard n * 12 >= r.anzahl, rot > 0 else { return nil }
        let v = blau / rot
        return (wert: v, einig: Double(v > 1 ? kuehl : warm) / Double(n))
    }
}
