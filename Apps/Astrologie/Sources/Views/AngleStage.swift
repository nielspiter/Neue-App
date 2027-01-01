import SwiftUI
import UIKit
import PhotoCore

/// Bild der neuen Gestaltung von „Heute“ (`LookVariant.bold`): links Mond, Winkel und Geburtsstelle, rechts daneben, was das ist. Der Winkel
/// ist der gerechnete, das Bild steht aber immer gleich: der Himmelskörper links, die Geburtsstelle rechts, das Feld nach oben offen.
/// Grad, Jahr und Horizont stehen in „So gerechnet“ (`AngleDome`).
struct StageScene: Equatable {
    /// Winkel in Grad, 0…180. nil: An diesem Tag gibt es keinen, zu sehen ist nur der Mond.
    var angle: Double?
    var isMoon: Bool
    var look: MoonLook
    var isTense: Bool
    /// Geburtsdaten fehlen noch: Die Stelle ist nur ein offener Ring.
    var isOpen = false

    init(_ scene: AngleScene) {
        angle = scene.angle
        isMoon = scene.transiting == .moon
        look = scene.moon
        isTense = scene.kind.isTense
    }

    private init(angle: Double?, look: MoonLook, isOpen: Bool) {
        self.angle = angle
        isMoon = true
        self.look = look
        isTense = false
        self.isOpen = isOpen
    }

    /// Ein Tag ohne Winkel.
    static func quiet(at date: Date, place: SkyPlace) -> StageScene {
        StageScene(angle: nil, look: MoonLook(at: date, place: place), isOpen: false)
    }

    /// Erklärbild, solange die Geburtsdaten fehlen.
    static func welcome(at date: Date) -> StageScene {
        StageScene(angle: 96, look: MoonLook(at: date), isOpen: true)
    }
}

/// Alle Worte im Bild.
struct StageWords: Equatable {
    var sky: String
    var birth: String?
    /// „günstig“ oder „angespannt“ steht immer da, die Farbe allein sagt es nie.
    var word: String?

    init(_ scene: AngleScene) {
        sky = T("stage.today", TransitText.body(scene.transiting))
        birth = T("your.\(scene.natal.rawValue)")
        word = Self.word(scene.kind)
    }

    private init(sky: String, birth: String?, word: String?) {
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

    /// Was VoiceOver zum Bild sagt; der Satz dazu steht in der Zeile darunter.
    var spoken: String { [sky, birth, word].compactMap { $0 }.joined(separator: ", ") }
}

/// Ein Kreis: der Himmelskörper oder die Geburtsstelle.
struct StageDisc: Equatable {
    let center: CGPoint
    let radius: CGFloat
}

/// Maße der Zeichnung, ohne Oberfläche und darum prüfbar. Himmelskörper und Geburtsstelle stehen außen vor dem Feld und verdecken es nie.
struct StageFigure {
    /// Spitze des Felds. Ohne Feld liegt sie außerhalb des Bilds.
    let tip: CGPoint
    let radius: CGFloat
    /// Anfang und Weite des Felds in Grad: 0 = rechts, gegen den Uhrzeigersinn.
    let from: Double
    let sweep: Double
    /// Liegen beide an derselben Stelle oder gibt es keinen Winkel, gibt es kein Feld; der Punkt sitzt dann auf dem Mond.
    let hasField: Bool
    let body: StageDisc
    let dot: StageDisc?

    /// Halbmesser und Abstand als Anteil am Halbmesser des Felds.
    private static let moon: CGFloat = 0.3
    private static let planet: CGFloat = 0.17
    private static let point: CGFloat = 0.13
    private static let gap: CGFloat = 0.08
    /// Darunter ist das Feld nur noch ein Strich. Gerechnete Winkel liegen nahe 0° oder über 50°.
    private static let narrow: Double = 30

