import SwiftUI
import UIKit
import PhotoCore

/// Der eine Maßstab aller Treppen: Innerhalb einer Treppe ist 1 € überall gleich hoch.
/// Käme der tiefste Preis über dem Wunsch der gelben Linie zu nahe, wird die ganze Treppe gleichmäßig gestaucht, nie eine einzelne Stufe.
struct Massstab: Equatable {
    let hoch: Double
    let ziel: Double
    let oben: CGFloat
    let linie: CGFloat
    /// Höhe von 1 € in Punkten.
    let k: CGFloat
    /// So weit liegt die Mitte des Punkts mindestens über der Linie, solange etwas fehlt.
    static let abstand: CGFloat = 11

    init(_ preise: [Double], ziel: Double, oben: CGFloat, linie: CGFloat) {
        let hoch = max(preise.max() ?? ziel, ziel)
        let platz = max(0, linie - oben)
        let voll: CGFloat = hoch - ziel >= 0.005 ? platz / CGFloat(hoch - ziel) : 0
        if let tief = preise.filter({ $0 > ziel + 0.004 }).min(), CGFloat(tief - ziel) * voll < Self.abstand {
            k = tief < hoch ? max(0, platz - Self.abstand) / CGFloat(hoch - tief) : 0
        } else {
            k = voll
        }
        self.hoch = hoch
        self.ziel = ziel
        self.oben = oben
        self.linie = linie
    }

    /// Höhe einer Stufe; ein Preis am oder unter dem Wunsch liegt auf der Linie.
    func y(_ preis: Double) -> CGFloat { preis > ziel + 0.004 ? oben + CGFloat(hoch - preis) * k : linie }
}

/// Markenzeichen „Preistreppe“: waagerecht echte Zeit vom ersten Messpunkt bis heute, senkrecht echter Preis (mit Versand).
/// Der Punkt ist heute, die gelbe Linie der Wunschpreis.
struct StairLine: View {
    let steps: [StairGeometry.Step]
    let target: Double?
    let now: Date
    /// So weit läuft die gelbe Linie links und rechts über den Text hinaus.
    var bleed: CGFloat = 0
    var big = true
    /// Gepunktet: Die App prüft diese Wache nicht selbst.
    var punkte = false
    /// Beschriftung im großen Bild: Preis und Tag am Anfang der Treppe, der Wunschpreis an der gelben Linie.
    var anfang: String? = nil
    var ziel: String? = nil
    var mass = Mass()

    /// Anteil eines Zeitpunkts zwischen erstem Messpunkt und heute.
    static func share(_ date: Date, of steps: [StairGeometry.Step], now: Date) -> CGFloat {
        guard let first = steps.first?.date, let last = steps.last?.date else { return 0 }
        let end = max(now, last)
        guard end > first else { return 0 }
        return CGFloat(date.timeIntervalSince(first) / end.timeIntervalSince(first))
    }

    /// Eckpunkte der Treppe in einer Fläche; jede Stufe schließt an die vorige an.
    static func corners(_ steps: [StairGeometry.Step], target: Double?, in size: CGSize, now: Date, top: CGFloat = 2, bottom: CGFloat = 2) -> [CGPoint] {
        guard let first = steps.first else { return [] }
        let prices = steps.map(\.price), line = size.height - bottom
        let scale = Massstab(prices, ziel: target ?? prices.min() ?? 0, oben: top, linie: line)
        // Ohne Wunschpreis und ohne Stufe: eine Gerade in der Mitte.
        let flat = target == nil && scale.k == 0
        func y(_ price: Double) -> CGFloat { flat ? size.height / 2 : scale.y(price) }
        var level = y(first.price)
        var out = [CGPoint(x: 0, y: level)]
        for step in steps.dropFirst() {
            let x = share(step.date, of: steps, now: now) * size.width
            out.append(CGPoint(x: x, y: level))
            level = y(step.price)
            out.append(CGPoint(x: x, y: level))
        }
        out.append(CGPoint(x: size.width, y: level))
        return out
    }

    static func targetY(_ steps: [StairGeometry.Step], target: Double?, in size: CGSize) -> CGFloat? {
        target == nil || steps.isEmpty ? nil : size.height - 2
    }

    var body: some View {
        let zeile = mass.line(.bild), schrift = mass.size(.bild)
        Canvas { ctx, size in
            let area = CGSize(width: max(1, size.width - 2 * bleed - 6), height: size.height)
            let lage = TreppenLage(steps, target: target, size: area, now: now, zeile: zeile,
                                   anfangBreit: anfang.map { Typo.width($0, schrift, .regular) }, zielBreit: ziel.map { Typo.width($0, schrift, .semibold) })
            if let y = lage.linie {
                var line = Path()
                line.move(to: CGPoint(x: 0, y: y))
                line.addLine(to: CGPoint(x: size.width, y: y))
                ctx.stroke(line, with: .color(Palette.mark), lineWidth: big ? 3 : 2)
            }
            let points = lage.ecken.map { CGPoint(x: $0.x + bleed, y: $0.y) }
            guard let end = points.last else { return }
            var stairs = Path()
            stairs.addLines(points)
            ctx.stroke(stairs, with: .color(punkte ? Palette.ghost : Palette.accent), style: .treppe(big ? 2.5 : 2, punkte: punkte))
            let r: CGFloat = big ? 4.5 : 3.5
            ctx.fill(Path(ellipseIn: CGRect(x: end.x - r, y: end.y - r, width: 2 * r, height: 2 * r)), with: .color(punkte ? Palette.ghost : Palette.accent))
            if let anfang {
                let wort: Text = Text(anfang).font(.custom(Typo.face(.regular), fixedSize: schrift)).foregroundStyle(Palette.muted)
                ctx.draw(wort, at: CGPoint(x: bleed, y: lage.anfang + zeile / 2), anchor: .leading)
            }
            if let ziel, let y = lage.ziel {
                let wort: Text = Text(ziel).font(.custom(Typo.face(.semibold), fixedSize: schrift)).foregroundStyle(Palette.markInk)
                ctx.draw(wort, at: CGPoint(x: bleed, y: y + zeile / 2), anchor: .leading)
            }
        }
        .accessibilityHidden(true)
    }
}

/// Wo im großen Bild Treppe, gelbe Linie und die beiden Beschriftungen liegen. Keine berührt eine Stufe, auch wenn der Preis gestiegen ist
/// oder schon am Anfang knapp über dem Wunschpreis lag: Dann rückt der Wunschpreis unter die Linie. Der Startpreis steht immer an der
/// ersten Stufe: über ihr, und wenn die Treppe gleich danach steigt, unter ihr.
struct TreppenLage: Equatable {
    let ecken: [CGPoint]
    let linie: CGFloat?
    /// Oberkante der Beschriftung am Anfang der Treppe.
    let anfang: CGFloat
    /// Oberkante der Beschriftung an der gelben Linie.
    let ziel: CGFloat?
    /// Weiß zwischen Schrift und Treppe.
    static let luft: CGFloat = 6
    /// Weiß zwischen Schrift und gelber Linie, halbe Strichstärke mitgerechnet.
    static let zurLinie: CGFloat = 5.5
    /// Weiß zwischen beiden Beschriftungen, wenn sie untereinander stehen.
    static let zueinander: CGFloat = 8

