import SwiftUI
import UIKit
import PhotoCore

/// Bild der neuen Gestaltung von „Heute“ (`LookVariant.bold`): Der Winkel ist ein gefülltes Feld zwischen zwei benannten Körpern. Gestellt
/// ist es wie `AngleDome`: links Osten, die Kante zwischen dunkel und hell ist der Horizont, gemessen wird im Tierkreis.
struct StageScene: Equatable {
    /// Bildschirmwinkel in Grad: 0 = rechts, gegen den Uhrzeigersinn.
    var skyTurn: Double
    /// nil: An diesem Tag gibt es keinen Winkel, zu sehen ist nur der Mond.
    var birthTurn: Double?
    var isMoon: Bool
    var look: MoonLook
    var isTense: Bool
    /// Geburtsdaten fehlen noch: Die Stelle ist nur ein offener Ring.
    var isOpen = false

    init(_ scene: AngleScene) {
        skyTurn = scene.skyTurn
        birthTurn = scene.birthTurn
        isMoon = scene.transiting == .moon
        look = scene.moon
        isTense = scene.kind.isTense
    }

    /// Für Tests und die Begrüßung.
    init(skyTurn: Double, birthTurn: Double?, isMoon: Bool = true, look: MoonLook, isTense: Bool = false, isOpen: Bool = false) {
        self.skyTurn = skyTurn
        self.birthTurn = birthTurn
        self.isMoon = isMoon
        self.look = look
        self.isTense = isTense
        self.isOpen = isOpen
    }

    /// Ein Tag ohne Winkel: der Mond dort, wo er in diesem Augenblick steht.
    static func quiet(at date: Date, place: SkyPlace) -> StageScene {
        let jd = Ephemeris.julianDay(date)
        let ascendant: Double = Ephemeris.angles(jdUT: jd, latitude: place.latitude, longitude: place.longitude).ascendant
        let moon: Double = Ephemeris.position(of: .moon, jdUT: jd).longitude
        return StageScene(skyTurn: AngleScene.turn(moon, ascendant: ascendant), birthTurn: nil, look: MoonLook(at: date, place: place))
    }

    /// Erklärbild, solange die Geburtsdaten fehlen.
    static func welcome(at date: Date) -> StageScene {
        StageScene(skyTurn: 118, birthTurn: 22, look: MoonLook(at: date), isOpen: true)
    }

    /// Anfang und Weite des Felds, auf dem kürzeren Weg.
    var arc: (from: Double, sweep: Double) {
        guard let birthTurn else { return (skyTurn, 0) }
        let ahead = Ephemeris.norm(skyTurn - birthTurn)
        return ahead <= 180 ? (birthTurn, ahead) : (skyTurn, 360 - ahead)
    }
}

/// Alle Worte im Bild.
struct StageWords: Equatable {
    var you: String
    var sky: String
    var birth: String?
    var year: String?
    var word: String?
    var detail: String?
    /// Nur die Zahl, wenn der ganze Satz nicht ins Feld passt.
    var short: String?

    /// „günstig“ oder „angespannt“ steht immer da, die Farbe allein sagt es nie. Ohne Geburtszeit heißt es „etwa 120°“.
    init(_ scene: AngleScene, year: String, timeKnown: Bool) {
        let degrees = Int(scene.angle.rounded())
        you = T("stage.you")
        sky = T("stage.today", TransitText.body(scene.transiting))
        birth = T("your.\(scene.natal.rawValue)")
        self.year = T("dome.year", year)
        word = Self.word(scene.kind)
        detail = T(timeKnown ? "stage.between" : "stage.between.about", degrees)
        short = timeKnown ? "\(degrees)°" : T("stage.about", degrees)
    }

    private init(sky: String, birth: String?, word: String?) {
        you = T("stage.you")
        self.sky = sky
        self.birth = birth
        self.word = word
    }

    static var quiet: StageWords { StageWords(sky: T("stage.today", TransitText.body(.moon)), birth: nil, word: T("stage.none")) }
    static var welcome: StageWords { StageWords(sky: T("welcome.moon"), birth: T("welcome.birth"), word: nil) }

