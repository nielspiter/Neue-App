import SwiftUI

/// Maße einer Kehre: oben waagerecht hin, rechts ein Halbkreis, unten zurück bis zum Pfeil (Pfeilspitze bei x = 0).
struct LaneMetrics: Equatable {
    let band: CGFloat
    /// Radius der Mittellinie.
    let radius: CGFloat
    let headLength: CGFloat
    /// Halbe Höhe des Pfeils.
    let headHalf: CGFloat
    /// So weit links außerhalb beginnt die Bahn (20 = am Bildschirmrand).
    var bleed: CGFloat = 0

    static let deadline = LaneMetrics(band: 18, radius: 64, headLength: 26, headHalf: 20)
    static let file = LaneMetrics(band: 18, radius: 72, headLength: 26, headHalf: 20)
    static let empty = LaneMetrics(band: 22, radius: 124, headLength: 34, headHalf: 26)
    static let result = LaneMetrics(band: 18, radius: 74, headLength: 28, headHalf: 21)
    static let claim = LaneMetrics(band: 26, radius: 70, headLength: 28, headHalf: 23)
    /// Klage in der eigenen Akte: klein, dort zählen die Schritte.
    static let claimSmall = LaneMetrics(band: 18, radius: 44, headLength: 24, headHalf: 18)
    static let welcome = LaneMetrics(band: 42, radius: 88, headLength: 48, headHalf: 42, bleed: 20)
    static let paid = LaneMetrics(band: 44, radius: 104, headLength: 54, headHalf: 46, bleed: 20)
    static let plus = LaneMetrics(band: 36, radius: 72, headLength: 42, headHalf: 34, bleed: 20)
    /// Größte Schrift: ohne Text in der Kehre, höchstens mit dem Betrag.
    static let largeEmpty = LaneMetrics(band: 20, radius: 34, headLength: 28, headHalf: 21)
    static let largeAmount = LaneMetrics(band: 24, radius: 52, headLength: 32, headHalf: 25)
    static let largeBleed = LaneMetrics(band: 24, radius: 52, headLength: 32, headHalf: 25, bleed: 20)

    var top: CGFloat { band / 2 + 6 }
    var bottom: CGFloat { top + 2 * radius }
    var middle: CGFloat { top + radius }
    var height: CGFloat { bottom + max(headHalf, band / 2) + 2 }

    func bendX(_ width: CGFloat) -> CGFloat { width - radius - band / 2 }

    func length(_ width: CGFloat) -> CGFloat {
        let x = bendX(width)
        return (x + bleed) + .pi * radius + (x - headLength)
    }

    /// Anteil, bei dem die Bahn genau die Mitte der Kehre erreicht.
    func half(_ width: CGFloat) -> CGFloat { (bendX(width) + bleed + .pi * radius / 2) / length(width) }

    /// Wo „heute“ liegt.
    enum Spot: Equatable {
        case top(x: CGFloat)
        /// Winkel im Uhrzeigersinn ab oben (0 … π).
        case bend(angle: CGFloat)
        case bottom(x: CGFloat)
    }

    func spot(_ share: CGFloat, width: CGFloat) -> Spot {
        let at = length(width) * min(max(share, 0), 1), x = bendX(width)
        if at <= x + bleed { return .top(x: at - bleed) }
        let turn = at - (x + bleed)
        if turn < .pi * radius { return .bend(angle: turn / radius) }
        return .bottom(x: x - (turn - .pi * radius))
    }

    /// Mittellinie, um `inset` nach innen versetzt (für die drei Linien einer Klage).
    func line(_ width: CGFloat, inset k: CGFloat = 0) -> Path {
        var path = Path()
        let x = bendX(width)
        path.move(to: CGPoint(x: -bleed, y: top + k))
        path.addLine(to: CGPoint(x: x, y: top + k))
        path.addArc(center: CGPoint(x: x, y: middle), radius: radius - k, startAngle: .degrees(-90), endAngle: .degrees(90), clockwise: false)
        path.addLine(to: CGPoint(x: headLength, y: bottom - k))
        return path
    }