    init(scene: StageScene, size: CGSize) {
        let angle: Double = scene.angle ?? 0
        let isField = angle >= Self.narrow
        let own: CGFloat = scene.isMoon ? Self.moon : Self.planet
        let half: CGFloat = CGFloat(angle / 2 * .pi / 180)
        let toBody: CGFloat = 1 + Self.gap + own
        let toDot: CGFloat = isField ? 1 + Self.gap + Self.point : toBody

        // Ausdehnung um die Spitze, in Halbmessern.
        let bodyX: CGFloat = -toBody * sin(half), bodyY: CGFloat = toBody * cos(half)
        let dotX: CGFloat = toDot * sin(half), dotY: CGFloat = toDot * cos(half)
        var left: CGFloat = bodyX - own, right: CGFloat = bodyX + own
        var low: CGFloat = bodyY - own, high: CGFloat = bodyY + own
        if scene.angle != nil {
            left = min(left, dotX - Self.point)
            right = max(right, dotX + Self.point)
            low = min(low, dotY - Self.point)
            high = max(high, dotY + Self.point)
        }
        if isField {
            low = min(low, 0)
            high = max(high, 1)
        }
        // Ein einzelner Mond füllt die Höhe nicht ganz.
        let share: CGFloat = isField ? 1 : 0.75
        let fit: CGFloat = min(size.width / (right - left), size.height / (high - low))
        let r: CGFloat = max(0, fit * share)
        let x: CGFloat = size.width / 2 - r * (left + right) / 2
        let y: CGFloat = size.height / 2 + r * (low + high) / 2

        tip = CGPoint(x: x, y: y)
        radius = r
        from = 90 - angle / 2
        sweep = angle
        hasField = isField
        body = StageDisc(center: CGPoint(x: x + r * bodyX, y: y - r * bodyY), radius: r * own)
        dot = scene.angle == nil ? nil : StageDisc(center: CGPoint(x: x + r * dotX, y: y - r * dotY), radius: r * Self.point)
    }
}

/// Das Bild über die ganze Breite. Bei großer Schrift stehen die Worte unter der Zeichnung.
struct AngleStage: View {
    let scene: StageScene
    let words: StageWords
    let width: CGFloat
    /// Mindesthöhe; lange Namen in großer Schrift dürfen das Bild höher machen.
    let height: CGFloat
    @Environment(\.dynamicTypeSize) private var typeSize

    private static let good = Ink.dynamic(0x35449A, 0x4557C0)
    /// Nicht orange: Das ist die Geburt.
    private static let tense = Ink.dynamic(0x7A2F63, 0x9A3F7E)
    private static let birthOnSky = Color(hex: 0xFF9A57)
    private static let margin: CGFloat = 12

