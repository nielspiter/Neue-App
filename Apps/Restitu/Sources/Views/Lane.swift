import SwiftUI

// MARK: - Die eine Regel

/// Wie lang der helle Teil jedes Bandes ist, auf „Fristen“, „Akten“, in der Akte, im Brief und in den kleinen Zeichen: Das ganze
/// Band sind 30 Tage, die Pfeilspitze ist der letzte Tag. Ein Tag ist damit überall gleich lang, 13 Tage sehen immer nach mehr aus als 4.
enum BandRule {
    static let days = 30

    /// Helle Teile bei so vielen Tagen bis zum letzten Tag (heute = 0). Am letzten Tag bleibt die Spitze hell, danach nichts.
    static func openDays(left: Int) -> Int { left < 0 ? 0 : min(max(left, 1), days) }

    /// Länge des hellen Teils: die Spitze und davor gleich lange Tage.
    static func openLength(_ open: Int, total: CGFloat, tip: CGFloat) -> CGFloat {
        guard open > 0 else { return 0 }
        return tip + CGFloat(min(open, days) - 1) * (total - tip) / CGFloat(days - 1)
    }

    /// Dunkler Anteil für die kleinen Zeichen.
    static func doneShare(left: Int) -> Double { 1 - Double(openDays(left: left)) / Double(days) }
}

// MARK: - Farben des Bandes

/// Grundton, Licht und Schatten einer Bandseite, je hell und dunkel.
struct BandTone {
    typealias Pair = (UInt32, UInt32)
    let base: Pair
    let light: Pair
    let dark: Pair

    static let past = BandTone(base: (0x1D3C8F, 0x8FA8F0), light: (0x3D62BE, 0xB4C5FA), dark: (0x142B69, 0x6F88D2))
    static let pastBack = BandTone(base: (0x132C70, 0x34509F), light: (0x1D3C8F, 0x34509F), dark: (0x0C1D4C, 0x263C7B))
    static let open = BandTone(base: (0x8799D3, 0x4A5A8C), light: (0xA9B7E2, 0x5E70A8), dark: (0x6E82C2, 0x3B4972))
    static let openBack = BandTone(base: (0x5F73B5, 0x343B55), light: (0x5F73B5, 0x343B55), dark: (0x465A9C, 0x2A3046))
    /// Noch gar nichts: der Weg, der erst entsteht (Prüfen, leere Akten).
    static let pale = BandTone(base: (0xDCE4F5, 0x1F2538), light: (0xEAF0FB, 0x29304A), dark: (0xCBD6EE, 0x191E2E))
    static let paleBack = BandTone(base: (0xCCD7EF, 0x191E2E), light: (0xCCD7EF, 0x191E2E), dark: (0xB9C7E6, 0x131724))
    static let paid = BandTone(base: (0x15803D, 0x4ADE80), light: (0x2FA05A, 0x86EFAC), dark: (0x0E5F2C, 0x22A851))
    /// Geht an andere oder ist zu Ende (Provision, abgelehnt).
    static let gone = BandTone(base: (0x5A6272, 0x7C8494), light: (0x5A6272, 0x7C8494), dark: (0x434A58, 0x5E6675))

    var color: Color { Palette.dynamic(base.0, base.1) }

    private static func mix(_ a: UInt32, _ b: UInt32, _ t: Double) -> UInt32 {
        func channel(_ shift: UInt32) -> UInt32 {
            let x = Double((a >> shift) & 0xFF), y = Double((b >> shift) & 0xFF)
            return UInt32((x + (y - x) * t).rounded()) << shift
        }
        return channel(16) | channel(8) | channel(0)
    }

    private func toned(_ other: Pair, _ t: Double) -> Color {
        Palette.dynamic(Self.mix(base.0, other.0, t), Self.mix(base.1, other.1, t))
    }

    /// Vorderer Schenkel: Glanz auf der Biegung, Schatten an ihrem Rand.
    func front(bend x: CGFloat, radius r: CGFloat, width: CGFloat) -> LinearGradient {
        func at(_ v: CGFloat) -> CGFloat { min(max(v / max(width, 1), 0), 1) }
        return LinearGradient(stops: [
            Gradient.Stop(color: color, location: at(x - 1.2 * r)),
            Gradient.Stop(color: toned(light, 0.35), location: at(x - 0.1 * r)),
            Gradient.Stop(color: toned(light, 1), location: at(x + 0.45 * r)),
            Gradient.Stop(color: toned(light, 0.3), location: at(x + 0.8 * r)),
            Gradient.Stop(color: toned(dark, 0.6), location: at(x + r))
        ], startPoint: .leading, endPoint: .trailing)
    }

    /// Hinterer Schenkel: zur Biegung hin dunkler.
    func back(bend x: CGFloat, radius r: CGFloat, width: CGFloat) -> LinearGradient {
        func at(_ v: CGFloat) -> CGFloat { min(max(v / max(width, 1), 0), 1) }
        return LinearGradient(stops: [
            Gradient.Stop(color: color, location: at(x - 0.6 * r)),
            Gradient.Stop(color: toned(dark, 0.55), location: at(x + 0.45 * r)),
            Gradient.Stop(color: toned(dark, 1), location: at(x + 0.85 * r))
        ], startPoint: .leading, endPoint: .trailing)
    }

    /// Gerader Pfeil: am rechten Ende etwas dunkler.
    var straight: LinearGradient {
        LinearGradient(stops: [Gradient.Stop(color: color, location: 0), Gradient.Stop(color: color, location: 0.75),
                               Gradient.Stop(color: toned(dark, 1), location: 1)], startPoint: .leading, endPoint: .trailing)
    }
}

// MARK: - Form

/// Maße des Bandes: hinten läuft es weg, rechts biegt es um, vorn kommt es als Pfeil zurück. Breite = ganzer Bildschirm.
struct BandMetrics: Equatable {
    /// Halbe Breite der Biegung.
    let radius: CGFloat
    let backTop: CGFloat
    let backHeight: CGFloat
    let frontTop: CGFloat
    let frontHeight: CGFloat
    let headLength: CGFloat
    /// So weit steht die Spitze oben und unten über.
    let headOver: CGFloat

    static let edge: CGFloat = 20

    static let large = BandMetrics(radius: 104, backTop: 0, backHeight: 64, frontTop: 106, frontHeight: 112, headLength: 84, headOver: 34)
    static let deadline = BandMetrics(radius: 81, backTop: 0, backHeight: 48, frontTop: 78, frontHeight: 76, headLength: 52, headOver: 23)
    /// Niedriger Bildschirm (SE): Antworten und die nächste Akte passen mit ins erste Bild.
    static let deadlineTight = BandMetrics(radius: 60, backTop: 0, backHeight: 38, frontTop: 62, frontHeight: 54, headLength: 42, headOver: 17)
    /// Ergebnis der Prüfung auf niedrigem Bildschirm; hinten ist Platz für zwei Zeilen.
    static let result = BandMetrics(radius: 74, backTop: 0, backHeight: 50, frontTop: 81, frontHeight: 76, headLength: 56, headOver: 24)
    /// Größte Schrift: niedrig, damit Betrag und Antworten ins erste Bild passen.
    static let low = BandMetrics(radius: 44, backTop: 0, backHeight: 22, frontTop: 40, frontHeight: 42, headLength: 38, headOver: 12)

