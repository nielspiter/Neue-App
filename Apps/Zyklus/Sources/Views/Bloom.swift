import SwiftUI

// Die Zeichen von Calendula, überall gleich: volle Blüte oder Fläche in Koralle = eingetragene Periode, Umriss = möglich,
// hellblaue Fläche mit runden Enden = fruchtbar (geschätzt), Blatt = eigener Eintrag, Punkt in Tinte = heute.

/// Formen als Pfade, damit Canvas und Ansichten dieselben benutzen.
enum BloomShape {
    /// Zahl der Blütenblätter nach Größe.
    static func count(_ radius: CGFloat) -> Int { radius < 15 ? 8 : radius < 30 ? 12 : 16 }

    /// Strichstärke einer Umrissblüte.
    static func stroke(_ radius: CGFloat) -> CGFloat { max(1.2, min(2, radius / 18)) }

    /// Ein Blütenblatt nach rechts: innen schmal und rund, außen breit und rund.
    static func petal(from inner: CGFloat, to outer: CGFloat, width: CGFloat) -> Path {
        let half = width / 2, narrow = half * 0.42, end = outer - half
        var p = Path()
        p.move(to: CGPoint(x: inner, y: -narrow))
        p.addLine(to: CGPoint(x: end, y: -half))
        p.addArc(center: CGPoint(x: end, y: 0), radius: half, startAngle: .degrees(-90), endAngle: .degrees(90), clockwise: false)
        p.addLine(to: CGPoint(x: inner, y: narrow))
        p.addArc(center: CGPoint(x: inner, y: 0), radius: narrow, startAngle: .degrees(90), endAngle: .degrees(270), clockwise: false)
        p.closeSubpath()
        return p
    }

    /// Blütenblatt Nummer `index`, oben beginnend und im Uhrzeigersinn, um den Nullpunkt.
    /// `seed` gibt jeder Blüte ihre eigene, feste Form: etwas gedreht, die Blätter leicht verschieden lang.
    static func petal(_ index: Int, of count: Int, radius: CGFloat, outline: Bool, seed: Int? = nil) -> Path {
        let share: CGFloat = radius < 15 ? 0.34 : 0.38
        let line = outline ? stroke(radius) : 0
        let room: CGFloat = 2 * CGFloat.pi * radius * 0.86 / CGFloat(count)
        let width: CGFloat = room * (outline ? 0.98 : 0.84)
        let reach: CGFloat = seed.map { 1 - 0.09 * vary($0, index) } ?? 1
        let shape = petal(from: radius * share + line / 2, to: radius * reach - line / 2, width: max(0.5, width * reach - line))
        var turn: CGFloat = CGFloat(index) / CGFloat(count) * 2 * CGFloat.pi - CGFloat.pi / 2
        if let seed {
            let step: CGFloat = 2 * CGFloat.pi / CGFloat(count)
            turn += (vary(seed, -1) - 0.5) * step + (vary(seed, index + 100) - 0.5) * 0.045
        }
        return shape.applying(CGAffineTransform(rotationAngle: turn))
    }

    /// Fester Wert von 0 bis 1 je Blüte und Blatt; dieselben Zahlen ergeben immer denselben Wert.
    static func vary(_ seed: Int, _ index: Int) -> CGFloat {
        let wave = sin(Double(seed % 9973) * 12.9898 + Double(index) * 78.233) * 43758.5453
        return CGFloat(wave - wave.rounded(.down))
    }

    /// Ein Zyklus hat überall dieselbe Blüte: Der Wert hängt nur an seinem ersten Tag.
    static func seed(_ start: Date) -> Int { CycleMath.days(from: Date(timeIntervalSinceReferenceDate: 0), to: start) }

    /// Blatt mit der Spitze am Nullpunkt, `length` lang nach rechts.
    static func leaf(_ length: CGFloat) -> Path {
        var p = Path()
        p.move(to: .zero)
        p.addQuadCurve(to: CGPoint(x: length, y: 0), control: CGPoint(x: length * 0.45, y: -length * 0.36))
        p.addQuadCurve(to: .zero, control: CGPoint(x: length * 0.45, y: length * 0.36))
        p.closeSubpath()
        return p
    }

    static func circle(_ center: CGPoint, _ radius: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
    }
}