    func head() -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: bottom))
        path.addLine(to: CGPoint(x: headLength + 0.5, y: bottom - headHalf))
        path.addLine(to: CGPoint(x: headLength + 0.5, y: bottom + headHalf))
        path.closeSubpath()
        return path
    }

    /// Linien einer Klage: drei je 6 breit mit 4 Abstand; sonst eine volle Bahn.
    func strands(_ count: Int) -> (width: CGFloat, insets: [CGFloat]) {
        guard count > 1 else { return (band, [0]) }
        let gap: CGFloat = 4, w = (band - CGFloat(count - 1) * gap) / CGFloat(count)
        return (w, (0..<count).map { -band / 2 + w / 2 + CGFloat($0) * (w + gap) })
    }
}

/// Der gefüllte oder der offene Teil einer Bahn. `value` zählt in Stücken: 26 von 30 Tagen = 26 Stücke.
struct LaneFill: Shape {
    let metrics: LaneMetrics
    let pieces: Int
    var strands = 1
    /// true = verstrichen, false = noch offen.
    let done: Bool
    var value: Double

    var animatableData: Double {
        get { value }
        set { value = newValue }
    }

    /// Anfang und Ende jedes gezeichneten Stücks als Anteil der Bahn. Die Lücken zählen nicht zu den Tagen.
    static func spans(pieces: Int, value: Double, done: Bool, gap: Double) -> [(from: Double, to: Double)] {
        let n = max(pieces, 1)
        let piece = (1 - Double(n - 1) * gap) / Double(n)
        return (0..<n).compactMap { i in
            let filled = min(max(value - Double(i), 0), 1)
            let start = Double(i) * (piece + gap)
            let span = done ? (from: start, to: start + piece * filled) : (from: start + piece * filled, to: start + piece)
            return span.to - span.from > 0.00001 ? span : nil
        }
    }

    func path(in rect: CGRect) -> Path {
        let set = metrics.strands(strands)
        let gap = pieces > 1 ? 2 / Double(metrics.length(rect.width)) : 0
        let spans = Self.spans(pieces: pieces, value: value, done: done, gap: gap)
        var out = Path()
        for inset in set.insets {
            let line = metrics.line(rect.width, inset: inset)
            for s in spans {
                out.addPath(line.trimmedPath(from: CGFloat(s.from), to: CGFloat(s.to))
                    .strokedPath(StrokeStyle(lineWidth: set.width, lineCap: .butt)))
            }
        }
        return out
    }
}

private struct LaneHead: Shape {
    let metrics: LaneMetrics
    func path(in rect: CGRect) -> Path { metrics.head() }
}

/// Der Strich „heute“: 3 breit, 6 Überstand, senkrecht zur Bahn.
private struct LaneMark: Shape {
    let metrics: LaneMetrics
    let share: CGFloat

    func path(in rect: CGRect) -> Path {
        let long = metrics.band + 12
        let bar = Path(roundedRect: CGRect(x: -1.5, y: -long / 2, width: 3, height: long), cornerRadius: 1.5)
        switch metrics.spot(share, width: rect.width) {
        case .top(let x): return bar.offsetBy(dx: x, dy: metrics.top)
        case .bottom(let x): return bar.offsetBy(dx: x - 1, dy: metrics.bottom)
        case .bend(let angle):
            let place = CGAffineTransform(translationX: metrics.bendX(rect.width) + metrics.radius * sin(angle),
                                          y: metrics.middle - metrics.radius * cos(angle)).rotated(by: angle)
            return bar.applying(place)
        }
    }
}

/// Die Kehre der App: Dunkel = geschehen, hell = noch offen, Grün = ausgezahlt. Reine Zeichnung; Vorlesetexte setzt die Seite.
struct ReturnLane: View {
    let metrics: LaneMetrics
    var pieces = 1
    var strands = 1
    /// In Stücken; bei `pieces == 1` der Anteil 0 … 1.
    let value: Double
    var color: Color = Palette.accent
    var head: Color = Palette.bandOpen
    var showsToday = false
    /// Beim Erscheinen läuft die Füllung in so vielen Sekunden durch; 0 = steht sofort.
    var run: Double = 0

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// nil = Ruhestand, also genau `value`.
    @State private var running: Double?
    @State private var headOn = false
    @State private var visible = false