    /// Beim Eintippen: Alle drei Schritte passen mit dem Band auf eine Seite.
    static let step = BandMetrics(radius: 56, backTop: 0, backHeight: 34, frontTop: 52, frontHeight: 52, headLength: 38, headOver: 15)

    var tip: CGFloat { Self.edge }
    /// Wo „noch 4“ beginnt: so weit hinter der Spitze, dass sie dort hoch genug für eine Zeile ist.
    var leftInset: CGFloat { self == .low ? 18 : 14 }
    var neck: CGFloat { tip + headLength }
    var height: CGFloat { frontTop + frontHeight + headOver }
    /// Luft zwischen der oberen Ecke der Spitze und dem hinteren Schenkel.
    var clearance: CGFloat { frontTop - headOver - (backTop + backHeight) }

    func bendX(_ width: CGFloat) -> CGFloat { width - Self.edge - radius }

    struct Slice: Equatable {
        var x: CGFloat
        var y: CGFloat
        var height: CGFloat
        var isFront: Bool
    }

    /// Schnitt durch die Biegung: -90° ist hinten, +90° vorn.
    func bend(_ angle: CGFloat, width: CGFloat) -> Slice {
        let t = (sin(angle) + 1) / 2
        return Slice(x: bendX(width) + radius * cos(angle), y: backTop + (frontTop - backTop) * t,
                     height: backHeight + (frontHeight - backHeight) * t, isFront: angle >= 0)
    }

    /// Länge der Biegung, wie das Auge sie misst (in Aufsicht verkürzt).
    private var arc: CGFloat { 0.8 * .pi * radius }

    /// Schnitt an der Grenze vor den letzten `open` Tagen (die Spitze zählt als einer).
    func slice(open: Int, width: CGFloat) -> Slice {
        let x = bendX(width), front = x - neck
        let total = x + arc + front + headLength
        var at = total - BandRule.openLength(open, total: total, tip: headLength)
        if at <= x { return Slice(x: at, y: backTop, height: backHeight, isFront: false) }
        at -= x
        if at < arc { return bend(-.pi / 2 + .pi * at / arc, width: width) }
        return Slice(x: max(x - (at - arc), neck), y: frontTop, height: frontHeight, isFront: true)
    }
}

extension BandMetrics {
    /// Wo der Strich „heute“ steht. In der Biegung liegen die Tage am äußersten Rand dicht hintereinander: Dort rückt er höchstens
    /// einen guten Tag nach innen, damit er im Band steht und nicht an der Kante klemmt.
    func mark(open: Int, width: CGFloat) -> Slice {
        let s = slice(open: open, width: width)
        guard s.x > bendX(width) + 0.8 * radius else { return s }
        let angle: CGFloat = acos(0.8)
        return bend(s.isFront ? angle : -angle, width: width)
    }
}

/// Was an einem Fristband steht: im dunklen Teil, was um ist, am hellen, was bleibt. Ein heller Streifen ist ein Tag.
struct DayLabels: Equatable {
    /// „26 Tage um“; leer = nicht bekannt oder noch kein Tag.
    var past = ""
    /// „noch 4“, das ausführlichste zuerst. Es gilt das erste, das in den hellen Teil passt.
    var left: [String] = []
}

/// Wo die Worte eines Fristbandes stehen, damit sie einander und „Heute“ nie berühren.
struct DayPlan: Equatable {
    enum Past: Equatable {
        /// Vorn, rechts neben „heute“.
        case front
        /// Hinten: allein, wenn der Tag des Briefs darüber steht, sonst als zweite Zeile unter ihm.
        case back
        /// Der dunkle Teil ist noch zu kurz: hinter dem Tag des Briefs über dem Band.
        case above
        /// Kein Platz am Band: Die Seite nennt es darunter.
        case none
    }

    /// Breiten der Worte in ihrer Schrift.
    struct Widths {
        var back: CGFloat = 0
        var past: CGFloat = 0
        var left: [CGFloat] = []
    }

    var past: Past = .none
    /// Welcher der Texte aus `DayLabels.left` passt; nil = keiner.
    var left: Int?
    /// Kurz nach dem Absenden liegt „heute“ unter dem Tag des Briefs: Dann steht dieser in einer eigenen Zeile über „Heute“.
    var isStacked = false

    static let gap: CGFloat = 12

    init(metrics m: BandMetrics, open: Int, width: CGFloat, text: Widths) {
        guard open > 0 else { return }
        let isAllOpen = open >= BandRule.days
        let s = m.mark(open: open, width: width)
        let end: CGFloat = isAllOpen || !s.isFront ? m.bendX(width) : s.x
        left = text.left.firstIndex { m.tip + m.leftInset + $0 + 8 <= end }
        guard !isAllOpen else { return }
        isStacked = text.back > 0 && !s.isFront && s.x < m.tip + text.back + 10
        guard text.past > 0 else { return }
        if s.isFront, s.x + Self.gap + text.past <= m.bendX(width) + 0.5 * m.radius {
            past = .front
        } else if text.back > 0 {
            past = !isStacked || m.tip + text.past + 8 <= s.x ? .back : .above
        }
    }
}

/// Zwei Orte an den Enden des hinteren Schenkels und was unterwegs geschah („3 Std. 40 Min. später als geplant“).
struct BandEnds: Equatable {
    let from: String
    let to: String
    var note = ""
    /// Der Satz gehört zur Ankunft und steht unter dem Ziel.
    var isAtEnd = false
}

/// Hinterer oder vorderer Schenkel als je ein Umriss; Schaft und Spitze haben keine Naht.
struct BandShape: Shape {
    let metrics: BandMetrics
    let isFront: Bool

    func path(in rect: CGRect) -> Path {
        let m = metrics, w = rect.width, steps = 40
        let from: CGFloat = isFront ? 0 : -.pi / 2
        let slices = (0...steps).map { m.bend(from + .pi / 2 * CGFloat($0) / CGFloat(steps), width: w) }
        var top = slices.map { CGPoint(x: $0.x, y: $0.y) }
        var bottom = slices.map { CGPoint(x: $0.x, y: $0.y + $0.height) }
        if isFront {
            let y = m.frontTop, h = m.frontHeight
            top += [CGPoint(x: m.neck, y: y), CGPoint(x: m.neck, y: y - m.headOver), CGPoint(x: m.tip, y: y + h / 2),
                    CGPoint(x: m.neck, y: y + h + m.headOver), CGPoint(x: m.neck, y: y + h)]
        } else {
            top.insert(CGPoint(x: 0, y: m.backTop), at: 0)
            bottom.insert(CGPoint(x: 0, y: m.backTop + m.backHeight), at: 0)
        }
        var path = Path()
        path.addLines(top + bottom.reversed())
        path.closeSubpath()
        return path
    }
}

