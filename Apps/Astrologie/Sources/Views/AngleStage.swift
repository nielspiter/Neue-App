import SwiftUI
import UIKit
import PhotoCore

/// Bild der neuen Gestaltung von „Heute“ (`LookVariant.bold`): Der Winkel ist ein gefülltes Feld zwischen zwei benannten Körpern. Gestellt
/// ist es wie `AngleDome`: links Osten, die Kante zwischen dunkel und hell ist der Horizont, gemessen wird im Tierkreis. Tage ohne Winkel und
/// „gleiche Stelle“ haben kein Feld; sie zeigt `MoonBlock`.
struct StageScene: Equatable {
    /// Bildschirmwinkel in Grad: 0 = rechts, gegen den Uhrzeigersinn.
    var skyTurn: Double
    var birthTurn: Double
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
    init(skyTurn: Double, birthTurn: Double, isMoon: Bool = true, look: MoonLook, isTense: Bool = false, isOpen: Bool = false) {
        self.skyTurn = skyTurn
        self.birthTurn = birthTurn
        self.isMoon = isMoon
        self.look = look
        self.isTense = isTense
        self.isOpen = isOpen
    }

    /// Erklärbild, solange die Geburtsdaten fehlen.
    static func welcome(at date: Date) -> StageScene {
        StageScene(skyTurn: 118, birthTurn: 22, look: MoonLook(at: date), isOpen: true)
    }

    /// Anfang und Weite des Felds, auf dem kürzeren Weg.
    var arc: (from: Double, sweep: Double) {
        let ahead = Ephemeris.norm(skyTurn - birthTurn)
        return ahead <= 180 ? (birthTurn, ahead) : (skyTurn, 360 - ahead)
    }
}

/// Alle Worte im Bild. Grad und Jahr stehen nur in „So gerechnet“.
struct StageWords: Equatable {
    var you: String
    /// „Mond heute“.
    var sky: String
    /// „Saturn“, darunter `origin`: „bei deiner Geburt“.
    var birth: String
    var origin: String?
    /// nil nur, solange die Geburtsdaten fehlen.
    var word: String?

    /// „günstig“ oder „angespannt“ steht immer da, die Farbe allein sagt es nie.
    init(_ scene: AngleScene) {
        you = T("stage.you")
        sky = T("stage.today", TransitText.body(scene.transiting))
        birth = TransitText.body(scene.natal)
        origin = T("stage.atbirth")
        word = Self.word(scene.kind)
    }

    private init(sky: String, birth: String) {
        you = T("stage.you")
        self.sky = sky
        self.birth = birth
    }

    static var welcome: StageWords { StageWords(sky: T("welcome.moon"), birth: T("welcome.birth")) }

    static func word(_ kind: AspectKind) -> String {
        switch kind {
        case .conjunction: return T("word.conjunction")
        case .sextile, .trine: return T("word.trine.short")
        case .square, .opposition: return T("stage.tense")
        }
    }

