import SwiftUI

// Die Schnur (Markenzeichen): verschlungen = Frage, gerade = Antwort, Haken = Betrug. Alles gezeichnet, keine Bilddateien.
// Rechnung in `CordTrack` (ohne Oberfläche testbar), Aussehen in `CordInk`. VoiceOver überspringt jede Zeichnung.

/// Farben einer Kordel: Rand, Fläche, Licht und Rille.
struct CordTone {
    let edge: Color
    let body: Color
    let light: Color
    let groove: Color

    static let green = CordTone(
        edge: Look.dynamic(light: 0x0A5C3D, dark: 0x1F7A56), body: Look.dynamic(light: 0x0E7C53, dark: 0x5CCB98),
        light: Look.dynamic(light: 0x3FA47C, dark: 0xA5EBCB), groove: Look.dynamic(light: 0x075033, dark: 0x2C8F68)
    )
    static let red = CordTone(
        edge: Look.dynamic(light: 0x8F1529, dark: 0xB23A4C), body: Look.dynamic(light: 0xC5233B, dark: 0xFF7A8A),
        light: Look.dynamic(light: 0xEE6E80, dark: 0xFFC0C8), groove: Look.dynamic(light: 0x7C1022, dark: 0xC24C5D)
    )
    static let amber = CordTone(
        edge: Look.dynamic(light: 0x744400, dark: 0x9A6A1C), body: Look.dynamic(light: 0xB26D08, dark: 0xF5B94A),
        light: Look.dynamic(light: 0xE3A94C, dark: 0xFFDFA3), groove: Look.dynamic(light: 0x6A3E00, dark: 0xB88224)
    )
    static let gray = CordTone(
        edge: Look.dynamic(light: 0xB9C0CB, dark: 0x24262E), body: Look.dynamic(light: 0xD9DEE6, dark: 0x3A3D47),
        light: Look.dynamic(light: 0xF3F5F8, dark: 0x555966), groove: Look.dynamic(light: 0xA9B1BD, dark: 0x1C1E25)
    )
}

/// Verlauf einer Schnur: glatte Kurve durch wenige Punkte, alle 2 pt ein Messpunkt, dazu die Kreuzungen.
struct CordTrack {
    struct Crossing: Equatable {
        /// Messpunkt des Strangs, der hier oben liegt.
        let over: Int
        /// Halbe Länge des Stücks, das noch einmal gezeichnet wird.
        let reach: Int
    }

    static let step: CGFloat = 2
    let stations: [CGPoint]
    let crossings: [Crossing]

    init(through points: [CGPoint], width: CGFloat) {
        let even = Self.evenly(Self.smooth(points))
        stations = even
        crossings = Self.findCrossings(even, width: width)
    }

    func point(_ index: Int) -> CGPoint { stations[min(max(index, 0), stations.count - 1)] }

    /// Richtung der Schnur an einem Messpunkt (Länge 1).
    func direction(_ index: Int) -> CGPoint {
        let a = point(index - 1)
        let b = point(index + 1)
        let length = max(hypot(b.x - a.x, b.y - a.y), 0.001)
        return CGPoint(x: (b.x - a.x) / length, y: (b.y - a.y) / length)
    }

    func path(from first: Int, to last: Int) -> Path {
        var path = Path()
        let start = max(first, 0)
        let end = min(last, stations.count - 1)
        guard start < end else { return path }
        path.move(to: stations[start])
        for index in (start + 1)...end { path.addLine(to: stations[index]) }
        return path
    }

    /// Catmull-Rom-Kurve (zentripetal): keine Spitzen, geht durch jeden Punkt.
    private static func smooth(_ points: [CGPoint]) -> [CGPoint] {
        guard points.count > 1, let last = points.last else { return points }
        var out: [CGPoint] = []
        for index in 0..<(points.count - 1) {
            let a = points[max(index - 1, 0)]
            let b = points[index]
            let c = points[index + 1]
            let d = points[min(index + 2, points.count - 1)]
            let t1 = knot(a, b)
            let t2 = t1 + knot(b, c)
            let t3 = t2 + knot(c, d)
            let count = max(6, Int(distance(b, c) / 2))
            for part in 0..<count {
                let t = t1 + (t2 - t1) * CGFloat(part) / CGFloat(count)
                let a1 = mix(a, b, 0, t1, t)
                let a2 = mix(b, c, t1, t2, t)
                let a3 = mix(c, d, t2, t3, t)
                let b1 = mix(a1, a2, 0, t2, t)
                let b2 = mix(a2, a3, t1, t3, t)
                out.append(mix(b1, b2, t1, t2, t))
            }
        }
        out.append(last)
        return out
    }

    private static func distance(_ a: CGPoint, _ b: CGPoint) -> CGFloat { hypot(a.x - b.x, a.y - b.y) }
    private static func knot(_ a: CGPoint, _ b: CGPoint) -> CGFloat { max(distance(a, b).squareRoot(), 0.001) }

    private static func mix(_ p: CGPoint, _ q: CGPoint, _ from: CGFloat, _ to: CGFloat, _ t: CGFloat) -> CGPoint {
        let share = (t - from) / (to - from)
        return CGPoint(x: p.x + (q.x - p.x) * share, y: p.y + (q.y - p.y) * share)
    }