/// Weiße Fugen zwischen den offenen Tagen.
private struct BandSeams: Shape {
    let metrics: BandMetrics
    let open: Int
    let isFront: Bool

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let limit = metrics.bendX(rect.width) + 0.9 * metrics.radius
        for k in stride(from: open - 1, to: 1, by: -1) {
            let s = metrics.slice(open: k, width: rect.width)
            guard s.isFront == isFront, s.x < limit else { continue }
            path.addRect(CGRect(x: s.x - 1.5, y: s.y - 1, width: 3, height: s.height + 2))
        }
        if isFront, open > 0 {
            path.addRect(CGRect(x: metrics.neck, y: metrics.frontTop - metrics.headOver, width: 3, height: metrics.frontHeight + 2 * metrics.headOver))
        }
        return path
    }
}

/// Was beim ersten Erscheinen schon zu sehen ist: erst der hintere Schenkel nach rechts, dann der vordere zurück.
private struct BandReveal: Shape {
    let isFront: Bool
    var share: Double

    var animatableData: Double {
        get { share }
        set { share = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let part = CGFloat(min(max(isFront ? share * 2 - 1 : share * 2, 0), 1))
        let long = rect.width * part
        return Path(CGRect(x: isFront ? rect.width - long : 0, y: -10, width: long, height: rect.height + 20))
    }
}

/// Das Band der App. Dunkel = geschehen, hell = steht noch aus, Grün = ausgezahlt. Vorlesetexte setzt die Seite.
struct BandView: View {
    enum Look: Equatable {
        /// Ganz in einer Farbe: Beispiel, noch nicht gefordert, ausgezahlt.
        case whole, open, paid
        /// Hinten und vorn hell, ohne Tage: Noch ist nichts geschickt.
        case ahead
        /// Ganz blass: Es gibt noch nichts.
        case pale
        /// So viele helle Tage (`BandRule.openDays`); 0 = Frist um.
        case days(Int)
    }

    let metrics: BandMetrics
    let look: Look
    /// Steht im hinteren Schenkel. Bei der niedrigen Fassung bleibt er leer.
    var backText = ""
    var backSize: CGFloat = 15
    /// Statt `backText`: Start und Ziel an beiden Enden des hinteren Schenkels.
    var ends: BandEnds?
    /// Was um ist und was bleibt, direkt am Band.
    var labels = DayLabels()
    /// Beschriftung vorn, hinter der Spitze.
    var frontText = ""
    /// Großer Betrag vorn.
    var amount = ""
    /// Der Strich „Heute“ mit seinem Wort. In der Liste der Akten stehen die Tage schon in der Zeile darüber.
    var showsToday = true
    /// Beim Erscheinen läuft das Band in so vielen Sekunden durch; 0 = steht sofort.
    var run: Double = 0
    /// Der hintere Schenkel steht schon (er ist beim Eintippen gewachsen): Es läuft nur noch die Wendung.
    var turnsOnly = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var progress: Double = 0
    @State private var didAppear = false

    private var openDays: Int? { if case .days(let n) = look { return n } else { return nil } }
    private var labelFont: UIFont { Self.labelFont(metrics) }

    /// „Heute“ steht zwischen den Schenkeln: Die Schrift wächst nur so weit, wie dort Platz ist.
    private static func labelFont(_ m: BandMetrics) -> UIFont {
        Typo.fixedUI(15, .semibold, max: m == .deadlineTight ? 18 : m == .deadline ? 23 : 24)
    }

    /// Zwei Zeilen im hinteren Schenkel.
    private var twoLineFont: UIFont {
        let limit: CGFloat = (metrics.backHeight - 3) / 2 / 1.2
        return Typo.fixedUI(min(15, limit), .semibold, max: max(limit, 10))
    }

    /// Ob und wo die Worte an das Band passen. Auch die Seite fragt hier, was sie noch darunter nennen muss.
    static func plan(_ m: BandMetrics, open: Int, backText: String, backSize: CGFloat = 15, labels: DayLabels, width: CGFloat) -> DayPlan {
        let font = labelFont(m)
        func long(_ s: String, _ f: UIFont) -> CGFloat { s.isEmpty ? 0 : Typo.width(s, f) }
        let text = DayPlan.Widths(back: long(backText, Typo.fixedUI(backSize, .semibold, max: backSize + 5)),
                                  past: long(labels.past, font), left: labels.left.map { long($0, font) })
        return DayPlan(metrics: m, open: open, width: width, text: text)
    }

    private func plan(_ w: CGFloat) -> DayPlan {
        Self.plan(metrics, open: openDays ?? 0, backText: backText, backSize: backSize, labels: labels, width: w)
    }

    /// Liegt „heute“ noch hinten, steht das Wort über dem Band. Ab 14 offenen Tagen ist das auf jedem iPhone so.
    private var headroom: CGFloat {
        guard showsToday, case .days(let n) = look, n >= 14, n < BandRule.days || !backText.isEmpty else { return 0 }
        // Das Band ist immer so breit wie der Bildschirm.
        let isStacked: Bool = self.plan(UIScreen.main.bounds.width).isStacked
        return labelFont.lineHeight + 12 + (isStacked ? labelFont.lineHeight + 3 : 0)
    }

    var body: some View {
        GeometryReader { geo in
            drawing(geo.size.width)
                .frame(width: geo.size.width, height: metrics.height, alignment: .topLeading)
                .offset(y: headroom)
        }
        .frame(height: metrics.height + headroom)
        .accessibilityHidden(true)
        .onAppear {
            guard !didAppear else { return }
            didAppear = true
            withAnimation(reduceMotion ? .easeOut(duration: 0.3) : .easeInOut(duration: max(run, 0.01))) { progress = 1 }
        }
    }

    private var isRunning: Bool { run > 0 && !reduceMotion }

    /// Wo „heute“ liegt; nil, wenn alles offen oder die Frist um ist.
    private func todaySlice(_ w: CGFloat) -> BandMetrics.Slice? {
        guard let n = openDays, n > 0, n < BandRule.days else { return nil }
        return metrics.mark(open: n, width: w)
    }

    private func drawing(_ w: CGFloat) -> some View {
        let slice = todaySlice(w)
        let shown = run > 0 ? progress : 1
        return ZStack(alignment: .topLeading) {
            back(w, slice).mask { BandReveal(isFront: false, share: isRunning && !turnsOnly ? shown : 1) }
            front(w, slice).mask { BandReveal(isFront: true, share: isRunning ? (turnsOnly ? 0.5 + shown / 2 : shown) : 1) }
            words(w, slice).opacity(shown)
        }
        .opacity(run > 0 && reduceMotion ? shown : 1)
    }

