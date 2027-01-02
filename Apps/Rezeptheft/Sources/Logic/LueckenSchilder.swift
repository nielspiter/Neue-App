import CoreGraphics
import Foundation

// Startseite, wenn etwas fehlt: Jede fehlende Zutat ist ein gestrichelter Platz im Bild, und jedes Schild zeigt mit einer kurzen Linie
// auf genau seinen Platz. Hier nur die Rechnung; gezeichnet wird in Logic/MengenMaler.swift.

/// Platz einer Zutat im Feld 400 × 310.
struct LueckenPlatz: Equatable, Sendable {
    var zutat: Int
    var x: Double
    var y: Double
    var r: Double
    var istFluss = false
    var istBlock = false
}

extension MengenPlan {
    /// Plätze aller Stücke, von losen Zutaten nur die fehlenden: Ein Haufen Reis darf unter einem Schild liegen.
    func plaetze(fehlt: Set<Int>) -> [LueckenPlatz] {
        var out: [LueckenPlatz] = stuecke.map { stueck in
            let stoff = Stoff.von(stueck.form)
            return LueckenPlatz(zutat: stueck.zutat, x: stueck.x, y: stueck.y, r: stueck.r, istFluss: stoff.istFluss, istBlock: stoff.istBlock)
        }
        for haufen in streu where fehlt.contains(haufen.zutat) {
            out.append(LueckenPlatz(zutat: haufen.zutat, x: haufen.x, y: haufen.y, r: kreis(haufen, fehlt: fehlt)))
        }
        return out
    }

    /// Halbmesser des Kreises, der für einen fehlenden Haufen dasteht: so groß wie sein Kern, ohne ein Stück zu berühren.
    private func kreis(_ haufen: Streu, fehlt: Set<Int>) -> Double {
        var r: Double = min(haufen.w * 0.8, 46, haufen.y - MengenBild.frei)
        for stueck in stuecke {
            let weg: Double = hypot(haufen.x - stueck.x, haufen.y - stueck.y)
            r = min(r, weg - stueck.r - 4)
        }
        for other in streu where other.zutat != haufen.zutat && fehlt.contains(other.zutat) {
            r = min(r, hypot(haufen.x - other.x, haufen.y - other.y) / 2 - 2)
        }
        return max(14, r)
    }
}

enum LueckenSchilder {
    /// Ein Schild mit seiner Linie, in Punkten.
    struct Lage: Equatable, Sendable {
        var kasten: CGRect
        /// Anfang der Linie am Schild.
        var von: CGPoint
        /// Punkt auf dem Platz der Zutat.
        var zu: CGPoint

        var mitte: CGPoint { CGPoint(x: kasten.midX, y: kasten.midY) }
    }

    /// Abstand zu den Seiten und zwischen zwei Schildern.
    static let rand: Double = 20
    static let luecke: Double = 12
    private static let schritt: Double = 6

    private struct Kreis {
        var x: Double
        var y: Double
        var r: Double
        var eigen: Bool
        var istFluss: Bool
    }

    private struct Flaeche {
        var breite: Double
        var hoehe: Double
        var oben: Double
    }

    /// Lage aller Schilder. Probiert jede Reihenfolge, damit das erste Schild dem letzten nicht den einzigen guten Platz nimmt.
    static func lagen(_ wuensche: [SchildWunsch], plaetze: [LueckenPlatz], breite: Double, hoehe: Double, oben: Double) -> [Lage?] {
        guard !wuensche.isEmpty, breite > 0 else { return wuensche.map { _ in nil } }
        let b: Double = breite / MengenBild.breite
        let imBild: [LueckenPlatz] = plaetze.map { platz in
            var out = platz
            out.x = platz.x * b
            out.y = platz.y * b + oben
            out.r = platz.r * b
            return out
        }
        let flaeche = Flaeche(breite: breite, hoehe: hoehe, oben: oben)
        var best: [Lage?] = wuensche.map { _ in nil }
        var least = Double.infinity
        for folge in reihenfolgen(wuensche.count) {
            var lagen: [Lage?] = wuensche.map { _ in nil }
            var belegt: [CGRect] = []
            var summe = 0.0
            for index in folge {
                guard let fund = platz(wuensche[index], imBild, flaeche, belegt: belegt) else {
                    summe += 5000
                    continue
                }
                summe += fund.kosten
                lagen[index] = fund.lage
                belegt.append(fund.lage.kasten)
                belegt.append(feld(fund.lage))
            }
            if summe < least {
                least = summe
                best = lagen
            }
        }
        return best
    }

    /// Alle Reihenfolgen von bis zu drei Schildern.
    static func reihenfolgen(_ count: Int) -> [[Int]] {
        switch count {
        case 2: return [[0, 1], [1, 0]]
        case 3: return [[0, 1, 2], [0, 2, 1], [1, 0, 2], [1, 2, 0], [2, 0, 1], [2, 1, 0]]
        default: return [Array(0..<count)]
        }
    }

    /// Auch über eine Linie legt sich kein anderes Schild.
    private static func feld(_ lage: Lage) -> CGRect {
        let x: CGFloat = min(lage.von.x, lage.zu.x), y: CGFloat = min(lage.von.y, lage.zu.y)
        return CGRect(x: x, y: y, width: abs(lage.von.x - lage.zu.x), height: abs(lage.von.y - lage.zu.y))
    }