    static func word(_ kind: AspectKind) -> String {
        switch kind {
        case .conjunction: return T("word.conjunction")
        case .sextile, .trine: return T("word.trine.short")
        case .square, .opposition: return T("stage.tense")
        }
    }
}

/// Eine Zeile Schrift im Bild.
struct StageLine: Equatable {
    let text: String
    let size: CGFloat
    let isStrong: Bool

    var font: Font { .system(size: size, weight: isStrong ? .semibold : .regular) }

    /// Breite mit 6 % Luft.
    var box: CGSize {
        let font = UIFont.systemFont(ofSize: size, weight: isStrong ? .semibold : .regular)
        let width: CGFloat = (text as NSString).size(withAttributes: [.font: font]).width
        return CGSize(width: ceil(width * 1.06), height: ceil(font.lineHeight))
    }
}

/// Ein Schild mit seinem festen Platz.
struct StageLabel: Equatable {
    enum Role { case word, you, birth, sky }
    let role: Role
    let rect: CGRect
    let lines: [StageLine]
    /// Im gefüllten Feld ist die Schrift immer weiß.
    let isInside: Bool
}

/// Ein Kreis: der Himmelskörper oder die Geburtsstelle.
struct StageDisc: Equatable {
    let center: CGPoint
    let radius: CGFloat

    /// Abstand vom Rand des Kreises zur Fläche.
    func gap(to rect: CGRect) -> CGFloat { StageFrame.distance(center, rect) - radius }
}

/// Mittelpunkt, Halbmesser und Kreise. Verschoben und vergrößert wird immer das ganze Bild; die Winkel bleiben die gerechneten.
struct StageFrame {
    let size: CGSize
    let center: CGPoint
    let radius: CGFloat
    let from: Double
    let sweep: Double
    let body: StageDisc
    let dot: StageDisc?
    /// Punkte auf dem Rand des Felds, eng genug, dass keine Schriftzeile dazwischenpasst.
    private let edge: [CGPoint]

    private static let inset: CGFloat = 12
    private static let margin: CGFloat = 14

    /// `shift`: 0 links, 0,5 mittig, 1 rechts. `isFloating`: Der Horizont darf in die Mitte rücken. nil, wenn es so nicht hineinpasst.
    init?(scene: StageScene, size: CGSize, radius d: CGFloat, shift: CGFloat, isFloating: Bool, isCompact: Bool) {
        let arc = scene.arc
        let bodyShare: CGFloat = scene.isMoon ? 0.28 : 0.1
        let bodyRadius: CGFloat = bodyShare * d
        let dotRadius: CGFloat = max(0.067 * d, 9)

        // Wie weit reicht das Bild vom Mittelpunkt aus in jede Richtung?
        var left: CGFloat = 8, right: CGFloat = 8, up: CGFloat = 8, down: CGFloat = 8
        func include(_ turn: Double, _ r: CGFloat) {
            let p = DomeLayout.point(.zero, d, turn)
            left = max(left, r - p.x)
            right = max(right, r + p.x)
            up = max(up, r - p.y)
            down = max(down, r + p.y)
        }
        include(scene.skyTurn, bodyRadius)
        if let birthTurn = scene.birthTurn {
            include(birthTurn, dotRadius)
            for i in 0...24 { include(arc.from + arc.sweep * Double(i) / 24, 0) }
        }
        let lowest: CGFloat = Self.inset + left
        let highest: CGFloat = size.width - Self.inset - right
        guard highest >= lowest else { return nil }

        let band: CGFloat = isCompact ? 48 : 60
        let above: CGFloat = max(up + Self.margin, band)
        let below: CGFloat = max(down + Self.margin, band)
        let spare: CGFloat = size.height - above - below
        guard spare >= 0 else { return nil }
        let y: CGFloat
        if below <= band, !isFloating {
            y = size.height - below
        } else if above <= band, !isFloating {
            y = above
        } else {
            y = above + spare / 2
        }

        let c = CGPoint(x: lowest + (highest - lowest) * shift, y: y)
        self.size = size
        center = c
        radius = d
        from = arc.from
        sweep = arc.sweep
        body = StageDisc(center: DomeLayout.point(c, d, scene.skyTurn), radius: bodyRadius)
        dot = scene.birthTurn.map { StageDisc(center: DomeLayout.point(c, d, $0), radius: dotRadius) }
        edge = scene.birthTurn == nil ? [] : Self.outline(c, d, arc.from, arc.sweep)
    }