    private func back(_ w: CGFloat, _ slice: BandMetrics.Slice?) -> some View {
        let shape = BandShape(metrics: metrics, isFront: false), x = metrics.bendX(w), r = metrics.radius
        let n = openDays ?? 0
        // Hell ist hier nur, was hinter „heute“ liegt; sind alle 30 Tage offen, der ganze Schenkel.
        let start: CGFloat? = n >= BandRule.days ? 0 : slice.flatMap { $0.isFront ? nil : $0.x }
        let tone: BandTone = look == .pale ? .paleBack : look == .ahead ? .openBack : .pastBack
        return ZStack(alignment: .topLeading) {
            shape.fill(tone.back(bend: x, radius: r, width: w))
            if let start {
                shape.fill(BandTone.openBack.back(bend: x, radius: r, width: w)).mask { Rectangle().padding(.leading, start) }
                BandSeams(metrics: metrics, open: n, isFront: false).fill(Palette.paper)
            }
        }
    }

    private func front(_ w: CGFloat, _ slice: BandMetrics.Slice?) -> some View {
        let shape = BandShape(metrics: metrics, isFront: true), x = metrics.bendX(w), r = metrics.radius
        let tone = frontTone
        let n = openDays ?? 0
        // Rechts von „heute“ ist vorn alles vergangen; liegt „heute“ hinten, ist vorn alles offen.
        let past = slice.map { $0.isFront ? max(w - $0.x, 0) : 0 } ?? 0
        return ZStack(alignment: .topLeading) {
            shape.fill(tone.front(bend: x, radius: r, width: w))
            if n > 0 {
                shape.fill(BandTone.open.front(bend: x, radius: r, width: w)).mask { Rectangle().padding(.trailing, past) }
                BandSeams(metrics: metrics, open: n, isFront: true).fill(Palette.paper)
            }
        }
    }

    private var frontTone: BandTone {
        switch look {
        case .open, .ahead: return .open
        case .paid: return .paid
        case .pale: return .pale
        case .whole, .days: return .past
        }
    }

    /// Schrift vorn: dunkel auf hellem Band.
    private var frontInk: Color {
        switch look {
        case .open, .ahead: return Palette.ink
        case .pale: return Palette.muted
        case .whole, .paid, .days: return Palette.onAccent
        }
    }

    // MARK: Schrift

    @ViewBuilder private func words(_ w: CGFloat, _ slice: BandMetrics.Slice?) -> some View {
        let x = metrics.bendX(w)
        let plan: DayPlan = self.plan(w)
        if let ends { endWords(ends, max(x + 0.35 * metrics.radius - metrics.tip, 0)) } else { backWords(w, plan) }
        dayWords(x, slice, plan)
        if !frontText.isEmpty {
            Text(frontText).font(Font(labelFont)).foregroundStyle(frontInk)
                .lineLimit(1).minimumScaleFactor(0.7)
                .frame(width: max(x + 0.3 * metrics.radius - metrics.neck - 14, 0), height: metrics.frontHeight, alignment: .leading)
                .offset(x: metrics.neck + 14, y: metrics.frontTop)
        }
        if !amount.isEmpty {
            BigNumber(text: amount, size: 66, color: frontInk)
                .frame(width: max(w - metrics.edgeOfAmount - metrics.tip - 14, 0), height: metrics.frontHeight, alignment: .leading)
                .offset(x: metrics.edgeOfAmount, y: metrics.frontTop)
        }
        // Bei größter Schrift reicht der Platz nicht für „Heute“ und „26 Tage um“: Der Strich dazwischen sagt es dann allein.
        if showsToday, let slice { mark(slice, w, showsWord: metrics != .low || plan.past != .front) }
    }

