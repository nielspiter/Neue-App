import SwiftUI
import UIKit
import PhotoCore

/// Bild der neuen Gestaltung von „Heute“ (`LookVariant.bold`): eine Skizze des Himmels. Über dem Horizont spannt sich ein Bogen, darauf
/// stehen der Himmelskörper von heute und die Stelle bei der Geburt, beide mit Namen; eine Linie mit einem Wort verbindet sie, und unter dem
/// Horizont steht derselbe Zusammenhang als ganzer Satz. Die Abstände sind nicht maßstäblich (das Wort „Skizze“ steht im Bild): Nur die
/// Reihenfolge stimmt, ein größerer Winkel steht weiter auseinander. Die gerechneten Winkel zeigt „So gerechnet“ (`AngleDome`).
struct StageScene: Equatable {
    var transiting: Planet = .moon
    /// nil am ruhigen Tag und solange die Geburtsdaten fehlen.
    var natal: Planet?
    var kind: AspectKind?
    var look: MoonLook
    /// Geburtsdaten fehlen noch: Die Stelle ist nur ein offener Ring.
    var isOpen = false

    var hasBirth: Bool { natal != nil || isOpen }
    var isTense: Bool { kind?.isTense ?? false }

    init(_ scene: AngleScene) {
        transiting = scene.transiting
        natal = scene.natal
        kind = scene.kind
        look = scene.moon
    }

    private init(look: MoonLook, isOpen: Bool) {
        self.look = look
        self.isOpen = isOpen
    }

    /// Kein Winkel heute: der Mond allein auf seinem Bogen.
    static func quiet(at date: Date, place: SkyPlace) -> StageScene { StageScene(look: MoonLook(at: date, place: place), isOpen: false) }

    /// Erklärbild, solange die Geburtsdaten fehlen.
    static func welcome(at date: Date) -> StageScene { StageScene(look: MoonLook(at: date), isOpen: true) }
}

/// Alle Worte im Bild. Grad und Jahr stehen nur in „So gerechnet“.
struct StageWords: Equatable {
    /// „Mond heute“.
    var sky: String
    /// „Saturn“, darunter `origin`: „bei deiner Geburt“.
    var birth: String?
    var origin: String?
    /// „günstig“ oder „angespannt“ an der Linie; bei „gleiche Stelle“ gibt es keine Linie.
    var word: String?
    /// Der ganze Satz unter dem Horizont; nil nur, solange die Geburtsdaten fehlen.
    var sentence: String?

    init(_ scene: AngleScene) {
        sky = T("stage.today", TransitText.body(scene.transiting))
        birth = TransitText.body(scene.natal)
        origin = T("stage.atbirth")
        word = Self.word(scene.kind)
        sentence = Self.sentence(scene.transiting, scene.kind, scene.natal)
    }

    private init(sky: String, birth: String?, sentence: String?) {
        self.sky = sky
        self.birth = birth
        self.sentence = sentence
    }

    static var welcome: StageWords { StageWords(sky: T("welcome.moon"), birth: T("welcome.birth"), sentence: nil) }
    static var quiet: StageWords { StageWords(sky: T("stage.today", TransitText.body(.moon)), birth: nil, sentence: T("stage.quiet.why")) }

    static func word(_ kind: AspectKind) -> String? {
        switch kind {
        case .conjunction: return nil
        case .sextile, .trine: return T("word.trine.short")
        case .square, .opposition: return T("stage.tense")
        }
    }

    /// „Der Mond und Saturn stehen günstig zueinander.“ Steht ein Körper zu seiner eigenen Stelle, heißt es „Mond heute und Mond bei deiner Geburt“.
    static func sentence(_ transiting: Planet, _ kind: AspectKind, _ natal: Planet) -> String {
        let isOwn: Bool = transiting == natal
        let first: String = isOwn ? T("stage.today", TransitText.body(transiting)) : T("the.\(transiting.rawValue)")
        let second: String = isOwn ? T("proof.birth", TransitText.body(natal)) : T("the.\(natal.rawValue)")
        switch kind {
        case .conjunction: return T("stage.line.same", T("the.\(transiting.rawValue)"), T("the.\(natal.rawValue)")).firstUpper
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
    let birth: StageDisc?
    let labels: [StageLabel]
    struct Link: Equatable {
        let from: CGPoint
        let to: CGPoint
    }
    /// Linie zwischen den Körpern; nil, wenn sie dicht beieinander stehen oder der Mond allein ist.
    let link: Link?
    /// Scheitel des Bogens und wie tief er bis zum Bildrand fällt (bis auf den Horizont).
    private let top: CGFloat
    private let fall: CGFloat

    /// Halber Abstand der beiden Körper als Anteil der halben Breite. Nicht maßstäblich, aber ein größerer Winkel steht weiter auseinander.
    static func reach(_ kind: AspectKind?) -> CGFloat {
        switch kind {
        case .conjunction: return 0
        case .sextile: return 0.42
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

        // Am ruhigen Tag steht der Mond allein in der Mitte.
        guard scene.hasBirth else {
            sky = StageDisc(center: CGPoint(x: middle, y: crown), radius: radius)
            birth = nil
            link = nil
            let line = StageLine.fitting(words.sky, size: nameSize, isStrong: true, width: size.width - 2 * Ink.gutter)
            let place = CGRect(x: middle - line.box.width / 2, y: crown + radius + 6, width: line.box.width, height: line.box.height)
            labels = [StageLabel(role: .sky, rect: place, lines: [line])]
            return
        }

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
        var names: [StageLine] = [StageLine.fitting(words.birth ?? "", size: nameSize, isStrong: true, width: room)]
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

/// Das Bild über die ganze Breite, in jedem Zustand gleich hoch: oben der Himmel, unter dem Horizont der Satz.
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
        drawBody(context, scene.transiting, sketch.sky, look: scene.look)
        if let birth = sketch.birth { drawBirth(context, birth) }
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
        // Die Phase bei der Geburt ist hier nicht gerechnet: Der Geburtsmond ist eine volle Scheibe.
        var full = scene.look
        full.illuminated = 1
        drawBody(context, natal, disc, look: full)
    }

    private func drawBody(_ context: GraphicsContext, _ body: Planet, _ disc: StageDisc, look: MoonLook) {
        let c = disc.center, r = disc.radius
        switch body {
        case .moon:
            MoonDisc.draw(in: context, center: c, radius: r, look: look)
        case .sun:
            PlanetBall.glow(context, at: c, radius: r * 1.5, color: Color(hex: 0xFFE9A8), strength: 0.6)
            let shade = Gradient(colors: [Color(hex: 0xFFF6D6), Color(hex: 0xF6C643)])
            context.fill(Self.circle(disc), with: .radialGradient(shade, center: c, startRadius: 0, endRadius: r))
        default:
            // `PlanetBall` zeichnet Kugeln mit 8 Punkt Halbmesser; hier dieselben, nur größer.
            var layer = context
            layer.translateBy(x: c.x, y: c.y)
            layer.scaleBy(x: r / 8, y: r / 8)
            PlanetBall.draw(body, in: layer, at: .zero, isNaked: true)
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

    /// Höhe des Bilds. Sie hängt nur vom iPhone ab, nicht vom Tag: Winkel, „gleiche Stelle“ und ruhiger Tag sind gleich hoch.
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
