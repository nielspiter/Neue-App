import Foundation
import Accelerate

/// Schärfe als mittlere Breite der schärfsten Kanten, gemessen am Original (bis 2400 px), in Kacheln und in beiden Richtungen.
///
/// Das Bild wird leicht weichgezeichnet und die Kantensteilheit vorher/nachher verglichen: Eine scharfe Kante verliert dabei viel,
/// eine schon unscharfe fast nichts. Daraus folgt die Breite der Kante, unabhängig von Kontrast und Motiv. Es zählen die
/// schärfsten Kacheln, damit ein gewollt unscharfer Hintergrund nicht stört. Verwackeln macht nur eine Richtung breit,
/// darum gilt die schlechtere der beiden Richtungen.
///
/// Geeicht am 21.12.2026 mit 29 gemeinfreien Fotos aus `qa/beispielfotos` (je scharf und künstlich unscharf): scharf 0 von 29
/// Fehlalarme, weichgezeichnet 114 von 116 erkannt, stark verwackelt 48 von 58. Starkes Bildrauschen verdeckt Unschärfe:
/// dann schweigt die Messung lieber, als ein gutes Foto schlechtzureden.
enum Schaerfe {
    /// Ab dieser Kantenbreite (Tausendstel der langen Bildkante, mindestens Pixel) gilt ein Foto als unscharf.
    static let unscharfAb = 0.7
    /// Längste Kante, auf die für die Messung verkleinert wird.
    static let messkante = 2400.0

    /// Graustufen 0…1 zeilenweise. Ergebnis in Tausendsteln der langen Kante; nil = keine Kanten im Bild (z. B. Nebel, leere Wand).
    static func kantenbreite(_ grau: [Float], breite w: Int, hoehe h: Int) -> Double? {
        // Unter 1000 px zählt die Breite in Pixeln: Auch eine perfekte Kante ist gut einen halben Pixel breit, sonst gälte jedes kleine Bild als unscharf.
        let lang = Double(max(w, h, 1000)) / 1000
        let kachel = min(max(48, Int(Double(max(w, h)) / 8)), min(w, h) - 1)
        guard kachel >= 16, grau.count == w * h else { return nil }
        let sigma = 1.5 * lang
        let weich = weichgezeichnet(grau, w, h, sigma: sigma)
        let richtungen = [1, w].map { schritt in
            kacheln(scharf: steilheit(grau, w, h, schritt: schritt), weich: steilheit(weich, w, h, schritt: schritt),
                    w, h, kachel: kachel, sigma: sigma, lang: lang)
        }
        // Erst nur kräftige Kanten; gibt es keine, auch zarte (sehr weiche Bilder haben keine kräftigen).
        for mindestens in [0.03, 0.012] {
            let breiten = richtungen.compactMap { schaerfste($0.filter { $0.kraft >= mindestens }.map(\.breite)) }
            if let schlechteste = breiten.max() { return schlechteste }
        }
        return nil
    }

    private static func schaerfste(_ werte: [Double]) -> Double? {
        guard werte.count >= 2 else { return nil }
        let sortiert = werte.sorted()
        return sortiert[min(sortiert.count - 1, max(1, sortiert.count / 10))]
    }

    /// Gauß-Weichzeichner, getrennt nach Zeilen und Spalten, Ränder fortgesetzt.
    static func weichgezeichnet(_ bild: [Float], _ w: Int, _ h: Int, sigma: Double) -> [Float] {
        let r = Int((3 * sigma).rounded(.up))
        var kern = (-r...r).map { Float(exp(-Double($0 * $0) / (2 * sigma * sigma))) }
        let summe = kern.reduce(0, +)
        kern = kern.map { $0 / summe }
        var quer = [Float](repeating: 0, count: w * h)
        var fertig = quer
        var zeile = [Float](repeating: 0, count: w + 2 * r)
        bild.withUnsafeBufferPointer { ein in
            quer.withUnsafeMutableBufferPointer { aus in
                for y in 0..<h {
                    for x in 0..<r {
                        zeile[x] = ein[y * w]
                        zeile[r + w + x] = ein[y * w + w - 1]
                    }
                    zeile.withUnsafeMutableBufferPointer { z in
                        z.baseAddress!.advanced(by: r).update(from: ein.baseAddress! + y * w, count: w)
                        for j in 0...(2 * r) {
                            var k = kern[j]
                            let ziel = aus.baseAddress! + y * w
                            vDSP_vsma(z.baseAddress! + j, 1, &k, ziel, 1, ziel, 1, vDSP_Length(w))
                        }
                    }
                }
            }
        }
        quer.withUnsafeBufferPointer { ein in
            fertig.withUnsafeMutableBufferPointer { aus in
                for y in 0..<h {
                    let ziel = aus.baseAddress! + y * w
                    for j in 0...(2 * r) {
                        var k = kern[j]
                        let q = min(max(y + j - r, 0), h - 1)
                        vDSP_vsma(ein.baseAddress! + q * w, 1, &k, ziel, 1, ziel, 1, vDSP_Length(w))
                    }
                }
            }
        }
        return fertig
    }

    /// Helligkeitsunterschied zum Nachbarn (`schritt` 1 = rechts, w = darunter).
    private static func steilheit(_ bild: [Float], _ w: Int, _ h: Int, schritt: Int) -> [Float] {
        var aus = [Float](repeating: 0, count: w * h)
        bild.withUnsafeBufferPointer { b in
            aus.withUnsafeMutableBufferPointer { a in
                vDSP_vsub(b.baseAddress!, 1, b.baseAddress! + schritt, 1, a.baseAddress!, 1, vDSP_Length(w * h - schritt))
            }
        }
        if schritt == 1 { for y in 0..<h { aus[y * w + w - 1] = 0 } }
        return aus
    }

    private static func kacheln(scharf: [Float], weich: [Float], _ w: Int, _ h: Int, kachel n: Int,
                                sigma: Double, lang: Double) -> [(breite: Double, kraft: Double)] {
        let s4 = vierte(scharf), w4 = vierte(weich)
        var liste: [(breite: Double, kraft: Double)] = []
        for y0 in stride(from: 0, through: h - n, by: n) {
            for x0 in stride(from: 0, through: w - n, by: n) {
                var a: Float = 0, b: Float = 0, spitze: Float = 0
                for y in y0..<(y0 + n) {
                    let i = y * w + x0
                    var teil: Float = 0
                    s4.withUnsafeBufferPointer { vDSP_sve($0.baseAddress! + i, 1, &teil, vDSP_Length(n)) }
                    a += teil
                    w4.withUnsafeBufferPointer { vDSP_sve($0.baseAddress! + i, 1, &teil, vDSP_Length(n)) }
                    b += teil
                    weich.withUnsafeBufferPointer { vDSP_maxmgv($0.baseAddress! + i, 1, &teil, vDSP_Length(n)) }
                    spitze = max(spitze, teil)
                }
                guard b > 0 else { continue }
                // Für eine weiche Kante der Breite s gilt: Summe(Steilheit⁴) ~ 1/s³, nachher sqrt(s² + sigma²).
                let q = pow(Double(a / b), 1.0 / 3)
                liste.append((breite: sigma / sqrt(max(q * q - 1, 1e-3)) / lang, kraft: Double(spitze) * lang))
            }
        }
        return liste
    }

    private static func vierte(_ x: [Float]) -> [Float] {
        var y = [Float](repeating: 0, count: x.count)
        vDSP_vsq(x, 1, &y, 1, vDSP_Length(x.count))
        var z = y
        vDSP_vsq(y, 1, &z, 1, vDSP_Length(x.count))
        return z
    }
}