    /// Der Tag des Briefs, bei Bedarf mit „10 Tage um“ darunter.
    @ViewBuilder private func backWords(_ w: CGFloat, _ plan: DayPlan) -> some View {
        // Sind alle Tage offen, liefen sonst die weißen Fugen durch die Schrift.
        let isAbove = plan.isStacked || openDays == BandRule.days
        let inner: CGFloat = max(metrics.bendX(w) + 0.35 * metrics.radius - metrics.tip, 0)
        let long: CGFloat = isAbove ? w - 2 * metrics.tip : inner
        let isDouble = plan.past == .back && !isAbove
        let font = isDouble ? twoLineFont : Typo.fixedUI(backSize, .semibold, max: backSize + 5)
        let line = labelFont.lineHeight
        let aboveY: CGFloat = metrics.backTop - metrics.backHeight / 2 - line / 2 - 5 - (plan.isStacked ? line + 3 : 0)
        if !backText.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                Text(plan.past == .above ? backText + ", " + labels.past : backText)
                if isDouble { Text(labels.past) }
            }
            .font(Font(font)).foregroundStyle(isAbove ? Palette.ink : look == .pale ? Palette.muted : Color.white)
            .lineLimit(1).minimumScaleFactor(0.7)
            .frame(width: long, height: metrics.backHeight, alignment: .leading)
            .offset(x: metrics.tip, y: isAbove ? aboveY : metrics.backTop)
        }
        if plan.past == .back, isAbove {
            Text(labels.past).font(Font(labelFont)).foregroundStyle(Color.white)
                .lineLimit(1).fixedSize()
                .frame(height: metrics.backHeight)
                .offset(x: metrics.tip, y: metrics.backTop)
        }
    }

    /// „noch 4“ im hellen und „26 Tage um“ im dunklen Teil, links und rechts von „heute“.
    @ViewBuilder private func dayWords(_ x: CGFloat, _ slice: BandMetrics.Slice?, _ plan: DayPlan) -> some View {
        if let k = plan.left {
            // Die Fugen machen hinter dem Wort Platz; darüber und darunter bleiben die Tage zählbar.
            Text(labels.left[k]).font(Font(labelFont)).foregroundStyle(Palette.ink)
                .lineLimit(1).fixedSize()
                .padding(.trailing, 4)
                .background(BandTone.open.color)
                .frame(height: metrics.frontHeight)
                .offset(x: metrics.tip + metrics.leftInset, y: metrics.frontTop)
        }
        if plan.past == .front, let slice {
            Text(labels.past).font(Font(labelFont)).foregroundStyle(Palette.onAccent)
                .lineLimit(1).fixedSize()
                .frame(height: metrics.frontHeight)
                .offset(x: slice.x + DayPlan.gap, y: metrics.frontTop)
        }
    }

    /// Start links, Ziel rechts an der Biegung, dazwischen der Weg. Sind die Namen dafür zu lang, steht die Strecke in einer Zeile.
    private func endWords(_ ends: BandEnds, _ long: CGFloat) -> some View {
        let font = ends.note.isEmpty ? Typo.fixedUI(backSize, .semibold, max: backSize + 5) : twoLineFont
        let names: CGFloat = Typo.width(ends.from, font) + Typo.width(ends.to, font)
        let isApart = !ends.from.isEmpty && !ends.to.isEmpty && names + 44 <= long
        return VStack(alignment: isApart && ends.isAtEnd ? .trailing : .leading, spacing: 0) {
            if isApart {
                HStack(spacing: 8) {
                    Text(ends.from).fixedSize()
                    HStack(spacing: 0) {
                        Rectangle().fill(Color.white.opacity(0.6)).frame(height: 1.5)
                        Image(systemName: "chevron.right").font(.system(size: 9, weight: .bold)).padding(.leading, -5)
                    }
                    Text(ends.to).fixedSize()
                }
            } else {
                let route = [ends.from, ends.to].filter { !$0.isEmpty }.joined(separator: " → ")
                if !route.isEmpty { Text(route) }
            }
            if !ends.note.isEmpty { Text(ends.note) }
        }
        .font(Font(font)).foregroundStyle(Color.white)
        .lineLimit(1).minimumScaleFactor(0.6)
        .frame(width: long, height: metrics.backHeight, alignment: .leading)
        .offset(x: metrics.tip, y: metrics.backTop)
    }

    /// Der Strich „heute“ und sein Wort: vorn darüber zwischen den Schenkeln, in der Biegung darunter, hinten über dem Band. Beim
    /// niedrigen Band ist dazwischen kein Platz, dort ist es ein Fähnchen am Strich.
    @ViewBuilder private func mark(_ s: BandMetrics.Slice, _ w: CGFloat, showsWord: Bool) -> some View {
        let isLow = metrics == .low
        let word = T("band.today"), long = Typo.width(word, labelFont), line = labelFont.lineHeight
        let place = Self.todayPlace(s, metrics: metrics, width: w, word: long)
        // In der Biegung liegt das dunkle Band gleich darüber: Dort beginnt der Strich erst am hellen Teil.
        let between: CGFloat = Self.gapY(metrics, line: line)
        let up: CGFloat = place == .below ? 0 : place == .gap ? max(s.y - between - line, 0) : isLow ? 6 : 10
        let down: CGFloat = isLow ? 8 : 16
        Capsule().fill(Palette.ink).frame(width: isLow ? 4 : 3, height: s.height + up + down)
            .offset(x: s.x - (isLow ? 2 : 1.5), y: s.y - up)
        let y = Self.todayY(place, s, metrics: metrics, up: up, down: down, line: line)
        if !showsWord {
            EmptyView()
        } else if place == .inside {
            // Bei wenigen Tagen läge das Wort sonst lose im dunklen Teil. Als Fähnchen am Strich gehört es klar zu ihm.
            let flag = RoundedRectangle(cornerRadius: 6, style: .continuous)
            Text(word).font(Font(labelFont)).foregroundStyle(Palette.paper)
                .lineLimit(1).fixedSize()
                .padding(.leading, Self.flagPad).padding(.trailing, Self.flagPad - 1).padding(.vertical, 4)
                .background(Palette.ink, in: flag)
                .overlay { flag.stroke(Palette.paper, lineWidth: 1.5) }
                .offset(x: s.x - 1.5, y: y - 4)
        } else {
            Text(word).font(Font(labelFont)).foregroundStyle(Palette.ink)
                .lineLimit(1).fixedSize()
                .offset(x: place == .gap ? Self.gapX(s, metrics: metrics, word: long)
                        : min(max(s.x - long / 2, metrics.tip), w - BandMetrics.edge - long), y: y)
        }
    }

    /// Luft zwischen Strich und Wort im Fähnchen.
    private static let flagPad: CGFloat = 10

    enum TodayPlace: Equatable { case inside, gap, below, above }

    private static func todayY(_ place: TodayPlace, _ s: BandMetrics.Slice, metrics: BandMetrics, up: CGFloat, down: CGFloat, line: CGFloat) -> CGFloat {
        switch place {
        case .inside: return s.y + (s.height - line) / 2
        case .gap: return gapY(metrics, line: line)
        case .above: return s.y - up - line - 1
        case .below: return max(s.y + s.height + down + 2, metrics.frontTop + metrics.frontHeight + 5)
        }
    }

    static func todayPlace(_ s: BandMetrics.Slice, metrics: BandMetrics, width: CGFloat, word: CGFloat) -> TodayPlace {
        guard s.isFront else { return .above }
        guard metrics == .low else {
            return gapX(s, metrics: metrics, word: word) + word <= metrics.bendX(width) + 0.2 * metrics.radius ? .gap : .below
        }
        return s.x + 12 + word <= metrics.bendX(width) + 0.55 * metrics.radius ? .inside : .below
    }
}

extension BandView {
    /// „Heute“ zwischen den Schenkeln: mittig über dem Strich, aber neben der oberen Ecke der Spitze.
    static func gapX(_ s: BandMetrics.Slice, metrics: BandMetrics, word: CGFloat) -> CGFloat { max(s.x - word / 2, metrics.neck + 6) }

    private static func gapY(_ m: BandMetrics, line: CGFloat) -> CGFloat {
        let top = m.backTop + m.backHeight
        return top + max((m.frontTop - top - line) * 0.35, 0)
    }
}

extension BandMetrics {
    /// Wo der Betrag vorn beginnt: am Ansatz der Spitze, damit er im Pfeil steht.
    var edgeOfAmount: CGFloat { neck - 20 }
}

/// Das Band beim Eintippen: Mit jeder beantworteten Frage wird ein Stück des hinteren Schenkels dunkel und trägt die Antwort. Die
/// Wendung zum Betrag bleibt blass, bis das Ergebnis da ist.
struct CheckBand: View {
    struct Piece: Equatable {
        let text: String
        let isDone: Bool
    }

    let pieces: [Piece]
    /// Das Stück des laufenden Schritts wächst beim Erscheinen, die davor stehen schon.
    let current: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isReady = false