    init(_ steps: [StairGeometry.Step], target: Double?, size: CGSize, now: Date, zeile: CGFloat, anfangBreit: CGFloat?, zielBreit: CGFloat?) {
        let hatZiel = target != nil && !steps.isEmpty, tief: CGFloat = 2 + Self.zurLinie + zeile
        func ecken(oben: CGFloat, unten: CGFloat) -> [CGPoint] {
            StairLine.corners(steps, target: target, in: size, now: now, top: oben, bottom: unten)
        }
        // Der Wunschpreis steht über der gelben Linie; berührt er dort etwas, darunter.
        func wunsch(_ punkte: [CGPoint], bis boden: CGFloat?) -> CGFloat? {
            guard let zielBreit, hatZiel else { return nil }
            let oberkante = size.height - 2 - Self.zurLinie - zeile
            let frei = max(Self.spanne(punkte, bis: zielBreit + Self.luft).unten + Self.luft, boden ?? 0)
            return frei <= oberkante ? oberkante : nil
        }
        // Steigt die Treppe gleich nach dem Anfang, gehört der Startpreis unter die erste Stufe; darüber braucht das Bild dann keinen Platz.
        var unter: (ecken: [CGPoint], unten: CGFloat, anfang: CGFloat, ziel: CGFloat?)?
        if let anfangBreit {
            let versuche: [CGFloat] = zielBreit == nil || !hatZiel ? [2] : [2, tief]
            for unten in versuche where unter == nil {
                let punkte = ecken(oben: 2, unten: unten)
                let boden = hatZiel ? size.height - unten - Self.zurLinie : size.height
                guard let top = Self.unterDerStufe(punkte, breit: anfangBreit, zeile: zeile, boden: boden) else { continue }
                let schrift = unten == tief ? size.height - 2 - zeile : wunsch(punkte, bis: top + zeile + Self.zueinander)
                if hatZiel, zielBreit != nil, schrift == nil { continue }
                unter = (punkte, unten, top, schrift)
            }
        }
        if let unter {
            self.ecken = unter.ecken
            linie = hatZiel ? size.height - unter.unten : nil
            anfang = unter.anfang
            ziel = unter.ziel
            return
        }
        let kopf: CGFloat = anfangBreit == nil ? 2 : 2 + Self.luft + zeile
        var fuss: CGFloat = 2
        var punkte = ecken(oben: kopf, unten: fuss)
        var schrift = wunsch(punkte, bis: nil)
        if schrift == nil, hatZiel, zielBreit != nil {
            fuss = tief
            punkte = ecken(oben: kopf, unten: fuss)
            schrift = size.height - 2 - zeile
        }
        self.ecken = punkte
        linie = hatZiel ? size.height - fuss : nil
        anfang = Self.spanne(punkte, bis: (anfangBreit ?? 0) + Self.luft).oben - Self.luft - zeile
        ziel = schrift
    }

    /// Oberkante einer Beschriftung unter der ersten Stufe: nur, wenn die Treppe über ihr steigt und sonst nichts im Weg liegt.
    private static func unterDerStufe(_ ecken: [CGPoint], breit: CGFloat, zeile: CGFloat, boden: CGFloat) -> CGFloat? {
        guard let stufe = ecken.first?.y else { return nil }
        let bereich = spanne(ecken, bis: breit + luft), top = stufe + luft
        guard bereich.oben < stufe - 0.5, bereich.unten < stufe + 0.5, top + zeile <= boden else { return nil }
        return top
    }

    /// Steigt der Preis gleich nach dem Anfang?
    static func steigt(_ steps: [StairGeometry.Step]) -> Bool { steps.count > 1 && steps[1].price > steps[0].price + 0.004 }

    /// Höchste und tiefste Stelle der Treppe über der Breite einer Beschriftung.
    static func spanne(_ ecken: [CGPoint], bis x: CGFloat) -> (oben: CGFloat, unten: CGFloat) {
        guard let erste = ecken.first else { return (0, 0) }
        var oben = erste.y, unten = erste.y
        for (a, b) in zip(ecken, ecken.dropFirst()) where min(a.x, b.x) <= x {
            oben = min(oben, a.y, b.y)
            unten = max(unten, a.y, b.y)
        }
        return (oben, unten)
    }
}

/// Kleine Treppe in der Liste: dieselbe Zeichenregel. Ist der Wunschpreis erreicht, gibt die Linie nach wie beim großen Treffer.
struct ScaleStairs: View {
    let steps: [StairGeometry.Step]
    let target: Double
    let now: Date
    /// Gepunktet: Die App prüft diese Wache nicht selbst.
    var punkte = false

    /// Bis 25 % über dem Wunschpreis haben alle Zeilen denselben Maßstab; eine höhere Treppe füllt ihre Höhe selbst.
    static let full = 0.25
    static let height: CGFloat = 34
    /// So viel Weiß bleibt immer zwischen Punkt und Linie, solange noch etwas fehlt.
    static let least: CGFloat = 5
    private static let base: CGFloat = 30, dentDepth: CGFloat = 8, dentWidth: CGFloat = 36

    private var hit: Bool { (steps.last?.price ?? .infinity) <= target + 0.004 }

    /// Fehlen mindestens 30 % des heutigen Preises, liegt der Wunsch weiter weg, als das kleine Bild zeigen kann: Die Linie ist gestrichelt
    /// und rückt ganz nach unten.
    static func fern(_ price: Double?, target: Double) -> Bool {
        guard let price, price > 0 else { return false }
        return (price - target) / price >= 0.3
    }

    /// Anteil über dem Wunschpreis, der die volle Höhe hat.
    static func scale(_ steps: [StairGeometry.Step], target: Double) -> Double {
        guard target > 0, let high = steps.map(\.price).max() else { return full }
        return max(full, (high - target) / target)
    }

    /// Höhe über der gelben Linie.
    static func rise(_ price: Double, target: Double, scale: Double = ScaleStairs.full) -> CGFloat {
        guard target > 0, price > target + 0.004 else { return 0 }
        return least + CGFloat((price - target) / target / scale) * (28 - least)
    }

    /// Eckpunkte der Treppe bis zum Punkt. Beim Treffer endet die Zeitachse mit dem Preis, der ihn brachte.
    static func corners(_ steps: [StairGeometry.Step], target: Double, now: Date, end: CGFloat, hit: Bool) -> [CGPoint] {
        guard let first = steps.first, let last = steps.last else { return [] }
        let until = hit ? last.date : now, full = Self.scale(steps, target: target)
        var level = base - rise(first.price, target: target, scale: full)
        var out = [CGPoint(x: 1, y: level)]
        for step in steps.dropFirst() {
            let x = max(1, StairLine.share(step.date, of: steps, now: until) * end)
            out.append(CGPoint(x: x, y: level))
            level = base - rise(step.price, target: target, scale: full)
            out.append(CGPoint(x: x, y: level))
        }
        if !hit { out.append(CGPoint(x: end, y: level)) }
        return out
    }

    var body: some View {
        Canvas { ctx, size in
            let end: CGFloat = hit ? 100 : size.width - 4
            let fern = Self.fern(steps.last?.price, target: target)
            ctx.stroke(goldLine(size.width, dent: end, y: fern ? size.height - 1 : Self.base), with: .color(Palette.mark),
                       style: StrokeStyle(lineWidth: 2, lineJoin: .round, dash: fern ? [2, 3] : []))
            var points = Self.corners(steps, target: target, now: now, end: end, hit: hit)
            guard let last = points.last else { return }
            let dot = CGPoint(x: end, y: hit ? Self.base + Self.dentDepth - 4.5 : last.y)
            if hit, points.count > 1 { points[points.count - 1] = dot }
            if points.count > 1 {
                var stairs = Path()
                stairs.addLines(points)
                ctx.stroke(stairs, with: .color(punkte ? Palette.ghost : Palette.accent), style: .treppe(2, punkte: punkte))
            }
            ctx.fill(Path(ellipseIn: CGRect(x: dot.x - 3.5, y: dot.y - 3.5, width: 7, height: 7)), with: .color(punkte ? Palette.ghost : Palette.accent))
        }
        .frame(width: 120, height: hit ? Self.height + 6 : Self.height)
        .accessibilityHidden(true)
    }