    private static func evenly(_ points: [CGPoint]) -> [CGPoint] {
        guard var here = points.first else { return [] }
        var out = [here]
        var rest = step
        for next in points.dropFirst() {
            var length = distance(here, next)
            while length >= rest {
                let share = rest / length
                here = CGPoint(x: here.x + (next.x - here.x) * share, y: here.y + (next.y - here.y) * share)
                out.append(here)
                length = distance(here, next)
                rest = step
            }
            rest -= length
            here = next
        }
        return out
    }

    /// Wo sich die Schnur selbst kreuzt; an jeder Kreuzung liegt abwechselnd der eine und der andere Strang oben.
    private static func findCrossings(_ points: [CGPoint], width: CGFloat) -> [Crossing] {
        let count = points.count
        let gap = max(Int((width * 1.2).rounded(.up)), 2)
        guard count > gap + 2 else { return [] }
        var found: [(first: Int, second: Int, sine: CGFloat)] = []
        for i in 0..<(count - 1) {
            let a = points[i]
            var j = i + gap
            while j < count - 1 {
                let c = points[j]
                let away = max(abs(a.x - c.x), abs(a.y - c.y))
                if away > 5 {
                    // So viele Messpunkte kann es bis zur nächsten Berührung mindestens noch dauern.
                    j += max(1, Int((away - 5) / step))
                    continue
                }
                let b = points[i + 1]
                let d = points[j + 1]
                let turn = (b.x - a.x) * (d.y - c.y) - (b.y - a.y) * (d.x - c.x)
                if turn != 0 {
                    let t = ((c.x - a.x) * (d.y - c.y) - (c.y - a.y) * (d.x - c.x)) / turn
                    let u = ((c.x - a.x) * (b.y - a.y) - (c.y - a.y) * (b.x - a.x)) / turn
                    if t >= 0, t < 1, u >= 0, u < 1 { found.append((i, j, abs(turn) / (step * step))) }
                }
                j += 1
            }
        }
        var visits: [(station: Int, crossing: Int)] = []
        for (index, item) in found.enumerated() {
            visits.append((item.first, index))
            visits.append((item.second, index))
        }
        visits.sort { $0.station < $1.station }
        var over = [Int?](repeating: nil, count: found.count)
        var seen = Set<Int>()
        var isOver = true
        for visit in visits {
            if seen.insert(visit.crossing).inserted {
                if isOver { over[visit.crossing] = visit.station }
            } else if over[visit.crossing] == nil {
                over[visit.crossing] = visit.station
            }
            isOver = over[visit.crossing] != visit.station
        }
        return found.enumerated().map { index, item in
            let wide = Int(((width * 0.95 + 3) / 2 / max(0.45, item.sine)).rounded(.up)) + 1
            return Crossing(over: over[index] ?? item.first, reach: min(wide, Int((width * 1.1).rounded())))
        }
    }
}

/// Zeichnet Schnur, Perle und Haken in einen `Canvas`.
enum CordInk {
    static func draw(_ track: CordTrack, width: CGFloat, tone: CordTone, ground: Color, in context: GraphicsContext) {
        let last = track.stations.count - 1
        guard last > 1 else { return }
        strand(track, 0, last, width: width, tone: tone, in: context)
        for crossing in track.crossings {
            let gap = track.path(from: crossing.over - crossing.reach, to: crossing.over + crossing.reach)
            context.stroke(gap, with: .color(ground), lineWidth: width + max(2, width * 0.3))
            strand(track, crossing.over - crossing.reach - 2, crossing.over + crossing.reach + 2, width: width, tone: tone, in: context)
        }
    }

    private static func strand(_ track: CordTrack, _ first: Int, _ last: Int, width: CGFloat, tone: CordTone, in context: GraphicsContext) {
        let line = track.path(from: first, to: last)
        context.stroke(line, with: .color(tone.edge), lineWidth: width)
        context.stroke(line, with: .color(tone.body), lineWidth: width * 0.86)
        guard width > 4 else { return }
        let period = max(2, Int((width * 0.31).rounded()))
        let lean = max(1, Int((width * 0.17).rounded()))
        var grooves = Path()
        // Rillen immer an denselben Messpunkten, damit sie an den Kreuzungen weiterlaufen.
        var index = (max(first, 0) + period - 1) / period * period
        let end = min(last, track.stations.count - 1)
        while index <= end {
            groove(track, index, lean: lean, width: width, into: &grooves)
            index += period
        }
        twist(grooves, width: width, tone: tone, in: context)
    }

    private static func groove(_ track: CordTrack, _ index: Int, lean: Int, width: CGFloat, into path: inout Path) {
        let z = width * 0.37
        let u = track.point(index - lean)
        let v = track.point(index + lean)
        let c = track.point(index)
        let n1 = track.direction(index - lean)
        let n2 = track.direction(index + lean)
        let n = track.direction(index)
        path.move(to: CGPoint(x: u.x - n1.y * z, y: u.y + n1.x * z))
        path.addCurve(
            to: CGPoint(x: v.x + n2.y * z, y: v.y - n2.x * z),
            control1: CGPoint(x: c.x - n.y * z * 0.6, y: c.y + n.x * z * 0.6),
            control2: CGPoint(x: c.x + n.y * z * 0.6, y: c.y - n.x * z * 0.6)
        )
    }