extension GraphicsContext {
    /// `heart`: Punkt in der Mitte. Ohne Angabe nach der Größe; wo Blüten verschiedener Stärke zusammenstehen, haben ihn alle.
    func bloom(_ center: CGPoint, _ radius: CGFloat, color: Color = Palette.coral, outline: Bool = false, count: Int? = nil,
               seed: Int? = nil, heart: Bool? = nil) {
        let count = count ?? BloomShape.count(radius)
        let move = CGAffineTransform(translationX: center.x, y: center.y)
        for index in 0..<count {
            let petal = BloomShape.petal(index, of: count, radius: radius, outline: outline, seed: seed).applying(move)
            if outline {
                stroke(petal, with: .color(color), style: StrokeStyle(lineWidth: BloomShape.stroke(radius), lineJoin: .round))
            } else {
                fill(petal, with: .color(color))
            }
        }
        if heart ?? (radius >= 15) { dot(center, radius * 0.17, color: color) }
    }

    func dot(_ center: CGPoint, _ radius: CGFloat, color: Color, ring: CGFloat = 0) {
        if ring > 0 { fill(BloomShape.circle(center, radius + ring / 2), with: .color(Palette.bg)) }
        fill(BloomShape.circle(center, ring > 0 ? radius - ring / 2 : radius), with: .color(color))
    }

    /// Blatt mit der Spitze bei `point`, `degrees` gedreht (negativ = nach oben).
    func leaf(_ point: CGPoint, degrees: CGFloat, length: CGFloat, color: Color = Palette.ink) {
        let turn = CGAffineTransform(rotationAngle: degrees * .pi / 180)
            .concatenating(CGAffineTransform(translationX: point.x, y: point.y))
        fill(BloomShape.leaf(length).applying(turn), with: .color(color))
    }

    /// Fruchtbare Tage an der Pflanze: dieselbe hellblaue Fläche wie im Kalender, hier senkrecht.
    func fertileBand(x: CGFloat, from top: CGFloat, to bottom: CGFloat, width: CGFloat) {
        let rect = CGRect(x: x - width / 2, y: top, width: width, height: max(1, bottom - top))
        fill(Path(roundedRect: rect, cornerRadius: min(width, rect.height) / 2), with: .color(Palette.fertileBand))
    }

    func stem(_ path: Path, width: CGFloat, color: Color) {
        stroke(path, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: .round))
    }

    func stem(from a: CGPoint, to b: CGPoint, width: CGFloat = 5, color: Color = Palette.stem) {
        var p = Path()
        p.move(to: a)
        p.addLine(to: b)
        stem(p, width: width, color: color)
    }
}

extension Flow {
    /// Radius der Blüte im Kalender und an der Pflanze.
    var bloomRadius: CGFloat {
        switch self {
        case .spotting: return 5
        case .light: return 7
        case .medium: return 10
        case .heavy: return 13
        }
    }

    /// Eingetragen, aber ohne Stärke.
    static let unknownRadius: CGFloat = 8

    /// Zahl der Blütenblätter, in jeder Größe gleich: Eine Stärke sieht überall gleich aus.
    var petals: Int {
        switch self {
        case .spotting: return 6
        case .light: return 8
        case .medium: return 10
        case .heavy: return 12
        }
    }

    /// Radius der Blüte auf den Kacheln.
    var tileRadius: CGFloat {
        switch self {
        case .spotting: return 8
        case .light: return 14
        case .medium: return 20
        case .heavy: return 27
        }
    }
}

/// Eine einzelne Blüte als Ansicht. Für VoiceOver verborgen, der Text daneben sagt es.
struct BloomView: View {
    var radius: CGFloat
    var color: Color = Palette.coral
    var outline = false
    var count: Int? = nil
    var heart: Bool? = nil

    var body: some View {
        Canvas { context, size in
            context.bloom(CGPoint(x: size.width / 2, y: size.height / 2), radius, color: color, outline: outline, count: count,
                          heart: heart)
        }
        .frame(width: radius * 2 + 2, height: radius * 2 + 2)
        .accessibilityHidden(true)
    }
}

struct LeafView: View {
    var length: CGFloat = 22

    var body: some View {
        Canvas { context, size in
            context.leaf(CGPoint(x: 1, y: size.height * 0.78), degrees: -26, length: length)
        }
        .frame(width: length, height: length * 0.75)
        .accessibilityHidden(true)
    }
}

struct DotView: View {
    var radius: CGFloat = 5
    var color: Color = Palette.fertile