    private static func outline(_ c: CGPoint, _ d: CGFloat, _ from: Double, _ sweep: Double) -> [CGPoint] {
        var points: [CGPoint] = []
        let steps = max(1, Int((d / 8).rounded(.up)))
        for i in 0...steps {
            let r: CGFloat = d * CGFloat(i) / CGFloat(steps)
            points.append(DomeLayout.point(c, r, from))
            points.append(DomeLayout.point(c, r, from + sweep))
        }
        let length: Double = Double(d) * sweep * .pi / 180
        let bows = max(1, Int((length / 8).rounded(.up)))
        for i in 0...bows { points.append(DomeLayout.point(c, d, from + sweep * Double(i) / Double(bows))) }
        return points
    }

    static func distance(_ p: CGPoint, _ rect: CGRect) -> CGFloat {
        let dx: CGFloat = max(rect.minX - p.x, 0, p.x - rect.maxX)
        let dy: CGFloat = max(rect.minY - p.y, 0, p.y - rect.maxY)
        return hypot(dx, dy)
    }

    enum Side { case inside, outside, across }

    /// Liegt die Fläche ganz im Feld, ganz daneben oder auf seinem Rand?
    func side(of rect: CGRect, gap: CGFloat = 5) -> Side {
        guard dot != nil else { return .outside }
        let wide = rect.insetBy(dx: -gap, dy: -gap)
        for p in edge where wide.contains(p) { return .across }
        let dx: CGFloat = rect.midX - center.x
        let dy: CGFloat = center.y - rect.midY
        guard hypot(dx, dy) < radius else { return .outside }
        let turn: Double = Double(atan2(dy, dx)) * 180 / .pi
        return Ephemeris.norm(turn - from) < sweep ? .inside : .outside
    }

    /// Frei von Mittelpunkt, Himmelskörper und Geburtsstelle, und außerhalb des Felds nie quer über dem Horizont.
    func isFree(_ rect: CGRect, inside: Bool) -> Bool {
        if !inside, rect.maxY > center.y - 4, rect.minY < center.y + 4 { return false }
        if Self.distance(center, rect) < 10 { return false }
        if body.gap(to: rect) < 7 { return false }
        if let dot, dot.gap(to: rect) < 6 { return false }
        return side(of: rect) == (inside ? .inside : .outside)
    }

    /// Mond und Geburtsstelle liegen (fast) aufeinander.
    var isClose: Bool {
        guard let dot else { return false }
        let apart: CGFloat = hypot(dot.center.x - body.center.x, dot.center.y - body.center.y)
        return apart < body.radius + dot.radius + 20
    }
    var overlaps: Bool {
        guard let dot else { return false }
        return hypot(dot.center.x - body.center.x, dot.center.y - body.center.y) < body.radius + dot.radius
    }
}

/// Plätze aller Schilder, ohne Oberfläche und darum prüfbar: Keines berührt ein anderes, einen Körper oder den Rand des Felds.
struct StageLayout {
    let frame: StageFrame
    /// Leer nur, wenn wirklich nichts passt; dann stehen die Namen unter dem Bild.
    let labels: [StageLabel]

