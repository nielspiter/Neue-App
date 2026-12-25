import Foundation

/// Wie stark jeder Punkt heller wird, wenn eine Person im Gegenlicht steht. Reine Rechnung an einer kleinen Fassung des Fotos.
///
/// Drei Regeln, geeicht an den Beispielfotos (docs/messung.md):
/// 1. Nur dunkle Flächen werden heller, ab hellem Mittelgrau bleibt alles, wie es war. Der Übergang ist weich, folgt aber den Kanten
///    im Foto. Eine einfache Weichzeichnung gäbe dort einen hellen Saum.
/// 2. Tiefes Schwarz (Haare) steigt weniger, sonst wird es grau.
/// 3. Haut bekommt einen einheitlichen warmen Ton: Im Schatten haben die Farbkanäle zu wenig Abstufungen, einzelne Stellen kippen ins Graugrüne.
enum Schattenkarte {
    /// Längste Kante der kleinen Fassung.
    static let kante = 640

    /// Verstärkung je Farbkanal in linearem Licht, drei Werte je Punkt.
    static func faktoren(_ bild: Raster, stufen: Double) -> [Float] {
        let w = bild.breite, h = bild.hoehe, n = w * h, s = Float(max(0, stufen)), kraft = min(1, s)
        guard n > 0, s > 0 else { return [Float](repeating: 1, count: n * 3) }
        let lang = Float(max(w, h))
        var licht = [Float](repeating: 0, count: n), rotGruen = licht, blauGruen = licht
        for i in 0..<n {
            let r = max(1e-4, Raster.linear(bild.werte[i * 3]))
            let g = max(1e-4, Raster.linear(bild.werte[i * 3 + 1]))
            let b = max(1e-4, Raster.linear(bild.werte[i * 3 + 2]))
            licht[i] = log2(0.2126 * r + 0.7152 * g + 0.0722 * b)
            rotGruen[i] = log2(r / g)
            blauGruen[i] = log2(b / g)
        }
        let grund = kantentreu(licht, w, h, max(2, Int((lang * 0.03).rounded())), 0.35)

        // Wo es heller wird (0…1) und wo Haut ist (0…1).
        var maske = [Float](repeating: 0, count: n), haut = maske
        var summe: Float = 0, summeRot: Float = 0, summeBlau: Float = 0
        for i in 0..<n {
            let hell = grund[i]
            let dunkel: Float = 1 - uebergang(hell, 0.08, 0.5)
            let nichtSchwarz: Float = 0.55 + 0.45 * uebergang(hell, 0.001, 0.012)
            maske[i] = dunkel * nichtSchwarz
            let roetlich: Float = weich(rotGruen[i], 0.06, 0.22) - weich(rotGruen[i], 1.4, 2)
            let nichtBlau: Float = 1 - weich(blauGruen[i], -0.05, 0.12)
            let mittel: Float = uebergang(hell, 0.008, 0.02) - uebergang(hell, 0.2, 0.4)
            haut[i] = roetlich * nichtBlau * mittel
            summe += haut[i]
            summeRot += haut[i] * rotGruen[i]
            summeBlau += haut[i] * blauGruen[i]
        }

        var aus = [Float](repeating: 1, count: n * 3)
        for i in 0..<n {
            let zeichnung = min(1, max(-1, licht[i] - grund[i]))
            let blenden: Float = maske[i] * (s + 0.45 * kraft * zeichnung)
            let f = exp2(blenden)
            aus[i * 3] = f
            aus[i * 3 + 1] = f
            aus[i * 3 + 2] = f
        }
        guard summe > 0.002 * Float(n) else { return aus }

        let zielRot = summeRot / summe, zielBlau = summeBlau / summe
        let weit = max(2, Int((lang * 0.02).rounded())), nah = max(1, Int((lang * 0.004).rounded()))
        // Auch der graue Glanz auf der Stirn gehört dazu, wenn ringsum Haut ist.
        let umfeld = mittelwert(mittelwert(haut, w, h, weit), w, h, weit)
        let ortRot = mittelwert(rotGruen.map { min(2, max(-0.2, $0)) }, w, h, nah)
        let ortBlau = mittelwert(blauGruen.map { min(0.4, max(-2, $0)) }, w, h, nah)
        for i in 0..<n {
            let nahe = weich(umfeld[i], 0.35, 0.75)
            guard nahe > 0 else { continue }
            let passt: Float = 1 - weich(abs(ortRot[i] - zielRot), 0.75, 1.1)
            let zug: Float = 0.7 * kraft * nahe * passt
            let fehltRot: Float = min(0.6, max(-0.25, zielRot - ortRot[i]))
            let fehltBlau: Float = min(0.25, max(-0.6, zielBlau - ortBlau[i]))
            let rot = exp2(zug * (fehltRot + 0.1)), blau = exp2(zug * (fehltBlau - 0.15))
            // Nur der Farbton ändert sich, nicht die Helligkeit.
            let r = exp2(rotGruen[i]), b = exp2(blauGruen[i])
            let vorher: Float = 0.2126 * r + 0.7152 + 0.0722 * b
            let nachher: Float = 0.2126 * r * rot + 0.7152 + 0.0722 * b * blau
            let gleich = vorher / nachher * exp2(0.3 * kraft * nahe)
            aus[i * 3] *= rot * gleich
            aus[i * 3 + 1] *= gleich
            aus[i * 3 + 2] *= blau * gleich
        }
        return aus
    }