    var body: some View {
        Circle().fill(color).frame(width: radius * 2, height: radius * 2).accessibilityHidden(true)
    }
}

/// Fruchtbare Tage (geschätzt) als Stück der hellblauen Fläche, wie im Kalender und am Stiel.
struct FertileSign: View {
    var scale: CGFloat = 1

    var body: some View {
        Capsule().fill(Palette.fertileBand)
            .overlay { Capsule().strokeBorder(Palette.fertile, style: StrokeStyle(lineWidth: 1.5, dash: [3, 3])) }
            .frame(width: 28 * scale, height: 18 * scale)
            .accessibilityHidden(true)
    }
}

/// Eingetragene Periode als Stück der Fläche im Kalender.
struct PeriodSign: View {
    var scale: CGFloat = 1

    var body: some View {
        Capsule().fill(Palette.band).frame(width: 28 * scale, height: 18 * scale).accessibilityHidden(true)
    }
}

/// Möglicher Beginn der Periode im Kalender: Umriss um die Ziffer, am wahrscheinlichsten Tag dicker.
struct PossibleSign: View {
    var size: CGFloat
    var isLikely = false

    var body: some View {
        Circle().strokeBorder(Palette.coral, lineWidth: isLikely ? 2.5 : 1.25).frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

/// Große Blüte, die sich Blatt für Blatt im Uhrzeigersinn füllt (`isOpen`). Mit „Bewegung reduzieren“ nur überblendet.
struct OpeningBloom: View {
    let radius: CGFloat
    let isOpen: Bool
    var count = 18
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            BloomView(radius: radius, outline: true, count: count)
                .opacity(isOpen ? 0 : 1)
                .animation(.easeOut(duration: 0.2).delay(reduceMotion ? 0 : 0.85), value: isOpen)
            ForEach(0..<count, id: \.self) { index in
                PetalShape(index: index, count: count, radius: radius)
                    .fill(Palette.coral)
                    .opacity(isOpen ? 1 : 0)
                    .animation(.easeOut(duration: 0.15).delay(reduceMotion ? 0 : Double(index) * 0.045), value: isOpen)
            }
            Circle().fill(Palette.coral).frame(width: radius * 0.34, height: radius * 0.34)
        }
        .frame(width: radius * 2 + 2, height: radius * 2 + 2)
        .accessibilityHidden(true)
    }
}

private struct PetalShape: Shape {
    let index: Int
    let count: Int
    let radius: CGFloat

    func path(in rect: CGRect) -> Path {
        BloomShape.petal(index, of: count, radius: radius, outline: false)
            .applying(CGAffineTransform(translationX: rect.midX, y: rect.midY))
    }
}

/// Stimmung als kleine Blume (60 × 62). `nil` = „nichts davon“: nur der Stiel.
struct MoodFigure: View {
    let mood: Symptom?
    let color: Color

    var body: some View {
        Canvas { context, _ in draw(context) }
            .frame(width: 60, height: 62)
            .accessibilityHidden(true)
    }

    private func draw(_ c: GraphicsContext) {
        switch mood {
        case .calm?:
            stalk(c, 37)
            fan(c, CGPoint(x: 30, y: 33), [-180, -150, -120, -90, -60, -30, 0], 7, 20, 7.6)
            c.dot(CGPoint(x: 30, y: 33), 3.4, color: color)
        case .happy?:
            stalk(c, 46)
            c.bloom(CGPoint(x: 30, y: 25), 20, color: color, count: 12)
        case .irritable?:
            stalk(c, 44)
            for i in 0..<12 {
                var spike = Path()
                spike.move(to: CGPoint(x: 7, y: -2.6))
                spike.addLine(to: CGPoint(x: i.isMultiple(of: 2) ? 23 : 15, y: 0))
                spike.addLine(to: CGPoint(x: 7, y: 2.6))
                spike.closeSubpath()
                c.fill(place(spike, CGPoint(x: 30, y: 25), CGFloat(i) * 30 - 90), with: .color(color))
            }
            c.dot(CGPoint(x: 30, y: 25), 3.4, color: color)
        case .sad?:
            var bent = Path()
            bent.move(to: CGPoint(x: 19, y: 60))
            bent.addCurve(to: CGPoint(x: 30, y: 14), control1: CGPoint(x: 19, y: 30), control2: CGPoint(x: 20, y: 11))
            c.stem(bent, width: 3, color: color)
            fan(c, CGPoint(x: 33, y: 22), [10, 40, 70, 100, 130], 6, 20, 7)
            c.dot(CGPoint(x: 32, y: 20), 4, color: color)
        case .anxious?:
            stalk(c, 42)
            fan(c, CGPoint(x: 30, y: 48), [-108, -72], 7, 34, 8.4)
            fan(c, CGPoint(x: 30, y: 48), [-90], 7, 38, 8.4)
        case .moodSwings?:
            stalk(c, 46)
            for i in 0..<12 {
                let isSmall = i > 6
                fan(c, CGPoint(x: 30, y: 25), [-90 + CGFloat(i) * 30], 7.6, isSmall ? 13 : 20, isSmall ? 5 : 8.6)
            }
            c.dot(CGPoint(x: 30, y: 25), 3.4, color: color)
        case .energetic?:
            stalk(c, 43)
            c.bloom(CGPoint(x: 30, y: 25), 17, color: color, count: 12)
            for i in 0..<12 {
                let a = (CGFloat(i) * 30 - 75) * .pi / 180
                c.dot(CGPoint(x: 30 + 22.5 * cos(a), y: 25 + 22.5 * sin(a)), 2, color: color)
            }
        default:
            stalk(c, 22)
        }
    }