    var body: some View {
        let m = BandMetrics.step
        GeometryReader { geo in
            drawing(m, geo.size.width)
        }
        .frame(height: m.height)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.45), value: pieces)
        .onAppear {
            withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.45)) { isReady = true }
        }
    }

    /// Wo Stück `k` beginnt; das letzte reicht bis an den Rand der Biegung.
    static func start(_ k: Int, of count: Int, width: CGFloat) -> CGFloat {
        (width - BandMetrics.edge) * CGFloat(k) / CGFloat(max(count, 1))
    }

    private func drawing(_ m: BandMetrics, _ w: CGFloat) -> some View {
        let x = m.bendX(w), r = m.radius, long = Self.start(1, of: pieces.count, width: w)
        let back = BandShape(metrics: m, isFront: false)
        return ZStack(alignment: .topLeading) {
            back.fill(BandTone.paleBack.back(bend: x, radius: r, width: w))
            back.fill(BandTone.pastBack.back(bend: x, radius: r, width: w)).mask(alignment: .topLeading) { filled(long) }
            ForEach(1..<max(pieces.count, 1), id: \.self) { k in
                Rectangle().fill(Palette.paper).frame(width: 3, height: m.backHeight + 2)
                    .offset(x: CGFloat(k) * long - 1.5, y: -1)
            }
            BandShape(metrics: m, isFront: true).fill(BandTone.pale.front(bend: x, radius: r, width: w))
            ForEach(pieces.indices, id: \.self) { k in label(k, m, long) }
            Text(T("check.possible")).font(Typo.fixed(15, .semibold, max: 20)).foregroundStyle(Palette.muted)
                .lineLimit(1).minimumScaleFactor(0.7)
                .frame(width: max(x - m.neck - 14, 0), height: m.frontHeight, alignment: .leading)
                .offset(x: m.neck + 14, y: m.frontTop)
        }
    }

    private func isFilled(_ k: Int) -> Bool { pieces[k].isDone && (k < current || isReady) }

    private func filled(_ long: CGFloat) -> some View {
        HStack(spacing: 0) {
            ForEach(pieces.indices, id: \.self) { k in
                Rectangle().frame(width: isFilled(k) ? long : 0).frame(width: long, alignment: .leading)
            }
        }
    }

    private func label(_ k: Int, _ m: BandMetrics, _ long: CGFloat) -> some View {
        let lead: CGFloat = k == 0 ? m.tip : 11
        return Text(pieces[k].text).font(Typo.fixed(15, .semibold, max: 20)).foregroundStyle(Color.white)
            .lineLimit(1).minimumScaleFactor(0.7)
            .frame(width: max(long - lead - 8, 0), height: m.backHeight, alignment: .leading)
            .offset(x: CGFloat(k) * long + lead)
            .opacity(isFilled(k) ? 1 : 0)
    }
}

/// Großer Betrag oder „13 Tage“, eine Zeile.
struct BigNumber: View {
    let text: String
    var size: CGFloat = 68
    var color: Color = Palette.ink

    var body: some View {
        Text(text).font(Typo.number(size)).tracking(-0.025 * size)
            .foregroundStyle(color)
            .lineLimit(1).minimumScaleFactor(0.45)
            // Alle Beträge und Tage beginnen an derselben Kante wie der Text.
            .offset(x: 1.5 - Typo.leadingGap(text, size: size))
    }
}

// MARK: - Frist

/// Eine laufende Frist in Tagen (30 nach dem Brief, 14 nach der Erinnerung).
struct DeadlineSpan: Equatable {
    let total: Int
    let elapsed: Int
    let start: Date
    let end: Date
    /// Frist 2: Start ist die Erinnerung, nicht der Brief.
    var isReminder = false
    /// Frist schon abgelaufen (nicht nur letzter Tag).
    var overdue = false

    /// Tage der laufenden Frist und davon verstrichene. Ohne laufende Frist: nil.
    static func days(_ c: CaseFile, now: Date = .now) -> (total: Int, elapsed: Int)? {
        guard let end = c.activeDeadline else { return nil }
        let total = c.stage == .waitingSecond ? Deadlines.secondDays : Deadlines.firstDays
        let left = Deadlines.daysLeft(until: end, now: now)
        return (total, min(max(total - left, 0), total))
    }

    /// Für eine Akte mit laufender Frist.
    init?(file: CaseFile, now: Date = .now) {
        guard let d = Self.days(file, now: now), let end = file.activeDeadline,
              let start = (file.stage == .waitingSecond ? file.remindedAt : file.sentAt) else { return nil }
        total = d.total
        elapsed = d.elapsed
        self.start = start
        self.end = end
        isReminder = file.stage == .waitingSecond
        overdue = CaseFlow.isOverdue(file, now: now)
    }

    /// Tage bis zum Fristende (heute = 0), nach Fristende negativ.
    var left: Int { overdue ? -1 : total - elapsed }

    /// Worte am Band. Am letzten Tag bleibt nur die Spitze, dazu sagt die Seite „heute“; nach Fristende zählt nichts mehr.
    func labels(isLong: Bool) -> DayLabels {
        guard !overdue else { return DayLabels() }
        return DayLabels(past: elapsed > 0 ? TPlural("band.past", count: elapsed, elapsed) : "",
                         left: left > 0 ? (isLong ? [CaseStatus.left(left)] : []) + [T("case.left", String(left))] : [])
    }

    /// Vorlesetext: am ersten Tag und nach Fristende eigene Sätze statt „Tag 0 von 30“.
    static func a11y(total: Int, elapsed: Int, end: Date, isReminder: Bool, overdue: Bool) -> String {
        if overdue { return T("band.a11y.overdue", end.longDay) }
        if elapsed == 0 { return T(isReminder ? "band.a11y.today.reminder" : "band.a11y.today", end.longDay) }
        return T("band.a11y", elapsed, total, end.longDay)
    }

    var a11y: String { Self.a11y(total: total, elapsed: elapsed, end: end, isReminder: isReminder, overdue: overdue) }
}

extension BandMetrics {
    /// Das Fristband, wie es auf diesen Bildschirm passt.
    @MainActor static func fitting(big: Bool) -> BandMetrics { big ? .low : PathSize.isTight ? .deadlineTight : .deadline }
}

/// Das Band einer laufenden Frist mit Anfang, „Heute“ und Fristende. Bei größter Schrift niedrig und ohne den Tag des Briefs.
struct DeadlineBand: View {
    let span: DeadlineSpan
    /// „noch 4 Tage“ statt „noch 4“, wo die Zahl nicht schon groß darüber steht.
    var showsLeft = false
    var run: Double = 0
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let big = typeSize.isAccessibilitySize
        let metrics: BandMetrics = .fitting(big: big)
        let open = BandRule.openDays(left: span.left)
        let sent = big ? "" : T(span.isReminder ? "band.reminder" : "band.sent", span.start.dayMonth)
        let labels = span.labels(isLong: showsLeft)
        let plan = BandView.plan(metrics, open: open, backText: sent, labels: labels, width: UIScreen.main.bounds.width)
        VStack(alignment: .leading, spacing: big ? 10 : metrics == .deadlineTight ? 4 : 6) {
            BandView(metrics: metrics, look: .days(open), backText: sent, labels: labels, run: run)
                .padding(.horizontal, -BandMetrics.edge)
            Text(caption(plan, labels)).font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Der letzte Tag unter der Pfeilspitze. Was im Band keinen Platz fand, steht hier, nichts doppelt.
    private func caption(_ plan: DayPlan, _ labels: DayLabels) -> String {
        if span.overdue { return T("band.over", span.end.dayMonthLong) }
        var parts = [T("band.deadline.large", span.end.dayMonthLong)]
        if plan.past == .none, !labels.past.isEmpty { parts.append(labels.past) }
        if showsLeft, plan.left == nil { parts.append(CaseStatus.left(span.left)) }
        return parts.joined(separator: ", ")
    }
}

// MARK: - Klage

/// Tage bis zum letzten Anmeldetag, groß, darunter dasselbe Band wie bei einer Frist.
struct ClaimBand: View {
    let proceeding: Proceeding
    var size: CGFloat = 84
    var run: Double = 0
    @Environment(\.today) private var today
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Nur mit bekanntem letzten Tag und solange man sich anmelden kann.
    static func fits(_ p: Proceeding, now: Date) -> Bool { (p.daysLeft(now: now) ?? -1) >= 0 }