    var body: some View {
        let moves = run > 0
        let shown = moves && !reduceMotion ? (running ?? 0) : value
        ZStack(alignment: .topLeading) {
            LaneFill(metrics: metrics, pieces: pieces, strands: strands, done: false, value: shown).fill(Palette.bandOpen)
            LaneFill(metrics: metrics, pieces: pieces, strands: strands, done: true, value: shown).fill(color)
            LaneHead(metrics: metrics).fill(Palette.bandOpen)
            LaneHead(metrics: metrics).fill(head).opacity(!moves || reduceMotion || headOn ? 1 : 0)
            if showsToday { LaneMark(metrics: metrics, share: CGFloat(value) / CGFloat(max(pieces, 1))).fill(Palette.ink) }
        }
        .frame(maxWidth: .infinity)
        .frame(height: metrics.height)
        .opacity(!moves || !reduceMotion || visible ? 1 : 0)
        .accessibilityHidden(true)
        .onAppear {
            guard moves, !visible else { return }
            if reduceMotion {
                withAnimation(.easeOut(duration: 0.3)) { visible = true }
            } else {
                visible = true
                withAnimation(.easeInOut(duration: run)) { running = value }
                withAnimation(.easeOut(duration: 0.12).delay(run)) { headOn = true }
            }
        }
        .onChange(of: value) { _, new in if running != nil { running = new } }
    }
}

/// Was in der Kehre steht: links bündig, senkrecht in der Mitte, rechts Platz für den Bogen.
struct LaneInner<Content: View>: View {
    let metrics: LaneMetrics
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 2) { content }
            .padding(.trailing, metrics.band + metrics.radius * 0.28)
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: 2 * metrics.radius - metrics.band)
            .offset(y: metrics.top + metrics.band / 2)
    }
}

/// Text in einer Bahn (Begrüßung, „Geld ist da“, Bezahlseite), senkrecht genau mittig. Schrumpft bis auf 70 %.
struct LaneCaption: View {
    let text: String
    let metrics: LaneMetrics
    var size: CGFloat = 17
    var color: Color = Palette.onAccent
    /// Untere Bahn: hinter dem Pfeil.
    var isBottom = false

    var body: some View {
        Text(text).font(Typo.fixed(size, .semibold, max: size + 4)).foregroundStyle(color)
            .lineLimit(1).minimumScaleFactor(0.7)
            .padding(.leading, isBottom ? metrics.headLength + 10 : 0)
            .padding(.trailing, metrics.radius)
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: metrics.band)
            .offset(y: (isBottom ? metrics.bottom : metrics.top) - metrics.band / 2)
    }
}

/// Großer Betrag oder „13 Tage“, eine Zeile.
struct BigNumber: View {
    let text: String
    var size: CGFloat = 52

    var body: some View {
        Text(text).font(Typo.value(size, .largeTitle)).tracking(-0.03 * size)
            .foregroundStyle(Palette.ink)
            .lineLimit(1).minimumScaleFactor(0.45)
            // Alle Beträge und Tage beginnen an derselben Kante wie der Text, auch mit einer „1“ vorn.
            .offset(x: 1.5 - Typo.leadingGap(text, size: size))
    }
}

// MARK: - Frist

/// Eine laufende Frist in Tagen: ein Stück je Fristtag (30 nach dem Brief, 14 nach der Erinnerung).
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

    /// Lage von „heute“ (0 = Brief, 1 = Fristende): genau der verstrichene Anteil.
    static func fraction(total: Int, elapsed: Int) -> Double { total > 0 ? Double(min(max(elapsed, 0), total)) / Double(total) : 0 }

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

    /// Vorlesetext: am ersten Tag und nach Fristende eigene Sätze statt „Tag 0 von 30“.
    static func a11y(total: Int, elapsed: Int, end: Date, isReminder: Bool, overdue: Bool) -> String {
        if overdue { return T("band.a11y.overdue", end.longDay) }
        if elapsed == 0 { return T(isReminder ? "band.a11y.today.reminder" : "band.a11y.today", end.longDay) }
        return T("band.a11y", elapsed, total, end.longDay)
    }

    var a11y: String { Self.a11y(total: total, elapsed: elapsed, end: end, isReminder: isReminder, overdue: overdue) }

    /// Was unter der Bahn Platz hat: zuerst fällt „· Frist“ weg, dann das Wort „Heute“.
    static func bottomLabels(todayStart: CGFloat, long: CGFloat, short: CGFloat, spacing: CGFloat = 8) -> (long: Bool, today: Bool) {
        if long + spacing <= todayStart { return (true, true) }
        return short + spacing <= todayStart ? (false, true) : (true, false)
    }
}

