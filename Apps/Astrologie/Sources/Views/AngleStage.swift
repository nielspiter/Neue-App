import SwiftUI
import UIKit
import PhotoCore

/// Bild der neuen Gestaltung von „Heute“ (`LookVariant.bold`): eine Skizze des Himmels. Über dem Horizont spannt sich ein Bogen, darauf
/// stehen der Himmelskörper von heute und die Stelle bei der Geburt, beide mit Namen; eine Linie verbindet sie, und unter dem
/// Horizont steht derselbe Zusammenhang als ganzer Satz. Die Abstände sind nicht maßstäblich (das steht im Bild): Nur die
/// Reihenfolge stimmt, ein größerer Winkel steht weiter auseinander. Die gerechneten Winkel zeigt „So gerechnet“ (`AngleDome`).
/// Der ruhige Tag und „gleiche Stelle“ haben keine Linie; sie zeigt `MoonBlock`.
struct StageScene: Equatable {
    var transiting: Planet = .moon
    /// nil, solange die Geburtsdaten fehlen.
    var natal: Planet?
    var kind: AspectKind?
    var look: MoonLook

    var isTense: Bool { kind?.isTense ?? false }

    init(_ scene: AngleScene) {
        transiting = scene.transiting
        natal = scene.natal
        kind = scene.kind
        look = scene.moon
    }

    private init(look: MoonLook) { self.look = look }

    /// Erklärbild, solange die Geburtsdaten fehlen: Die Stelle ist nur ein offener Ring.
    static func welcome(at date: Date) -> StageScene { StageScene(look: MoonLook(at: date)) }
}

/// Alle Worte im Bild. Grad und Jahr stehen nur in „So gerechnet“.
struct StageWords: Equatable {
    /// „Mond heute“.
    var sky: String
    /// „Saturn“, darunter `origin`: „bei deiner Geburt“.
    var birth: String
    var origin: String?
    /// „angespannt“ an der Linie, wenn sich beide gegenüberstehen. Sonst sagt es schon der Satz darunter, und zweimal wäre zu viel.
    var word: String?
    /// Der ganze Satz unter dem Horizont; nil nur, solange die Geburtsdaten fehlen.
    var sentence: String?

    init(_ scene: AngleScene) {
        sky = T("stage.today", TransitText.body(scene.transiting))
        birth = TransitText.body(scene.natal)
        origin = T("stage.atbirth")
        word = scene.kind == .opposition ? Self.word(scene.kind) : nil
        sentence = Self.sentence(scene.transiting, scene.kind, scene.natal)
    }

    private init(sky: String, birth: String) {
        self.sky = sky
        self.birth = birth
    }

    static var welcome: StageWords { StageWords(sky: T("welcome.moon"), birth: T("welcome.birth")) }

    static func word(_ kind: AspectKind) -> String? {
        switch kind {
        case .conjunction: return nil
        case .sextile, .trine: return T("word.trine.short")
        case .square, .opposition: return T("stage.tense")
        }
    }

    /// „Gleiche Stelle“ hat weder Linie noch Satz, dort spricht `MoonBlock`.
    /// „Der Mond und Saturn stehen günstig zueinander.“ Steht ein Körper zu seiner eigenen Stelle, heißt es „Mond heute und Mond bei deiner Geburt“.
    static func sentence(_ transiting: Planet, _ kind: AspectKind, _ natal: Planet) -> String? {
        let isOwn: Bool = transiting == natal
        let first: String = isOwn ? T("stage.today", TransitText.body(transiting)) : T("the.\(transiting.rawValue)")
        let second: String = isOwn ? T("proof.birth", TransitText.body(natal)) : T("the.\(natal.rawValue)")
        switch kind {
        case .conjunction: return nil
        case .sextile, .trine: return T("stage.line.good", first, second).firstUpper
        case .square: return T("stage.line.tense", first, second).firstUpper
        case .opposition: return T("stage.line.opposite", first, second).firstUpper
        }
    }