    private func goldLine(_ width: CGFloat, dent x: CGFloat, y: CGFloat) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: 0, y: y))
        if hit { p.addDent(x: x, y: y, width: Self.dentWidth, depth: Self.dentDepth) }
        p.addLine(to: CGPoint(x: width, y: y))
        return p
    }
}

extension StrokeStyle {
    /// Strich einer Treppe, durchgezogen oder gepunktet.
    static func treppe(_ breite: CGFloat, punkte: Bool) -> StrokeStyle {
        StrokeStyle(lineWidth: breite, lineCap: .round, lineJoin: .round, dash: punkte ? [1, breite + 3] : [])
    }
}

extension Path {
    /// Gerade bis zur Mulde, hinunter und wieder herauf.
    mutating func addDent(x: CGFloat, y: CGFloat, width: CGFloat, depth: CGFloat) {
        let half = width / 2, low = y + depth
        addLine(to: CGPoint(x: x - half, y: y))
        addCurve(to: CGPoint(x: x, y: low), control1: CGPoint(x: x - half / 2, y: y), control2: CGPoint(x: x - half / 2, y: low))
        addCurve(to: CGPoint(x: x + half, y: y), control1: CGPoint(x: x + half / 2, y: low), control2: CGPoint(x: x + half / 2, y: y))
    }
}

extension Watch {
    /// Alle Messpunkte als Stufen, mit Versand wie der Wunschpreis.
    var steps: [StairGeometry.Step] { sortedMarks.map(stufe) }

    func stufe(_ m: PriceMark) -> StairGeometry.Step { StairGeometry.Step(date: m.date, price: mitVersand(m)) }
}

/// Markenzeichen „Die Linie schlägt an“: Die Treppe fällt mit ihrer letzten Stufe durch die Goldlinie. Vor dem Treffer liegt die Linie
/// gespannt da, beim Treffer gibt sie wie eine Glockensaite unter dem Punkt nach und behält die Mulde.
struct StringGeometry: Equatable {
    /// Waagerechte Stufen bis zur letzten Kante; der Fall danach gehört zum Punkt.
    let stairs: [CGPoint]
    /// Stelle, an der der Preis die Linie trifft: heute.
    let hitX: CGFloat
    let line: CGFloat
    static let dot: CGFloat = 16, thick: CGFloat = 4, depth: CGFloat = 40, reach: CGFloat = 136
    /// So viel Platz braucht die Mulde unter der Linie.
    static let below: CGFloat = 48
    /// Verkleinert die Mulde, wo ein breiter Griff ihr den Platz nimmt.
    let mal: CGFloat

    init(steps: [StairGeometry.Step], target: Double, size: CGSize, start: CGFloat = 20, top: CGFloat = 2) {
        self.init(steps: steps, target: target, line: size.height - Self.below, hitX: start + (size.width - 2 * start) * 0.74, start: start, top: top)
    }

    /// Auf der Seite einer Wache steht rechts der Griff: Die Mulde endet mindestens 8 davor.
    static func vorDemGriff(_ ende: CGFloat) -> (hitX: CGFloat, mal: CGFloat) {
        let frei = max(1, ende - 8), mal = min(1, frei * 0.72 / Self.reach)
        return (frei - Self.reach * mal / 2, mal)
    }

    /// Beim Treffer steht der Wunschpreis unter der Linie, links der Mulde: Über der Linie käme er tiefen Stufen in die Quere.
    /// So breit darf er dort sein.
    func breiteUnterDerLinie(ab links: CGFloat) -> CGFloat {
        max(0, hitX - Self.reach * mal / 2 - 8 - links)
    }

    /// Oberkante dieser Beschriftung.
    var unterDerLinie: CGFloat { line + Self.thick / 2 + 5 }

    /// Die Zeitachse endet mit dem Preis, der den Treffer brachte. `top` ist die Höhe des höchsten Preises.
    init(steps: [StairGeometry.Step], target: Double, line: CGFloat, hitX: CGFloat, mal: CGFloat = 1, start: CGFloat, top: CGFloat) {
        self.line = line
        self.hitX = hitX
        self.mal = mal
        guard steps.count > 1, let last = steps.last, hitX > start else { stairs = []; return }
        let before = Array(steps.dropLast()), base = line - Self.thick / 2 - 2
        let scale = Massstab(before.map(\.price), ziel: target, oben: top, linie: line)
        func y(_ price: Double) -> CGFloat { price > target + 0.004 ? scale.y(price) : base }
        func x(_ date: Date) -> CGFloat { start + StairLine.share(date, of: steps, now: last.date) * (hitX - start) }
        var out: [CGPoint] = []
        for (i, step) in before.enumerated() {
            let next = i + 1 < before.count ? before[i + 1].date : last.date
            out.append(CGPoint(x: x(step.date), y: y(step.price)))
            out.append(CGPoint(x: x(next), y: y(step.price)))
        }
        stairs = out
    }

    /// So tief gibt die Saite nach. Das Nachschwingen macht die Feder der Bewegung, sie geht kurz über 1 hinaus.
    static func sag(_ phase: CGFloat) -> CGFloat { depth * max(0, phase) }

    /// Mitte des Punkts, der auf der Saite liegt.
    func dotY(fall: CGFloat, ring: CGFloat) -> CGFloat {
        let rest = line - Self.thick / 2 - Self.dot / 2
        let from = stairs.last?.y ?? rest
        return from + (rest - from) * min(1, max(0, fall)) + (fall >= 1 ? Self.sag(ring) * mal : 0)
    }
}

/// Die Goldlinie von Bildkante zu Bildkante, mit der Mulde unter dem Punkt.
struct GoldString: Shape {
    let geometry: StringGeometry
    var ring: CGFloat
    var animatableData: CGFloat {
        get { ring }
        set { ring = newValue }
    }

    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: geometry.line))
        p.addDent(x: geometry.hitX, y: geometry.line, width: StringGeometry.reach * geometry.mal, depth: StringGeometry.sag(ring) * geometry.mal)
        p.addLine(to: CGPoint(x: rect.maxX, y: geometry.line))
        return p
    }
}

/// Die Treppe mit ihrer letzten Stufe, die bis zum Punkt herunterfällt (`dot`: nur der Punkt).
struct FallingStairs: Shape {
    let geometry: StringGeometry
    var fall: CGFloat
    var ring: CGFloat
    var dot = false
    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(fall, ring) }
        set { fall = newValue.first; ring = newValue.second }
    }

    func path(in rect: CGRect) -> Path {
        let y = geometry.dotY(fall: fall, ring: ring), r = StringGeometry.dot / 2
        var p = Path()
        if dot {
            p.addEllipse(in: CGRect(x: geometry.hitX - r, y: y - r, width: 2 * r, height: 2 * r))
        } else if !geometry.stairs.isEmpty {
            p.addLines(geometry.stairs)
            p.addLine(to: CGPoint(x: geometry.hitX, y: y))
        }
        return p
    }
}

/// Welche Treffer schon einmal gespielt haben, damit jeder nur einmal schwingt, auch nach einem Neustart.
enum PlayedHits {
    static func key(_ id: UUID, price: Double) -> String { id.uuidString + "." + String(Int((price * 100).rounded())) }

    /// Die Begrüßung schwingt ein einziges Mal, beim ersten Eindruck.
    static let welcome = "willkommen"

    static func known(_ key: String, defaults: UserDefaults = .standard) -> Bool {
        defaults.stringArray(forKey: Prefs.playedHitsKey)?.contains(key) ?? false
    }