    /// Wie `weich`, Grenzen als lineare Helligkeit, `x` in Blenden.
    private static func uebergang(_ x: Float, _ a: Float, _ b: Float) -> Float { weich(x, log2(a), log2(b)) }

    /// Weicher Übergang von 0 (bei `a`) nach 1 (bei `b`).
    static func weich(_ x: Float, _ a: Float, _ b: Float) -> Float {
        let t = min(1, max(0, (x - a) / (b - a)))
        return t * t * (3 - 2 * t)
    }

    /// Weichzeichnen, das an Kanten haltmacht (geführter Filter): Kleine Unterschiede verschwinden, große bleiben.
    private static func kantentreu(_ g: [Float], _ w: Int, _ h: Int, _ radius: Int, _ epsilon: Float) -> [Float] {
        let m = mittelwert(g, w, h, radius), quadrat = mittelwert(g.map { $0 * $0 }, w, h, radius)
        var a = [Float](repeating: 0, count: g.count), b = a
        for i in g.indices {
            let streuung = max(0, quadrat[i] - m[i] * m[i])
            a[i] = streuung / (streuung + epsilon)
            b[i] = m[i] * (1 - a[i])
        }
        let ma = mittelwert(a, w, h, radius), mb = mittelwert(b, w, h, radius)
        var aus = a
        for i in g.indices { aus[i] = ma[i] * g[i] + mb[i] }
        return aus
    }

    /// Mittelwert im Quadrat mit Halbmesser `radius`; am Rand nur über vorhandene Punkte.
    private static func mittelwert(_ g: [Float], _ w: Int, _ h: Int, _ radius: Int) -> [Float] {
        var quer = [Float](repeating: 0, count: g.count), aus = quer
        g.withUnsafeBufferPointer { q in
            quer.withUnsafeMutableBufferPointer { z in
                for y in 0..<h { streifen(q, z, y * w, 1, w, radius) }
            }
        }
        quer.withUnsafeBufferPointer { q in
            aus.withUnsafeMutableBufferPointer { z in
                for x in 0..<w { streifen(q, z, x, w, h, radius) }
            }
        }
        return aus
    }

    /// Gleitender Mittelwert über eine Zeile oder Spalte.
    private static func streifen(_ q: UnsafeBufferPointer<Float>, _ z: UnsafeMutableBufferPointer<Float>,
                                 _ anfang: Int, _ schritt: Int, _ zahl: Int, _ radius: Int) {
        var summe = 0.0, drin = 0
        for i in 0..<min(zahl, radius) { summe += Double(q[anfang + i * schritt]); drin += 1 }
        for i in 0..<zahl {
            if i + radius < zahl { summe += Double(q[anfang + (i + radius) * schritt]); drin += 1 }
            if i - radius - 1 >= 0 { summe -= Double(q[anfang + (i - radius - 1) * schritt]); drin -= 1 }
            z[anfang + i * schritt] = Float(summe / Double(max(1, drin)))
        }
    }
}