    /// So groß wie möglich: zuerst die Schrift, dann das Bild. nil nur, solange die Fläche noch keine brauchbare Größe hat.
    static func make(scene: StageScene, words: StageWords, size: CGSize, isBig: Bool, isCompact: Bool) -> StageLayout? {
        guard size.width >= 200, size.height >= 120 else { return nil }
        let largest: CGFloat = min(size.width * 0.495, size.height * 0.66)

        func search(_ k: CGFloat, _ sizes: [CGFloat], inside: Bool, least: CGFloat, detail: String?) -> StageLayout? {
            var d: CGFloat = largest
            while d >= largest * least {
                for isFloating in [false, true] {
                    for shift in [CGFloat(0.5), 0, 1] {
                        guard let frame = StageFrame(scene: scene, size: size, radius: d, shift: shift, isFloating: isFloating, isCompact: isCompact) else { continue }
                        var placing = StagePlacing(frame: frame, words: words, detail: detail, scale: k, sizes: sizes, inside: inside)
                        if placing.run() { return StageLayout(frame: frame, labels: placing.labels) }
                    }
                }
                d *= 0.9
            }
            return nil
        }

        let scales: [CGFloat] = isBig ? [1.25, 1.1, 1, 0.9, 0.8] : [1, 0.9, 0.8]
        if words.word != nil, scene.arc.sweep > 30 {
            for k in scales {
                if let found = search(k, [32, 26, 20], inside: true, least: 0.55, detail: words.detail) { return found }
                if let found = search(k, [28, 22, 17], inside: true, least: 0.45, detail: words.short) { return found }
            }
        }
        for k in scales + [0.7] {
            if let found = search(k, [24, 20, 17], inside: false, least: 0.4, detail: words.detail) { return found }
        }
        var d: CGFloat = largest
        while d > 20 {
            if let frame = StageFrame(scene: scene, size: size, radius: d, shift: 0.5, isFloating: true, isCompact: true) { return StageLayout(frame: frame, labels: []) }
            d *= 0.9
        }
        return nil
    }
}

/// Verteilt die Schilder in einem festen Bild.
private struct StagePlacing {
    let frame: StageFrame
    let words: StageWords
    let detail: String?
    let scale: CGFloat
    let sizes: [CGFloat]
    let inside: Bool
    private(set) var labels: [StageLabel] = []

    init(frame: StageFrame, words: StageWords, detail: String?, scale: CGFloat, sizes: [CGFloat], inside: Bool) {
        self.frame = frame
        self.words = words
        self.detail = detail
        self.scale = scale
        self.sizes = sizes
        self.inside = inside
    }

    /// Steht das Wort im Feld, hat es Vorrang; sonst kommen erst die Namen, dann das Wort neben „Du“.
    mutating func run() -> Bool {
        if inside { return placeWord() && placeYou() && placeNames() }
        return placeYou() && placeNames() && placeWord()
    }

    private static func middle(_ rect: CGRect) -> CGPoint { CGPoint(x: rect.midX, y: rect.midY) }
    private static func apart(_ a: CGPoint, _ b: CGPoint) -> CGFloat { hypot(a.x - b.x, a.y - b.y) }

    private mutating func placeWord() -> Bool {
        guard let word = words.word else { return true }
        let c = frame.center
        let share: CGFloat = frame.sweep < 100 ? 0.62 : 0.52
        let wish = DomeLayout.point(c, frame.radius * share, frame.from + frame.sweep / 2)
        for size in sizes {
            var lines = [StageLine(text: word, size: size * scale, isStrong: true)]
            if let detail {
                let small: CGFloat = max(13, min(17, size * 0.53 + 2))
                lines.append(StageLine(text: detail, size: small * scale, isStrong: false))
            }
            let done: Bool
            if inside {
                done = place(.word, lines, inside: true, near: c, reach: frame.radius) { Self.apart(Self.middle($0), wish) }
            } else {
                done = place(.word, lines, inside: false, near: c, reach: frame.radius * 1.3) {
                    StageFrame.distance(c, $0) + Self.apart(Self.middle($0), c) * 0.2
                }
            }
            if done { return true }
        }
        return false
    }

    private mutating func placeYou() -> Bool {
        let c = frame.center
        let line = StageLine(text: words.you, size: 15 * scale, isStrong: true)
        return place(.you, [line], inside: false, near: c, reach: 34, limit: 34) { rect in
            let above: CGFloat = rect.minY < c.y ? 3 : 0
            return StageFrame.distance(c, rect) + above + abs(rect.midX - c.x) * 0.3
        }
    }