    /// `true` beim ersten Mal; danach nie wieder für denselben Treffer.
    static func first(_ key: String, defaults: UserDefaults = .standard) -> Bool {
        var known = defaults.stringArray(forKey: Prefs.playedHitsKey) ?? []
        guard !known.contains(key) else { return false }
        known.append(key)
        defaults.set(Array(known.suffix(100)), forKey: Prefs.playedHitsKey)
        return true
    }
}

/// Markenzeichen in Bewegung, randlos: Die Treppe zeichnet sich, der Punkt fällt, iPhone tippt, die Linie gibt nach und schwingt wie eine
/// angeschlagene Saite zweimal aus. Danach bleibt die Mulde. Nur beim ersten Eindruck und einmal je Treffer, sonst steht gleich das Endbild.
struct RingingStairs: View {
    let steps: [StairGeometry.Step]
    let target: Double
    /// Unter diesem Schlüssel wird gemerkt, dass es schon geschwungen hat.
    let key: String
    /// Hier beginnt die Treppe; die Linie läuft immer von Kante zu Kante.
    let start: CGFloat
    /// Beschriftung über der obersten Stufe und über der gelben Linie (nur Begrüßung).
    let hoch: String?
    let ziel: String?
    /// Beschriftung unter der gelben Linie (echter Treffer).
    let wunsch: String?
    var mass = Mass()
    @State private var drawn: CGFloat
    @State private var fall: CGFloat
    @State private var ring: CGFloat
    @State private var dot: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(steps: [StairGeometry.Step], target: Double, key: String, start: CGFloat = 20, hoch: String? = nil, ziel: String? = nil,
         wunsch: String? = nil) {
        self.steps = steps
        self.target = target
        self.key = key
        self.start = start
        self.hoch = hoch
        self.ziel = ziel
        self.wunsch = wunsch
        // Schwingt sie gleich, ist das erste Bild leer; sonst blitzte kurz das Ende auf.
        let waits = !ShotDemo.isShot && !ShotDemo.isOn && !UIAccessibility.isReduceMotionEnabled && !PlayedHits.known(key)
        _drawn = State(initialValue: waits ? 0 : 1)
        _fall = State(initialValue: waits ? 0 : 1)
        _ring = State(initialValue: waits ? 0 : 1)
        _dot = State(initialValue: !waits)
    }

    static let drawing = 1.2, falling = 0.25
    /// Dämpfung der Saite: 25 % über die Mulde hinaus, einmal zurück, dann still.
    static let damping = 0.4

    var body: some View {
        let zeile = mass.line(.bildBetrag)
        GeometryReader { geo in
            let g = StringGeometry(steps: steps, target: target, size: geo.size, start: start, top: hoch == nil ? 2 : zeile + 9)
            GoldString(geometry: g, ring: ring)
                .stroke(Palette.mark, style: StrokeStyle(lineWidth: StringGeometry.thick, lineJoin: .round))
            FallingStairs(geometry: g, fall: fall, ring: ring)
                .trim(from: 0, to: drawn)
                .stroke(Palette.accent, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
            FallingStairs(geometry: g, fall: fall, ring: ring, dot: true).fill(Palette.accent).opacity(dot ? 1 : 0)
            if let hoch {
                Text(hoch).schrift(.bildBetrag).foregroundStyle(Palette.muted).fixedSize().offset(x: 20).opacity(drawn > 0 ? 1 : 0)
            }
            if let ziel {
                Text(ziel).schrift(.bildBetrag, .semibold).foregroundStyle(Palette.markInk).fixedSize()
                    .offset(x: 20, y: g.line - StringGeometry.thick / 2 - 8 - zeile)
            }
            if let wunsch {
                Text(wunsch).schrift(.bild, .semibold).foregroundStyle(Palette.markInk).lineLimit(1).minimumScaleFactor(0.5)
                    .frame(width: g.breiteUnterDerLinie(ab: 20), height: mass.line(.bild), alignment: .leading)
                    .offset(x: 20, y: g.unterDerLinie)
            }
        }
        .accessibilityHidden(true)
        .task(id: key) { await play() }
    }

    private func play() async {
        guard !ShotDemo.isShot, !ShotDemo.isOn, PlayedHits.first(key) else { return }
        guard !reduceMotion else {
            Haptics.tap()
            return
        }
        var still = Transaction()
        still.disablesAnimations = true
        withTransaction(still) {
            drawn = 0
            fall = 0
            ring = 0
            dot = false
        }
        // Erst muss der Anfang auf dem Schirm sein, sonst hebt SwiftUI beides gegeneinander auf.
        try? await Task.sleep(for: .milliseconds(40))
        withAnimation(.easeInOut(duration: Self.drawing)) { drawn = 1 }
        try? await Task.sleep(for: .seconds(Self.drawing))
        dot = true
        withAnimation(.easeIn(duration: Self.falling)) { fall = 1 }
        try? await Task.sleep(for: .seconds(Self.falling))
        Haptics.tap()
        withAnimation(.spring(response: 0.45, dampingFraction: Self.damping)) { ring = 1 }
    }
}

/// Dasselbe Bild in Ruhe und ohne Zahlen, von Kante zu Kante (Bezahlseite): Die Treppe ist unten, die Linie gibt nach.
/// In einem niedrigen Bild ist die Mulde entsprechend kleiner.
struct Muldenbild: View {
    var body: some View {
        GeometryReader { geo in
            let mal: CGFloat = min(1, geo.size.height * 0.28 / StringGeometry.depth)
            let linie: CGFloat = geo.size.height - StringGeometry.depth * mal - StringGeometry.thick
            let g = StringGeometry(steps: Beispieltreppe.stufen(Date(timeIntervalSinceReferenceDate: 0), bisZiel: true), target: Beispieltreppe.ziel,
                                   line: linie, hitX: geo.size.width * 0.74, mal: mal, start: 0, top: 2)
            GoldString(geometry: g, ring: 1)
                .stroke(Palette.mark, style: StrokeStyle(lineWidth: StringGeometry.thick, lineJoin: .round))
            FallingStairs(geometry: g, fall: 1, ring: 1)
                .stroke(Palette.accent, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
            FallingStairs(geometry: g, fall: 1, ring: 1, dot: true).fill(Palette.accent)
        }
        .accessibilityHidden(true)
    }
}

/// Die Beispieltreppe für Begrüßung und Bezahlseite, nach derselben Zeichenregel wie jede echte.
enum Beispieltreppe {
    static let ziel = 75.0
    static func stufen(_ jetzt: Date, bisZiel: Bool) -> [StairGeometry.Step] {
        var tage: [(Double, Double)] = [(36, 93.9), (28, 89.9), (17, 86.9), (9, 81.9), (2, 76.9)]
        if bisZiel { tage.append((0, 75)) }
        return tage.map { StairGeometry.Step(date: jetzt.addingTimeInterval(-$0.0 * 86_400), price: $0.1) }
    }
}

/// Noch kein Preis: gepunktet, wie es laufen soll, von „Heute“ bis genau auf die Goldlinie.
struct EmptyStairs: View {
    var mass = Mass()
    /// Ecken bei 393 Breite; senkrecht als Anteil der Höhe bis zur Linie.
    private static let plan: [(x: CGFloat, y: CGFloat)] = [(20, 0), (86, 0), (86, 0.237), (152, 0.237), (152, 0.45), (218, 0.45), (218, 0.704), (284, 0.704)]