/// Die Kehre einer laufenden Frist mit Anfang, Ende und „Heute“. Bei Bedienungshilfe-Schriftgrößen stehen die Angaben darunter.
struct DeadlineLane<Inner: View>: View {
    let span: DeadlineSpan
    var metrics: LaneMetrics = .deadline
    /// Oben rechts, z. B. „Lufthansa ist am Zug“.
    var trailing = ""
    /// Steht in der Kehre auch bei größter Schrift etwas (der Betrag)?
    var keepsInner = false
    var run: Double = 0
    @ViewBuilder let inner: Inner
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if typeSize.isAccessibilitySize { large } else { normal }
    }

    private func lane(_ m: LaneMetrics) -> some View {
        ReturnLane(metrics: m, pieces: span.total, value: Double(span.elapsed),
                   head: span.overdue ? Palette.accent : Palette.bandOpen, showsToday: !span.overdue, run: run)
    }

    private var large: some View {
        let m = keepsInner ? LaneMetrics.largeAmount : LaneMetrics.largeEmpty
        return VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .topLeading) {
                lane(m)
                if keepsInner { LaneInner(metrics: m) { inner } }
            }
            if !trailing.isEmpty { Text(trailing).font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink) }
            Text(T("band.deadline.large", span.end.dayMonthLong)).font(Typo.text(17)).foregroundStyle(Palette.muted)
            if !span.overdue, span.elapsed > 0 {
                Text(T("band.today.large", span.elapsed, span.total)).font(Typo.text(17)).foregroundStyle(Palette.muted)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var normal: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(T(span.isReminder ? "band.reminder" : "band.sent", span.start.dayMonth))
                    .font(Typo.fixed(13, max: 18)).foregroundStyle(Palette.muted)
                    .layoutPriority(1)
                Spacer(minLength: 0)
                if !trailing.isEmpty { Text(trailing).font(Typo.fixed(13, .semibold, max: 18)).foregroundStyle(Palette.ink) }
            }
            .lineLimit(1).minimumScaleFactor(0.7)
            ZStack(alignment: .topLeading) {
                lane(metrics)
                LaneInner(metrics: metrics) { inner }
                GeometryReader { geo in labels(geo.size.width) }
            }
            .frame(height: metrics.bottom + 44)
        }
    }

    /// Enddatum links unter der Bahn, „Heute“ mittig unter dem Strich; liegt der Strich oben oder im Bogen, steht das Wort innen.
    private func labels(_ width: CGFloat) -> some View {
        let word = T("band.today"), end = span.end.dayMonth
        let bold = Typo.fixedUI(13, .semibold, max: 18), plain = Typo.fixedUI(13, max: 18)
        let wordWidth = Typo.width(word, bold)
        let spot = metrics.spot(CGFloat(DeadlineSpan.fraction(total: span.total, elapsed: span.elapsed)), width: width)
        let row = metrics.bottom + 22
        var place: CGPoint? = nil
        var fits = (long: true, today: false)
        switch spot {
        case .bottom(let x):
            fits = DeadlineSpan.bottomLabels(todayStart: x - 1 - wordWidth / 2, long: Typo.width(T("band.deadline", end), plain), short: Typo.width(end, plain))
            if fits.today { place = CGPoint(x: x - 1 - wordWidth / 2, y: row) }
        case .top(let x):
            place = CGPoint(x: min(max(x - wordWidth / 2, 0), width - wordWidth), y: metrics.top + metrics.band / 2 + 8)
        case .bend(let angle):
            let inner = metrics.radius - metrics.band / 2 - 10
            let y = metrics.middle - inner * cos(angle)
            place = CGPoint(x: metrics.bendX(width) + inner * sin(angle) - wordWidth, y: y - bold.lineHeight / 2)
        }
        return ZStack(alignment: .topLeading) {
            Text(fits.long ? T("band.deadline", end) : end).font(Font(plain)).foregroundStyle(Palette.muted)
                .offset(y: row)
            if let place, !span.overdue {
                Text(word).font(Font(bold)).foregroundStyle(Palette.ink)
                    .offset(x: place.x, y: place.y)
            }
        }
        .lineLimit(1).fixedSize()
    }
}

// MARK: - Klage