    /// Was VoiceOver zum Bild sagt.
    var spoken: String {
        let born: String = [birth, origin].compactMap { $0 }.joined(separator: " ")
        return [sky, born, word ?? "", sentence ?? ""].filter { !$0.isEmpty }.joined(separator: ", ")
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

    /// So groß wie gewünscht, aber nie breiter als `width`.
    static func fitting(_ text: String, size: CGFloat, isStrong: Bool, width: CGFloat) -> StageLine {
        var line = StageLine(text: text, size: size, isStrong: isStrong)
        while line.box.width > width, line.size > 9 { line = StageLine(text: text, size: line.size - 0.5, isStrong: isStrong) }
        return line
    }
}

/// Name unter einem Körper oder das Wort an der Linie, mit festem Platz.
struct StageLabel: Equatable {
    enum Role { case sky, birth, word }
    let role: Role
    let rect: CGRect
    let lines: [StageLine]
}

/// Ein Himmelskörper im Bild.
struct StageDisc: Equatable {
    let center: CGPoint
    let radius: CGFloat
    var box: CGRect { CGRect(x: center.x - radius, y: center.y - radius, width: 2 * radius, height: 2 * radius) }
}

/// Plätze im Himmel über dem Horizont, ohne Oberfläche und darum prüfbar. Die beiden Körper stehen spiegelgleich auf dem Bogen.
struct SkySketch {
    let size: CGSize
    let sky: StageDisc
    let birth: StageDisc
    let labels: [StageLabel]
    struct Link: Equatable {
        let from: CGPoint
        let to: CGPoint
    }
    /// Linie zwischen den Körpern; nil, wenn sie dicht beieinander stehen.
    let link: Link?
    /// Scheitel des Bogens und wie tief er bis zum Bildrand fällt (bis auf den Horizont).
    private let top: CGFloat
    private let fall: CGFloat

    /// Halber Abstand der beiden Körper als Anteil der halben Breite. Nicht maßstäblich, aber ein größerer Winkel steht weiter auseinander.
    static func reach(_ kind: AspectKind?) -> CGFloat {
        switch kind {
        case .conjunction: return 0
        case .sextile: return 0.46
        case .square, .none: return 0.5
        case .trine: return 0.58
        case .opposition: return 0.66
        }
    }

    /// Höhe des Bogens bei `u`: 0 in der Mitte, 1 am Bildrand.
    private static func drop(_ u: CGFloat, _ fall: CGFloat) -> CGFloat { fall * abs(u * u * u) }

    /// `scale`: wie viel größer die Schrift ist als üblich.
    init(scene: StageScene, words: StageWords, size: CGSize, scale: CGFloat) {
        self.size = size
        let middle: CGFloat = size.width / 2
        let radius: CGFloat = min(36, size.height * 0.175)
        let crown: CGFloat = radius + 8
        let depth: CGFloat = max(0, size.height - crown)
        top = crown
        fall = depth
        let isLarge: Bool = size.height >= 160
        let nameSize: CGFloat = (isLarge ? 17 : 16) * scale
        let noteSize: CGFloat = (isLarge ? 14 : 13) * scale

        let small: CGFloat = radius * 0.78
        let wish: CGFloat = Self.reach(scene.kind) * middle
        // „Gleiche Stelle“: dicht nebeneinander, nie übereinander. Saturns Ring ragt über die Kugel hinaus.
        let half: CGFloat = max(wish, (radius + small * (scene.natal == .saturn ? 1.75 : 1) + 8) / 2)
        let y: CGFloat = crown + Self.drop(half / middle, depth)
        let left = StageDisc(center: CGPoint(x: middle - half, y: y), radius: radius)
        let right = StageDisc(center: CGPoint(x: middle + half, y: y), radius: small)
        sky = left
        birth = right

        var found: [StageLabel] = []
        let room: CGFloat = middle - Ink.gutter - 6
        let labelTop: CGFloat = y + radius + 6
        func put(_ role: StageLabel.Role, _ lines: [StageLine], under x: CGFloat, from low: CGFloat, to high: CGFloat) {
            let width: CGFloat = lines.map(\.box.width).max() ?? 0
            let height: CGFloat = lines.reduce(0) { $0 + $1.box.height }
            let start: CGFloat = min(max(x - width / 2, low), high - width)
            found.append(StageLabel(role: role, rect: CGRect(x: start, y: labelTop, width: width, height: height), lines: lines))
        }
        put(.sky, [StageLine.fitting(words.sky, size: nameSize, isStrong: true, width: room)], under: left.center.x, from: Ink.gutter, to: middle - 6)
        var names: [StageLine] = [StageLine.fitting(words.birth, size: nameSize, isStrong: true, width: room)]
        if let origin = words.origin { names.append(StageLine.fitting(origin, size: noteSize, isStrong: false, width: room)) }
        put(.birth, names, under: right.center.x, from: middle + 6, to: size.width - Ink.gutter)

        // Anfang und Ende der Linie; stehen die Körper dicht beieinander, gibt es keine.
        let start = CGPoint(x: left.box.maxX + 7, y: y)
        let end = CGPoint(x: right.box.minX - (scene.natal == .saturn ? small * 0.75 + 5 : 7), y: y)
        link = end.x - start.x > 20 ? Link(from: start, to: end) : nil
        if let word = words.word {
            let line = StageLine.fitting(word, size: nameSize, isStrong: true, width: end.x - start.x)
            let center: CGFloat = (start.x + end.x) / 2
            let place = CGRect(x: center - line.box.width / 2, y: y + 4, width: line.box.width, height: line.box.height)
            found.append(StageLabel(role: .word, rect: place, lines: [line]))
        }
        labels = found
    }

