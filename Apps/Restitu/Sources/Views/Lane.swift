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
    static let deadline = BandMetrics(radius: 81, backTop: 0, backHeight: 44, frontTop: 74, frontHeight: 76, headLength: 52, headOver: 23)
    static let result = BandMetrics(radius: 74, backTop: 0, backHeight: 44, frontTop: 75, frontHeight: 76, headLength: 56, headOver: 24)
    /// Größte Schrift: niedrig, damit Betrag und Antworten ins erste Bild passen.
    static let low = BandMetrics(radius: 44, backTop: 0, backHeight: 22, frontTop: 40, frontHeight: 42, headLength: 38, headOver: 12)

    var tip: CGFloat { Self.edge }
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
        /// So viele helle Tage (`BandRule.openDays`); 0 = Frist um.
        case days(Int)
    }

    let metrics: BandMetrics
    let look: Look
    /// Steht im hinteren Schenkel. Bei der niedrigen Fassung bleibt er leer.
    var backText = ""
    var backSize: CGFloat = 15
    /// Beschriftung vorn, hinter der Spitze.
    var frontText = ""
    /// Großer Betrag vorn.
    var amount = ""
    /// Das Wort „Heute“ am Strich.
    var showsToday = true
    /// Beim Erscheinen läuft das Band in so vielen Sekunden durch; 0 = steht sofort.
    var run: Double = 0

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var progress: Double = 0
    @State private var didAppear = false

    private var openDays: Int? { if case .days(let n) = look { return n } else { return nil } }
    private var labelFont: UIFont { Typo.fixedUI(15, .semibold, max: 24) }
    /// Liegt „heute“ noch hinten, steht das Wort über dem Band. Ab 14 offenen Tagen ist das auf jedem iPhone so.
    private var headroom: CGFloat {
        guard showsToday, case .days(let n) = look, n >= 14, n < BandRule.days || !backText.isEmpty else { return 0 }
        return labelFont.lineHeight + 12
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
        return metrics.slice(open: n, width: w)
    }

    private func drawing(_ w: CGFloat) -> some View {
        let slice = todaySlice(w)
        let shown = run > 0 ? progress : 1
        return ZStack(alignment: .topLeading) {
            back(w, slice).mask { BandReveal(isFront: false, share: isRunning ? shown : 1) }
            front(w, slice).mask { BandReveal(isFront: true, share: isRunning ? shown : 1) }
            labels(w, slice).opacity(shown)
        }
        .opacity(run > 0 && reduceMotion ? shown : 1)
    }

    private func back(_ w: CGFloat, _ slice: BandMetrics.Slice?) -> some View {
        let shape = BandShape(metrics: metrics, isFront: false), x = metrics.bendX(w), r = metrics.radius
        let n = openDays ?? 0
        // Hell ist hier nur, was hinter „heute“ liegt; sind alle 30 Tage offen, der ganze Schenkel.
        let start: CGFloat? = n >= BandRule.days ? 0 : slice.flatMap { $0.isFront ? nil : $0.x }
        return ZStack(alignment: .topLeading) {
            shape.fill(BandTone.pastBack.back(bend: x, radius: r, width: w))
            if let start {
                shape.fill(BandTone.openBack.back(bend: x, radius: r, width: w)).mask { Rectangle().padding(.leading, start) }
                BandSeams(metrics: metrics, open: n, isFront: false).fill(Palette.paper)
            }
        }
    }

    private func front(_ w: CGFloat, _ slice: BandMetrics.Slice?) -> some View {
        let shape = BandShape(metrics: metrics, isFront: true), x = metrics.bendX(w), r = metrics.radius
        let tone: BandTone = look == .open ? .open : look == .paid ? .paid : .past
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

    // MARK: Schrift

    @ViewBuilder private func labels(_ w: CGFloat, _ slice: BandMetrics.Slice?) -> some View {
        let x = metrics.bendX(w)
        let font = Typo.fixedUI(backSize, .semibold, max: backSize + 5)
        let long = backText.isEmpty ? 0 : Typo.width(backText, font)
        // Kurz nach dem Absenden liegt „heute“ unter der Schrift: Dann steht sie über dem Band und der Strich entfällt.
        // Sind alle Tage offen, liefen sonst die weißen Fugen durch die Schrift.
        let isAbove = slice.map { !$0.isFront && $0.x < metrics.tip + long + 10 } ?? (openDays == BandRule.days)
        if !backText.isEmpty {
            Text(backText).font(Font(font)).foregroundStyle(isAbove ? Palette.ink : Color.white)
                .lineLimit(1).minimumScaleFactor(0.7)
                .frame(width: max(x + 0.35 * metrics.radius - metrics.tip, 0), height: metrics.backHeight, alignment: .leading)
                .offset(x: metrics.tip, y: isAbove ? metrics.backTop - metrics.backHeight / 2 - labelFont.lineHeight / 2 - 5 : metrics.backTop)
        }
        if !frontText.isEmpty {
            Text(frontText).font(Font(labelFont)).foregroundStyle(look == .open ? Palette.ink : Palette.onAccent)
                .lineLimit(1).minimumScaleFactor(0.7)
                .frame(width: max(x + 0.3 * metrics.radius - metrics.neck - 14, 0), height: metrics.frontHeight, alignment: .leading)
                .offset(x: metrics.neck + 14, y: metrics.frontTop)
        }
        if !amount.isEmpty {
            BigNumber(text: amount, size: 66, color: Palette.onAccent)
                .frame(width: max(w - metrics.edgeOfAmount - metrics.tip - 14, 0), height: metrics.frontHeight, alignment: .leading)
                .offset(x: metrics.edgeOfAmount, y: metrics.frontTop)
        }
        if let slice, !isAbove { mark(slice, w) }
    }

    /// Der Strich „heute“ und sein Wort: vorn rechts daneben, wenn dort Platz ist, in der Biegung darunter, hinten darüber.
    @ViewBuilder private func mark(_ s: BandMetrics.Slice, _ w: CGFloat) -> some View {
        let isLow = metrics == .low
        let word = T("band.today"), long = Typo.width(word, labelFont), line = labelFont.lineHeight
        let place = Self.todayPlace(s, metrics: metrics, width: w, word: long)
        // In der Biegung liegt das dunkle Band gleich darüber: Dort beginnt der Strich erst am hellen Teil.
        let up: CGFloat = place == .below ? 0 : isLow ? 6 : 10, down: CGFloat = isLow ? 8 : 16
        Capsule().fill(Palette.ink).frame(width: isLow ? 4 : 3, height: s.height + up + down)
            .offset(x: s.x - (isLow ? 2 : 1.5), y: s.y - up)
        if showsToday {
            let y = Self.todayY(place, s, metrics: metrics, up: up, down: down, line: line)
            let x = place == .inside ? s.x + 12 : min(max(s.x - long / 2, metrics.tip), w - BandMetrics.edge - long)
            Text(word).font(Font(labelFont)).foregroundStyle(place == .inside ? Palette.onAccent : Palette.ink)
                .lineLimit(1).fixedSize()
                .offset(x: x, y: y)
        }
    }

    enum TodayPlace: Equatable { case inside, below, above }

    private static func todayY(_ place: TodayPlace, _ s: BandMetrics.Slice, metrics: BandMetrics, up: CGFloat, down: CGFloat, line: CGFloat) -> CGFloat {
        switch place {
        case .inside: return s.y + (s.height - line) / 2
        case .above: return s.y - up - line - 1
        case .below: return max(s.y + s.height + down + 2, metrics.frontTop + metrics.frontHeight + 5)
        }
    }

    static func todayPlace(_ s: BandMetrics.Slice, metrics: BandMetrics, width: CGFloat, word: CGFloat) -> TodayPlace {
        guard s.isFront else { return .above }
        return s.x + 12 + word <= metrics.bendX(width) + 0.55 * metrics.radius ? .inside : .below
    }
}