    var body: some View {
        if let left = proceeding.daysLeft(now: today), left >= 0, let until = proceeding.registrationUntil.flatMap({ DayKey.date($0) }) {
            let big = typeSize.isAccessibilitySize
            let since = proceeding.openSince.flatMap { DayKey.date($0) }
            VStack(alignment: .leading, spacing: 0) {
                BigNumber(text: left == 0 ? T("band.today") : left == 1 ? T("deadlines.day1") : T("deadlines.days", left), size: size)
                Text(T("proc.daysCaption")).font(Typo.text(17)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                // Länger als 30 Tage zeigt das Band nicht: Dann keine Zahl an die Streifen schreiben.
                let labels = DayLabels(left: left > 0 && left <= BandRule.days ? [T("case.left", String(left))] : [])
                BandView(metrics: .fitting(big: big), look: .days(BandRule.openDays(left: left)),
                         backText: big ? "" : since.map { T("proc.openSinceShort", $0.dayMonthYear) } ?? "", labels: labels, run: run)
                    .padding(.horizontal, -BandMetrics.edge)
                    .padding(.top, 24)
                Text(T("proc.lastDayLabel", until.dayMonthYear)).font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 9)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("proc.until", until.longDay) + ", " + RegistrationDeadline.daysText(left))
            .accessibilityIdentifier("registrationUntil")
        }
    }
}

// MARK: - Akten und Brief

/// Was der Pfeil einer Akte zeigt.
enum FileBand: Equatable {
    /// Helle Tage bis zum letzten Tag (`BandRule.openDays`); 0 = Frist um.
    case days(Int)
    /// Noch nichts geschickt, oder ein letzter Tag steht noch nicht fest: alles steht aus.
    case ahead
    /// Alles getan, nur die Antwort (Spitze) steht aus: Schlichtung, angemeldet.
    case waiting
    case paid, ended

    static func of(_ c: CaseFile, proceeding p: Proceeding?, now: Date) -> FileBand {
        switch c.stage {
        case .paid: return .paid
        case .rejected: return .ended
        case .registered, .conciliation: return .waiting
        case .draft:
            guard c.kind == .proceeding, let p else { return .ahead }
            if p.state(now: now) == .closed { return .ended }
            return p.daysLeft(now: now).map { .days(BandRule.openDays(left: $0)) } ?? .ahead
        case .waitingFirst, .waitingSecond:
            guard let end = c.activeDeadline else { return .waiting }
            return .days(BandRule.openDays(left: Deadlines.daysLeft(until: end, now: now)))
        }
    }
}

/// Gerader Pfeil nach links, ein Umriss.
struct DayArrowShape: Shape {
    let band: CGFloat

    static func tip(_ band: CGFloat) -> CGFloat { (band * 0.8).rounded() }
    static func over(_ band: CGFloat) -> CGFloat { (band * 0.24).rounded() }

    func path(in rect: CGRect) -> Path {
        let over = Self.over(band), neck = Self.tip(band), h = band + 2 * over
        return Path { path in
            path.addLines([
                CGPoint(x: 0, y: h / 2), CGPoint(x: neck, y: 0), CGPoint(x: neck, y: over), CGPoint(x: rect.width, y: over),
                CGPoint(x: rect.width, y: over + band), CGPoint(x: neck, y: over + band), CGPoint(x: neck, y: h)
            ])
            path.closeSubpath()
        }
    }
}

/// Der Stand einer Akte. Solange etwas läuft oder aussteht, dasselbe Band wie auf „Fristen“ in niedrig: 13 Tage füllen überall
/// denselben Teil. Erledigtes ist ein schmaler gerader Pfeil, der rechts aus dem Bild läuft; den rechten Rand gleicht die Seite aus.
struct DayArrow: View {
    let look: FileBand

    var body: some View {
        switch look {
        case .days(let n): bent(.days(n))
        case .ahead: bent(.ahead)
        case .waiting: bent(.days(1))
        case .paid: straight(.paid)
        case .ended: straight(.gone)
        }
    }

    private func bent(_ look: BandView.Look) -> some View {
        BandView(metrics: .low, look: look, showsToday: false).padding(.leading, -BandMetrics.edge)
    }

    private func straight(_ tone: BandTone) -> some View {
        let band: CGFloat = 14
        return DayArrowShape(band: band).fill(tone.straight)
            .frame(height: band + 2 * DayArrowShape.over(band))
            .accessibilityHidden(true)
    }
}

/// Gerader Pfeil nach links über einen Anteil der Breite, dahinter abgetrennt, was an andere geht (Vergleich auf der Bezahlseite).
struct BackArrow: Shape {
    let share: Double

    func path(in rect: CGRect) -> Path {
        let half = rect.height * 0.357, neck = rect.minX + rect.height * 0.443
        let end = rect.minX + max(rect.width * CGFloat(min(max(share, 0), 1)), neck - rect.minX)
        return Path { path in
            path.addLines([
                CGPoint(x: rect.minX, y: rect.midY), CGPoint(x: neck, y: rect.minY), CGPoint(x: neck, y: rect.midY - half),
                CGPoint(x: end, y: rect.midY - half), CGPoint(x: end, y: rect.midY + half),
                CGPoint(x: neck, y: rect.midY + half), CGPoint(x: neck, y: rect.maxY)
            ])
            path.closeSubpath()
        }
    }
}

// MARK: - Klein, für Listen

/// Die Kehre im Kleinen (44 × 36), immer gleich breit.
struct MiniLane: View {
    enum Look: Equatable {
        case draft, conciliation, paid, rejected
        /// Dunkler Teil nach `BandRule` (30 Tage = ganze Länge).
        case running(Double)
        /// Klage, Anmeldung möglich; 0 = letzter Tag noch nicht bekannt.
        case claim(Double)
        case claimRegistered, claimClosed
    }

    let look: Look
    @Environment(\.dynamicTypeSize) private var typeSize

    @MainActor
    static func look(_ c: CaseFile, now: Date) -> Look {
        look(c, proceeding: c.kind == .proceeding ? CatalogStore.shared.proceeding(id: c.proceedingID) : nil, now: now)
    }

    static func look(_ c: CaseFile, proceeding p: Proceeding?, now: Date) -> Look {
        switch c.stage {
        case .paid: return .paid
        case .registered: return .claimRegistered
        case .rejected: return c.kind == .proceeding ? .claimClosed : .rejected
        case .conciliation: return .conciliation
        case .draft:
            guard c.kind == .proceeding else { return .draft }
            if let p, p.state(now: now) == .closed { return .claimClosed }
            return .claim(p?.daysLeft(now: now).map { BandRule.doneShare(left: $0) } ?? 0)
        case .waitingFirst, .waitingSecond:
            guard let end = c.activeDeadline else { return .running(1) }
            return .running(BandRule.doneShare(left: Deadlines.daysLeft(until: end, now: now)))
        }
    }