    private static func twist(_ grooves: Path, width: CGFloat, tone: CordTone, in context: GraphicsContext) {
        context.stroke(grooves, with: .color(tone.groove.opacity(0.75)), style: StrokeStyle(lineWidth: max(0.8, width * 0.1), lineCap: .round))
        let shifted = grooves.applying(CGAffineTransform(translationX: -width * 0.09, y: -width * 0.07))
        context.stroke(shifted, with: .color(tone.light.opacity(0.8)), style: StrokeStyle(lineWidth: max(0.6, width * 0.09), lineCap: .round))
    }

    /// Gerades Stück von oben nach unten. `phase` verschiebt das Muster, damit Zeilen ohne Naht aneinanderstoßen.
    static func vertical(x: CGFloat, from top: CGFloat, to bottom: CGFloat, width: CGFloat, tone: CordTone, phase: CGFloat = 0, in context: GraphicsContext) {
        guard bottom > top else { return }
        context.fill(Path(CGRect(x: x - width / 2, y: top, width: width, height: bottom - top)), with: .color(tone.edge))
        context.fill(Path(CGRect(x: x - width * 0.43, y: top, width: width * 0.86, height: bottom - top)), with: .color(tone.body))
        let period = width * 0.62
        let z = width * 0.37
        let lean = width * 0.34
        var grooves = Path()
        var y = top - phase.truncatingRemainder(dividingBy: period) - period
        while y < bottom + period {
            grooves.move(to: CGPoint(x: x - z, y: y - lean))
            grooves.addCurve(
                to: CGPoint(x: x + z, y: y + lean),
                control1: CGPoint(x: x - z * 0.6, y: y), control2: CGPoint(x: x + z * 0.6, y: y)
            )
            y += period
        }
        var inside = context
        inside.clip(to: Path(CGRect(x: x - width / 2, y: top, width: width, height: bottom - top)))
        twist(grooves, width: width, tone: tone, in: inside)
    }

    /// Umwickeltes Ende: beginnt bei `point` und zeigt in Richtung `angle`.
    static func wrap(at point: CGPoint, angle: Angle, width: CGFloat, tone: CordTone, in context: GraphicsContext) {
        var local = context
        local.translateBy(x: point.x, y: point.y)
        local.rotate(by: angle)
        let box = CGRect(x: -width * 0.1, y: -width * 0.56, width: width * 0.95, height: width * 1.12)
        local.fill(Path(roundedRect: box, cornerRadius: width * 0.2), with: .color(tone.edge))
        for index in 0..<3 {
            var thread = Path()
            let x = width * (0.16 + CGFloat(index) * 0.24)
            thread.move(to: CGPoint(x: x, y: -width * 0.46))
            thread.addLine(to: CGPoint(x: x, y: width * 0.46))
            local.stroke(thread, with: .color(tone.light.opacity(0.7)), lineWidth: max(0.6, width * 0.07))
        }
    }

    static func bead(at center: CGPoint, radius: CGFloat, fill: BeadFill, in context: GraphicsContext) {
        let box = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
        context.fill(Path(ellipseIn: box), with: .radialGradient(
            fill.gradient, center: CGPoint(x: center.x - radius * 0.28, y: center.y - radius * 0.4), startRadius: 0, endRadius: radius * 1.6
        ))
    }

    /// Angelhaken mit Widerhaken; `eye` ist die Mitte der Öse. Gesamthöhe 134 × `scale`, Breite 84 × `scale`.
    static func hook(eye: CGPoint, scale: CGFloat, tone: CordTone, halo: Color? = nil, in context: GraphicsContext) {
        var local = context
        local.translateBy(x: eye.x, y: eye.y)
        local.scaleBy(x: scale, y: scale)
        let shaft = hookShaft
        let ring = Path(ellipseIn: CGRect(x: -8, y: -8, width: 16, height: 16))
        if let halo {
            local.stroke(shaft, with: .color(halo), style: StrokeStyle(lineWidth: 28, lineCap: .round))
        }
        local.stroke(ring, with: .color(tone.edge), lineWidth: 6.5)
        local.stroke(shaft, with: .color(tone.edge), lineWidth: 12)
        local.fill(hookBarb(inset: 0), with: .color(tone.edge))
        local.stroke(ring, with: .color(tone.body), lineWidth: 4.2)
        local.stroke(shaft, with: .color(tone.body), lineWidth: 9.6)
        local.fill(hookBarb(inset: 1), with: .color(tone.body))
    }