    private mutating func placeNames() -> Bool {
        if let dot = frame.dot, let birth = words.birth {
            var lines = [StageLine(text: birth, size: 17 * scale, isStrong: true)]
            if let year = words.year { lines.append(StageLine(text: year, size: 14 * scale, isStrong: false)) }
            let limit: CGFloat = frame.isClose ? frame.body.radius * 2 + 44 : 58
            guard placeName(.birth, lines, of: dot, other: frame.body, limit: limit) else { return false }
        }
        let line = StageLine(text: words.sky, size: 17 * scale, isStrong: true)
        return placeName(.sky, [line], of: frame.body, other: frame.dot, limit: 44)
    }

    /// Ein Name steht immer näher an seinem eigenen Körper als am anderen (außer sie liegen aufeinander; dann trennt sie die Farbe).
    private mutating func placeName(_ role: StageLabel.Role, _ lines: [StageLine], of own: StageDisc, other: StageDisc?, limit: CGFloat) -> Bool {
        let rival = frame.isClose ? nil : other
        return place(role, lines, inside: false, near: own.center, reach: own.radius + limit, limit: limit) { rect in
            let gap: CGFloat = own.gap(to: rect)
            if let rival, gap > rival.gap(to: rect) { return .infinity }
            return gap + Self.apart(Self.middle(rect), own.center) * 0.1
        }
    }

    /// Der beste freie Platz im Umkreis; `cost` ist klein, wo es gut ist.
    private mutating func place(_ role: StageLabel.Role, _ lines: [StageLine], inside: Bool, near p: CGPoint, reach: CGFloat,
                                limit: CGFloat = 100_000, cost: (CGRect) -> CGFloat) -> Bool {
        let boxes: [CGSize] = lines.map(\.box)
        let width: CGFloat = boxes.map(\.width).max() ?? 0
        let height: CGFloat = boxes.reduce(0) { $0 + $1.height }
        let left: CGFloat = max(Ink.gutter, p.x - reach - width)
        let right: CGFloat = min(frame.size.width - Ink.gutter - width, p.x + reach)
        let top: CGFloat = max(8, p.y - reach - height)
        let bottom: CGFloat = min(frame.size.height - 6 - height, p.y + reach)
        guard right >= left, bottom >= top else { return false }

        // Der letzte Schritt liegt genau am rechten Seitenrand.
        var columns: [CGFloat] = Array(stride(from: left, to: right, by: 6))
        columns.append(right)
        var best: (rect: CGRect, cost: CGFloat)?
        for y in stride(from: top, through: bottom, by: 5) {
            for x in columns {
                let rect = CGRect(x: x, y: y, width: width, height: height)
                let price: CGFloat = cost(rect)
                if price > limit { continue }
                if let best, best.cost <= price { continue }
                let wide = rect.insetBy(dx: -8, dy: -2)
                if labels.contains(where: { $0.rect.intersects(wide) }) { continue }
                if frame.isFree(rect, inside: inside) { best = (rect, price) }
            }
        }
        guard let found = best else { return false }
        labels.append(StageLabel(role: role, rect: found.rect, lines: lines, isInside: inside))
        return true
    }
}

/// Merkt sich die letzte Verteilung: Gesucht wird nur neu, wenn sich Himmel, Worte oder Größe ändern, nicht bei jedem Zeichnen.
final class StageMemory {
    private struct Key: Equatable {
        let scene: StageScene
        let words: StageWords
        let size: CGSize
        let isBig: Bool
        let isCompact: Bool
    }
    private var last: (key: Key, layout: StageLayout?)?

    func layout(_ scene: StageScene, _ words: StageWords, _ size: CGSize, isBig: Bool, isCompact: Bool) -> StageLayout? {
        let key = Key(scene: scene, words: words, size: size, isBig: isBig, isCompact: isCompact)
        if let last, last.key == key { return last.layout }
        let layout = StageLayout.make(scene: scene, words: words, size: size, isBig: isBig, isCompact: isCompact)
        last = (key, layout)
        return layout
    }
}

/// Das Bild über die ganze Breite.
struct AngleStage: View {
    let scene: StageScene
    let words: StageWords
    let size: CGSize
    var isCompact = false
    /// Was VoiceOver vorliest.
    let spoken: String
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var memory = StageMemory()