    var body: some View {
        let scale: CGFloat = typeSize.isAccessibilitySize ? 1.5 : 1
        Canvas { context, _ in
            context.scaleBy(x: scale, y: scale)
            draw(&context)
        }
        .frame(width: 44 * scale, height: 36 * scale)
        .accessibilityHidden(true)
    }

    private var isClaim: Bool {
        switch look {
        case .claim, .claimRegistered, .claimClosed: return true
        default: return false
        }
    }

    /// Gefüllter Anteil, Farbe der Füllung, Farbe des Pfeils.
    private var style: (CGFloat, Color, Color) {
        switch look {
        // Noch nichts geschickt: alles hell. Bei der Stelle oder angemeldet: der Weg ist gegangen, das Geld (Spitze) steht aus.
        case .draft: return (1, Palette.bandOpen, Palette.bandOpen)
        case .conciliation, .claimRegistered: return (1, Palette.accent, Palette.bandOpen)
        case .paid: return (1, Palette.paid, Palette.paid)
        case .rejected: return (0.5, Palette.muted, Palette.bandOpen)
        case .running(let f): return (CGFloat(f), Palette.accent, f >= 1 ? Palette.accent : Palette.bandOpen)
        case .claim(let f): return (CGFloat(f), Palette.accent, Palette.bandOpen)
        case .claimClosed: return (1, Palette.muted, Palette.muted)
        }
    }

    private func draw(_ context: inout GraphicsContext) {
        // Die äußere Linie einer Klage liegt weiter außen als eine einfache Bahn: Der Bogen rückt nach links, nichts wird abgeschnitten.
        let r: CGFloat = 10, half: CGFloat = isClaim ? 3.9 : 3, x = 44 - r - half - 0.1, tip: CGFloat = 9.5
        let (share, color, head) = style
        let width: CGFloat = isClaim ? 1.8 : 6
        let offsets: [CGFloat] = isClaim ? [-3, 0, 3] : [0]
        for k in offsets {
            var line = Path()
            line.move(to: CGPoint(x: 0, y: 8 + k))
            line.addLine(to: CGPoint(x: x, y: 8 + k))
            line.addArc(center: CGPoint(x: x, y: 18), radius: r - k, startAngle: .degrees(-90), endAngle: .degrees(90), clockwise: false)
            line.addLine(to: CGPoint(x: tip, y: 28 - k))
            if look == .draft {
                context.stroke(line, with: .color(color), style: StrokeStyle(lineWidth: width, dash: [4, 3]))
                continue
            }
            if share < 1 { context.stroke(line, with: .color(Palette.bandOpen), lineWidth: width) }
            if share > 0 { context.stroke(line.trimmedPath(from: 0, to: share), with: .color(color), lineWidth: width) }
        }
        var arrow = Path()
        arrow.move(to: CGPoint(x: 0, y: 28))
        arrow.addLine(to: CGPoint(x: tip + 0.3, y: 21))
        arrow.addLine(to: CGPoint(x: tip + 0.3, y: 35))
        arrow.closeSubpath()
        context.fill(arrow, with: .color(head))
        if look == .claimRegistered {
            // Angemeldet: ein Haken im Zeichen (Grün bleibt dem Geld vorbehalten).
            var tick = Path()
            tick.move(to: CGPoint(x: 17, y: 18))
            tick.addLine(to: CGPoint(x: 20.5, y: 21.5))
            tick.addLine(to: CGPoint(x: 27, y: 14.5))
            context.stroke(tick, with: .color(Palette.accent), style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round))
        }
    }
}

/// Das Zeichen als Linien-Symbol: für die Leiste und die Begrüßung (Zeichenfläche 24 × 24).
struct ReturnSymbol: Shape {
    func path(in rect: CGRect) -> Path {
        let s = min(rect.width, rect.height) / 24
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * s, y: rect.minY + y * s) }
        var path = Path()
        path.move(to: p(3, 7))
        path.addLine(to: p(15, 7))
        path.addArc(center: p(15, 12), radius: 5 * s, startAngle: .degrees(-90), endAngle: .degrees(90), clockwise: false)
        path.addLine(to: p(8, 17))
        path.move(to: p(11, 13))
        path.addLine(to: p(7, 17))
        path.addLine(to: p(11, 21))
        return path
    }
}

// MARK: - Prüfen: was wem zusteht

/// Die Staffel der möglichen Beträge im Blatt „So wird gerechnet“: je Zeile Betrag und Bedingung.
struct ClaimRates: View {
    struct Row: Equatable {
        let amount: String
        let condition: String
        /// Einschränkung, die genau zu diesem Betrag gehört.
        var note = ""
    }

    let rows: [Row]

    /// Sätze nach Verkehrsmittel, der kleinste zuerst (dieselben Zahlen rechnet `Rules.swift`).
    static func rows(_ mode: TransportMode) -> [Row] {
        func euro(_ v: Double) -> String { v.formatted(.currency(code: "EUR").precision(.fractionLength(0)).locale(AppLang.locale)) }
        func percent(_ v: Double) -> String { v.formatted(.percent.precision(.fractionLength(0)).locale(AppLang.locale)) }
        switch mode {
        case .flight:
            return [Row(amount: euro(FlightRules.band(distanceKm: 1500, bothInScope: false)), condition: T("check.upToKm", 1500.0.whole)),
                    Row(amount: euro(FlightRules.band(distanceKm: 3500, bothInScope: false)), condition: T("check.upToKm", 3500.0.whole)),
                    Row(amount: euro(FlightRules.band(distanceKm: 3501, bothInScope: false)), condition: T("check.overKm", 3500.0.whole),
                        note: T("check.euMax", euro(FlightRules.band(distanceKm: 3501, bothInScope: true))))]
        case .rail:
            return [Row(amount: percent(RailRules.share(delayMinutes: 60)), condition: T("check.fromMin", 60)),
                    Row(amount: percent(RailRules.share(delayMinutes: 120)), condition: T("check.fromMin", 120))]
        case .bus:
            return [Row(amount: percent(0.5), condition: T("check.overMin", 120))]
        }
    }

    var body: some View {
        RowStack(items: rows) { row in
            VStack(alignment: .leading, spacing: 2) {
                Text(row.amount).font(Typo.fixed(28, max: 40)).foregroundStyle(Palette.ink)
                Text(row.condition).font(Typo.text(17)).foregroundStyle(Palette.ink)
                if !row.note.isEmpty { Text(row.note).font(Typo.text(15)).foregroundStyle(Palette.muted) }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 12)
            .accessibilityElement(children: .combine)
        }
    }
}
