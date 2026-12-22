import Foundation

/// Horizont als eine lange, gerade Linie, oben hell und unten dunkler (Himmel über Meer oder Land). Im Zweifel kein Ergebnis:
/// Teller, Regale, Bücher und Kleidung haben auch Kanten, aber keinen Himmel darüber.
///
/// Eigene Messung statt `VNDetectHorizonRequest`: Der schwankte um gut ein Grad und meldete am 22.12.2026 bei 5 von 29 Alltagsfotos einen
/// Horizont, den es nicht gibt. Hier wird für jeden Winkel gezählt, wie viele Bildspalten auf einer gemeinsamen Geraden eine Kante haben.
/// Zahlen zur Eichung: docs/messung.md.
struct Horizont: Equatable, Sendable {
    /// Positiv = steigt nach rechts, also gegen den Uhrzeigersinn gekippt.
    var grad: Double
    /// Höhe der Linie in der Bildmitte, 0 = oben, 1 = unten.
    var lage: Double
    /// Wo die Linie wirklich zu sehen ist, in 16 Abschnitten von links nach rechts (dazwischen steht etwas davor).
    var abschnitte: [Bool]

    private static let winkel = stride(from: -14.0, through: 14.0, by: 0.25).map { $0 }

    static func suchen(_ bild: Raster) -> Horizont? {
        let r = bild.verkleinert(auf: 512), w = r.breite, h = r.hoehe
        guard w >= 64, h >= 64 else { return nil }
        var grau = [Float](repeating: 0, count: w * h)
        for i in 0..<(w * h) {
            let a: Float = 0.299 * r.werte[i * 3], b: Float = 0.587 * r.werte[i * 3 + 1], c: Float = 0.114 * r.werte[i * 3 + 2]
            grau[i] = a + b + c
        }
        let g: [Float] = weich(grau, w, h)
        // Dunkle Fotos haben schwächere Kanten: alle Schwellen wachsen mit der hellsten Stelle.
        let hoch = Float(min(1, max(0.25, Raster.anteil(g, 0.98))))
        let schwelle = 0.012 * hoch

        // Kantenpunkte: oben heller als unten, je Spalte nur die steilste Stelle, höchstens 22° geneigt.
        struct Punkt { var x: Float, y: Float, neigung: Float }
        var punkte: [Punkt] = [], gegen: [Punkt] = []
        for x in 1..<(w - 1) {
            for y in 2..<(h - 2) {
                let i = y * w + x
                let gy: Float = (g[i + w] - g[i - w]) / 2, m: Float = abs(gy)
                guard m >= schwelle, m >= abs(g[i] - g[i - 2 * w]) / 2, m > abs(g[i + 2 * w] - g[i]) / 2 else { continue }
                let gx: Float = (g[i + 1] - g[i - 1]) / 2
                let neigung = Float(atan2(Double(gy < 0 ? -gx : gx), Double(m)) * 180 / Double.pi)
                guard abs(neigung) <= 22 else { continue }
                let p = Punkt(x: Float(x) - Float(w) / 2, y: Float(y), neigung: neigung)
                if gy < 0 { punkte.append(p) } else { gegen.append(p) }
            }
        }
        guard punkte.count >= 20 else { return nil }

        // Je Winkel die Zeile mit den meisten Punkten.
        func zaehlen(_ p: [Punkt], _ grad: Double) -> (zahl: Int, zeile: Float) {
            let t = Float(tan(grad * .pi / 180)), n = h / 2 + 2
            var fach = [Int](repeating: 0, count: n + 1)
            for q in p where abs(q.neigung - Float(grad)) <= 8 {
                let b = Int(((q.y + q.x * t) / 2).rounded())
                if b >= 0, b < n { fach[b] += 1 }
            }
            var beste = (zahl: 0, zeile: Float(0))
            for b in 0..<n where fach[b] + fach[b + 1] > beste.zahl { beste = (zahl: fach[b] + fach[b + 1], zeile: Float(b) * 2 + 1) }
            return beste
        }
        let reihen = winkel.map { (grad: $0, treffer: zaehlen(punkte, $0)) }
        guard let beste = reihen.max(by: { $0.treffer.zahl < $1.treffer.zahl }), beste.treffer.zahl >= 20 else { return nil }

        // Ausgleichsgerade durch die Punkte dieser Linie.
        let t0 = Float(tan(beste.grad * .pi / 180))
        var auf = punkte.filter { abs($0.y + $0.x * t0 - beste.treffer.zeile) <= 3 && abs($0.neigung - Float(beste.grad)) <= 8 }
        var steigung = 0.0, mitte = 0.0
        for _ in 0..<3 {
            let n = Double(auf.count)
            guard n >= 20 else { return nil }
            var sx = 0.0, sy = 0.0, sxx = 0.0, sxy = 0.0
            for p in auf { let x = Double(p.x), y = Double(p.y); sx += x; sy += y; sxx += x * x; sxy += x * y }
            let nenner = n * sxx - sx * sx
            guard nenner > 0 else { return nil }
            steigung = (n * sxy - sx * sy) / nenner
            mitte = (sy - steigung * sx) / n
            auf = auf.filter { abs(Double($0.y) - mitte - steigung * Double($0.x)) <= 1.5 }
        }
        let grad = atan(-steigung) * 180 / .pi
        var spalten = [Bool](repeating: false, count: w), abschnitte = [Bool](repeating: false, count: 16)
        for p in auf {
            let x = min(w - 1, max(0, Int(p.x + Float(w) / 2)))
            spalten[x] = true
            abschnitte[min(15, x * 16 / w)] = true
        }
        let deckung = Double(spalten.filter { $0 }.count) / Double(w), lage = mitte / Double(h)
        guard deckung >= 0.45, abschnitte.filter({ $0 }).count >= 12, lage >= 0.12, lage <= 0.88 else { return nil }

        // Eine andere, fast gleich lange Linie mit anderer Neigung: Regal, Gebäude, Fluchtlinien.
        let andere = winkel.filter { abs($0 - grad) > 2 }.map { max(zaehlen(punkte, $0).zahl, zaehlen(gegen, $0).zahl) }.max() ?? 0
        guard Double(andere) / Double(w) <= 0.95 * deckung else { return nil }

        // Himmel darüber: fast überall heller als das, was darunter liegt, und nicht unruhiger.
        var heller = 0, obenSumme = 0.0, untenSumme = 0.0, obenZahl = 0, untenZahl = 0
        var unruheOben = 0.0, unruheUnten = 0.0, zahlOben = 0, zahlUnten = 0
        let nah = 0.25 * Double(h)
        for s in 0..<16 {
            var a = 0.0, b = 0.0, na = 0, nb = 0
            for x in (s * w / 16)..<((s + 1) * w / 16) {
                let linie = mitte + steigung * (Double(x) - Double(w) / 2)
                for y in 0..<h {
                    let d = Double(y) - linie
                    guard abs(d) > 4 else { continue }
                    let i = y * w + x
                    let quer: Float = x + 1 < w ? abs(g[i + 1] - g[i]) : 0, hoch: Float = y + 1 < h ? abs(g[i + w] - g[i]) : 0
                    let u = Double(quer + hoch)
                    if d < 0 { unruheOben += u; zahlOben += 1 } else { unruheUnten += u; zahlUnten += 1 }
                    guard abs(d) < nah else { continue }
                    if d < 0 { a += Double(g[i]); na += 1 } else { b += Double(g[i]); nb += 1 }
                }
            }
            if na > 0, nb > 0, a / Double(na) > b / Double(nb) { heller += 1 }
            obenSumme += a; untenSumme += b; obenZahl += na; untenZahl += nb
        }
        guard heller >= 15, obenZahl > 0, untenZahl > 0,
              obenSumme / Double(obenZahl) - untenSumme / Double(untenZahl) >= 0.08 * Double(hoch),
              unruheOben / Double(max(1, zahlOben)) <= 1.3 * unruheUnten / Double(max(1, zahlUnten)) else { return nil }
        return Horizont(grad: grad, lage: lage, abschnitte: abschnitte)
    }

    /// Leichte Weichzeichnung (1 4 6 4 1) in beiden Richtungen, Ränder fortgesetzt.
    private static func weich(_ g: [Float], _ w: Int, _ h: Int) -> [Float] {
        let k: [Float] = [1.0 / 16, 4.0 / 16, 6.0 / 16, 4.0 / 16, 1.0 / 16]
        var quer = g, fertig = g
        for y in 0..<h {
            for x in 0..<w {
                var s: Float = 0
                for j in 0..<5 { s += k[j] * g[y * w + min(w - 1, max(0, x + j - 2))] }
                quer[y * w + x] = s
            }
        }
        for y in 0..<h {
            for x in 0..<w {
                var s: Float = 0
                for j in 0..<5 { s += k[j] * quer[min(h - 1, max(0, y + j - 2)) * w + x] }
                fertig[y * w + x] = s
            }
        }
        return fertig
    }
}