    private static let ground = Ink.dynamic(0xE9EDF7, 0x1D2342)
    private static let good = Ink.dynamic(0x35449A, 0x4557C0)
    /// Nicht orange: Das ist die Geburt.
    private static let tense = Ink.dynamic(0x7A2F63, 0x9A3F7E)
    private static let birthOnSky = Color(hex: 0xFF9A57)
    private static let birthOnGround = Ink.dynamic(0xA84306, 0xFF9A57)
    private static let muteOnGround = Ink.dynamic(0x4A5164, 0xC3C8D6)

    var body: some View {
        let layout = memory.layout(scene, words, size, isBig: typeSize.isAccessibilitySize, isCompact: isCompact)
        VStack(alignment: .leading, spacing: 8) {
            if let layout {
                Canvas { context, _ in draw(context, layout) }
                    .frame(width: size.width, height: size.height)
            }
            if layout?.labels.isEmpty ?? true { legend }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
        .accessibilityAddTraits(.isImage)
    }

    /// Rückfall, wenn kein Schild ins Bild passt.
    private var legend: some View {
        VStack(alignment: .leading, spacing: 2) {
            if let word = words.word {
                Text([word, words.detail].compactMap { $0 }.joined(separator: ", ")).foregroundStyle(Ink.ink)
            }
            Text(words.sky).foregroundStyle(Ink.ink)
            if let birth = words.birth { Text(birth).foregroundStyle(Ink.birthText) }
        }
        .font(InkFont.text(15, weight: .semibold))
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, Ink.gutter)
    }

    private static func circle(_ center: CGPoint, _ radius: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: 2 * radius, height: 2 * radius))
    }

    private func draw(_ context: GraphicsContext, _ layout: StageLayout) {
        let frame = layout.frame
        let c = frame.center
        context.fill(Path(CGRect(x: 0, y: 0, width: size.width, height: c.y)), with: .color(Ink.sky))
        context.fill(Path(CGRect(x: 0, y: c.y, width: size.width, height: max(0, size.height - c.y))), with: .color(Self.ground))
        if frame.dot != nil { drawField(context, frame) }

        let isUp = frame.body.center.y <= c.y + 0.5
        if scene.isMoon {
            MoonDisc.draw(in: context, center: frame.body.center, radius: frame.body.radius, look: scene.look)
        } else {
            context.fill(Self.circle(frame.body.center, frame.body.radius), with: .color(isUp ? Ink.onSky : Ink.midnight))
        }
        if let dot = frame.dot { drawBirth(context, dot, overlaps: frame.overlaps) }
        CenterMark.draw(context, at: c, radius: 7)
        for label in layout.labels { drawLabel(context, label, frame) }
    }

    /// Das Feld. Der dünne Rand in derselben Farbe hält auch einen Winkel von 0° sichtbar.
    private func drawField(_ context: GraphicsContext, _ frame: StageFrame) {
        var field = Path()
        field.move(to: frame.center)
        for i in 0...90 {
            field.addLine(to: DomeLayout.point(frame.center, frame.radius, frame.from + frame.sweep * Double(i) / 90))
        }
        field.closeSubpath()
        let color: Color = scene.isTense ? Self.tense : Self.good
        context.fill(field, with: .color(color))
        context.stroke(field, with: .color(color), style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
    }

    private func drawBirth(_ context: GraphicsContext, _ dot: StageDisc, overlaps: Bool) {
        if scene.isOpen {
            context.fill(Self.circle(dot.center, dot.radius), with: .color(Ink.sky))
            context.stroke(Self.circle(dot.center, dot.radius), with: .color(Ink.birth), style: StrokeStyle(lineWidth: 3, dash: [5, 4]))
            return
        }
        // Auf dem Mond trennt ein dunkler Ring den Punkt von der Scheibe.
        if overlaps { context.fill(Self.circle(dot.center, dot.radius + 2.5), with: .color(Color(hex: 0x1B2350))) }
        context.fill(Self.circle(dot.center, dot.radius), with: .color(Ink.birth))
    }

    private func color(_ label: StageLabel, line: Int, isUp: Bool) -> Color {
        if label.isInside { return Ink.onSky }
        if label.role == .birth {
            if line == 0 { return isUp ? Self.birthOnSky : Self.birthOnGround }
            return isUp ? Ink.skyMute : Self.muteOnGround
        }
        return isUp ? Ink.onSky : Ink.ink
    }

    /// Namen beginnen auf der Seite ihres Körpers, Wort und „Du“ stehen mittig in ihrer Fläche.
    private func drawLabel(_ context: GraphicsContext, _ label: StageLabel, _ frame: StageFrame) {
        let isUp = label.rect.midY < frame.center.y
        let anchor: UnitPoint
        let x: CGFloat
        switch label.role {
        case .word, .you:
            anchor = .center
            x = label.rect.midX
        case .birth, .sky:
            let own: CGFloat = label.role == .sky ? frame.body.center.x : (frame.dot?.center.x ?? 0)
            let isLeft = label.rect.midX < own
            anchor = isLeft ? .trailing : .leading
            x = isLeft ? label.rect.maxX : label.rect.minX
        }
        var y: CGFloat = label.rect.minY
        for (index, line) in label.lines.enumerated() {
            let height: CGFloat = line.box.height
            let text = Text(line.text).font(line.font).foregroundColor(color(label, line: index, isUp: isUp))
            context.draw(text, at: CGPoint(x: x, y: y + height / 2), anchor: anchor)
            y += height
        }
    }
}