    var body: some View {
        let zeile = mass.line(.leer)
        GeometryReader { geo in
            let line = geo.size.height - 10, top: CGFloat = 24, scale = geo.size.width / 393
            let hit = CGPoint(x: 284 * scale, y: line)
            Path { p in
                p.move(to: CGPoint(x: 0, y: line))
                p.addLine(to: CGPoint(x: geo.size.width, y: line))
            }
            .stroke(Palette.mark, lineWidth: 3)
            Path { p in
                p.addLines(Self.plan.map { CGPoint(x: $0.x * scale, y: top + $0.y * (line - top)) })
                p.addLine(to: CGPoint(x: hit.x, y: line - 10))
            }
            .stroke(Palette.ghost, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round, dash: [1, 6]))
            Circle().fill(Palette.accent).frame(width: 12, height: 12).position(hit)
            wort(T("day.today")).offset(x: 20)
            wort(T("empty.yours")).offset(x: hit.x + 14, y: line - 10 - zeile)
        }
        .accessibilityHidden(true)
    }

    private func wort(_ text: String) -> some View {
        Text(text).schrift(.leer).foregroundStyle(Palette.muted).lineLimit(1).fixedSize()
    }
}

// MARK: Feste Stufen (neue Gestaltung)

/// Welche Preise als Stufen dastehen. Beschriftet sind nur der erste und der heutige. Gab es mehr als acht, steht unter dem Bild, wie viele
/// es zeigt.
struct Stufenwahl: Equatable {
    let stufen: [StairGeometry.Step]
    /// So viele verschiedene Preise hintereinander gab es insgesamt.
    let gesamt: Int
    static let hoechstens = 8
    /// Bei sehr großer Schrift brauchen die Beschriftungen mehr Breite.
    static let hoechstensGross = 5

    init(_ steps: [StairGeometry.Step], hoechstens: Int = Stufenwahl.hoechstens) {
        let staende: [StairGeometry.Step] = Self.staende(steps)
        stufen = Self.wichtigste(staende, hoechstens: hoechstens)
        gesamt = staende.count
    }

    /// Der erste Preis bekommt eine Beschriftung; gibt es nur den heutigen, steht der schon neben seiner Stufe.
    var zeigtAnfang: Bool { stufen.count > 1 }

    /// Weiß zwischen zwei Stufen.
    static let luft: CGFloat = 4

    /// Breite einer Stufe, wenn alle zusammen mit ihren Lücken genau die Breite füllen.
    static func spalte(_ zahl: Int, breite: CGFloat) -> CGFloat {
        guard zahl > 0 else { return 0 }
        return max(1, (breite - CGFloat(zahl - 1) * luft) / CGFloat(zahl))
    }

    /// Derselbe Preis mehrmals hintereinander ist eine Stufe, ab dem ersten Tag.
    static func staende(_ steps: [StairGeometry.Step]) -> [StairGeometry.Step] {
        var out: [StairGeometry.Step] = []
        for step in steps {
            if let vorher = out.last, abs(vorher.price - step.price) < 0.005 { continue }
            out.append(step)
        }
        return out
    }

    /// Zuerst der heutige und der erste Preis, dann der höchste und der tiefste, dann die größten Sprünge; gezeigt nach dem Datum.
    static func wichtigste(_ staende: [StairGeometry.Step], hoechstens zahl: Int) -> [StairGeometry.Step] {
        guard staende.count > zahl else { return staende }
        let preise: [Double] = staende.map(\.price)
        var reihe: [Int] = [staende.count - 1, 0]
        if let hoch = preise.max(), let i = preise.firstIndex(of: hoch) { reihe.append(i) }
        if let tief = preise.min(), let i = preise.lastIndex(of: tief) { reihe.append(i) }
        func sprung(_ i: Int) -> Double { abs(preise[i] - preise[i - 1]) }
        reihe += (1..<staende.count).sorted { a, b in
            let sa: Double = sprung(a), sb: Double = sprung(b)
            return sa == sb ? a > b : sa > sb
        }
        var wahl: [Int] = []
        for i in reihe where wahl.count < zahl && !wahl.contains(i) { wahl.append(i) }
        return wahl.sorted().map { staende[$0] }
    }
}

/// War ein Preis zwischen dem ersten und dem heutigen der höchste, steht er an seiner Stufe. Sonst wirkte der erste wie der höchste.
enum Stufenspitze {
    /// Die Stufe mit dem höchsten Preis; nil, wenn sie als erste oder letzte schon beschriftet ist.
    static func stufe(_ preise: [Double]) -> Int? {
        guard let erster = preise.first, let letzter = preise.last, let hoch = preise.max() else { return nil }
        guard hoch - erster >= 0.005, hoch - letzter >= 0.005 else { return nil }
        return preise.firstIndex(of: hoch)
    }

    /// Ecke oben links der Beschriftung: über der Stufe, sonst rechts oder links neben ihrer Spitze; nil, wenn sie nirgends frei steht.
    /// - Parameter belegt: die anderen Beschriftungen.
    static func ort(_ i: Int, hoehen: [CGFloat], plaetze: [Stufenlage.Platz], bild: CGSize, text: CGSize, belegt: [CGRect]) -> CGPoint? {
        guard hoehen.indices.contains(i), plaetze.count == hoehen.count, text.width <= bild.width else { return nil }
        let eigen: Stufenlage.Platz = plaetze[i]
        let spitze: CGFloat = bild.height - hoehen[i]
        let mitte: CGFloat = eigen.x + eigen.breite / 2 - text.width / 2
        let orte: [CGPoint] = [
            CGPoint(x: min(max(0, mitte), bild.width - text.width), y: spitze - 4 - text.height),
            CGPoint(x: eigen.x + eigen.breite + 6, y: spitze),
            CGPoint(x: eigen.x - 6 - text.width, y: spitze),
        ]
        var voll: [CGRect] = belegt
        for (platz, hoch) in zip(plaetze, hoehen) {
            voll.append(CGRect(x: platz.x, y: bild.height - hoch, width: platz.breite, height: hoch))
        }
        return orte.first { ort in
            let flaeche = CGRect(origin: ort, size: text)
            guard flaeche.minX >= 0, flaeche.maxX <= bild.width, flaeche.minY >= 0, flaeche.maxY <= bild.height else { return false }
            let mitLuft: CGRect = flaeche.insetBy(dx: -4, dy: -3)
            return !voll.contains { $0.intersects(mitLuft) }
        }
    }
}

/// Wie hoch die Stufen sind und wie viel Platz für sie bleibt.
enum Stufenmass {
    /// Fehlen nur Cents, bleibt ein Strich zu sehen. Mehr nicht: Jede größere Stufe steht im wahren Verhältnis zu den anderen.
    static let kante: CGFloat = 3
    static let darueber: CGFloat = 6

    /// Höhe jeder Stufe über dem Boden. Der Boden ist der Wunschpreis, 1 € überall gleich hoch; ein Preis am oder unter dem Wunsch liegt im
    /// Boden. Ohne Wunschpreis stehen alle auf einem gleich hohen Sockel, dann stimmen die Unterschiede.
    static func hoehen(_ preise: [Double], ziel: Double?, platz: CGFloat) -> [CGFloat] {
        guard let hoch = preise.max(), let tief = preise.min() else { return [] }
        let boden: Double = ziel ?? tief
        let sockel: CGFloat = ziel == nil ? platz * 0.35 : 0
        guard hoch - boden >= 0.005 else { return preise.map { _ in sockel } }
        let jeEuro: CGFloat = (platz - sockel) / CGFloat(hoch - boden)
        return preise.map { preis in
            let ueber: Double = preis - boden
            guard ueber >= 0.005 else { return sockel }
            return sockel + max(kante, CGFloat(ueber) * jeEuro)
        }
    }

