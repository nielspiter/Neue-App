import SwiftUI
import UIKit
import PhotoCore

/// Bild der neuen Gestaltung von „Heute“ (`LookVariant.bold`): der Nachthimmel bis hinter die Uhr (`TodaySky`), darin der Himmelskörper von
/// heute groß und angeschnitten und die Stelle bei der Geburt. „Gleiche Stelle“: Der Geburtsplanet liegt auf dem Rand des Monds. Sonst steht
/// er links davon, und eine Linie verbindet beide. Die Abstände sind nicht maßstäblich (das steht im Bild): Nur die Reihenfolge stimmt, ein
/// größerer Winkel steht weiter auseinander. Die gerechneten Winkel zeigt „So gerechnet“ (`AngleDome`). Am ruhigen Tag steht der Mond allein.
struct StageScene: Equatable {
    var transiting: Planet = .moon
    /// nil, solange die Geburtsdaten fehlen, und am ruhigen Tag.
    var natal: Planet?
    var kind: AspectKind?
    var look: MoonLook
    /// Ruhiger Tag: nur der Mond.
    var isAlone = false

    var isTense: Bool { kind?.isTense ?? false }

    init(_ scene: AngleScene) {
        transiting = scene.transiting
        natal = scene.natal
        kind = scene.kind
        look = scene.moon
    }

    private init(look: MoonLook, isAlone: Bool) {
        self.look = look
        self.isAlone = isAlone
    }

    /// Erklärbild, solange die Geburtsdaten fehlen: Die Stelle ist nur ein offener Ring.
    static func welcome(at date: Date) -> StageScene { StageScene(look: MoonLook(at: date), isAlone: false) }

    /// Kein Winkel heute, oder ohne Ort: nur der Mond.
    static func quiet(at date: Date, place: SkyPlace?) -> StageScene {
        let look: MoonLook = place.map { MoonLook(at: date, place: $0) } ?? MoonLook(at: date)
        return StageScene(look: look, isAlone: true)
    }
}

/// Alle Worte zum Bild. Grad und Jahr stehen nur in „So gerechnet“.
struct StageWords: Equatable {
    /// „Mond heute“, auf dem Mond.
    var sky: String
    /// „Dein Saturn“, darunter `origin`: „bei deiner Geburt“. Bei „gleiche Stelle“ sagt das schon der Satz.
    var birth: String?
    var origin: String?
    /// „angespannt“ an der Linie, wenn sich beide gegenüberstehen. Sonst sagt es schon der Satz darunter, und zweimal wäre zu viel.
    var word: String?
    /// Der ganze Satz unter dem Himmel; nil nur, solange die Geburtsdaten fehlen.
    var sentence: String?
    /// „Gleiche Stelle“ oder die Mondphase, nur für VoiceOver.
    var unseen: String?

    init(_ scene: AngleScene) {
        let isMeeting: Bool = scene.kind == .conjunction
        sky = T("stage.today", TransitText.body(scene.transiting))
        birth = T("stage.your.\(scene.natal.rawValue)")
        origin = isMeeting ? nil : T("stage.atbirth")
        word = scene.kind == .opposition ? Self.word(scene.kind) : nil
        sentence = Self.sentence(scene.transiting, scene.kind, scene.natal)
        unseen = isMeeting ? T("word.conjunction").firstUpper : nil
    }

    private init(sky: String, birth: String?) {
        self.sky = sky
        self.birth = birth
    }

    static var welcome: StageWords { StageWords(sky: T("welcome.moon"), birth: T("welcome.birth")) }

    /// „Ruhiger Mond. Er trifft heute keinen deiner Geburtsplaneten.“
    static func quiet(at date: Date) -> StageWords {
        var words = StageWords(sky: T("stage.today", TransitText.body(.moon)), birth: nil)
        words.sentence = T("stage.quiet") + ". " + T("stage.quiet.why")
        words.unseen = T(MoonPhase(at: date).name.key)
        return words
    }