    private static var hookShaft: Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: 9))
        path.addLine(to: CGPoint(x: 0, y: 92))
        path.addCurve(to: CGPoint(x: 70, y: 92), control1: CGPoint(x: 0, y: 140), control2: CGPoint(x: 70, y: 140))
        path.addLine(to: CGPoint(x: 70, y: 76))
        return path
    }

    private static func hookBarb(inset: CGFloat) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 76 - 1.2 * inset, y: 78))
        path.addLine(to: CGPoint(x: 76 - 1.2 * inset, y: 70))
        path.addCurve(to: CGPoint(x: 69 + 0.2 * inset, y: 32 + 5 * inset), control1: CGPoint(x: 76 - 1.2 * inset, y: 55), control2: CGPoint(x: 73 - 0.7 * inset, y: 43 + 3.5 * inset))
        path.addCurve(to: CGPoint(x: 47 + 3.5 * inset, y: 75 - 2.2 * inset), control1: CGPoint(x: 64 + 0.6 * inset, y: 50 + 2 * inset), control2: CGPoint(x: 56 + 2 * inset, y: 64 - inset))
        path.addCurve(to: CGPoint(x: 64 + 1.2 * inset, y: 69.5 - 2.5 * inset), control1: CGPoint(x: 54 + 2.5 * inset, y: 74.5 - 2.5 * inset), control2: CGPoint(x: 60 + 1.5 * inset, y: 72.5 - 2.5 * inset))
        path.addLine(to: CGPoint(x: 64 + 1.2 * inset, y: 78))
        path.closeSubpath()
        return path
    }
}

/// Perle: eine Perle ist eine Frage. Matt, ohne Glanzpunkt; der Sprech-Knopf ist die größte.
enum BeadFill {
    case green, amber, light

    var gradient: Gradient {
        switch self {
        case .green: return Gradient(stops: [.init(color: Look.accentLight, location: 0), .init(color: Look.accent, location: 0.45), .init(color: Look.accentDeep, location: 1)])
        case .amber: return Gradient(colors: [Look.dynamic(light: 0xC98326, dark: 0xF8C769), Look.dynamic(light: 0x9A5B00, dark: 0xE0A436)])
        case .light: return Gradient(colors: [Look.dynamic(light: 0xEDF0F4, dark: 0x6A6E7B), Look.dynamic(light: 0xC6CDD7, dark: 0x4A4D58)])
        }
    }
}

/// Runde grüne Fläche für die großen Knöpfe (Sprechen, Fertig, Vorlesen).
struct BeadBackground: View {
    var body: some View {
        GeometryReader { proxy in
            Circle().fill(RadialGradient(
                gradient: BeadFill.green.gradient, center: UnitPoint(x: 0.36, y: 0.3), startRadius: 0, endRadius: proxy.size.width * 0.8
            ))
        }
    }
}

// MARK: Fertige Zeichnungen

/// Freie Schnur durch Punkte (Koordinaten der eigenen Fläche).
struct Cord: View {
    let points: [CGPoint]
    let width: CGFloat
    var tone: CordTone = .green
    var ground: Color = Look.paper
    var endBead: CGFloat = 0

    var body: some View {
        Canvas { context, _ in
            CordInk.draw(CordTrack(through: points, width: width), width: width, tone: tone, ground: ground, in: context)
            if endBead > 0, let last = points.last { CordInk.bead(at: last, radius: endBead, fill: .green, in: context) }
        }
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }
}

/// Der Knoten des Einstiegs. `pull` von 0 (verschlungen) bis 1 (gerade gezogen). Entwurfsmaß 393 × 500, oben 80 pt Überstand.
struct KnotCord: View, Animatable {
    var pull: Double = 0
    var scale: CGFloat = 1
    var tone: CordTone = .green
    /// Bis zu welcher Höhe (Entwurfsmaß) gezeichnet wird.
    var depth: CGFloat = 476
    var endBead: CGFloat = 25
    /// Die Schnur kommt hinter Kameraaussparung oder Dynamic Island hervor, statt über die Mobilfunkanzeige zu laufen. Ohne Aussparung
    /// steht dort die Uhr; dann kommt sie rechts daneben ins Bild.
    var entersCentered = true

    var animatableData: Double {
        get { pull }
        set { pull = newValue }
    }

    static let overhang: CGFloat = 80
    private static let shape: [(CGFloat, CGFloat)] = [
        (272, -80), (270, 54), (250, 108), (204, 178), (150, 246), (112, 232), (122, 186), (186, 176), (262, 206), (286, 258), (246, 292),
        (186, 258), (142, 190), (150, 122), (206, 100), (262, 142), (256, 208), (212, 268), (197, 330)
    ]

    private var points: [CGPoint] {
        let entry: [(CGFloat, CGFloat)] = entersCentered ? [(204, -80), (228, 40), (234, 110)] : Array(Self.shape.prefix(3))
        let all: [(CGFloat, CGFloat)] = entry + Array(Self.shape.dropFirst(3)) + [(196, 330 + (depth - 330) * 0.45), (196, depth)]
        return all.enumerated().map { index, item in
            // Gerade gezogen liegen alle Punkte auf einer Linie, gleichmäßig verteilt.
            let share = CGFloat(index) / CGFloat(all.count - 1)
            let straightY = -Self.overhang + (depth + Self.overhang) * share
            let p = CGFloat(pull)
            let x = item.0 + (196 - item.0) * p
            let y = item.1 + (straightY - item.1) * p
            return CGPoint(x: x * scale, y: (y + Self.overhang) * scale)
        }
    }