    /// Platz für die Stufen selbst: Über der ersten steht noch ihre Beschriftung.
    /// - Parameter anteil: Höhe der ersten Stufe, gemessen an der höchsten. Ist die erste niedriger, dürfen die Stufen höher werden.
    static func platz(hoehe: CGFloat, schild: CGFloat, anteil: CGFloat = 1) -> CGFloat {
        guard schild > 0, anteil > 0 else { return max(0, hoehe) }
        return max(0, min(hoehe, (hoehe - schild - darueber) / anteil))
    }

    /// Höhe der ersten Stufe, gemessen an der höchsten.
    static func anteil(_ preise: [Double], ziel: Double?) -> CGFloat { (hoehen(preise, ziel: ziel, platz: 1000).first ?? 0) / 1000 }

    /// Oberkante der Beschriftung neben der letzten Stufe: auf Höhe des Preises, aber nie im gelben Boden.
    static func daneben(stufe: CGFloat, hoehe: CGFloat, block: CGFloat) -> CGFloat { max(0, hoehe - max(stufe, block + 4)) }

    /// Darunter wären die Stufen nicht mehr zu unterscheiden.
    static func mindestens(schild: CGFloat, block: CGFloat) -> CGFloat { max(schild + darueber + 54, block + 8) }

    /// So hoch soll das Bild auf kleinen iPhones sein, bevor ein zweiter weiterer Preis darunter Platz bekommt.
    static let gut: CGFloat = 150

    /// Auf kleinen iPhones: wie viele Zeilen ganz unter das Bild passen. Die übrigen stehen hinter „Alle Preise“.
    static func zeilenzahl(frei: CGFloat, zeilen: [CGFloat], schluss: CGFloat, hoechstens: Int) -> Int {
        var zahl: Int = min(hoechstens, zeilen.count)
        while zahl > 1, zeilen.prefix(zahl).reduce(0, +) + schluss > frei { zahl -= 1 }
        return zahl
    }

    /// Fehlt zu allen Zeilen nur noch eine und passt sie in `frei` (Platz der Schlusszeile und gesparte Abstände), steht auch sie da.
    /// Fehlen mehr, bleibt die Schlusszeile mit „Alle Preise“.
    static func mitLetzter(_ zahl: Int, zeilen: [CGFloat], frei: CGFloat) -> Int {
        guard zahl > 0, zahl == zeilen.count - 1, let letzte = zeilen.last else { return zahl }
        return letzte <= frei ? zahl + 1 : zahl
    }

    /// Höhe des Bilds: was übrig bleibt, wenn möglichst viele Zeilen darunter ganz zu sehen sind. Keine steht halb unter der Leiste.
    static func bild(sichtbar: CGFloat, fest: CGFloat, zeilen: [CGFloat], mindestens: CGFloat, hoechstens: CGFloat) -> CGFloat {
        let grenze: CGFloat = max(mindestens, hoechstens)
        var zahl: Int = zeilen.count
        while zahl >= 0 {
            let frei: CGFloat = sichtbar - fest - zeilen.prefix(zahl).reduce(0, +)
            if frei >= mindestens { return min(grenze, frei) }
            zahl -= 1
        }
        return mindestens
    }
}

/// Wo jede Stufe waagerecht liegt. Alle sind gleich breit: Die Breite sagt nichts über die Dauer, nur die Reihenfolge zählt.
struct Stufenlage: Equatable {
    struct Platz: Equatable {
        let x: CGFloat
        let breite: CGFloat
    }
    let plaetze: [Platz]
    /// Der Preis über der ersten Stufe stünde auf einer höheren daneben: Dann steht er mit seinem Tag in einer Zeile über dem ganzen Bild.
    let verdeckt: Bool
    /// Zwischen der letzten Stufe und ihrer Beschriftung.
    static let abstand: CGFloat = 10

    /// - Parameter seite: Breite der Beschriftung des heutigen Preises. Sie steht rechts neben der letzten Stufe, oder über ihr, wenn der
    ///   Preis im gelben Boden liegt.
    /// - Parameter schild: Breite der Beschriftung des ersten Preises; 0, wenn es keine gibt.
    init(hoehen: [CGFloat], innen: CGFloat, seite: CGFloat, schild: CGFloat) {
        let zahl: Int = hoehen.count
        let imBoden: Bool = zahl > 1 && hoehen.last == 0
        let spalte: CGFloat
        if imBoden {
            let alle: CGFloat = Stufenwahl.spalte(zahl, breite: innen)
            // Ist die Beschriftung breiter als eine Stufe, werden alle schmaler, damit sie rechts noch ganz Platz hat.
            let schmal: CGFloat = Stufenwahl.spalte(zahl - 1, breite: innen - seite - Stufenwahl.luft)
            spalte = alle >= seite ? alle : schmal
        } else {
            spalte = Stufenwahl.spalte(zahl, breite: innen - seite - Self.abstand)
        }
        let schritt: CGFloat = spalte + Stufenwahl.luft
        verdeckt = hoehen.enumerated().contains { i, hoch in
            i > 0 && CGFloat(i) * schritt < schild && hoch > hoehen[0]
        }
        plaetze = hoehen.indices.map { Platz(x: CGFloat($0) * schritt, breite: spalte) }
    }
}

/// Der Preisverlauf als feste Stufen mit Rand. Über der ersten stehen ihr Preis und ihr Tag, bei der letzten der heutige und was noch fehlt,
/// dazwischen nichts. Stünde die erste Beschriftung auf einer höheren Stufe, liegt sie in einer Zeile über dem Bild, und ein feiner Strich
/// führt hinab. Darunter liegt `Preisboden` mit dem Wunschpreis.
struct Stufenbild: View {
    let wahl: Stufenwahl
    let ziel: Double?
    let currency: String
    let now: Date
    let breite: CGFloat
    let hoehe: CGFloat
    /// „heute“ oder der Tag, an dem der letzte Preis zuletzt stimmte.
    let letzterTag: String
    let istHeute: Bool
    /// Die App prüft diese Wache nicht selbst: Die letzte Stufe ist grau.
    var ungeprueft = false
    /// Der Preis steht schon groß über dem Bild (Treffer): Dann nennt die letzte Stufe nur den Tag.
    var nurTag = false
    var mass = Mass()

    private static let toene: [Color] = [Palette.dynamic(0xD3E9EA, 0x12343A), Palette.dynamic(0xBFDFE1, 0x17434A),
                                         Palette.dynamic(0xA9D4D7, 0x1C525B), Palette.dynamic(0x8FC7CB, 0x21616B)]
    private static let grau = Palette.dynamic(0x9AA8B8, 0x4A5865)
    static let rand: CGFloat = 20
    /// Ein Preis am oder unter dem Wunsch hat keine Höhe: Er ist ein Strich im gelben Boden, bündig mit dessen Oberkante.
    private static let strich: CGFloat = 4

    /// Höhe der Beschriftung über der ersten Stufe.
    static func schildHoehe(_ wahl: Stufenwahl, _ mass: Mass) -> CGFloat {
        wahl.zeigtAnfang ? mass.line(.griff) + mass.line(.bild) : 0
    }

    /// Höhe der drei Zeilen neben der letzten Stufe.
    static func blockHoehe(_ mass: Mass) -> CGFloat { mass.line(.griff) + mass.line(.bild) + mass.line(.bildBetrag) }

    /// „noch 1,90 €“. Liegt der Preis im Boden oder fehlt der Wunschpreis, gibt es keinen Rest.
    private var rest: String? {
        guard let ziel, let letzter = wahl.stufen.last?.price, letzter - ziel >= 0.005 else { return nil }
        return T("row.left", (letzter - ziel).money(currency))
    }