    var body: some View {
        let isBig = typeSize.isAccessibilitySize
        let layout = isBig ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12)) : AnyLayout(HStackLayout(spacing: 18))
        let inner: CGFloat = max(0, width - 2 * Ink.gutter)
        let side: CGFloat = (isBig ? inner * 0.6 : inner * 0.48).rounded()
        let tall: CGFloat = max(60, isBig ? height * 0.6 : height - 2 * Self.margin)
        layout {
            Canvas { context, size in draw(context, StageFigure(scene: scene, size: size)) }
                .frame(width: side, height: tall)
            names
        }
        .padding(.horizontal, Ink.gutter)
        .padding(.vertical, Self.margin)
        .frame(maxWidth: .infinity, minHeight: height, alignment: .leading)
        .background(Ink.sky)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(words.spoken)
        .accessibilityAddTraits(.isImage)
    }

    private var names: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let word = words.word {
                Text(word).font(InkFont.title(24)).tracking(-0.4).foregroundStyle(Ink.onSky)
                    .padding(.bottom, 2)
            }
            name(words.sky, color: Ink.onSky, isOpen: false)
            if let birth = words.birth { name(birth, color: Self.birthOnSky, isOpen: scene.isOpen) }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Ein Punkt in der Farbe des Körpers, dahinter sein Name.
    private func name(_ text: String, color: Color, isOpen: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 7) {
            Circle()
                .strokeBorder(color, lineWidth: isOpen ? 2 : 5)
                .frame(width: 9, height: 9)
            Text(text).font(InkFont.text(15, weight: .semibold)).foregroundStyle(color)
        }
    }

    private static func circle(_ disc: StageDisc, wider: CGFloat = 0) -> Path {
        let r: CGFloat = disc.radius + wider
        return Path(ellipseIn: CGRect(x: disc.center.x - r, y: disc.center.y - r, width: 2 * r, height: 2 * r))
    }

    private func draw(_ context: GraphicsContext, _ figure: StageFigure) {
        if figure.hasField { drawField(context, figure) }
        if scene.isMoon {
            MoonDisc.draw(in: context, center: figure.body.center, radius: figure.body.radius, look: scene.look)
        } else {
            context.fill(Self.circle(figure.body), with: .color(Ink.onSky))
        }
        guard let dot = figure.dot else { return }
        if scene.isOpen {
            context.stroke(Self.circle(dot, wider: -1.5), with: .color(Ink.birth), style: StrokeStyle(lineWidth: 3, dash: [5, 4]))
            return
        }
        // Auf dem Mond trennt ein dunkler Ring den Punkt von der Scheibe.
        if !figure.hasField { context.fill(Self.circle(dot, wider: 2.5), with: .color(Color(hex: 0x1B2350))) }
        context.fill(Self.circle(dot), with: .color(Ink.birth))
    }

    private func drawField(_ context: GraphicsContext, _ figure: StageFigure) {
        var field = Path()
        field.move(to: figure.tip)
        for i in 0...90 {
            field.addLine(to: DomeLayout.point(figure.tip, figure.radius, figure.from + figure.sweep * Double(i) / 90))
        }
        field.closeSubpath()
        context.fill(field, with: .color(scene.isTense ? Self.tense : Self.good))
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

/// Wie hoch das Bild sein darf, damit Satz, Grund, Tipps, Knopf und Schutzhinweis im ersten Ausschnitt stehen.
struct TodayRoom {
    let width: CGFloat
    let viewport: CGFloat
    let isBig: Bool

    /// iPhone SE: kleinerer Titel, engere Abstände.
    var isCompact: Bool { viewport < 640 }
    static let least: CGFloat = 104
    /// Breite der Spalte „Eher tun“, „Eher lassen“ (`DayTips`).
    static var tipLabel: CGFloat { min(150, 98 * InkFont.scaled(15) / 15) }

    private var inner: CGFloat { width - 2 * Ink.gutter }

    static func textHeight(_ text: String, size: CGFloat, isStrong: Bool, width: CGFloat) -> CGFloat {
        let font = UIFont.systemFont(ofSize: InkFont.scaled(size), weight: isStrong ? .semibold : .regular)
        let box = CGSize(width: max(width, 1), height: .greatestFiniteMagnitude)
        let options: NSStringDrawingOptions = [.usesLineFragmentOrigin, .usesFontLeading]
        return ceil((text as NSString).boundingRect(with: box, options: options, attributes: [.font: font], context: nil).height)
    }

    /// Braucht ein Tagessatz auf dem kleinsten iPhone mehr als zwei Zeilen, wird der Titel noch etwas kleiner.
    func titleSize(_ headline: String) -> CGFloat {
        guard isCompact else { return 34 }
        let height: CGFloat = Self.textHeight(headline, size: 28, isStrong: true, width: inner)
        return height > InkFont.scaled(28) * 1.2 * 2.5 ? 24 : 28
    }

    /// Höhe des Bilds ohne Geburtsdaten und bei großer Schrift; sonst die Obergrenze.
    var picture: CGFloat { (width * (isBig ? 0.46 : (isCompact ? 0.36 : 0.385))).rounded() }

    /// `hints`: die beiden Tipps, die auf der Seite stehen.
    func stage(headline: String, reason: String, hints: [String]) -> CGFloat {
        if isBig { return picture }
        let title: CGFloat = Self.textHeight(headline, size: titleSize(headline), isStrong: true, width: inner)
        let why: CGFloat = Self.textHeight(reason, size: 15, isStrong: false, width: inner - 24)
        let note: CGFloat = Self.textHeight(T("note.entertainment"), size: 13, isStrong: false, width: inner)
        let column: CGFloat = inner - Self.tipLabel - 12
        let tips: CGFloat = hints.reduce(0) { $0 + Self.textHeight($1, size: 15, isStrong: false, width: column) + 22 }
        // Einzeilige Texte (Datum, Rat, auf großen iPhones der Weg zu allen Tipps), dann Abstände, Linien, Knopf, weicher Rand über der Leiste.
        let growth: CGFloat = InkFont.scaled(17) / 17
        let lines: CGFloat = (isCompact ? 39 : 59) * growth
        let fixed: CGFloat = isCompact ? 144 : 156
        let rest: CGFloat = viewport - title - why - note - tips - lines - fixed
        return min(picture, max(Self.least, rest)).rounded()
    }
}