/// „Tag eintragen“: öffnet dieselbe Wahl wie das Plus im Tagebuch, Foto oder nur Text.
struct DayEntryMenu: View {
    let onPhoto: () -> Void
    let onText: () -> Void

    var body: some View {
        Menu {
            Button { onPhoto() } label: { Label(T("today.diary.photo"), systemImage: "camera") }
            Button { onText() } label: { Label(T("today.diary.text"), systemImage: "square.and.pencil") }
        } label: {
            Text(T("diary.add"))
                .font(InkFont.text(17, weight: .semibold))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .foregroundStyle(Ink.onMidnight)
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, minHeight: 54)
                .background(Ink.midnight, in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

/// Wie hoch das Bild sein darf, damit Satz, Rat, Knopf und Schutzhinweis im ersten Ausschnitt stehen.
struct TodayRoom {
    let width: CGFloat
    let viewport: CGFloat
    let isBig: Bool

    /// iPhone SE: kleinerer Titel, die Tipps stehen unter dem Knopf.
    var isCompact: Bool { viewport < 640 }
    var titleSize: CGFloat { isCompact ? 28 : 34 }
    static let least: CGFloat = 230

    static func textHeight(_ text: String, size: CGFloat, isStrong: Bool, width: CGFloat) -> CGFloat {
        let font = UIFont.systemFont(ofSize: InkFont.scaled(size), weight: isStrong ? .semibold : .regular)
        let box = CGSize(width: max(width, 1), height: .greatestFiniteMagnitude)
        let options: NSStringDrawingOptions = [.usesLineFragmentOrigin, .usesFontLeading]
        return ceil((text as NSString).boundingRect(with: box, options: options, attributes: [.font: font], context: nil).height)
    }

    func stage(headline: String) -> CGFloat {
        if isBig { return (width * 0.66).rounded() }
        let ideal: CGFloat = width * (isCompact ? 0.72 : 0.83)
        let inner: CGFloat = width - 2 * Ink.gutter
        let title: CGFloat = Self.textHeight(headline, size: titleSize, isStrong: true, width: inner)
        let note: CGFloat = Self.textHeight(T("note.entertainment"), size: 13, isStrong: false, width: inner)
        // Datum und Abstände, Zeile zum Rat, Tipps, Knopf, weicher Rand über der Leiste.
        let growth: CGFloat = InkFont.scaled(17) / 17
        let rows: CGFloat = isCompact ? 90 : 185
        let fixed: CGFloat = isCompact ? 104 : 116
        let rest: CGFloat = viewport - title - note - rows * growth - fixed
        return min(ideal, max(Self.least, rest)).rounded()
    }
}