    /// Was VoiceOver zum Bild sagt; der ganze Satz steht in der Zeile darunter.
    var spoken: String {
        let born: String = [birth, origin].compactMap { $0 }.joined(separator: " ")
        return [sky, born, word ?? ""].filter { !$0.isEmpty }.joined(separator: ", ")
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
    let dot: StageDisc
    /// Punkte auf dem Rand des Felds, eng genug, dass keine Schriftzeile dazwischenpasst.
    private let edge: [CGPoint]

    private static let inset: CGFloat = 12
    private static let margin: CGFloat = 14

    /// `shift`: 0 links, 0,5 mittig, 1 rechts. `isFloating`: Der Horizont darf in die Mitte rücken. nil, wenn es so nicht hineinpasst.
    init?(scene: StageScene, size: CGSize, radius d: CGFloat, shift: CGFloat, isFloating: Bool, isCompact: Bool) {
        let arc = scene.arc
        let moonShare: CGFloat = isCompact ? 0.31 : 0.28
        let bodyShare: CGFloat = scene.isMoon ? moonShare : 0.1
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
        include(scene.birthTurn, dotRadius)
        for i in 0...24 { include(arc.from + arc.sweep * Double(i) / 24, 0) }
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
        dot = StageDisc(center: DomeLayout.point(c, d, scene.birthTurn), radius: dotRadius)
        edge = Self.outline(c, d, arc.from, arc.sweep)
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
        if dot.gap(to: rect) < 6 { return false }
        return side(of: rect) == (inside ? .inside : .outside)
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
        let largest: CGFloat = min(size.width * 0.495, size.height * (isCompact ? 0.72 : 0.66))

        func search(_ k: CGFloat, _ sizes: [CGFloat], inside: Bool, least: CGFloat) -> StageLayout? {
            var d: CGFloat = largest
            while d >= largest * least {
                for isFloating in [false, true] {
                    for shift in [CGFloat(0.5), 0, 1] {
                        guard let frame = StageFrame(scene: scene, size: size, radius: d, shift: shift, isFloating: isFloating, isCompact: isCompact) else { continue }
                        var placing = StagePlacing(frame: frame, words: words, scale: k, sizes: sizes, inside: inside)
                        if placing.run() { return StageLayout(frame: frame, labels: placing.labels) }
                    }
                }
                d *= 0.9
            }
            return nil
        }

        let scales: [CGFloat] = isBig ? [1.25, 1.1, 1, 0.9, 0.8] : [1, 0.9, 0.8]
        if words.word != nil {
            for k in scales {
                if let found = search(k, [32, 26, 20], inside: true, least: 0.55) { return found }
                if let found = search(k, [28, 22, 17], inside: true, least: 0.45) { return found }
            }
        }
        for k in scales + [0.7] {
            if let found = search(k, [24, 20, 17], inside: false, least: 0.4) { return found }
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
    let scale: CGFloat
    let sizes: [CGFloat]
    let inside: Bool
    private(set) var labels: [StageLabel] = []

    init(frame: StageFrame, words: StageWords, scale: CGFloat, sizes: [CGFloat], inside: Bool) {
        self.frame = frame
        self.words = words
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
            let lines = [StageLine(text: word, size: size * scale, isStrong: true)]
            let done: Bool
            if inside {
                done = place(.word, lines, inside: true, near: c, reach: frame.radius) { Self.apart(Self.middle($0), wish) }
            } else {
                // Nicht in einer Zeile mit „Du“, sonst liest man „Du günstig“.
                let you: CGRect = labels.first { $0.role == .you }?.rect ?? .null
                done = place(.word, lines, inside: false, near: c, reach: frame.radius * 1.3) { rect in
                    let beside: CGFloat = rect.minY < you.maxY && rect.maxY > you.minY ? 60 : 0
                    return StageFrame.distance(c, rect) + Self.apart(Self.middle(rect), c) * 0.2 + beside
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
        var lines = [StageLine(text: words.birth, size: 17 * scale, isStrong: true)]
        if let origin = words.origin { lines.append(StageLine(text: origin, size: 14 * scale, isStrong: false)) }
        guard placeName(.birth, lines, of: frame.dot, other: frame.body, limit: 58) else { return false }
        let sky = StageLine(text: words.sky, size: 17 * scale, isStrong: true)
        return placeName(.sky, [sky], of: frame.body, other: frame.dot, limit: 44)
    }

    /// Ein Name steht immer näher an seinem eigenen Körper als am anderen.
    private mutating func placeName(_ role: StageLabel.Role, _ lines: [StageLine], of own: StageDisc, other: StageDisc, limit: CGFloat) -> Bool {
        return place(role, lines, inside: false, near: own.center, reach: own.radius + limit, limit: limit) { rect in
            let gap: CGFloat = own.gap(to: rect)
            if gap > other.gap(to: rect) { return .infinity }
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

/// Das Bild über die ganze Breite; es füllt die Höhe, die `FirstScreen` ihm gibt.
struct AngleStage: View {
    let scene: StageScene
    let words: StageWords
    var isCompact = false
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
        GeometryReader { geo in picture(geo.size) }
            .background(Ink.sky)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(words.spoken)
            .accessibilityAddTraits(.isImage)
    }

    @ViewBuilder private func picture(_ size: CGSize) -> some View {
        if let layout = memory.layout(scene, words, size, isBig: typeSize.isAccessibilitySize, isCompact: isCompact) {
            Canvas { context, _ in draw(context, layout) }
                .overlay(alignment: .bottomLeading) { if layout.labels.isEmpty { legend } }
        }
    }

    /// Rückfall, wenn kein Schild ins Bild passt.
    private var legend: some View {
        Text(words.spoken)
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(Ink.ink)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Ink.gutter)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Self.ground)
    }

    private static func circle(_ center: CGPoint, _ radius: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: 2 * radius, height: 2 * radius))
    }

    private func draw(_ context: GraphicsContext, _ layout: StageLayout) {
        let frame = layout.frame
        let c = frame.center, size = frame.size
        context.fill(Path(CGRect(x: 0, y: 0, width: size.width, height: c.y)), with: .color(Ink.sky))
        context.fill(Path(CGRect(x: 0, y: c.y, width: size.width, height: max(0, size.height - c.y))), with: .color(Self.ground))
        drawField(context, frame)

        let isUp = frame.body.center.y <= c.y + 0.5
        if scene.isMoon {
            MoonDisc.draw(in: context, center: frame.body.center, radius: frame.body.radius, look: scene.look)
        } else {
            context.fill(Self.circle(frame.body.center, frame.body.radius), with: .color(isUp ? Ink.onSky : Ink.midnight))
        }
        drawBirth(context, frame.dot)
        CenterMark.draw(context, at: c, radius: 7)
        for label in layout.labels { drawLabel(context, label, frame) }
    }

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

    private func drawBirth(_ context: GraphicsContext, _ dot: StageDisc) {
        if scene.isOpen {
            context.fill(Self.circle(dot.center, dot.radius), with: .color(Ink.sky))
            context.stroke(Self.circle(dot.center, dot.radius), with: .color(Ink.birth), style: StrokeStyle(lineWidth: 3, dash: [5, 4]))
            return
        }
        context.fill(Self.circle(dot.center, dot.radius), with: .color(Ink.birth))
    }

    private func color(_ label: StageLabel, line: Int, isUp: Bool) -> Color {
        if label.isInside { return Ink.onSky }
        if line > 0 { return isUp ? Ink.skyMute : Self.muteOnGround }
        if label.role == .birth { return isUp ? Self.birthOnSky : Self.birthOnGround }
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
            let own: CGFloat = label.role == .sky ? frame.body.center.x : frame.dot.center.x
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

/// Die zwei Tage ohne Winkelfeld: der Mond groß auf dunklem Grund, daneben groß, was heute ist. „Gleiche Stelle“ zeigt den Geburtsplaneten
/// mit Namen auf dem Mond, der ruhige Tag nur den Mond. Kein Horizont, kein „Du“, keine Linie: Hier gibt es nichts zu messen.
struct MoonBlock: View {
    struct Line: Hashable {
        let text: String
        var isBirth = false
    }

    let title: String
    /// Ohne Geburtsplaneten ist es ein Satz, sonst die Legende mit Farbpunkten.
    let lines: [Line]
    /// Name auf der orangen Scheibe.
    var planet: String?
    var isMoon = true
    let look: MoonLook
    /// Name der Mondphase, nur für VoiceOver.
    var phase: String?
    let room: TodayRoom

    /// „gleiche Stelle“.
    static func same(_ scene: AngleScene, room: TodayRoom) -> MoonBlock {
        let natal = TransitText.body(scene.natal)
        return MoonBlock(title: StageWords.word(.conjunction),
                         lines: [Line(text: T("stage.today", TransitText.body(scene.transiting))), Line(text: T("proof.birth", natal), isBirth: true)],
                         planet: natal, isMoon: scene.transiting == .moon, look: scene.moon, room: room)
    }

    /// „Ruhiger Mond“.
    static func quiet(at date: Date, place: SkyPlace, room: TodayRoom) -> MoonBlock {
        MoonBlock(title: T("stage.quiet"), lines: [Line(text: T("stage.quiet.why"))], look: MoonLook(at: date, place: place),
                  phase: T(MoonPhase(at: date).name.key), room: room)
    }

    /// Höher wird die Fläche nie, sonst steht der Mond im Leeren.
    static func ideal(_ room: TodayRoom, isQuiet: Bool) -> CGFloat { (room.width * (isQuiet ? 0.5 : 0.7)).rounded() }

    private var isQuiet: Bool { planet == nil }
    /// Spalte des Monds samt Seitenrand und Abstand zur Schrift.
    private var moonSide: CGFloat { (room.width * (isQuiet ? 0.44 : 0.53)).rounded() }
    private static let gap: CGFloat = 14
    private var textWidth: CGFloat { room.isBig ? room.width - 2 * Ink.gutter : room.width - moonSide - Ink.gutter }
    /// Luft über und unter dem Mond.
    private var air: CGFloat { room.isCompact ? (isQuiet ? 10 : 16) : 20 }

    var body: some View {
        Group {
            if room.isBig {
                VStack(alignment: .leading, spacing: 14) {
                    disc(room.width * (isQuiet ? 0.36 : 0.44)).frame(maxWidth: .infinity)
                    words
                }
                .padding(.horizontal, Ink.gutter)
                .padding(.vertical, 18)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            } else {
                words
                    .padding(.leading, moonSide)
                    .padding(.trailing, Ink.gutter)
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity, minHeight: 104, maxHeight: .infinity, alignment: .leading)
                    .background { GeometryReader { geo in moon(geo.size) } }
            }
        }
        .background(Ink.sky)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
        .accessibilityAddTraits(.isImage)
    }

    var spoken: String {
        let all: [String] = [title] + lines.map(\.text) + [phase ?? ""]
        return all.filter { !$0.isEmpty }.joined(separator: ", ")
    }

    private func moon(_ size: CGSize) -> some View {
        let column: CGFloat = moonSide - Ink.gutter - Self.gap
        let side: CGFloat = max(0, min(column, size.height - 2 * air))
        return disc(side).position(x: Ink.gutter + column / 2, y: size.height / 2)
    }

    private func disc(_ side: CGFloat) -> some View {
        ZStack {
            if isMoon {
                MoonDisc(look: look)
            } else {
                Circle().fill(Ink.onSky).padding(side * 0.12)
            }
            if let planet { birthPlace(planet, side: side * 0.46) }
        }
        .frame(width: side, height: side)
    }

    /// Ein dunkler Ring trennt die Geburtsstelle vom Mond.
    private func birthPlace(_ name: String, side: CGFloat) -> some View {
        let dark = Color(hex: 0x1B2350)
        return Text(name)
            .font(.system(size: Self.fit(name, size: 17, weight: .semibold, width: side * 0.86, least: 9), weight: .semibold))
            .foregroundStyle(dark)
            .lineLimit(1)
            .fixedSize()
            .frame(width: side, height: side)
            .background(Ink.birth, in: Circle())
            .padding(3)
            .background(dark, in: Circle())
    }

    private var words: some View {
        let big: CGFloat = isQuiet ? (room.isCompact ? 26 : 28) : (room.isCompact ? 30 : 34)
        let small: CGFloat = room.isCompact ? 15 : 16
        // Farbpunkt und Abstand gehören zur Zeile.
        let lineWidth: CGFloat = isQuiet ? textWidth : textWidth - 17
        return VStack(alignment: .leading, spacing: isQuiet ? 4 : 6) {
            Text(title)
                .font(.system(size: Self.fit(title, size: big, weight: .semibold, width: textWidth), weight: .semibold))
                .tracking(-0.5)
                .foregroundStyle(Ink.onSky)
                .padding(.bottom, isQuiet ? 0 : 4)
            ForEach(lines, id: \.self) { line in
                let size: CGFloat = Self.fit(line.text, size: small, weight: .semibold, width: lineWidth)
                if isQuiet {
                    Text(line.text).font(.system(size: size)).foregroundStyle(Ink.skyMute)
                } else {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Circle().fill(line.isBirth ? Ink.birth : Ink.onSky).frame(width: 9, height: 9)
                        Text(line.text).font(.system(size: size, weight: .semibold)).foregroundStyle(line.isBirth ? Color(hex: 0xFF9A57) : Ink.onSky)
                    }
                }
            }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Mitgewachsene Schriftgröße, so weit verkleinert, dass das längste Wort mit 6 % Luft in die Breite passt.
    static func fit(_ text: String, size: CGFloat, weight: UIFont.Weight, width: CGFloat, least: CGFloat = 11) -> CGFloat {
        let words: [String] = text.split(separator: " ").map(String.init)
        var result: CGFloat = InkFont.scaled(size)
        while result > least {
            let font = UIFont.systemFont(ofSize: result, weight: weight)
            let widest: CGFloat = words.map { ($0 as NSString).size(withAttributes: [.font: font]).width }.max() ?? 0
            if widest * 1.06 <= width { break }
            result -= 1
        }
        return max(result, least)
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

/// Maße des ersten Ausschnitts von „Heute“.
struct TodayRoom {
    let width: CGFloat
    let viewport: CGFloat
    let isBig: Bool

    /// iPhone SE: kleinerer Titel, engere Abstände.
    var isCompact: Bool { viewport < 640 }
    /// Breite der Spalte „Eher tun“, „Eher lassen“ (`DayTips`).
    static var tipLabel: CGFloat { min(150, 98 * InkFont.scaled(15) / 15) }
    /// Zeichen vor „Eher tun“ und „Eher lassen“ und sein Abstand zum Wort.
    static var tipSymbol: CGFloat { (20 * InkFont.scaled(15) / 15).rounded(.up) }
    static let tipSymbolGap: CGFloat = 6

    /// Breite der Spalte mit Zeichen: nur so breit wie das längere Wort, mit 2 % Luft.
    static func tipLabelWidth(_ words: [String]) -> CGFloat {
        let font = UIFont.systemFont(ofSize: InkFont.scaled(15), weight: .semibold)
        let widths: [CGFloat] = words.map { ($0 as NSString).size(withAttributes: [.font: font]).width }
        let widest: CGFloat = widths.max() ?? 0
        return (tipSymbol + tipSymbolGap + widest * 1.02).rounded(.up) + 1
    }

    /// Kleiner wird das Bild nie; dann rollt die Seite.
    var least: CGFloat { isBig ? ideal : 170 }
    var ideal: CGFloat { (width * (isBig ? 0.66 : 0.88)).rounded() }

    static func textHeight(_ text: String, size: CGFloat, isStrong: Bool, width: CGFloat) -> CGFloat {
        let font = UIFont.systemFont(ofSize: InkFont.scaled(size), weight: isStrong ? .semibold : .regular)
        let box = CGSize(width: max(width, 1), height: .greatestFiniteMagnitude)
        let options: NSStringDrawingOptions = [.usesLineFragmentOrigin, .usesFontLeading]
        return ceil((text as NSString).boundingRect(with: box, options: options, attributes: [.font: font], context: nil).height)
    }

    /// Braucht ein Tagessatz auf dem kleinsten iPhone mehr als zwei Zeilen, wird der Titel noch etwas kleiner.
    func titleSize(_ headline: String) -> CGFloat {
        guard isCompact else { return 34 }
        let height: CGFloat = Self.textHeight(headline, size: 28, isStrong: true, width: width - 2 * Ink.gutter)
        return height > InkFont.scaled(28) * 1.2 * 2.5 ? 24 : 28
    }
}

/// Der erste Ausschnitt: Titel, Bild, alles bis zum Schutzhinweis, in dieser Reihenfolge. Das Bild bekommt die Höhe, die übrig bleibt, und
/// was danach kommt, beginnt erst unter der Menüleiste: Über ihr steht keine angeschnittene Zeile. Ein vierter Teil (das Tagebuch am ruhigen
/// Tag) steht noch im ersten Ausschnitt, wenn er ganz hineinpasst, sonst ganz darunter.
struct FirstScreen: Layout {
    let room: TodayRoom
    /// Solange sie gleich bleibt, behält das Bild seine Höhe, auch wenn darunter ein Tipp aufklappt.
    let id: String
    /// Größte und kleinste Höhe des Bilds; nil nimmt die Maße des Winkelbilds. Kleiner als sein Inhalt wird es nie.
    var ideal: CGFloat?
    var least: CGFloat?

    /// Weicher Rand über der Leiste (`fadesIntoTabBar`).
    static let fade: CGFloat = 28
    /// So weit unter dem ersten Ausschnitt beginnt der vierte Teil, der nicht mehr hineinpasst.
    static let drop: CGFloat = 12

    struct Fit: Equatable {
        var stage: CGFloat
        /// Der vierte Teil steht im ersten Ausschnitt.
        var holdsExtra: Bool
    }

    struct Memory {
        var key = ""
        var fits: [CGFloat: Fit] = [:]
    }

    /// Höhe des Bilds, wenn Titel und Rest zusammen `others` hoch sind. `extra`: Höhe des vierten Teils.
    static func fit(_ room: TodayRoom, others: CGFloat, extra: CGFloat? = nil, least: CGFloat? = nil, ideal: CGFloat? = nil) -> Fit {
        let low: CGFloat = least ?? room.least
        let high: CGFloat = max(low, ideal ?? room.ideal)
        let free: CGFloat = room.viewport - fade - others
        let holds: Bool = extra.map { free - $0 >= low } ?? false
        let rest: CGFloat = holds ? free - (extra ?? 0) : free
        return Fit(stage: min(high, max(low, rest)).rounded(.down), holdsExtra: holds)
    }

    func makeCache(subviews: Subviews) -> Memory { Memory() }
    func updateCache(_ cache: inout Memory, subviews: Subviews) {}

    /// Anfang und Höhe jedes Teils und die Höhe von allem.
    private func plan(_ subviews: Subviews, width: CGFloat, cache: inout Memory) -> (parts: [(y: CGFloat, height: CGFloat)], total: CGFloat) {
        let free = ProposedViewSize(width: width, height: nil)
        var heights: [CGFloat] = subviews.map { $0.sizeThatFits(free).height }
        let limit: CGFloat = room.viewport - Self.fade
        var holds = false
        if heights.count > 1 {
            let extra: CGFloat? = heights.count > 3 ? heights[3] : nil
            let key = "\(id) \(room.viewport) \(room.isBig) \(extra ?? 0)"
            if cache.key != key { cache = Memory(key: key) }
            let others: CGFloat = heights[0] + heights.dropFirst(2).prefix(1).reduce(0, +)
            let low: CGFloat = max(least ?? room.least, heights[1].rounded(.up))
            let fit: Fit = cache.fits[width] ?? Self.fit(room, others: others, extra: extra, least: low, ideal: ideal)
            cache.fits[width] = fit
            heights[1] = fit.stage
            holds = fit.holdsExtra
        }
        var parts: [(y: CGFloat, height: CGFloat)] = []
        var y: CGFloat = 0
        for (index, height) in heights.enumerated() {
            if index == 3, !holds { y = max(y, limit) + Self.drop }
            parts.append((y: y, height: height))
            y += height
        }
        return (parts, max(y, limit))
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Memory) -> CGSize {
        let width: CGFloat = proposal.width ?? room.width
        return CGSize(width: width, height: plan(subviews, width: width, cache: &cache).total)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Memory) {
        let parts = plan(subviews, width: bounds.width, cache: &cache).parts
        for (subview, part) in zip(subviews, parts) {
            subview.place(at: CGPoint(x: bounds.minX, y: bounds.minY + part.y), anchor: .topLeading,
                          proposal: ProposedViewSize(width: bounds.width, height: part.height))
        }
    }
}