    var body: some View {
        Cord(points: points, width: 17 * scale, tone: tone, endBead: endBead * scale)
            .frame(width: 393 * scale, height: (depth + Self.overhang + endBead + 1) * scale)
    }
}

/// Das große Fragezeichen: Bogen, Schlinge, darunter die Perle (Sprech-Knopf).
struct QuestionCord: View {
    let scale: CGFloat
    var width: CGFloat { max(9, 19 * min(1, 0.45 + scale * 0.55)) }

    private static let shape: [(CGFloat, CGFloat)] = [
        (-86, 98), (-90, 62), (-62, 18), (-6, -2), (56, 16), (88, 64), (78, 114), (36, 152), (-10, 184), (-34, 216), (-30, 250), (0, 270),
        (30, 252), (34, 218), (14, 191), (-13, 181)
    ]

    var size: CGSize { CGSize(width: 184 * scale + width * 2, height: 272 * scale + width + 2) }

    private var points: [CGPoint] {
        Self.shape.map { CGPoint(x: size.width / 2 + $0.0 * scale, y: ($0.1 + 2) * scale + width / 2 + 1) }
    }

    var body: some View {
        let points = self.points
        let width = self.width
        Canvas { context, _ in
            CordInk.draw(CordTrack(through: points, width: width), width: width, tone: .green, ground: Look.paper, in: context)
            CordInk.wrap(at: points[0], angle: .degrees(92), width: width, tone: .green, in: context)
        }
        .frame(width: size.width, height: size.height)
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }
}

/// Beim Zuhören: Jedes gehörte Wort legt eine Schlinge in die Schnur, lange Wörter eine hohe. Ohne Worte ist sie gerade.
struct ListeningCord: View {
    let words: [String]
    static let maxLoops = 8

    nonisolated static func heights(_ words: [String]) -> [CGFloat] {
        words.suffix(maxLoops).map { word in 26 + 8 * CGFloat(min(max(word.count, 1), 10) - 1) }
    }

    var body: some View {
        let heights = Self.heights(words)
        Canvas { context, size in
            let points = Self.points(heights: heights, in: size)
            CordInk.draw(CordTrack(through: points, width: 10), width: 10, tone: .green, ground: Look.paper, in: context)
        }
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }

    nonisolated static func points(heights: [CGFloat], in size: CGSize) -> [CGPoint] {
        let base = size.height - 8
        var points = [CGPoint(x: -16, y: base), CGPoint(x: 18, y: base)]
        guard !heights.isEmpty else { return points + [CGPoint(x: size.width - 18, y: base), CGPoint(x: size.width + 16, y: base)] }
        let advance = (size.width - 90) / CGFloat(max(heights.count, maxLoops))
        let start = (size.width - advance * CGFloat(heights.count)) / 2
        let tallest = max(20, (size.height - 24) / 1.35)
        for index in 0...(heights.count * 12) {
            let t = CGFloat(index) / 12
            let loop = min(Int(t), heights.count - 1)
            let u = t - CGFloat(loop)
            let next = heights[min(loop + 1, heights.count - 1)]
            let height = min(tallest, heights[loop] + (next - heights[loop]) * u * u * (3 - 2 * u))
            let turn = 2 * CGFloat.pi * t
            points.append(CGPoint(
                x: start + t * advance + 17 * sin(turn) * (height / 50).squareRoot(),
                y: base - height * 1.35 * (1 - cos(turn)) / 2
            ))
        }
        return points + [CGPoint(x: size.width - 18, y: base), CGPoint(x: size.width + 16, y: base)]
    }
}

/// Während die Antwort entsteht: Eine Schlinge läuft die Schnur entlang.
struct WaitingCord: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 24, paused: reduceMotion)) { timeline in
            let seconds = timeline.date.timeIntervalSinceReferenceDate
            let share = reduceMotion ? 0.5 : seconds.truncatingRemainder(dividingBy: 2.4) / 2.4
            Canvas { context, size in
                let points = Self.points(share: share, in: size)
                CordInk.draw(CordTrack(through: points, width: 10), width: 10, tone: .green, ground: Look.paper, in: context)
            }
        }
        .frame(height: 74)
        .accessibilityHidden(true)
    }

    nonisolated static func points(share: CGFloat, in size: CGSize) -> [CGPoint] {
        let base = size.height - 8
        let middle = 40 + (size.width - 80) * share
        var points = [CGPoint(x: -16, y: base), CGPoint(x: (middle - 36) / 2 - 8, y: base)]
        for index in 0...12 {
            let turn = 2 * CGFloat.pi * CGFloat(index) / 12
            points.append(CGPoint(x: middle - 16 + 32 * CGFloat(index) / 12 + 16 * sin(turn), y: base - 26 * (1 - cos(turn))))
        }
        return points + [CGPoint(x: (middle + 36 + size.width) / 2 + 8, y: base), CGPoint(x: size.width + 16, y: base)]
    }
}