    private func stalk(_ c: GraphicsContext, _ top: CGFloat) {
        c.stem(from: CGPoint(x: 30, y: 60), to: CGPoint(x: 30, y: top), width: 3, color: color)
    }

    private func fan(_ c: GraphicsContext, _ center: CGPoint, _ angles: [CGFloat], _ inner: CGFloat, _ outer: CGFloat, _ width: CGFloat) {
        for angle in angles {
            c.fill(place(BloomShape.petal(from: inner, to: outer, width: width), center, angle), with: .color(color))
        }
    }

    private func place(_ path: Path, _ center: CGPoint, _ degrees: CGFloat) -> Path {
        path.applying(CGAffineTransform(rotationAngle: degrees * .pi / 180)
            .concatenating(CGAffineTransform(translationX: center.x, y: center.y)))
    }
}

/// Zeichen der Menüleiste (26 × 24), aus denselben Formen wie die Seiten.
struct TabGlyph: View {
    let tab: String
    let color: Color

    var body: some View {
        Canvas { context, _ in draw(context) }
            .frame(width: 26, height: 24)
            .accessibilityHidden(true)
    }

    private func draw(_ c: GraphicsContext) {
        switch tab {
        case "today":
            for i in 0..<8 {
                let capsule = Path(roundedRect: CGRect(x: 5, y: -2, width: 6.2, height: 4), cornerRadius: 2)
                c.fill(capsule.applying(CGAffineTransform(rotationAngle: CGFloat(i) * .pi / 4)
                    .concatenating(CGAffineTransform(translationX: 13, y: 12))), with: .color(color))
            }
            c.dot(CGPoint(x: 13, y: 12), 2.4, color: color)
        case "calendar":
            c.stem(Path(roundedRect: CGRect(x: 3, y: 4, width: 20, height: 17.5), cornerRadius: 5), width: 2, color: color)
            c.stem(from: CGPoint(x: 3.5, y: 10), to: CGPoint(x: 22.5, y: 10), width: 2, color: color)
        case "history":
            let stems: [(x: CGFloat, top: CGFloat, dot: CGFloat)] = [(5, 11, 8), (13, 7, 4), (21, 13.5, 10.5)]
            for s in stems {
                c.stem(from: CGPoint(x: s.x, y: 21), to: CGPoint(x: s.x, y: s.top), width: 2.2, color: color)
                c.dot(CGPoint(x: s.x, y: s.dot), 3.2, color: color)
            }
        default:
            c.stem(BloomShape.circle(CGPoint(x: 13, y: 7.5), 4.3), width: 2.2, color: color)
            var shoulders = Path()
            shoulders.move(to: CGPoint(x: 4.5, y: 21))
            shoulders.addCurve(to: CGPoint(x: 13, y: 15), control1: CGPoint(x: 5.6, y: 17), control2: CGPoint(x: 9, y: 15))
            shoulders.addCurve(to: CGPoint(x: 21.5, y: 21), control1: CGPoint(x: 17, y: 15), control2: CGPoint(x: 20.4, y: 17))
            c.stem(shoulders, width: 2.2, color: color)
        }
    }
}