    var body: some View {
        let preise: [Double] = wahl.stufen.map(\.price)
        let innen: CGFloat = breite - 2 * Self.rand
        let seite: CGFloat = seitenBreite(innen)
        // Welche Stufe höher ist, hängt nicht von der Höhe des Bilds ab.
        let anteile: [CGFloat] = Stufenmass.hoehen(preise, ziel: ziel, platz: 1000)
        let lage = Stufenlage(hoehen: anteile, innen: innen, seite: seite, schild: wahl.zeigtAnfang ? anfangBreite : 0)
        let schild: CGFloat = lage.verdeckt ? mass.line(.griff) : Self.schildHoehe(wahl, mass)
        // Über dem ganzen Bild braucht die Zeile Platz auch über der höchsten Stufe.
        let anteil: CGFloat = lage.verdeckt ? 1 : Stufenmass.anteil(preise, ziel: ziel)
        let platz: CGFloat = Stufenmass.platz(hoehe: hoehe, schild: schild, anteil: anteil)
        let hoehen: [CGFloat] = Stufenmass.hoehen(preise, ziel: ziel, platz: platz)
        let imBoden: Bool = hoehen.count > 1 && hoehen.last == 0
        let blockX: CGFloat = imBoden ? (lage.plaetze.last?.x ?? 0) : innen - seite
        let blockY: CGFloat = Stufenmass.daneben(stufe: hoehen.last ?? 0, hoehe: hoehe, block: blockHier)
        let block = CGRect(x: blockX, y: blockY, width: seite, height: blockHier)
        let erster: CGRect = anfangFlaeche(lage, erste: hoehen.first ?? 0, schild: schild, innen: innen)
        let spitze: CGPoint? = hoechsterOrt(preise, hoehen: hoehen, lage: lage, innen: innen, belegt: [erster, block])
        ZStack(alignment: .topLeading) {
            ForEach(Array(hoehen.enumerated()), id: \.offset) { i, stufe in
                let ort: Stufenlage.Platz = lage.plaetze[i]
                Rectangle().fill(farbe(i)).frame(width: ort.breite, height: stufe > 0 ? stufe : Self.strich)
                    .offset(x: ort.x, y: hoehe - stufe)
            }
            if wahl.zeigtAnfang, let erste = hoehen.first {
                if lage.verdeckt {
                    anfangZeile.frame(width: innen, height: schild, alignment: .leading)
                    Rectangle().fill(Palette.ghost)
                        .frame(width: 1, height: max(0, hoehe - erste - schild))
                        .offset(x: ((lage.plaetze.first?.breite ?? 0) / 2).rounded(), y: schild)
                } else {
                    anfangSchild
                        .frame(height: schild, alignment: .bottomLeading)
                        .offset(x: 0, y: hoehe - erste - schild - Stufenmass.darueber)
                }
            }
            if let spitze {
                Text(hoechsterText).schrift(.bild, .medium).foregroundStyle(Palette.ink)
                    .lineLimit(1).fixedSize()
                    .offset(x: spitze.x, y: spitze.y)
            }
            daneben(seite).offset(x: blockX, y: blockY)
        }
        .frame(width: innen, height: hoehe, alignment: .topLeading)
        .padding(.horizontal, Self.rand)
        .accessibilityHidden(true)
        // Der Strich eines erreichten Preises liegt auf dem gelben Boden.
        .zIndex(1)
    }

    private func farbe(_ i: Int) -> Color {
        let zahl: Int = wahl.stufen.count
        if i == zahl - 1 { return ungeprueft ? Self.grau : Palette.accent }
        let ton: Int = Self.toene.count - (zahl - 1) + i
        return Self.toene[min(Self.toene.count - 1, max(0, ton))]
    }

    // MARK: Der erste Preis

    private var anfangPreis: String { wahl.stufen.first?.price.money(currency) ?? "" }
    private var anfangTag: String { wahl.stufen.first.map { Preisstand.beschriftung($0.date, now: now) } ?? "" }

    private var anfangBreite: CGFloat {
        let preis: CGFloat = Typo.width(anfangPreis, mass.size(.griff), .semibold)
        let tag: CGFloat = Typo.width(anfangTag, mass.size(.bild), .regular)
        return max(preis, tag) * 1.06
    }

    private var anfangSchild: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(anfangPreis).schrift(.griff, .semibold)
            Text(anfangTag).schrift(.bild)
        }
        .foregroundStyle(Palette.ink)
        .lineLimit(1).fixedSize()
    }

    /// „18. Nov. 93,90 €“ in einer Zeile.
    private var anfangZeile: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(anfangTag).schrift(.bild)
            Text(anfangPreis).schrift(.griff, .semibold)
        }
        .foregroundStyle(Palette.ink)
        .lineLimit(1).minimumScaleFactor(0.7)
    }

    /// Wo der erste Preis steht, mit seinem Strich zur Stufe.
    private func anfangFlaeche(_ lage: Stufenlage, erste: CGFloat, schild: CGFloat, innen: CGFloat) -> CGRect {
        guard wahl.zeigtAnfang else { return .null }
        guard lage.verdeckt else {
            return CGRect(x: 0, y: hoehe - erste - schild - Stufenmass.darueber, width: anfangBreite, height: schild)
        }
        let tag: CGFloat = Typo.width(anfangTag, mass.size(.bild), .regular)
        let preis: CGFloat = Typo.width(anfangPreis, mass.size(.griff), .semibold)
        return CGRect(x: 0, y: 0, width: min(innen, (tag + preis) * 1.06 + 6), height: schild)
    }

    // MARK: Der höchste Preis

    private var hoechsterText: String { T("stair.highest", (wahl.stufen.map(\.price).max() ?? 0).money(currency)) }

    private func hoechsterOrt(_ preise: [Double], hoehen: [CGFloat], lage: Stufenlage, innen: CGFloat, belegt: [CGRect]) -> CGPoint? {
        guard let i = Stufenspitze.stufe(preise) else { return nil }
        let breit: CGFloat = (Typo.width(hoechsterText, mass.size(.bild), .medium) * 1.06).rounded(.up)
        let text = CGSize(width: breit, height: mass.line(.bild))
        let bild = CGSize(width: innen, height: hoehe)
        return Stufenspitze.ort(i, hoehen: hoehen, plaetze: lage.plaetze, bild: bild, text: text, belegt: belegt)
    }

    // MARK: Der heutige Preis

    private var letzterPreis: String { wahl.stufen.last?.price.money(currency) ?? "" }

    private var blockHier: CGFloat {
        if nurTag { return mass.line(.bild) }
        return Self.blockHoehe(mass) - (rest == nil ? mass.line(.bildBetrag) : 0)
    }

    /// So breit wie die längste Zeile, höchstens die halbe Breite.
    private func seitenBreite(_ innen: CGFloat) -> CGFloat {
        let preis: CGFloat = nurTag ? 0 : Typo.width(letzterPreis, mass.size(.griff), .semibold)
        let tag: CGFloat = Typo.width(letzterTag, mass.size(.bild), .medium)
        let fehlt: CGFloat = nurTag ? 0 : rest.map { Typo.width($0, mass.size(.bildBetrag), .semibold) } ?? 0
        return min(innen / 2, (max(preis, tag, fehlt) * 1.06).rounded(.up))
    }

    private func daneben(_ seite: CGFloat) -> some View {
        let farbe: Color = ungeprueft ? Palette.ink : Palette.accent
        return VStack(alignment: .leading, spacing: 0) {
            if !nurTag { Text(letzterPreis).schrift(.griff, .semibold).foregroundStyle(Palette.ink) }
            Text(letzterTag).schrift(.bild, istHeute ? .medium : .regular).foregroundStyle(istHeute ? farbe : Palette.ink)
            if !nurTag, let rest { Text(rest).schrift(.bildBetrag, .semibold).foregroundStyle(farbe) }
        }
        // Nur sehr lange Beträge in sehr großer Schrift werden etwas kleiner.
        .lineLimit(1).minimumScaleFactor(0.7)
        .frame(width: seite, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Der gelbe Boden, auf dem die Stufen stehen: der Wunschpreis mit Betrag. Gibt es darüber kein Bild, weil kein Preis je darüber lag, steht
/// rechts darin, von wann der heutige ist; weicht er vom Wunschpreis ab, auch sein Betrag. Ohne Wunschpreis grau.
struct Preisboden: View {
    let ziel: String?
    /// Der erreichte Preis, nur wenn er vom Wunschpreis abweicht: Derselbe Betrag stünde sonst zweimal da.
    var preis: String? = nil
    /// Sein Tag.
    var tag: String? = nil
    /// Der Tag unter dem Endpunkt der Linie und die Breite des Bands.
    var unterPunkt: Bandtag? = nil
    var ganz: CGFloat = 0
    var mass = Mass()

    /// Flach wie eine Ziellinie, gerade hoch genug für eine Zeile.
    private static let flach: CGFloat = 30

    var body: some View {
        inhalt
            .foregroundStyle(ziel == nil ? Palette.ink : Palette.onMark)
            .padding(.vertical, 4)
            .frame(maxWidth: .infinity, minHeight: Self.flach, alignment: .leading)
            .background(ziel == nil ? Palette.hair : Palette.mark)
            .accessibilityHidden(true)
    }

    @ViewBuilder private var inhalt: some View {
        if let unterPunkt {
            mitTag(unterPunkt)
        } else if let tag {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 0) {
                    wunsch.fixedSize().padding(.leading, 20)
                    Spacer(minLength: 8)
                    stand(preis, tag, .trailing).padding(.trailing, 20)
                }
                VStack(alignment: .leading, spacing: 4) {
                    wunsch.fixedSize(horizontal: false, vertical: true)
                    stand(preis, tag, .leading)
                }
                .padding(.horizontal, 20)
            }
        } else {
            wunsch.fixedSize(horizontal: false, vertical: true).padding(.horizontal, 20)
        }
    }

    private func mitTag(_ tag: Bandtag) -> some View {
        let wort = Text(tag.wort).schrift(.bildBetrag, .semibold).lineLimit(1).fixedSize().offset(x: tag.links(ganz))
        let breit: CGFloat = Typo.width(satz, mass.size(.text), gewicht) * 1.04
        return Group {
            if tag.nebenWunsch(breit, ganz: ganz) {
                ZStack(alignment: .leading) {
                    wunsch.lineLimit(1).fixedSize().padding(.leading, Stufenbild.rand)
                    wort
                }
            } else {
                VStack(alignment: .leading, spacing: 0) {
                    wort
                    wunsch.fixedSize(horizontal: false, vertical: true).padding(.horizontal, Stufenbild.rand)
                }
            }
        }
    }

    /// Dass der Wunschpreis fehlt, steht schon ganz oben; hier, was das heißt.
    private var satz: String { ziel ?? T("target.clear") }
    private var gewicht: Font.Weight { ziel == nil ? .regular : .semibold }
    private var wunsch: some View { Text(satz).schrift(.text, gewicht) }

    private func stand(_ preis: String?, _ tag: String, _ seite: HorizontalAlignment) -> some View {
        VStack(alignment: seite, spacing: 0) {
            if let preis {
                Text(preis).schrift(.griff, .semibold)
                Text(tag).schrift(.bild, .medium)
            } else {
                Text(tag).schrift(.griff, .semibold)
            }
        }
        .lineLimit(1).fixedSize()
    }
}