/// Dreifache Bahn einer Klage: verstrichene Zeit seit Öffnung des Registers, in der Kehre die Tage bis zum letzten Anmeldetag.
struct ClaimLane: View {
    let proceeding: Proceeding
    var isSmall = false
    @Environment(\.today) private var today
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Nur mit bekanntem Anfang und Ende und solange man sich anmelden kann.
    static func fits(_ p: Proceeding, now: Date) -> Bool { p.progress(now: now) != nil && (p.daysLeft(now: now) ?? -1) >= 0 }

    var body: some View {
        if let share = proceeding.progress(now: today), let left = proceeding.daysLeft(now: today),
           let since = proceeding.openSince.flatMap({ DayKey.date($0) }), let until = proceeding.registrationUntil.flatMap({ DayKey.date($0) }) {
            let big = typeSize.isAccessibilitySize
            let m = big ? LaneMetrics.largeAmount : isSmall ? .claimSmall : .claim
            VStack(alignment: .leading, spacing: 2) {
                if !big {
                    Text(T("proc.openSinceShort", since.dayMonthYear)).font(Typo.fixed(13, max: 18)).foregroundStyle(Palette.muted)
                }
                ZStack(alignment: .topLeading) {
                    ReturnLane(metrics: m, strands: 3, value: share)
                    LaneInner(metrics: m) {
                        BigNumber(text: left == 0 ? T("band.today") : left == 1 ? T("deadlines.day1") : T("deadlines.days", left),
                                  size: isSmall && !big ? 36 : 52)
                        if !big { caption(15) }
                    }
                }
                if big { caption(17) }
                Text(T("proc.lastDayLabel", until.dayMonthYear)).font(big ? Typo.text(17) : Typo.fixed(13, max: 18))
                    .foregroundStyle(Palette.muted)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("proc.until", until.longDay) + ", " + RegistrationDeadline.daysText(left))
            .accessibilityIdentifier("registrationUntil")
        }
    }

    private func caption(_ size: CGFloat) -> some View {
        Text(T("proc.daysCaption")).font(Typo.text(size, .regular, .subheadline)).foregroundStyle(Palette.muted)
            .fixedSize(horizontal: false, vertical: true)
    }
}

// MARK: - Klein, für Listen