    /// Der Bogen von Horizont zu Horizont.
    var bow: Path {
        var path = Path()
        for i in 0...80 {
            let u: CGFloat = CGFloat(i) / 40 - 1
            let point = CGPoint(x: size.width / 2 * (1 + u), y: top + Self.drop(u, fall))
            if i == 0 { path.move(to: point) } else { path.addLine(to: point) }
        }
        return path
    }
}

/// Das Bild über die ganze Breite, jeden Tag gleich hoch: oben der Himmel, unter dem Horizont der Satz.
struct AngleStage: View {
    let scene: StageScene
    let words: StageWords
    let room: TodayRoom

    private static let ground = Ink.dynamic(0xE9EDF7, 0x1D2342)
    private static let good = Color(hex: 0xAFC0FF)
    /// Nicht orange: Das ist die Geburt. Angespannt ist die Linie auch gestrichelt, nicht nur anders gefärbt.
    private static let tense = Color(hex: 0xF3B3DC)
    private static let birthOnSky = Color(hex: 0xFF9A57)

    private var scale: CGFloat { min(InkFont.scaled(17) / 17, room.isBig ? 1.3 : 1.15) }

    var body: some View {
        VStack(spacing: 0) {
            Canvas { context, size in
                draw(context, SkySketch(scene: scene, words: words, size: size, scale: scale))
            }
            .frame(height: room.sky)
            .background(Ink.sky)
            caption
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(words.spoken)
        .accessibilityAddTraits(.isImage)
    }

    /// Wird nie gekürzt; nur bei sehr großer Schrift wächst der Boden mit.
    private var caption: some View {
        Text(words.sentence ?? "")
            .font(InkFont.text(room.isCompact ? 15 : 16, weight: .semibold))
            .foregroundStyle(Ink.ink)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Ink.gutter)
            .padding(.vertical, 4)
            .frame(maxWidth: .infinity, minHeight: room.ground)
            .background(Self.ground)
    }

    private static func circle(_ disc: StageDisc) -> Path { Path(ellipseIn: disc.box) }

    private func draw(_ context: GraphicsContext, _ sketch: SkySketch) {
        context.stroke(sketch.bow, with: .color(Ink.skyMute.opacity(0.45)), style: StrokeStyle(lineWidth: 1.5, lineCap: .round, dash: [1, 6]))
        let tint: Color = scene.isTense ? Self.tense : Self.good
        if scene.kind != nil, let link = sketch.link {
            var line = Path()
            line.move(to: link.from)
            line.addLine(to: link.to)
            context.stroke(line, with: .color(tint), style: StrokeStyle(lineWidth: 3, lineCap: .round, dash: scene.isTense ? [7, 7] : []))
        }
        Self.drawBody(context, scene.transiting, sketch.sky, look: scene.look)
        drawBirth(context, sketch.birth)
        for label in sketch.labels { drawLabel(context, label, tint: tint) }

        let note = Text(T("stage.sketch")).font(.system(size: 12 * scale)).foregroundColor(Ink.skyMute)
        context.draw(note, at: CGPoint(x: sketch.size.width - Ink.gutter, y: 8), anchor: .topTrailing)
    }