/// Noch kein Preis: blasse Stufen ohne Zahlen, wie es laufen soll, bis auf den Boden.
struct LeereStufen: View {
    private static let anteile: [CGFloat] = [1, 0.79, 0.63, 0.36, 0.1]

    var body: some View {
        GeometryReader { geo in
            let spalte: CGFloat = Stufenwahl.spalte(Self.anteile.count, breite: geo.size.width)
            let schritt: CGFloat = spalte + Stufenwahl.luft
            ZStack(alignment: .topLeading) {
                ForEach(Array(Self.anteile.enumerated()), id: \.offset) { i, anteil in
                    let hoch: CGFloat = geo.size.height * anteil
                    Rectangle().fill(i == Self.anteile.count - 1 ? Palette.ghost : Palette.hair)
                        .frame(width: spalte, height: hoch)
                        .offset(x: CGFloat(i) * schritt, y: geo.size.height - hoch)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
            .clipped()
        }
        .padding(.horizontal, Stufenbild.rand)
        .accessibilityHidden(true)
    }
}

/// Ein Preisschild am Faden: zeigt, was fotografiert oder eingefügt wird, statt ein leeres Kamerabild vorzutäuschen.
struct PriceTag: View {
    enum Inhalt { case preis, adresse }
    let text: String
    let inhalt: Inhalt
    /// Klein oben rechts auf dem Schild.
    var ecke: String? = nil
    /// Das eigene Foto füllt das Schild, solange es gelesen wird; ein Beispiel stünde dann wie ein falsches Ergebnis da.
    var foto: UIImage? = nil

    var body: some View {
        ZStack(alignment: .topLeading) {
            karte.rotationEffect(.degrees(-4), anchor: UnitPoint(x: 156 / 300, y: 100.8 / 190))
            Path { p in
                p.move(to: CGPoint(x: 12, y: 16.8))
                p.addCurve(to: CGPoint(x: 62.4, y: 56.4), control1: CGPoint(x: 40.8, y: 7.2), control2: CGPoint(x: 55.2, y: 31.2))
            }
            .stroke(Palette.ghost, style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
        }
        .frame(width: 300, height: 190)
        .accessibilityHidden(true)
    }

    private var karte: some View {
        let flaeche = RoundedRectangle(cornerRadius: 14.4, style: .continuous), size: CGFloat = inhalt == .preis ? 44.4 : 24
        return ZStack(alignment: .topLeading) {
            flaeche.fill(Palette.sheet).overlay(flaeche.stroke(Palette.line, lineWidth: 1.5))
                .frame(width: 225.6, height: 146.4).offset(x: 40.8, y: 26.4)
            if let foto {
                Image(uiImage: foto).resizable().scaledToFill().frame(width: 225.6, height: 146.4).clipShape(flaeche).offset(x: 40.8, y: 26.4)
            }
            // Auf dem Foto bleibt das Loch ein Loch.
            Circle().fill(Palette.sheet).overlay(Circle().stroke(Palette.ghost, lineWidth: 1.5)).frame(width: 14.4, height: 14.4).offset(x: 57.6, y: 45.6)
            if foto == nil { aufdruck(size) }
        }
        .frame(width: 300, height: 190, alignment: .topLeading)
    }

    private func aufdruck(_ size: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            if let ecke {
                Text(ecke).font(.custom(Typo.face(.regular), fixedSize: 12)).foregroundStyle(Palette.muted).lineLimit(1)
                    .frame(width: 160, alignment: .trailing).offset(x: 92, y: 45)
            }
            Text(text)
                .font(.custom(Typo.face(inhalt == .preis ? .light : .regular), fixedSize: size)).tracking(-0.6)
                .foregroundStyle(Palette.ink).lineLimit(1).truncationMode(.middle)
                // Preis und Adresse stehen auf derselben Grundlinie (0,97 der Schriftgröße unter der Oberkante).
                .frame(width: 200).offset(x: 53.6, y: 115.2 - 0.97 * size)
            Capsule().fill(Palette.mark).frame(width: 151.8, height: 3).offset(x: 77.7, y: 134.1)
        }
        .frame(width: 300, height: 190, alignment: .topLeading)
    }
}