    private static func platz(_ wunsch: SchildWunsch, _ plaetze: [LueckenPlatz], _ flaeche: Flaeche,
                              belegt: [CGRect]) -> (lage: Lage, kosten: Double)? {
        let ziele: [CGPoint] = enden(wunsch.zutat, plaetze, flaeche)
        guard !ziele.isEmpty else { return nil }
        let kreise: [Kreis] = plaetze.map { platz in
            Kreis(x: platz.x, y: platz.y, r: platz.istBlock ? platz.r * 0.8 : platz.r, eigen: platz.zutat == wunsch.zutat, istFluss: platz.istFluss)
        }
        let voll: [CGRect] = belegt.map { $0.insetBy(dx: -CGFloat(luecke), dy: -CGFloat(luecke)) }
        let halfW: Double = wunsch.width / 2, halfH: Double = wunsch.height / 2
        let left: Double = rand + halfW, right: Double = max(left, flaeche.breite - rand - halfW)
        let top: Double = flaeche.oben + 8 + halfH, bottom: Double = max(top, flaeche.hoehe - 10 - halfH)
        var least = Double.infinity
        var best: Lage?
        for y in stride(from: top, through: bottom, by: schritt) {
            for x in stride(from: left, through: right, by: schritt) {
                let kasten = CGRect(x: x - halfW, y: y - halfH, width: wunsch.width, height: wunsch.height)
                if voll.contains(where: { $0.intersects(kasten) }) { continue }
                let verdeckt: Double = kreise.reduce(0) { $0 + deckt($1, kasten) }
                if verdeckt >= least { continue }
                for ziel in ziele {
                    guard let lage = gerade(kasten, ziel) else { continue }
                    let lang: Double = hypot(Double(lage.von.x - ziel.x), Double(lage.von.y - ziel.y))
                    var kosten: Double = verdeckt + abs(lang - 14) * 1.5
                    if kosten >= least { continue }
                    for kreis in kreise where !kreis.eigen && abstand(kreis, lage) < kreis.r { kosten += 60 }
                    if belegt.contains(where: { $0.insetBy(dx: -8, dy: -8).contains(ziel) }) { kosten += 200 }
                    if kosten < least {
                        least = kosten
                        best = lage
                    }
                }
            }
        }
        return best.map { (lage: $0, kosten: least) }
    }

    /// Mögliche Enden der Linie: auf dem gestrichelten Rand oder kurz dahinter, sichtbar und auf keiner anderen Zutat.
    private static func enden(_ zutat: Int, _ plaetze: [LueckenPlatz], _ flaeche: Flaeche) -> [CGPoint] {
        let fremde = plaetze.filter { $0.zutat != zutat }
        var out: [CGPoint] = []
        for platz in plaetze where platz.zutat == zutat {
            // Ein Stück Butter ist eckig: nur Punkte, die sicher darauf liegen.
            let teile: [Double] = platz.istBlock ? [0.45] : [0.8, 1]
            for teil in teile {
                for step in 0..<24 {
                    let winkel: Double = Double(step) * Double.pi / 12
                    let x: Double = platz.x + cos(winkel) * platz.r * teil
                    let y: Double = platz.y + sin(winkel) * platz.r * teil
                    guard x >= 8, x <= flaeche.breite - 8, y >= flaeche.oben + 6, y <= flaeche.hoehe - 8 else { continue }
                    if fremde.contains(where: { hypot(x - $0.x, y - $0.y) < $0.r + 5 }) { continue }
                    out.append(CGPoint(x: x, y: y))
                }
            }
        }
        return out
    }

    /// Wie sehr das Schild diese Zutat verdeckt. In ein großes Gefäß passt es gut hinein, auf einer anderen Zutat steht es falsch.
    private static func deckt(_ kreis: Kreis, _ kasten: CGRect) -> Double {
        let dx: Double = min(Double(kasten.maxX), max(Double(kasten.minX), kreis.x)) - kreis.x
        let dy: Double = min(Double(kasten.maxY), max(Double(kasten.minY), kreis.y)) - kreis.y
        let tief: Double = kreis.r - hypot(dx, dy)
        guard tief > 0 else { return 0 }
        if kreis.eigen { return tief * (kreis.istFluss ? 0.1 : 2) }
        return tief * 4 + 30
    }

    /// Kürzeste Linie vom Schild zum Ziel; nil, wenn das Schild das Ziel verdeckt.
    private static func gerade(_ kasten: CGRect, _ ziel: CGPoint) -> Lage? {
        if kasten.insetBy(dx: -8, dy: -8).contains(ziel) { return nil }
        let von: CGPoint
        if ziel.y > kasten.minY && ziel.y < kasten.maxY {
            von = CGPoint(x: ziel.x < kasten.minX ? kasten.minX : kasten.maxX, y: ziel.y)
        } else {
            // Die Enden des Schilds sind rund: Die Linie beginnt an der geraden Kante.
            let rund: CGFloat = kasten.height / 2
            von = CGPoint(x: min(kasten.maxX - rund, max(kasten.minX + rund, ziel.x)), y: ziel.y < kasten.minY ? kasten.minY : kasten.maxY)
        }
        return Lage(kasten: kasten, von: von, zu: ziel)
    }

    /// Abstand der Mitte einer Zutat zur Linie.
    private static func abstand(_ kreis: Kreis, _ lage: Lage) -> Double {
        let ax = Double(lage.von.x), ay = Double(lage.von.y)
        let dx: Double = Double(lage.zu.x) - ax, dy: Double = Double(lage.zu.y) - ay
        let lang: Double = max(0.000_001, dx * dx + dy * dy)
        let teil: Double = min(1, max(0, ((kreis.x - ax) * dx + (kreis.y - ay) * dy) / lang))
        return hypot(kreis.x - ax - teil * dx, kreis.y - ay - teil * dy)
    }
}