    private func drawBirth(_ context: GraphicsContext, _ disc: StageDisc) {
        guard let natal = scene.natal else {
            context.fill(Self.circle(disc), with: .color(Ink.sky))
            context.stroke(Self.circle(disc), with: .color(Ink.birth), style: StrokeStyle(lineWidth: 3, dash: [5, 4]))
            return
        }
        Self.drawBody(context, natal, disc, look: Self.full(scene.look))
    }

    /// Die Phase bei der Geburt ist hier nicht gerechnet: Der Geburtsmond ist eine volle Scheibe.
    fileprivate static func full(_ look: MoonLook) -> MoonLook {
        var full = look
        full.illuminated = 1
        return full
    }

    fileprivate static func drawBody(_ context: GraphicsContext, _ body: Planet, _ disc: StageDisc, look: MoonLook, hasGlow: Bool = true) {
        let c = disc.center, r = disc.radius
        switch body {
        case .moon:
            MoonDisc.draw(in: context, center: c, radius: r, look: look)
        case .sun:
            if hasGlow { PlanetBall.glow(context, at: c, radius: r * 1.5, color: Color(hex: 0xFFE9A8), strength: 0.6) }
            let shade = Gradient(colors: [Color(hex: 0xFFF6D6), Color(hex: 0xF6C643)])
            context.fill(circle(disc), with: .radialGradient(shade, center: c, startRadius: 0, endRadius: r))
        default:
            // `PlanetBall` zeichnet Kugeln mit 8 Punkt Halbmesser; hier dieselben, nur größer.
            var layer = context
            layer.translateBy(x: c.x, y: c.y)
            layer.scaleBy(x: r / 8, y: r / 8)
            PlanetBall.draw(body, in: layer, at: .zero, isNaked: true, hasGlow: hasGlow)
        }
    }

    private func drawLabel(_ context: GraphicsContext, _ label: StageLabel, tint: Color) {
        var y: CGFloat = label.rect.minY
        for (index, line) in label.lines.enumerated() {
            let height: CGFloat = line.box.height
            let color: Color
            switch label.role {
            case .sky: color = Ink.onSky
            case .word: color = tint
            case .birth: color = index == 0 ? Self.birthOnSky : Ink.skyMute
            }
            let text = Text(line.text).font(line.font).foregroundColor(color)
            context.draw(text, at: CGPoint(x: label.rect.midX, y: y + height / 2), anchor: .center)
            y += height
        }
    }
}

/// Die zwei Tage ohne Linie: der Mond groß auf dunklem Grund, daneben, was heute ist. Bei „gleiche Stelle“ liegt der Geburtsplanet als
/// Kugel halb auf dem Rand des Monds, so erkennt man beide; daneben beide Namen und ein Satz, was „gleiche Stelle“ heißt. Kein Horizont, keine Linie: Hier gibt es nichts zu messen.
struct MoonBlock: View {
    struct Line: Hashable {
        let text: String
        var isBirth = false
    }

    let title: String
    /// Ohne Geburtsplaneten ist es ein Satz, sonst die Legende mit Zeichen.
    let lines: [Line]
    /// Nur bei „gleiche Stelle“: „Der Mond steht heute dort, wo Mars bei deiner Geburt stand.“
    var why: String?
    /// nil am ruhigen Tag.
    var planet: Planet?
    var transiting: Planet = .moon
    let look: MoonLook
    /// Name der Mondphase, nur für VoiceOver.
    var phase: String?
    let room: TodayRoom

    /// „gleiche Stelle“.
    static func same(_ scene: AngleScene, room: TodayRoom) -> MoonBlock {
        // Steht ein Körper auf seiner eigenen Stelle, hießen beide gleich; dann steht dabei, welcher welcher ist.
        let isOwn: Bool = scene.transiting == scene.natal
        let sky: String = TransitText.body(scene.transiting), birth: String = TransitText.body(scene.natal)
        return MoonBlock(title: T("word.conjunction").firstUpper,
                  lines: [Line(text: isOwn ? T("stage.today", sky) : sky), Line(text: isOwn ? T("stage.atbirth") : birth, isBirth: true)],
                  why: T("stage.same.why", T("the.\(scene.transiting.rawValue)"), T("the.\(scene.natal.rawValue)")).firstUpper,
                  planet: scene.natal, transiting: scene.transiting, look: scene.moon, room: room)
    }