extension BandMetrics {
    /// Wo der Betrag vorn beginnt: am Ansatz der Spitze, damit er im Pfeil steht.
    var edgeOfAmount: CGFloat { neck - 20 }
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

    /// Vorlesetext: am ersten Tag und nach Fristende eigene Sätze statt „Tag 0 von 30“.
    static func a11y(total: Int, elapsed: Int, end: Date, isReminder: Bool, overdue: Bool) -> String {
        if overdue { return T("band.a11y.overdue", end.longDay) }
        if elapsed == 0 { return T(isReminder ? "band.a11y.today.reminder" : "band.a11y.today", end.longDay) }
        return T("band.a11y", elapsed, total, end.longDay)
    }

    var a11y: String { Self.a11y(total: total, elapsed: elapsed, end: end, isReminder: isReminder, overdue: overdue) }
}

/// Das Band einer laufenden Frist mit Anfang, „Heute“ und Fristende. Bei größter Schrift niedrig und ohne den Tag des Briefs.
struct DeadlineBand: View {
    let span: DeadlineSpan
    /// Mit „noch 4 Tage“, wo die Zahl nicht schon groß darüber steht.
    var showsLeft = false
    var run: Double = 0
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let big = typeSize.isAccessibilitySize
        VStack(alignment: .leading, spacing: big ? 10 : 9) {
            BandView(metrics: big ? .low : .deadline, look: .days(BandRule.openDays(left: span.left)),
                     backText: big ? "" : T(span.isReminder ? "band.reminder" : "band.sent", span.start.dayMonth), run: run)
                .padding(.horizontal, -BandMetrics.edge)
            Text(caption).font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var caption: String {
        if span.overdue { return T("band.over", span.end.dayMonthLong) }
        let end = T("band.deadline.large", span.end.dayMonthLong)
        guard showsLeft else { return end }
        return end + ", " + CaseStatus.left(span.left)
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
                BandView(metrics: big ? .low : .deadline, look: .days(BandRule.openDays(left: left)),
                         backText: big ? "" : since.map { T("proc.openSinceShort", $0.dayMonthYear) } ?? "", run: run)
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

// MARK: - Gerade, für Akten und Brief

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

/// Der Pfeil einer Akte, gleicher Maßstab in jeder Zeile (`BandRule`). Er läuft rechts aus dem Bild; den Rand gleicht die Seite aus.
struct DayArrow: View {
    let look: FileBand
    private var band: CGFloat { look == .paid || look == .ended ? 14 : 30 }

    var body: some View {
        let shape = DayArrowShape(band: band), tip = DayArrowShape.tip(band)
        let open = Self.open(look)
        GeometryReader { geo in
            let bright = BandRule.openLength(open, total: geo.size.width, tip: tip)
            ZStack(alignment: .topLeading) {
                shape.fill(tone.straight)
                if open > 0 {
                    shape.fill(BandTone.open.color).mask(alignment: .leading) { Rectangle().frame(width: bright) }
                    if case .days(let n) = look { seams(n, width: geo.size.width, tip: tip) }
                }
            }
        }
        .frame(height: band + 2 * DayArrowShape.over(band))
        .accessibilityHidden(true)
    }

    static func open(_ look: FileBand) -> Int {
        switch look {
        case .days(let n): return n
        case .ahead: return BandRule.days
        case .waiting: return 1
        case .paid, .ended: return 0
        }
    }

    private var tone: BandTone { look == .paid ? .paid : look == .ended ? .gone : .past }

    private func seams(_ n: Int, width: CGFloat, tip: CGFloat) -> some View {
        Path { path in
            for k in 1...max(n, 1) where n < BandRule.days || k < n {
                let x = BandRule.openLength(k, total: width, tip: tip)
                path.addRect(CGRect(x: x - 0.75, y: 0, width: k == n ? 2 : 1.5, height: 100))
            }
        }
        .fill(Palette.paper)
        .clipped()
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