/// Die Kehre im Kleinen (44 × 36), immer gleich breit.
struct MiniLane: View {
    enum Look: Equatable {
        case draft, conciliation, paid, rejected
        /// Verstrichener Anteil der Frist.
        case running(Double)
        /// Klage, Anmeldung möglich: verstrichener Anteil, 1 = Ende noch nicht bekannt.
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
            return .claim(p?.progress(now: now) ?? 1)
        case .waitingFirst, .waitingSecond:
            guard let d = DeadlineSpan.days(c, now: now) else { return .running(1) }
            return .running(DeadlineSpan.fraction(total: d.total, elapsed: d.elapsed))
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
        case .draft, .conciliation, .claimRegistered: return (1, Palette.accent, Palette.accent)
        case .paid: return (1, Palette.paid, Palette.paid)
        case .rejected: return (0.5, Palette.muted, Palette.bandOpen)
        case .running(let f): return (CGFloat(f), Palette.accent, f >= 1 ? Palette.accent : Palette.bandOpen)
        case .claim(let f): return (CGFloat(f), Palette.accent, Palette.bandOpen)
        case .claimClosed: return (0, Palette.accent, Palette.bandOpen)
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
            // Angemeldet: ein Haken in der Kehre (Grün bleibt dem Geld vorbehalten).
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

/// Gerader Pfeil nach rechts: der Hinweg einer Reise (Eingabe von Start und Ziel).
struct TripArrow: Shape {
    func path(in rect: CGRect) -> Path {
        let head: CGFloat = 16, half: CGFloat = 4
        var path = Path()
        path.addRect(CGRect(x: rect.minX, y: rect.midY - half, width: max(rect.width - head, 0) + 0.5, height: 2 * half))
        path.move(to: CGPoint(x: rect.maxX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX - head, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - head, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

/// Gerader Pfeil nach links bis zu einem Anteil der Breite: was mit einem Portal zurückkommt.
struct BackArrow: Shape {
    let share: Double

    func path(in rect: CGRect) -> Path {
        let head: CGFloat = 20, half: CGFloat = 6
        let end = rect.minX + max(rect.width * CGFloat(min(max(share, 0), 1)), head)
        var path = Path()
        path.addRect(CGRect(x: rect.minX + head - 0.5, y: rect.midY - half, width: end - rect.minX - head + 0.5, height: 2 * half))
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.minX + head, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX + head, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

// MARK: - Akten: Auszahlungen des Jahres

/// Ein Pfeil nach links; jeder Abschnitt ist eine Auszahlung im Verhältnis ihres Betrags, die früheste an der Spitze.
struct YearArrow: View {
    struct Part: Equatable {
        let party: String
        let amount: Double
    }

    let parts: [Part]
    static let head: CGFloat = 33

    /// Auszahlungen eines Jahres, die früheste zuerst.
    static func parts(_ cases: [CaseFile], year: Int, calendar: Calendar = .current) -> [Part] {
        cases.filter { c in
            guard c.stage == .paid, c.paidAmount > 0, let d = c.paidAt else { return false }
            return calendar.component(.year, from: d) == year
        }
        .sorted { ($0.paidAt ?? .distantPast) < ($1.paidAt ?? .distantPast) }
        .map { Part(party: $0.counterparty, amount: $0.paidAmount) }
    }

    /// Breiten im Verhältnis der Beträge, keine schmaler als 4 (bei sehr vielen Auszahlungen gleich schmal).
    static func widths(_ amounts: [Double], total: CGFloat, gap: CGFloat = 3) -> [CGFloat] {
        guard !amounts.isEmpty else { return [] }
        let room = max(total - gap * CGFloat(amounts.count - 1), 0), least: CGFloat = 4
        guard room > least * CGFloat(amounts.count) else { return amounts.map { _ in room / CGFloat(amounts.count) } }
        var small = Set<Int>()
        while true {
            let rest = room - least * CGFloat(small.count)
            let sum = amounts.indices.filter { !small.contains($0) }.reduce(0.0) { $0 + amounts[$1] }
            func width(_ i: Int) -> CGFloat { small.contains(i) ? least : rest * CGFloat(amounts[i] / max(sum, 0.01)) }
            let next = amounts.indices.filter { !small.contains($0) && width($0) < least }
            if next.isEmpty { return amounts.indices.map(width) }
            small.formUnion(next)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Canvas { context, size in
                let gap: CGFloat = parts.count > 40 ? 1 : 3
                let widths = Self.widths(parts.map(\.amount), total: size.width - Self.head, gap: gap)
                var arrow = Path()
                arrow.move(to: CGPoint(x: 0, y: 25))
                arrow.addLine(to: CGPoint(x: Self.head + 0.5, y: 0))
                arrow.addLine(to: CGPoint(x: Self.head + 0.5, y: 50))
                arrow.closeSubpath()
                context.fill(arrow, with: .color(Palette.paid))
                var x = Self.head
                for w in widths {
                    context.fill(Path(CGRect(x: x, y: 14, width: w, height: 22)), with: .color(Palette.paid))
                    x += w + gap
                }
            }
            .frame(height: 50)
            HStack(spacing: 12) {
                Text(parts.first?.party ?? "").padding(.leading, Self.head)
                Spacer(minLength: 0)
                if parts.count > 1 { Text(parts.last?.party ?? "") }
            }
            .font(Typo.fixed(13, max: 18)).foregroundStyle(Palette.muted)
            .lineLimit(1).minimumScaleFactor(0.8)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(parts.map { "\($0.party): \($0.amount.money())" }.joined(separator: ", "))
        .accessibilityIdentifier("yearArrow")
    }
}

// MARK: - Prüfen: was wem zusteht

/// Ineinanderliegende Bahnen vom Bildschirmrand: Jede endet genau vor ihrem Betrag. Gleiche Höhe für jedes Verkehrsmittel.
struct NestedLanes: View {
    struct Row: Equatable {
        let amount: String
        let condition: String
    }

    let rows: [Row]
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Sätze nach Verkehrsmittel, die innerste Bahn zuerst (dieselben Zahlen rechnet `Rules.swift`).
    static func rows(_ mode: TransportMode) -> [Row] {
        func euro(_ v: Double) -> String { v.formatted(.currency(code: "EUR").precision(.fractionLength(0)).locale(AppLang.locale)) }
        func percent(_ v: Double) -> String { v.formatted(.percent.precision(.fractionLength(0)).locale(AppLang.locale)) }
        switch mode {
        case .flight:
            return [Row(amount: euro(FlightRules.band(distanceKm: 1500, bothInScope: false)), condition: T("check.upToKm", 1500.0.whole)),
                    Row(amount: euro(FlightRules.band(distanceKm: 3500, bothInScope: false)), condition: T("check.upToKm", 3500.0.whole)),
                    Row(amount: euro(FlightRules.band(distanceKm: 3501, bothInScope: false)), condition: T("check.overKm", 3500.0.whole))]
        case .rail:
            return [Row(amount: percent(RailRules.share(delayMinutes: 60)), condition: T("check.fromMin", 60)),
                    Row(amount: percent(RailRules.share(delayMinutes: 120)), condition: T("check.fromMin", 120))]
        case .bus:
            return [Row(amount: percent(0.5), condition: T("check.overMin", 120))]
        }
    }

    private var isFlight: Bool { rows.count > 2 }
    private var band: CGFloat { isFlight ? 14 : 20 }
    /// Radien von innen nach außen; der äußere Rand liegt bei jedem Verkehrsmittel gleich.
    private var radii: [CGFloat] { isFlight ? [26, 62, 98] : rows.count == 2 ? [43, 95] : [95] }
    private var middle: CGFloat { (radii.last ?? 95) + band / 2 + 1 }
    /// Pfeilspitzen: 167 vom rechten Rand, genau vor den Texten.
    private func tip(_ width: CGFloat) -> CGFloat { max(width - 167, 120) }

    var body: some View {
        if typeSize.isAccessibilitySize { list } else { drawing }
    }

    private var drawing: some View {
        GeometryReader { geo in
            let w = geo.size.width
            ZStack(alignment: .topLeading) {
                ForEach(rows.indices, id: \.self) { i in
                    lane(radii[i], width: w).fill(color(i))
                    HStack(alignment: .firstTextBaseline, spacing: 9) {
                        Text(rows[i].amount).font(Typo.fixed(28, max: 32)).monospacedDigit().foregroundStyle(Palette.ink)
                        Text(rows[i].condition).font(Typo.fixed(13, max: 16)).foregroundStyle(Palette.muted)
                    }
                    .lineLimit(1).minimumScaleFactor(0.6)
                    .frame(width: tip(w) - 10, height: 34, alignment: .leading)
                    .offset(y: middle + radii[i] - 17)
                    .accessibilityElement(children: .combine)
                }
            }
        }
        .frame(height: 2 * middle + 10)
    }

    /// Bahn und Pfeil als eine Form.
    private func lane(_ r: CGFloat, width: CGFloat) -> Path {
        let xr = width - (radii.last ?? 95) - band / 2, tip = self.tip(width)
        let long: CGFloat = isFlight ? 21 : 27, half: CGFloat = isFlight ? 15 : 19
        var line = Path()
        line.move(to: CGPoint(x: -20, y: middle - r))
        line.addLine(to: CGPoint(x: xr, y: middle - r))
        line.addArc(center: CGPoint(x: xr, y: middle), radius: r, startAngle: .degrees(-90), endAngle: .degrees(90), clockwise: false)
        line.addLine(to: CGPoint(x: tip + long, y: middle + r))
        var out = line.strokedPath(StrokeStyle(lineWidth: band, lineCap: .butt))
        out.move(to: CGPoint(x: tip, y: middle + r))
        out.addLine(to: CGPoint(x: tip + long, y: middle + r - half))
        out.addLine(to: CGPoint(x: tip + long, y: middle + r + half))
        out.closeSubpath()
        return out
    }

    private func color(_ i: Int) -> Color {
        [Palette.accent3, Palette.accent2, Palette.accent][i + 3 - rows.count]
    }

    private var list: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(rows.indices, id: \.self) { i in
                VStack(alignment: .leading, spacing: 2) {
                    Text(rows[i].amount).font(Typo.fixed(36, max: 40)).monospacedDigit().foregroundStyle(Palette.ink)
                    Text(rows[i].condition).font(Typo.text(17)).foregroundStyle(Palette.muted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(alignment: .trailing) { MiniLane(look: .running(1)) }
                .padding(.vertical, 10)
                .accessibilityElement(children: .combine)
            }
        }
    }
}