    /// „Ruhiger Mond“.
    static func quiet(at date: Date, place: SkyPlace, room: TodayRoom) -> MoonBlock {
        MoonBlock(title: T("stage.quiet"), lines: [Line(text: T("stage.quiet.why"))], look: MoonLook(at: date, place: place),
                  phase: T(MoonPhase(at: date).name.key), room: room)
    }

    /// „Gleiche Stelle“ ist so hoch wie die Skizze; der ruhige Tag mindestens so hoch, dass der Mond seine ganze Spalte füllt.
    /// Auf dem SE reicht weniger: Dort soll der Knopf ohne Rollen zu sehen sein, und der Mond wirkt auch so groß.
    private var least: CGFloat { isQuiet ? Self.quietHeight(room) : room.stage }
    static func quietHeight(_ room: TodayRoom) -> CGFloat { room.isCompact ? 104 : quietMoon(room) + 40 }
    /// Durchmesser des Monds am ruhigen Tag, wenn die Höhe reicht.
    static func quietMoon(_ room: TodayRoom) -> CGFloat { (room.width * 0.44).rounded() - Ink.gutter - gap }
    private var isQuiet: Bool { planet == nil }
    /// Spalte des Monds samt Seitenrand und Abstand zur Schrift.
    private var moonSide: CGFloat { (room.width * (isQuiet ? 0.44 : 0.53)).rounded() }
    private static let gap: CGFloat = 14
    private var textWidth: CGFloat { room.isBig ? room.width - 2 * Ink.gutter : room.width - moonSide - Ink.gutter }
    /// Kleine iPhones: Titel und Legende passen neben den Mond, ohne dass das Bild wächst.
    private var isNarrow: Bool { room.viewport < 700 }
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
                    .frame(maxWidth: .infinity, minHeight: least, maxHeight: .infinity, alignment: .leading)
                    .background { GeometryReader { geo in moon(geo.size) } }
            }
        }
        .background(Ink.sky)
        .clipped()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
        .accessibilityAddTraits(.isImage)
    }

    var spoken: String {
        // Der Satz nennt beide Körper, die Legende wäre doppelt.
        let all: [String] = [title] + (why.map { [$0] } ?? lines.map(\.text)) + [phase ?? ""]
        return all.filter { !$0.isEmpty }.joined(separator: ", ")
    }

    private func moon(_ size: CGSize) -> some View {
        let column: CGFloat = moonSide - Ink.gutter - Self.gap
        let side: CGFloat = max(0, min(column, size.height - 2 * air))
        return disc(side).position(x: Ink.gutter + column / 2, y: size.height / 2)
    }

    @ViewBuilder private func disc(_ side: CGFloat) -> some View {
        if let planet {
            pair(planet, side: side)
        } else {
            MoonDisc(look: look).frame(width: side, height: side)
        }
    }

    /// Mond und Geburtsplanet im Quadrat `side`: Der Planet liegt rechts unten halb auf dem Rand des Monds und ragt wenig über das Quadrat
    /// hinaus. Saturn ist kleiner und sitzt weiter innen, weil sein Ring übersteht.
    static func places(_ side: CGFloat, planet: Planet) -> (sky: StageDisc, birth: StageDisc) {
        let isSaturn: Bool = planet == .saturn
        let spot = isSaturn ? CGPoint(x: side * 0.74, y: side * 0.84) : CGPoint(x: side * 0.82, y: side * 0.82)
        return (StageDisc(center: CGPoint(x: side / 2, y: side / 2), radius: side * 0.49), StageDisc(center: spot, radius: side * (isSaturn ? 0.17 : 0.22)))
    }

    /// Ein dunkler Rand trennt die Kugel vom Mond. Die Zeichenfläche ist größer als das Bild, damit der Lichthof nicht abbricht.
    private func pair(_ planet: Planet, side: CGFloat) -> some View {
        Canvas { context, _ in
            var layer = context
            layer.translateBy(x: side * 0.25, y: side * 0.25)
            let place = Self.places(side, planet: planet)
            AngleStage.drawBody(layer, transiting, place.sky, look: look)
            let gap = StageDisc(center: place.birth.center, radius: place.birth.radius + 4)
            layer.fill(Path(ellipseIn: gap.box), with: .color(Ink.sky))
            if planet == .saturn {
                // Auch der helle Ring braucht auf dem hellen Mond einen dunklen Rand.
                let wide: CGFloat = place.birth.radius * 1.86 + 3, high: CGFloat = place.birth.radius * 0.66 + 3
                let turn = CGAffineTransform(translationX: place.birth.center.x, y: place.birth.center.y).rotated(by: -20 * .pi / 180)
                layer.fill(Path(ellipseIn: CGRect(x: -wide, y: -high, width: 2 * wide, height: 2 * high)).applying(turn), with: .color(Ink.sky))
            }
            AngleStage.drawBody(layer, planet, place.birth, look: AngleStage.full(look), hasGlow: false)
        }
        .frame(width: side * 1.5, height: side * 1.5)
        .frame(width: side, height: side)
    }

    /// Zeichen vor der Legende: weißer Punkt für heute, für die Geburt dieselbe Kugel in klein.
    private func mark(isBirth: Bool) -> some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            if isBirth, let planet {
                AngleStage.drawBody(context, planet, StageDisc(center: center, radius: planet == .saturn ? 4.5 : 6), look: AngleStage.full(look), hasGlow: false)
            } else {
                context.fill(Path(ellipseIn: StageDisc(center: center, radius: 5).box), with: .color(Ink.onSky))
            }
        }
        .frame(width: Self.markSize, height: Self.markSize)
    }
    private static let markSize: CGFloat = 18

    private var words: some View {
        let big: CGFloat = isQuiet ? (room.isCompact ? 26 : 28) : (isNarrow ? 24 : 28)
        // „Gleiche Stelle“ bleibt in einer Zeile, darunter braucht der Satz den Platz.
        let whole: String = isQuiet ? title : title.replacingOccurrences(of: " ", with: "\u{00A0}")
        let titleSize: CGFloat = Self.fit(whole, size: big, weight: .semibold, width: textWidth)
        let small: CGFloat = room.isCompact || (!isQuiet && isNarrow) ? 15 : 16
        // Zeichen und Abstand gehören zur Zeile.
        let lineWidth: CGFloat = isQuiet ? textWidth : textWidth - Self.markSize - 7
        return VStack(alignment: .leading, spacing: isQuiet ? 4 : 6) {
            Text(whole)
                .font(.system(size: titleSize, weight: .semibold))
                .tracking(-0.5)
                .foregroundStyle(Ink.onSky)
                .padding(.bottom, isQuiet ? 0 : 4)
            ForEach(lines, id: \.self) { line in
                let size: CGFloat = Self.fit(line.text, size: small, weight: .semibold, width: lineWidth)
                if isQuiet {
                    Text(line.text).font(.system(size: size)).foregroundStyle(Ink.skyMute)
                } else {
                    HStack(alignment: .firstTextBaseline, spacing: 7) {
                        mark(isBirth: line.isBirth).alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] + size * 0.35 }
                        Text(line.text).font(.system(size: size, weight: .semibold)).foregroundStyle(line.isBirth ? Color(hex: 0xFF9A57) : Ink.onSky)
                    }
                }
            }
            if let why {
                Text(why)
                    .font(.system(size: whySize(why, titleSize: titleSize, lineSize: small, lineWidth: lineWidth)))
                    .foregroundStyle(Ink.onSky)
                    .padding(.top, 2)
            }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }

    /// So groß, dass Titel, Legende und Satz in die feste Höhe des Bilds passen; erst bei sehr großer Schrift wächst es mit.
    private func whySize(_ why: String, titleSize: CGFloat, lineSize: CGFloat, lineWidth: CGFloat) -> CGFloat {
        var size: CGFloat = InkFont.scaled(lineSize)
        guard !room.isBig else { return size }
        var used: CGFloat = Self.tall(title, size: titleSize, weight: .semibold, width: .greatestFiniteMagnitude) + 4
        for line in lines {
            let fitted: CGFloat = Self.fit(line.text, size: lineSize, weight: .semibold, width: lineWidth)
            used += max(Self.tall(line.text, size: fitted, weight: .semibold, width: lineWidth), Self.markSize) + 6
        }
        // 20 Rand, 8 Abstand vor dem Satz, 4 Luft.
        let free: CGFloat = room.stage - used - 32
        while size > 12, Self.tall(why, size: size, weight: .regular, width: textWidth) > free { size -= 0.5 }
        return size
    }

    private static func tall(_ text: String, size: CGFloat, weight: UIFont.Weight, width: CGFloat) -> CGFloat {
        let box = CGSize(width: width, height: .greatestFiniteMagnitude)
        let font = UIFont.systemFont(ofSize: size, weight: weight)
        return ceil((text as NSString).boundingRect(with: box, options: [.usesLineFragmentOrigin, .usesFontLeading], attributes: [.font: font], context: nil).height)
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

/// „Wie war dein Tag?“: öffnet dieselbe Wahl wie das Plus im Tagebuch, Foto oder nur Text.
struct DayEntryMenu: View {
    let onPhoto: () -> Void
    let onText: () -> Void

    var body: some View {
        Menu {
            Button { onPhoto() } label: { Label(T("today.diary.photo"), systemImage: "camera") }
            Button { onText() } label: { Label(T("today.diary.text"), systemImage: "square.and.pencil") }
        } label: {
            Text(T("diary.mood"))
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
        .accessibilityHint(T("diary.add"))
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

    /// Weicher Rand über der Leiste (`fadesIntoTabBar`).
    static let fade: CGFloat = 28

    /// Höhe des Bilds. Sie hängt nur vom iPhone ab, nicht vom Tag: Winkel und „gleiche Stelle“ sind gleich hoch. Der ruhige Tag ist flacher (`QuietScreen`).
    var stage: CGFloat {
        if isBig { return 250 }
        return isCompact ? 174 : min(255, max(182, viewport - 490)).rounded()
    }
    /// Der Boden unter dem Horizont: zwei Zeilen Schrift.
    var ground: CGFloat { isCompact ? 46 : 54 }
    var sky: CGFloat { stage - ground }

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

/// Der erste Ausschnitt: Titel, Bild, alles bis zum Schutzhinweis. Er reicht immer bis zum weichen Rand über der Menüleiste; freier Platz
/// geht an die `Spacer` darin, und was danach kommt, beginnt erst darunter. Ist der Inhalt höher, rollt die Seite.
struct FirstScreen<Content: View>: View {
    let room: TodayRoom
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) { content }
            .frame(maxWidth: .infinity, minHeight: room.viewport - TodayRoom.fade, alignment: .topLeading)
    }
}

/// Der erste Ausschnitt am ruhigen Tag: Titel, flaches Bild, alles bis zum Schutzhinweis, dann das Tagebuch. Das Bild bekommt die Höhe, die
/// übrig bleibt, und das Tagebuch steht im ersten Ausschnitt, wenn es ganz hineinpasst, sonst ganz darunter: nie angeschnitten.
struct QuietScreen: Layout {
    let room: TodayRoom
    /// Solange sie gleich bleibt, behält das Bild seine Höhe, auch wenn darunter ein Tipp aufklappt.
    let id: String

    /// So weit unter dem ersten Ausschnitt beginnt das Tagebuch, das nicht mehr hineinpasst.
    static let drop: CGFloat = 12

    struct Fit: Equatable {
        var stage: CGFloat
        /// Das Tagebuch steht im ersten Ausschnitt.
        var holdsExtra: Bool
    }

    struct Memory {
        var key = ""
        var fits: [CGFloat: Fit] = [:]
    }

    /// Höhe des Bilds, wenn Titel und Rest zusammen `others` hoch sind. `extra`: Höhe des Tagebuchs. Kleiner als sein Inhalt (`least`)
    /// wird das Bild nie, und nie höher als die halbe Breite, sonst steht der Mond im Leeren.
    static func fit(_ room: TodayRoom, others: CGFloat, extra: CGFloat? = nil, least: CGFloat) -> Fit {
        let low: CGFloat = least
        let high: CGFloat = max(low, (room.width * 0.5).rounded())
        let free: CGFloat = room.viewport - TodayRoom.fade - others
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
        let limit: CGFloat = room.viewport - TodayRoom.fade
        var holds = false
        if heights.count > 1 {
            let extra: CGFloat? = heights.count > 3 ? heights[3] : nil
            let key = "\(id) \(room.viewport) \(room.isBig) \(extra ?? 0)"
            if cache.key != key { cache = Memory(key: key) }
            let others: CGFloat = heights[0] + heights.dropFirst(2).prefix(1).reduce(0, +)
            let low: CGFloat = heights[1].rounded(.up)
            let fit: Fit = cache.fits[width] ?? Self.fit(room, others: others, extra: extra, least: low)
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