/// Haken an der Schnur neben der Überschrift von „Betrug?“. Die Schnur kommt wie im Einstieg hinter Kameraaussparung oder Dynamic Island
/// hervor, statt durch die Statusleiste zu laufen. Ohne Aussparung hängt sie gerade rechts neben der Uhr.
struct HookOnCord: View {
    let entersCentered: Bool
    /// Länge über der Oberkante, damit beim Ziehen nach unten kein Ende zu sehen ist.
    private static let reach: CGFloat = 494
    private static let height: CGFloat = 184
    private static let scale: CGFloat = 0.85

    /// Freier Rand rechts neben der Überschrift; `width` ist die Breite des Inhalts.
    static func textMargin(width: CGFloat, entersCentered: Bool) -> CGFloat {
        entersCentered ? max(118, width / 2 - 52) : 118
    }

    static func points(width: CGFloat, entersCentered: Bool) -> [CGPoint] {
        let end = reach + 70
        guard entersCentered else {
            let x = width - 103
            return [CGPoint(x: x, y: 0), CGPoint(x: x, y: end)]
        }
        // So weit innen, dass auch die runden Ecken der Dynamic Island die Schnur verdecken.
        let start = width / 2 + 38
        let eye = start + 36
        return [
            CGPoint(x: start, y: 0), CGPoint(x: start, y: reach - 40), CGPoint(x: start, y: reach - 20),
            CGPoint(x: start + 14, y: reach), CGPoint(x: eye - 7, y: reach + 26),
            CGPoint(x: eye, y: reach + 52), CGPoint(x: eye, y: end)
        ]
    }

    var body: some View {
        Canvas { context, size in
            let points = Self.points(width: size.width, entersCentered: entersCentered)
            let track = CordTrack(through: points, width: 8)
            CordInk.draw(track, width: 8, tone: .red, ground: Look.paper, in: context)
            let end = points[points.count - 1]
            CordInk.hook(eye: CGPoint(x: end.x, y: end.y + 6), scale: Self.scale, tone: .red, in: context)
        }
        .frame(height: Self.reach + Self.height + 20)
        .offset(y: -Self.reach)
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }
}

/// Perle an der Schnur vor einer Antwort zum Antippen.
struct CordBead: View {
    var body: some View {
        Canvas { context, size in
            CordInk.bead(at: CGPoint(x: CordColumn.center, y: size.height / 2), radius: 12, fill: .green, in: context)
        }
        .frame(width: CordColumn.center * 2, height: 26)
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }
}

/// Der Haken allein. Die Öse sitzt bei x = 12 × `scale`.
struct HookPicture: View {
    var scale: CGFloat = 1
    var tone: CordTone = .red

    var body: some View {
        Canvas { context, _ in
            CordInk.hook(eye: CGPoint(x: 12 * scale, y: 12 * scale), scale: scale, tone: tone, in: context)
        }
        .frame(width: 90 * scale, height: 148 * scale)
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }
}

/// Die geprüfte Nachricht. Vorsicht: Sie hängt am Haken. Unklar: Darüber ein Knoten in Bernstein. Wohl harmlos: Die Schnur läuft vorbei.
struct HookedCard: View {
    let verdict: ScamVerdict
    let caption: String
    let message: String
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showsAll = false
    @State private var isPulled = false

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var scale: CGFloat { isLarge ? 0.8 : 1 }
    private var isHooked: Bool { verdict == .caution }
    private var isHarmless: Bool { verdict == .likelyHarmless }
    /// Das Loch liegt 24 pt unter der Oberkante, der Haken braucht darüber seine Höhe.
    static func hookRoom(scale: CGFloat) -> CGFloat { 128 * scale - 24 + 6 }