    static func word(_ kind: AspectKind) -> String? {
        switch kind {
        case .conjunction: return nil
        case .sextile, .trine: return T("word.trine.short")
        case .square, .opposition: return T("stage.tense")
        }
    }

    /// „Der Mond und Saturn stehen günstig zueinander.“ Steht ein Körper zu seiner eigenen Stelle, heißt es „Mond heute und Mond bei deiner Geburt“.
    static func sentence(_ transiting: Planet, _ kind: AspectKind, _ natal: Planet) -> String {
        if kind == .conjunction {
            return T("stage.same.why", T("the.\(transiting.rawValue)"), T("the.\(natal.rawValue)")).firstUpper
        }
        let isOwn: Bool = transiting == natal
        let first: String = isOwn ? T("stage.today", TransitText.body(transiting)) : T("the.\(transiting.rawValue)")
        let second: String = isOwn ? T("proof.birth", TransitText.body(natal)) : T("the.\(natal.rawValue)")
        let key: String
        switch kind {
        case .conjunction, .sextile, .trine: key = "stage.line.good"
        case .square: key = "stage.line.tense"
        case .opposition: key = "stage.line.opposite"
        }
        return T(key, first, second).firstUpper
    }

    /// Was VoiceOver zum Bild sagt; der Satz darunter wird für sich gelesen.
    var spoken: String {
        let born: String = [birth, origin].compactMap { $0 }.joined(separator: " ")
        return [unseen ?? "", sky, born, word ?? ""].filter { !$0.isEmpty }.joined(separator: ", ")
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

/// Name an einem Körper oder das Wort an der Linie, mit festem Platz.
struct StageLabel: Equatable {
    enum Role { case sky, birth, word, note }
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

/// Plätze im Himmel unter der Überschrift, ohne Oberfläche und darum prüfbar. Die Fläche beginnt erst unter dem Text: Der Mond kann
/// die Überschrift in keiner Sprache berühren.
struct SkyMap {
    let size: CGSize
    let sky: StageDisc
    /// nil, wenn der Mond allein steht.
    let birth: StageDisc?
    let labels: [StageLabel]
    struct Link: Equatable {
        let from: CGPoint
        let to: CGPoint
    }
    /// Linie zwischen den Körpern; nil bei „gleiche Stelle“ und am ruhigen Tag.
    let link: Link?

    /// Abstand der beiden Körper, 0 bis 1. Nicht maßstäblich, aber ein größerer Winkel steht weiter auseinander.
    static func reach(_ kind: AspectKind?) -> CGFloat {
        switch kind {
        case .conjunction: return 0
        case .sextile: return 0.2
        case .square, .none: return 0.45
        case .trine: return 0.7
        case .opposition: return 1
        }
    }

    /// So weit reicht ein Körper zur Seite: Saturns Ring ragt über die Kugel hinaus.
    static func side(_ planet: Planet?, _ radius: CGFloat) -> CGFloat { planet == .saturn ? radius * 1.9 : radius }

    /// `scale`: wie viel größer die Schrift ist als üblich.
    init(scene: StageScene, words: StageWords, size: CGSize, scale: CGFloat) {
        self.size = size
        let w: CGFloat = size.width
        let h: CGFloat = size.height
        let isMeeting: Bool = scene.kind == .conjunction
        let isLarge: Bool = h >= 190
        let nameSize: CGFloat = (isLarge ? 16 : 15) * scale
        let noteSize: CGFloat = (isLarge ? 14 : 13) * scale

        // Der Mond: rechts und unten angeschnitten. Mit einer Linie daneben ist er kleiner, damit sie Platz hat.
        let isWide: Bool = isMeeting || scene.isAlone
        let radius: CGFloat = isWide ? min(h * 0.72, w * 0.36) : min(h * 0.6, w * 0.27)
        let moonY: CGFloat = max(10 + radius, h - radius * 0.72)
        let moon = StageDisc(center: CGPoint(x: w - radius * 0.8, y: moonY), radius: radius)
        let moonLeft: CGFloat = moon.box.minX
        sky = moon

        // „Mond heute“ auf dem Mond, mit Abstand zur Unterkante.
        let wish = StageLine.fitting(words.sky, size: nameSize, isStrong: true, width: w * 0.6 - 20)
        let pillHeight: CGFloat = wish.box.height + 8
        let pillTop: CGFloat = h - min(30, h * 0.12) - pillHeight
        let pillRight: CGFloat = w - Ink.gutter
        /// So weit links darf das Schild beginnen.
        var pillLeft: CGFloat = Ink.gutter

        var found: [StageLabel] = []
        var disc: StageDisc?
        var line: Link?

        if isMeeting {
            let r: CGFloat = max(18, radius * (scene.natal == .saturn ? 0.2 : 0.25))
            let side: CGFloat = Self.side(scene.natal, r)
            var y: CGFloat = min(moonY + radius * 0.3, h - r - 14)
            // Kleiner Himmel: Der Planet steht über dem Schild, nicht daneben.
            let planetEnd: CGFloat = moonLeft + radius * 0.1 + side + 8
            let pillStart: CGFloat = pillRight - wish.box.width - 20
            let isTight: Bool = planetEnd > pillStart
            if isTight { y = min(y, pillTop - 4 - r) }
            let up: CGFloat = (y - moonY) / radius
            let across: CGFloat = radius * max(0, 1 - up * up).squareRoot()
            let center = CGPoint(x: moon.center.x - across, y: y)
            disc = StageDisc(center: center, radius: r)
            let name = StageLine.fitting(words.birth ?? "", size: nameSize, isStrong: true, width: moonLeft - 4 - Ink.gutter)
            let start: CGFloat = max(Ink.gutter, min(center.x - name.box.width / 2, moonLeft - 4 - name.box.width))
            let top: CGFloat = y - r - 4 - name.box.height
            let place = CGRect(x: start, y: top, width: name.box.width, height: name.box.height)
            found.append(StageLabel(role: .birth, rect: place, lines: [name]))
        } else if !scene.isAlone {
            let r: CGFloat = max(20, radius * 0.24)
            let side: CGFloat = Self.side(scene.natal, r)
            let room: CGFloat = moonLeft - 8 - Ink.gutter
            var names: [StageLine] = [StageLine.fitting(words.birth ?? "", size: nameSize, isStrong: true, width: room)]
            if let origin = words.origin { names.append(StageLine.fitting(origin, size: noteSize, isStrong: false, width: room)) }
            let width: CGFloat = names.map(\.box.width).max() ?? 0
            let height: CGFloat = names.reduce(0) { $0 + $1.box.height }

            let far: CGFloat = Ink.gutter + side
            let near: CGFloat = max(far + 24, moonLeft - 34 - side)
            let x: CGFloat = near + (far - near) * Self.reach(scene.kind)
            let y: CGFloat = max(10 + height + 6 + r, h * 0.42)
            let center = CGPoint(x: x, y: y)
            disc = StageDisc(center: center, radius: r)
            pillLeft = x + side + 8
            // Der Name steht über dem Planeten: Die Linie geht nach unten weg und läuft nie durch ihn hindurch.
            let start: CGFloat = max(Ink.gutter, min(x - width / 2, moonLeft - 8 - width))
            let place = CGRect(x: start, y: y - r - 6 - height, width: width, height: height)
            found.append(StageLabel(role: .birth, rect: place, lines: names))

            let dx: CGFloat = moon.center.x - x
            let dy: CGFloat = moonY - y
            let long: CGFloat = (dx * dx + dy * dy).squareRoot()
            let ux: CGFloat = dx / long
            let uy: CGFloat = dy / long
            let out: CGFloat = side + 7
            let rest: CGFloat = long - radius - 7
            let from = CGPoint(x: x + ux * out, y: y + uy * out)
            let to = CGPoint(x: x + ux * rest, y: y + uy * rest)
            line = Link(from: from, to: to)
            if let word = words.word {
                // Das Wort steht unter der Linie und darf auf jeder Seite 4 Punkte über ihre Enden hinaus: sonst wird „angespannt“ zu klein.
                let text = StageLine.fitting(word, size: nameSize, isStrong: true, width: to.x - from.x + 8)
                let middle = CGPoint(x: (from.x + to.x) / 2, y: (from.y + to.y) / 2)
                let drop: CGFloat = abs(dy / dx) * text.box.width / 2 + 5
                let left: CGFloat = min(middle.x - text.box.width / 2, moonLeft - 6 - text.box.width)
                let spot = CGRect(x: left, y: middle.y + drop, width: text.box.width, height: text.box.height)
                found.append(StageLabel(role: .word, rect: spot, lines: [text]))
                pillLeft = max(pillLeft, spot.maxX + 8)
            }
            let note = StageLine.fitting(T("stage.sketch"), size: 12 * scale, isStrong: false, width: moonLeft - Ink.gutter)
            let low = CGRect(x: Ink.gutter, y: h - 6 - note.box.height, width: note.box.width, height: note.box.height)
            found.append(StageLabel(role: .note, rect: low, lines: [note]))
            pillLeft = max(pillLeft, low.maxX + 8)
        }

        let pill = StageLine.fitting(words.sky, size: wish.size, isStrong: true, width: pillRight - pillLeft - 20)
        let pillWidth: CGFloat = pill.box.width + 20
        let badge = CGRect(x: pillRight - pillWidth, y: pillTop, width: pillWidth, height: pillHeight)
        found.append(StageLabel(role: .sky, rect: badge, lines: [pill]))
        birth = disc
        link = line
        labels = found
    }
}

/// Oberer Teil von „Heute“: Nachthimmel von ganz oben (hinter der Uhr) bis etwa zur halben Seite, darauf Datum und Überschrift, darunter das Bild.
struct TodaySky: View {
    var day: String?
    let headline: String
    let scene: StageScene
    let words: StageWords
    let room: TodayRoom
    @Environment(\.colorScheme) private var scheme

    /// Ganz oben, auch der Streifen hinter der Uhr: eine Farbe ohne Verlauf, damit beim Rollen keine Kante zu sehen ist.
    static let top = Color(hex: 0x141A42)
    private static let middle = Color(hex: 0x1B2358)
    private static let glow = Color(hex: 0x3A4AA0)
    private static let good = Color(hex: 0xAFC0FF)
    /// Nicht orange: Das ist die Geburt. Angespannt ist die Linie auch gestrichelt, nicht nur anders gefärbt.
    private static let tense = Color(hex: 0xF3B3DC)
    private static let birthOnSky = Color(hex: 0xFF9A57)
    private static let onMoon = Color(hex: 0x10153A)
    private static let quiet = Color(hex: 0xCBD3F3)

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            title
            picture
        }
        .background { backdrop }
        .clipped()
    }

    private var title: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let day { Text(day).font(InkFont.text(15)).foregroundStyle(Self.quiet) }
            Headline(text: headline, size: room.titleSize(headline), color: Ink.onSky)
        }
        .padding(.horizontal, Ink.gutter)
        .padding(.top, room.top + 8)
    }

    private var picture: some View {
        ZStack(alignment: .bottom) {
            Canvas { context, size in
                let map = SkyMap(scene: scene, words: words, size: size, scale: TodayRoom.scale(isBig: room.isBig))
                Self.drawBody(context, scene.transiting, map.sky, look: scene.look)
            }
            // Dunkles Aussehen: Himmel und Mond gehen weich in die Seite über.
            if scheme == .dark {
                LinearGradient(colors: [Ink.sheet.opacity(0), Ink.sheet], startPoint: .top, endPoint: .bottom).frame(height: 56)
            }
            Canvas { context, size in
                drawFront(context, SkyMap(scene: scene, words: words, size: size, scale: TodayRoom.scale(isBig: room.isBig)))
            }
        }
        .frame(maxWidth: .infinity, minHeight: room.leastPicture, maxHeight: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(words.spoken)
        .accessibilityAddTraits(.isImage)
    }

    // MARK: Himmel

    /// Ruhige Zufallszahl zwischen 0 und 1, für denselben Stern immer dieselbe.
    private static func chance(_ index: Int, _ salt: Double) -> CGFloat {
        let value: Double = sin(Double(index) * 12.9898 + salt) * 43_758.5453
        return CGFloat(value - value.rounded(.down))
    }

    /// Verlauf, heller Schein um den Mond und kleine Sterne (Schmuck, keine gerechneten; die echten zeigt „Himmel“).
    private var backdrop: some View {
        let top: CGFloat = room.top
        return Canvas { context, size in
            let page = Path(CGRect(origin: .zero, size: size))
            context.fill(page, with: .color(Self.top))
            let high: CGFloat = max(1, size.height - top)
            let under = Path(CGRect(x: 0, y: top, width: size.width, height: high))
            let down = Gradient(colors: [Self.top, Self.middle])
            context.fill(under, with: .linearGradient(down, startPoint: CGPoint(x: 0, y: top), endPoint: CGPoint(x: 0, y: size.height)))
            // Der Schein endet unter der Uhr.
            let center = CGPoint(x: size.width * 0.74, y: top + high * 0.62)
            let wide: CGFloat = high * 0.62
            let shine = Gradient(colors: [Self.glow.opacity(0.85), Self.glow.opacity(0)])
            context.fill(under, with: .radialGradient(shine, center: center, startRadius: 0, endRadius: wide))
            for index in 1...48 {
                let x: CGFloat = Self.chance(index, 1) * size.width
                let y: CGFloat = top + 4 + Self.chance(index, 2) * (high - 8)
                let dot: CGFloat = Self.chance(index, 3) > 0.7 ? 2 : 1.2
                let light: Double = 0.2 + 0.4 * Double(Self.chance(index, 4))
                let star = Path(ellipseIn: CGRect(x: x, y: y, width: dot, height: dot))
                context.fill(star, with: .color(Color.white.opacity(light)))
            }
        }
        .accessibilityHidden(true)
    }

    // MARK: Körper, Linie, Namen

    private static func circle(_ disc: StageDisc) -> Path { Path(ellipseIn: disc.box) }

    private func drawFront(_ context: GraphicsContext, _ map: SkyMap) {
        let tint: Color = scene.isTense ? Self.tense : Self.good
        if scene.kind != nil, let link = map.link {
            var line = Path()
            line.move(to: link.from)
            line.addLine(to: link.to)
            context.stroke(line, with: .color(tint), style: StrokeStyle(lineWidth: 3, lineCap: .round, dash: scene.isTense ? [7, 7] : []))
        }
        if let disc = map.birth { drawBirth(context, disc, moon: map.sky) }
        for label in map.labels { drawLabel(context, label, tint: tint) }
    }

    private func drawBirth(_ context: GraphicsContext, _ disc: StageDisc, moon: StageDisc) {
        guard let natal = scene.natal else {
            context.stroke(Self.circle(disc), with: .color(Ink.birth), style: StrokeStyle(lineWidth: 3, dash: [5, 4]))
            return
        }
        if scene.kind == .conjunction { drawGap(context, disc, natal: natal, moon: moon) }
        Self.drawBody(context, natal, disc, look: Self.full(scene.look))
    }

    /// Ein dunkler Rand trennt die Kugel vom Mond, auch Saturns hellen Ring. Nur auf dem Mond: Daneben ist es schon dunkel.
    private func drawGap(_ context: GraphicsContext, _ disc: StageDisc, natal: Planet, moon: StageDisc) {
        var layer = context
        layer.clip(to: Self.circle(moon))
        let around = StageDisc(center: disc.center, radius: disc.radius + 4)
        layer.fill(Self.circle(around), with: .color(Self.middle))
        guard natal == .saturn else { return }
        let wide: CGFloat = disc.radius * 1.86 + 3
        let high: CGFloat = disc.radius * 0.66 + 3
        let turn = CGAffineTransform(translationX: disc.center.x, y: disc.center.y).rotated(by: -20 * .pi / 180)
        let ring = Path(ellipseIn: CGRect(x: -wide, y: -high, width: 2 * wide, height: 2 * high))
        layer.fill(ring.applying(turn), with: .color(Self.middle))
    }

    /// Die Phase bei der Geburt ist hier nicht gerechnet: Der Geburtsmond ist eine volle Scheibe.
    private static func full(_ look: MoonLook) -> MoonLook {
        var full = look
        full.illuminated = 1
        return full
    }

    private static func drawBody(_ context: GraphicsContext, _ body: Planet, _ disc: StageDisc, look: MoonLook) {
        let c: CGPoint = disc.center
        let r: CGFloat = disc.radius
        switch body {
        case .moon:
            MoonDisc.draw(in: context, center: c, radius: r, look: look)
        case .sun:
            let shade = Gradient(colors: [Color(hex: 0xFFF6D6), Color(hex: 0xF6C643)])
            context.fill(circle(disc), with: .radialGradient(shade, center: c, startRadius: 0, endRadius: r))
        default:
            // `PlanetBall` zeichnet Kugeln mit 8 Punkt Halbmesser; hier dieselben, nur größer.
            var layer = context
            layer.translateBy(x: c.x, y: c.y)
            layer.scaleBy(x: r / 8, y: r / 8)
            PlanetBall.draw(body, in: layer, at: .zero, isNaked: true, hasGlow: false)
        }
    }

    private func drawLabel(_ context: GraphicsContext, _ label: StageLabel, tint: Color) {
        let used: CGFloat = label.lines.reduce(0) { $0 + $1.box.height }
        var y: CGFloat = label.rect.midY - used / 2
        if label.role == .sky {
            let pill = Path(roundedRect: label.rect, cornerRadius: label.rect.height / 2)
            context.fill(pill, with: .color(Color.white.opacity(0.94)))
        }
        for (index, line) in label.lines.enumerated() {
            let height: CGFloat = line.box.height
            let color: Color
            switch label.role {
            case .sky: color = Self.onMoon
            case .word: color = tint
            case .note: color = Self.quiet
            case .birth: color = index == 0 ? Self.birthOnSky : Self.quiet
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
    /// Höhe hinter Uhr und Akku; dort beginnt der Himmel.
    var top: CGFloat = 0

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

    /// Wie viel größer die Schrift im Bild ist als üblich.
    static func scale(isBig: Bool) -> CGFloat { min(InkFont.scaled(17) / 17, isBig ? 1.3 : 1.15) }

    /// So hoch ist das Bild unter der Überschrift mindestens; bei großer Schrift genau so hoch.
    var leastPicture: CGFloat {
        let base: CGFloat = isBig ? 150 : (isCompact ? 126 : 170)
        return (base * max(1, Self.scale(isBig: isBig))).rounded()
    }

    static func textHeight(_ text: String, size: CGFloat, isStrong: Bool, width: CGFloat) -> CGFloat {
        let font = UIFont.systemFont(ofSize: InkFont.scaled(size), weight: isStrong ? .semibold : .regular)
        let box = CGSize(width: max(width, 1), height: .greatestFiniteMagnitude)
        let options: NSStringDrawingOptions = [.usesLineFragmentOrigin, .usesFontLeading]
        return ceil((text as NSString).boundingRect(with: box, options: options, attributes: [.font: font], context: nil).height)
    }

    static func titleLines(_ text: String, size: CGFloat, width: CGFloat) -> Int {
        let font = UIFont.systemFont(ofSize: InkFont.scaled(size), weight: .semibold)
        let height: CGFloat = textHeight(text, size: size, isStrong: true, width: width)
        return Int((height / font.lineHeight).rounded())
    }

    /// Die Überschrift steht in zwei Zeilen, wenn sie groß genug bleibt, sonst in drei. So behält der Mond darunter seinen Platz.
    func titleSize(_ headline: String) -> CGFloat {
        guard !isBig else { return isCompact ? 28 : 30 }
        let room: CGFloat = width - 2 * Ink.gutter
        let two: [CGFloat] = isCompact ? [28, 26] : [32, 30, 28]
        let three: [CGFloat] = isCompact ? [26, 24, 22] : [30, 28, 26, 24]
        for size in two where Self.titleLines(headline, size: size, width: room) <= 2 { return size }
        for size in three where Self.titleLines(headline, size: size, width: room) <= 3 { return size }
        return isCompact ? 22 : 24
    }
}

/// Der erste Ausschnitt: oben der Himmel, darunter alles bis zum Schutzhinweis. Der Himmel bekommt die Höhe, die übrig bleibt: Über dem Knopf
/// entsteht keine leere Fläche, und was danach kommt, beginnt erst unter der Menüleiste. Ist der Inhalt zu hoch, rollt die Seite.
struct SkyFirst: Layout {
    let room: TodayRoom
    /// Solange sie gleich bleibt, behält der Himmel seine Höhe, auch wenn darunter ein Tipp aufklappt.
    let id: String

    struct Memory {
        var key = ""
        var skies: [CGFloat: CGFloat] = [:]
    }

    /// Höhe des Himmels samt Uhr. `rest`: Höhe von allem darunter; `least`: kleiner wird er nie. Bei großer Schrift bleibt er niedrig.
    static func sky(_ room: TodayRoom, rest: CGFloat, least: CGFloat) -> CGFloat {
        guard !room.isBig else { return least }
        let free: CGFloat = room.top + room.viewport - TodayRoom.fade - rest
        return max(least, free.rounded(.down))
    }

    func makeCache(subviews: Subviews) -> Memory { Memory() }
    func updateCache(_ cache: inout Memory, subviews: Subviews) {}

    private func heights(_ subviews: Subviews, width: CGFloat, cache: inout Memory) -> [CGFloat] {
        let free = ProposedViewSize(width: width, height: nil)
        var found: [CGFloat] = subviews.map { $0.sizeThatFits(free).height }
        guard found.count > 1 else { return found }
        let key = "\(id) \(room.viewport) \(room.top) \(room.isBig)"
        if cache.key != key { cache = Memory(key: key) }
        let rest: CGFloat = found.dropFirst().reduce(0, +)
        let least: CGFloat = found[0].rounded(.up)
        let sky: CGFloat = cache.skies[width] ?? Self.sky(room, rest: rest, least: least)
        cache.skies[width] = sky
        found[0] = sky
        return found
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Memory) -> CGSize {
        let width: CGFloat = proposal.width ?? room.width
        let total: CGFloat = heights(subviews, width: width, cache: &cache).reduce(0, +)
        return CGSize(width: width, height: total)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Memory) {
        let parts: [CGFloat] = heights(subviews, width: bounds.width, cache: &cache)
        var y: CGFloat = bounds.minY
        for (subview, height) in zip(subviews, parts) {
            subview.place(at: CGPoint(x: bounds.minX, y: y), anchor: .topLeading, proposal: ProposedViewSize(width: bounds.width, height: height))
            y += height
        }
    }
}