    var body: some View {
        card
            .padding(.top, isHooked ? Self.hookRoom(scale: scale) : (isHarmless ? 62 : 122))
            .padding(.trailing, isHarmless ? 40 : 0)
            .overlay(alignment: .top) { if !isHooked && !isHarmless { knot } }
            .overlay(alignment: .trailing) { if isHarmless { passingCord } }
            .offset(y: isHooked && !isPulled ? 12 : 0)
            .onAppear {
                guard !isPulled else { return }
                if reduceMotion || ScreenshotSupport.isShot { isPulled = true } else {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) { isPulled = true }
                }
            }
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(caption).smallText().foregroundStyle(Look.mute)
            if !message.isEmpty {
                Text(verbatim: message)
                    .font(.system(.subheadline))
                    .foregroundStyle(Look.ink)
                    .lineLimit(showsAll ? nil : 2)
                if message.count > 70 {
                    Button(showsAll ? T("note.message.less") : T("note.message.all")) { showsAll.toggle() }
                        .font(Look.linkFont)
                        .foregroundStyle(Look.accentText)
                        .frame(minHeight: 44)
                }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 20)
        .padding(.top, isHooked ? 44 : 14)
        .padding(.bottom, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Look.card)
                .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(Look.rule, lineWidth: Look.border))
        }
        .background { if isHooked { hook(inFront: false) } }
        .overlay { if isHooked { hook(inFront: true) } }
    }

    /// Hinter der Karte der ganze Haken, davor nur der Teil bis zum Loch.
    private func hook(inFront: Bool) -> some View {
        let reach: CGFloat = 520
        let scale = self.scale
        return GeometryReader { proxy in
            Canvas { context, _ in
                let hole = CGPoint(x: proxy.size.width * 0.55, y: reach + 24)
                let eye = CGPoint(x: hole.x - 35 * scale, y: hole.y - 128 * scale)
                var local = context
                if inFront {
                    local.fill(
                        Path(ellipseIn: CGRect(x: hole.x - 10, y: hole.y - 10.5, width: 26, height: 21)),
                        with: .color(Look.dynamic(light: 0x5B6370, dark: 0x000000))
                    )
                    local.clip(to: Path(CGRect(x: 0, y: 0, width: hole.x + 2, height: reach + 60)))
                }
                CordInk.vertical(x: eye.x, from: 0, to: eye.y - 7 * scale, width: 9, tone: .red, in: local)
                CordInk.hook(eye: eye, scale: scale, tone: .red, in: local)
            }
            .frame(width: proxy.size.width, height: reach + 60)
            .offset(y: -reach)
        }
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }

    /// Der Knoten aus dem Einstieg in Bernstein: noch nicht entwirrt.
    private var knot: some View {
        KnotCord(scale: 0.42, tone: .amber, depth: 330, endBead: 0)
            .offset(x: 40, y: -50)
            .accessibilityHidden(true)
    }

    private var passingCord: some View {
        Canvas { context, size in
            CordInk.vertical(x: size.width / 2, from: 9, to: size.height - 9, width: 9, tone: .green, in: context)
            CordInk.wrap(at: CGPoint(x: size.width / 2, y: 10), angle: .degrees(-90), width: 9, tone: .green, in: context)
            CordInk.wrap(at: CGPoint(x: size.width / 2, y: size.height - 10), angle: .degrees(90), width: 9, tone: .green, in: context)
        }
        .frame(width: 20)
        // Beginnt neben „Zurück“: Weiter oben liefe die Schnur durch die Batterieanzeige.
        .padding(.top, 4)
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }
}

/// Senkrechte Schnur hinter einer Zeile. Alle Zeilen einer Liste messen im selben Raum (`CordColumn.space`), dadurch läuft das Muster durch.
struct CordColumn: View {
    static let space = "cord"
    /// Mitte der Schnur vom linken Rand des Inhalts aus.
    static let center: CGFloat = 22
    var tone: CordTone = .green
    var startsHere = false
    var endsHere = false

    var body: some View {
        GeometryReader { proxy in
            let phase = proxy.frame(in: .named(Self.space)).minY
            Canvas { context, size in
                let x = Self.center
                let top: CGFloat = startsHere ? 8 : 0
                let bottom = endsHere ? max(top, size.height - 9) : size.height
                CordInk.vertical(x: x, from: top, to: bottom, width: 9, tone: tone, phase: max(phase + top, 0), in: context)
                if startsHere { CordInk.wrap(at: CGPoint(x: x, y: top + 1), angle: .degrees(-90), width: 9, tone: tone, in: context) }
                if endsHere { CordInk.wrap(at: CGPoint(x: x, y: bottom - 1), angle: .degrees(90), width: 9, tone: tone, in: context) }
            }
        }
        .frame(width: 44)
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }
}

/// Zeichen an der Schnur vor einer Zeile: Perle für eine Frage, Haken für „Vorsicht“, bernsteinfarbene Perle für „Unklar“.
struct CordMark: View {
    let zettel: Zettel
    private var isHook: Bool { zettel.mode == .scam && zettel.note.verdict == .caution }

    var body: some View {
        Canvas { context, _ in
            if isHook {
                CordInk.hook(eye: CGPoint(x: CordColumn.center, y: 7), scale: 0.38, tone: .red, halo: Look.paper, in: context)
            } else {
                CordInk.bead(at: CGPoint(x: CordColumn.center, y: 16), radius: 12, fill: fill, in: context)
            }
        }
        .frame(width: 56, height: 62)
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }

    private var fill: BeadFill {
        guard zettel.mode == .scam else { return .green }
        switch zettel.note.verdict {
        case .likelyHarmless: return .green
        case .caution, .unclear, .none: return .amber
        }
    }
}

/// Schriftregler: Die Schnur wird nach rechts dicker, die Perle sitzt über der gewählten Stufe.
struct SizeCord: View {
    let index: Int
    let count: Int

    var body: some View {
        Canvas { context, size in
            let middle = size.height / 2
            let bead = size.width * (CGFloat(index) + 0.5) / CGFloat(count)
            Self.part(from: 0, to: bead, middle: middle, total: size.width, tone: .green, in: context)
            Self.part(from: bead, to: size.width, middle: middle, total: size.width, tone: .gray, in: context)
            CordInk.bead(at: CGPoint(x: bead, y: middle), radius: 15, fill: .green, in: context)
        }
        .frame(height: 34)
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }

    private static func part(from start: CGFloat, to end: CGFloat, middle: CGFloat, total: CGFloat, tone: CordTone, in context: GraphicsContext) {
        func thickness(_ x: CGFloat) -> CGFloat { 5 + 21 * x / max(total, 1) }
        func wedge(_ share: CGFloat) -> Path {
            var path = Path()
            path.move(to: CGPoint(x: start, y: middle - thickness(start) * share))
            path.addLine(to: CGPoint(x: end, y: middle - thickness(end) * share))
            path.addLine(to: CGPoint(x: end, y: middle + thickness(end) * share))
            path.addLine(to: CGPoint(x: start, y: middle + thickness(start) * share))
            path.closeSubpath()
            return path
        }
        context.fill(wedge(0.5), with: .color(tone.edge))
        context.fill(wedge(0.43), with: .color(tone.body))
        var x = start + thickness(start) * 0.3
        while x < end - thickness(end) * 0.15 {
            let w = thickness(x)
            let half = w * 0.37
            let lean = w * 0.2
            var groove = Path()
            groove.move(to: CGPoint(x: x - lean, y: middle + half))
            groove.addCurve(
                to: CGPoint(x: x + lean, y: middle - half),
                control1: CGPoint(x: x, y: middle + half * 0.5), control2: CGPoint(x: x, y: middle - half * 0.5)
            )
            context.stroke(groove, with: .color(tone.groove.opacity(0.75)), lineWidth: w * 0.1)
            context.stroke(groove.applying(CGAffineTransform(translationX: -w * 0.09, y: 0)), with: .color(tone.light.opacity(0.85)), lineWidth: w * 0.09)
            x += w * 0.62
        }
    }
}

/// Bezahlseite: jede Perle eine Frage am Tag, die ersten hellen gibt es ohne Abo.
struct BeadString: View {
    let total: Int
    let free: Int
    private static let perRow = 10
    private var rows: Int { max(1, (total + Self.perRow - 1) / Self.perRow) }

    var body: some View {
        let rows = self.rows
        let total = self.total
        let free = self.free
        Canvas { context, size in
            let unit = size.width / 393
            let gap = 33 * unit
            let first = 47.5 * unit
            var points = [CGPoint(x: -14, y: 14)]
            var beads: [CGPoint] = []
            for row in 0..<rows {
                let y = 14 + CGFloat(row) * 39
                for index in 0..<Self.perRow where beads.count < total {
                    let column = row % 2 == 0 ? index : Self.perRow - 1 - index
                    beads.append(CGPoint(x: first + CGFloat(column) * gap, y: y))
                    if let bead = beads.last { points.append(bead) }
                }
                let isLast = row == rows - 1
                let goesRight = row % 2 == 0
                if isLast {
                    points.append(CGPoint(x: goesRight ? size.width + 14 : -14, y: y))
                } else {
                    let near = goesRight ? 356 * unit : 37 * unit
                    let far = goesRight ? 372 * unit : 21 * unit
                    points.append(contentsOf: [CGPoint(x: near, y: y), CGPoint(x: far, y: y + 10), CGPoint(x: far, y: y + 29)])
                }
            }
            CordInk.draw(CordTrack(through: points, width: 6), width: 6, tone: .green, ground: Look.paper, in: context)
            for (index, bead) in beads.enumerated() {
                CordInk.bead(at: bead, radius: 13 * min(unit, 1.15), fill: index < free ? .light : .green, in: context)
            }
        }
        .frame(height: 28 + CGFloat(rows - 1) * 39)
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }
}

/// Zeichen der drei Reiter, passend zur Schnur gezeichnet: Fragezeichen, Haken, Schnur mit Perlen.
struct TabGlyph: Shape {
    let tab: MainTab

    func path(in rect: CGRect) -> Path {
        var path = Path()
        switch tab {
        case .ask:
            path.move(to: CGPoint(x: 6.5, y: 8.5))
            path.addArc(center: CGPoint(x: 12, y: 8.5), radius: 5.5, startAngle: .degrees(180), endAngle: .degrees(416.9), clockwise: false)
            path.addCurve(to: CGPoint(x: 12, y: 17.1), control1: CGPoint(x: 13, y: 14.5), control2: CGPoint(x: 12, y: 15.4))
            path.addEllipse(in: CGRect(x: 11.2, y: 20.2, width: 1.6, height: 1.6))
        case .scam:
            path.addEllipse(in: CGRect(x: 6.3, y: 1.8, width: 3.4, height: 3.4))
            path.move(to: CGPoint(x: 8, y: 5.2))
            path.addLine(to: CGPoint(x: 8, y: 16))
            path.addArc(center: CGPoint(x: 12.7, y: 16), radius: 4.7, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: true)
            path.addLine(to: CGPoint(x: 17.4, y: 10.5))
            path.addLine(to: CGPoint(x: 14.4, y: 13.8))
        case .notes:
            path.move(to: CGPoint(x: 5, y: 2))
            path.addLine(to: CGPoint(x: 5, y: 22))
            for (y, end) in [(6.0, 21.0), (12.0, 21.0), (18.0, 18.0)] {
                path.addEllipse(in: CGRect(x: 3.8, y: y - 1.2, width: 2.4, height: 2.4))
                path.move(to: CGPoint(x: 11.5, y: y))
                path.addLine(to: CGPoint(x: end, y: y))
            }
        }
        let unit = min(rect.width, rect.height) / 24
        return path.applying(CGAffineTransform(scaleX: unit, y: unit).concatenating(CGAffineTransform(translationX: rect.minX, y: rect.minY)))
    }
}
