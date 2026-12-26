import SwiftUI
import PhotoCore

// Der Verlauf über mehrere Tage. Woche und Messwoche: je Tageszeit ein Strich wie im Tagesblatt (`WeekStrokes`). Bericht und PDF, bis zu
// Hunderten Tagen: zwei Spuren, der obere und der untere Wert je für sich, jede mit ihrer eigenen Grenze; ein Punkt ist das Mittel einer
// Tageszeit. Überall gilt: in der getönten Fläche = im Ziel, außerhalb und in Himbeere = nicht im Ziel.

/// Eine der zwei Spuren.
enum Track: CaseIterable {
    case upper, lower

    var name: String { self == .upper ? T("value.top") : T("value.bottom") }
    func value(_ mean: Average) -> Double { self == .upper ? mean.exactSystolic : mean.exactDiastolic }
    func number(_ mean: ShownMean) -> Int { self == .upper ? mean.systolic : mean.diastolic }
    func limit(_ target: TargetRange) -> Int { self == .upper ? target.systolicBelow : target.diastolicBelow }
    func isOver(_ check: TargetCheck) -> Bool { self == .upper ? check.isUpperOver : check.isLowerOver }
}

/// Lage der Werte in beiden Spuren: gleicher Maßstab, und die Linie liegt in beiden gleich hoch. Null ist die Oberkante einer Spur.
struct TrackLayout: Equatable {
    struct Dot: Equatable {
        let y: CGFloat
        let isOver: Bool
    }

    /// So viele mmHg zeigt jede Spur mindestens über und unter der Linie. Sonst sähen kleine Schwankungen groß aus.
    static let leastAbove: Double = 6
    static let leastBelow: Double = 10
    /// So weit läuft die Zielfläche unter der Spur noch aus.
    static let tail: CGFloat = 7

    /// Höhe einer Spur.
    let height: CGFloat
    /// mmHg über und unter der Linie.
    let above: Double
    let below: Double
    private let upperLine: Double
    private let lowerLine: Double

    init(_ means: [Average], target: TargetRange?, height: CGFloat) {
        self.height = height
        func reach(_ sign: Double, _ upper: Double, _ lower: Double) -> Double {
            let all = means.flatMap { [sign * ($0.exactSystolic - upper), sign * ($0.exactDiastolic - lower)] }
            return all.max() ?? 0
        }
        if let target {
            upperLine = Double(target.systolicBelow)
            lowerLine = Double(target.diastolicBelow)
            above = max(reach(1, upperLine, lowerLine), Self.leastAbove)
        } else {
            // Ohne Ziel beginnt jede Spur beim nächsten vollen Zehner über ihrem höchsten Wert.
            upperLine = ((means.map(\.exactSystolic).max() ?? 140) / 10).rounded(.up) * 10
            lowerLine = ((means.map(\.exactDiastolic).max() ?? 90) / 10).rounded(.up) * 10
            above = 0
        }
        below = max(reach(-1, upperLine, lowerLine), Self.leastBelow)
    }

    var unit: CGFloat { height / CGFloat(above + below) }
    /// Höhe der Grenze, in beiden Spuren gleich.
    var line: CGFloat { CGFloat(above) * unit }

    private func reference(_ track: Track) -> Double { track == .upper ? upperLine : lowerLine }
    func y(_ value: Double, _ track: Track) -> CGFloat { CGFloat(above - (value - reference(track))) * unit }

    /// Farbe und Seite der Linie sagen immer dasselbe: Ein Wert genau auf der Grenze steht auf der Linie, einer knapp darunter hängt an ihr.
    func dot(_ mean: Average, _ track: Track, target: TargetRange?, radius: CGFloat) -> Dot {
        let place = y(track.value(mean), track)
        guard let target else { return Dot(y: place, isOver: false) }
        let isOver = track.isOver(target.check(mean))
        return Dot(y: isOver ? min(place, line - radius) : max(place, line + radius + GoalZones.edge), isOver: isOver)
    }

    /// Ohne Ziel: Hilfslinien an vollen Zehnern, die oberste immer, jede mindestens `spacing` unter der vorigen.
    func grid(_ track: Track, spacing: CGFloat) -> [Int] {
        let step = [10, 20, 50, 100].first { CGFloat($0) * unit >= spacing } ?? 100
        let top = Int(reference(track))
        return Array(stride(from: top, through: top - Int(below), by: -step))
    }
}

/// Eine Tageszeit über 7, 30, 90 Tage oder länger: je Tag ein Platz. Dieselben Maße auf dem Bildschirm und im PDF.
struct BandLayout: Equatable {
    let tracks: TrackLayout
    let width: CGFloat
    let count: Int
    let radius: CGFloat

    /// `means`: alle Tageszeiten der Seite, damit sie auf derselben Skala liegen.
    init(_ means: [Average], target: TargetRange?, count: Int, width: CGFloat, height: CGFloat, dot: CGFloat = 5) {
        tracks = TrackLayout(means, target: target, height: height)
        self.width = width
        self.count = max(count, 1)
        radius = min(max(width / CGFloat(max(count, 1)) * 0.35, 1.2), dot)
    }

    private var inset: CGFloat { radius + 2 }
    private var step: CGFloat { count > 1 ? (width - 2 * inset) / CGFloat(count - 1) : 0 }

    /// Mitte des Punkts an diesem Tag.
    func x(_ index: Int) -> CGFloat { inset + CGFloat(index) * step }

    /// Tage mit Datum darunter: jeder in einer Woche, sonst in gleichen Abständen. Der letzte Tag heißt „heute“ und braucht Platz.
    func labelled(_ wanted: Int) -> [Int] {
        guard count > 7 else { return Array(0..<count) }
        let every = max(count / wanted, 1)
        return Array(stride(from: 0, to: count, by: every)).filter { count - $0 > every / 2 }
    }

    /// Linie durch die Punkte; an einem Tag ohne Messung ist sie unterbrochen.
    func path(_ dots: [TrackLayout.Dot?]) -> CGPath {
        let path = CGMutablePath()
        var isOpen = false
        for (index, dot) in dots.enumerated() {
            guard let dot else {
                isOpen = false
                continue
            }
            let point = CGPoint(x: x(index), y: dot.y)
            if isOpen { path.addLine(to: point) } else { path.move(to: point) }
            isOpen = true
        }
        return path
    }
}

/// Maße rechts neben den Spuren: dort stehen je Spur ihre Grenze und ihr Name.
enum TrackSide {
    static func width(_ text: CGFloat) -> CGFloat { min(words(text), text * 3.4) + 9 }

    private static func words(_ text: CGFloat) -> CGFloat {
        (Track.allCases.map { Praxis.width($0.name, text) } + [Praxis.width("135", text) + 2]).max() ?? 0
    }
}

extension GraphicsContext {
    func fillDot(x: CGFloat, y: CGFloat, radius: CGFloat, color: Color) {
        fill(Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: 2 * radius, height: 2 * radius)), with: .color(color))
    }

    /// Der Grund einer Spur: Zielfläche mit Grenze oder, ohne Ziel, Hilfslinien. Rechts stehen die Zahl der Linie und „Oben“ oder „Unten“.
    func trackGround(_ track: Track, layout: TrackLayout, target: TargetRange?, plot: CGFloat, width: CGFloat, text: CGFloat) {
        if let target {
            goalZone(from: 0, to: plot, top: layout.line, bottom: layout.height + TrackLayout.tail)
            sideNumber(track.limit(target), y: layout.line, width: width, text: text)
        } else {
            for value in layout.grid(track, spacing: text * 2.6) {
                let y = layout.y(Double(value), track)
                fill(Path(CGRect(x: 0, y: y - 0.5, width: plot, height: 1)), with: .color(Praxis.line))
                sideNumber(value, y: y, width: width, text: text)
            }
        }
        sideName(track, y: layout.line + text * 1.2, width: width, text: text)
    }

    /// „Oben“ oder „Unten“ rechts neben dem Feld.
    func sideName(_ track: Track, y: CGFloat, width: CGFloat, text: CGFloat) {
        let full = Praxis.width(track.name, text)
        let room = TrackSide.width(text) - 9
        let size = full <= room ? text : text * room / full
        draw(Text(verbatim: track.name).font(.system(size: size)).foregroundColor(Praxis.mute),
             at: CGPoint(x: width, y: y), anchor: .trailing)
    }

    func sideNumber(_ value: Int, y: CGFloat, width: CGFloat, text: CGFloat) {
        draw(Text(verbatim: "\(value)").font(.system(size: text, weight: .medium)).foregroundColor(Praxis.ink), at: CGPoint(x: width, y: y), anchor: .trailing)
    }
}

// MARK: Die Woche

/// Lage der Striche einer Woche: eine Skala für alle, beide Grenzen gehören dazu. Null ist die Oberkante des Felds.
struct WeekScale: Equatable {
    /// So weit reicht das Feld mindestens unter die untere Grenze, damit auch die untere Zielfläche zu sehen ist.
    static let leastBelow: Double = 8

    let top: Double
    let bottom: Double
    let height: CGFloat

    init(_ means: [Average], target: TargetRange?, height: CGFloat) {
        self.height = height
        let highest = means.map(\.exactSystolic).max()
        let lowest = means.map(\.exactDiastolic).min()
        if let target {
            let goalTop = Double(target.systolicBelow)
            let goalBottom = Double(target.diastolicBelow) - Self.leastBelow
            top = max(highest ?? goalTop, goalTop)
            bottom = min(lowest ?? goalBottom, goalBottom)
        } else {
            // Ohne Ziel reicht das Feld von einem vollen Zehner zum anderen.
            let high = ((highest ?? 140) / 10).rounded(.up) * 10
            let low = ((lowest ?? 80) / 10).rounded(.down) * 10
            top = high
            bottom = min(low, high - 10)
        }
    }

    var unit: CGFloat { height / CGFloat(top - bottom) }
    func y(_ value: Double) -> CGFloat { CGFloat(top - value) * unit }

    /// Ohne Ziel: Hilfslinien an vollen Zehnern, die oberste immer, jede mindestens `spacing` unter der vorigen.
    func grid(spacing: CGFloat) -> [Int] {
        let step = [10, 20, 50, 100].first { CGFloat($0) * unit >= spacing } ?? 100
        return Array(stride(from: Int(top), through: Int(bottom), by: -step))
    }
}

/// Sieben Tage nebeneinander, je Tageszeit ein Strich vom oberen bis zum unteren Mittel, links der Morgen, rechts der Abend. Dieselbe
/// Zeichnung wie im Tagesblatt: zwei Zielflächen, Himbeere nur außerhalb. Was das Ziel verfehlt, nennt seinen Wert, oben über dem Strich,
/// unten unter der Zielfläche. Was noch kommt oder ausgelassen ist, bleibt leer: Ein blasser Platzhalter sähe dort wie ein Wert aus.
struct WeekStrokes: View, Animatable {
    let days: [WeekColumn]
    /// Höhe des Felds, in dem die Striche stehen.
    var height: CGFloat = 110
    var target: TargetRange?
    /// Grenzen, Namen und Werte. Ohne sie bleibt nur das Muster der sieben Tage, bevor es eine Messung gibt: lauter kurze blasse Striche.
    var showsValues = false
    /// Jetzt. Was danach kommt, ist noch offen.
    var now: Date = AppClock.now
    /// Zum Abschluss der Messwoche ist kein Tag hervorgehoben.
    var marksToday = true
    /// 0 bis 1: Die Striche wachsen einer nach dem anderen.
    var progress: CGFloat = 1

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    private static var textSize: CGFloat { Praxis.size(15, relativeTo: .footnote, max: 25) }
    private static var valueSize: CGFloat { Praxis.size(14, relativeTo: .footnote, max: 17) }
    /// So weit läuft die untere Zielfläche unter dem Feld noch aus.
    private static let tail: CGFloat = 4
    /// Luft zwischen einem Wert und seinem Strich oder der Zielfläche.
    private static let air: CGFloat = 3

    // MARK: Nacheinander erscheinen

    static let places = 14
    private static let stagger = 0.09
    private static let single = 0.4
    static let duration = single + stagger * Double(places - 1)

    static func growth(_ progress: CGFloat, place: Int) -> CGFloat {
        guard progress < 1 else { return 1 }
        let time = Double(progress) * duration - stagger * Double(place)
        let share = min(max(time / single, 0), 1)
        return CGFloat(1 - (1 - share) * (1 - share))
    }

    // MARK: Maße

    private struct Slot {
        let part: Daypart
        let mean: Average?
        /// Abstand von der Mitte des Tages.
        var offset: CGFloat = 0
    }

    private var bar: CGFloat { height < 90 ? 10 : (height < 170 ? 12 : 14) }
    private var valueHeight: CGFloat { ceil(Self.valueSize * 0.76) }
    private var headroom: CGFloat { showsValues ? BarSpan.least + Self.air + valueHeight : 0 }
    /// Unter dem Feld: Auslauf der Zielfläche und darunter die Werte, die unten nicht im Ziel sind.
    private var footroom: CGFloat { showsValues ? Self.tail + Self.air + valueHeight : 0 }
    private var namesTop: CGFloat { headroom + height + footroom + 5 }

    /// Zwei Plätze je Tag. Messungen nachts und tagsüber bekommen einen eigenen dazu, keine fällt weg.
    private static func slots(_ day: WeekColumn) -> [Slot] {
        [Daypart.night, .morning, .daytime, .evening].compactMap { part in
            let mean = Insights.average(day.readings, part)
            return mean == nil && (part == .night || part == .daytime) ? nil : Slot(part: part, mean: mean)
        }
    }

    private func placed(_ day: WeekColumn, cell: CGFloat) -> [Slot] {
        let slots = Self.slots(day)
        let wanted: CGFloat = slots.count <= 2 ? bar + 7 : bar + 2
        let gaps = CGFloat(max(slots.count - 1, 1))
        let step = min(wanted, (cell - bar) / gaps)
        return slots.enumerated().map { index, slot in
            let place = CGFloat(index) - CGFloat(slots.count - 1) / 2
            return Slot(part: slot.part, mean: slot.mean, offset: place * step)
        }
    }

    /// Welche Tageszeiten eines Tages noch kommen. Gezeichnet werden sie nur im Muster vor der ersten Messung.
    static func openParts(_ day: WeekColumn, now: Date) -> [Daypart] {
        slots(day).filter { $0.mean == nil && Insights.isOpen($0.part, on: day.day, now: now) }.map(\.part)
    }

    /// Das höchste Mittel des Tages in diesem Wert, das nicht im Ziel ist. Es wird genannt.
    static func missed(_ day: WeekColumn, _ track: Track, target: TargetRange) -> Average? {
        slots(day).compactMap(\.mean).filter { track.isOver(target.check($0)) }.max { track.value($0) < track.value($1) }
    }

    // MARK: Zeichnen

    var body: some View {
        Canvas { context, size in draw(in: context, width: size.width) }
            .frame(height: namesTop + ceil(Self.textSize * 1.25))
    }

    private func draw(in context: GraphicsContext, width: CGFloat) {
        let means = days.flatMap { Self.slots($0) }.compactMap(\.mean)
        let scale = WeekScale(means, target: target, height: height)
        let plot = showsValues ? width - TrackSide.width(Self.textSize) : width
        var field = context
        field.translateBy(x: 0, y: headroom)
        if showsValues {
            drawGround(scale, means: means, plot: plot, width: width, in: field)
            drawStrokes(scale, plot: plot, in: field)
        } else {
            drawPattern(plot: plot, in: field)
        }
        drawNames(plot: plot, width: width, in: context)
    }

    /// Beide Zielflächen mit ihren Grenzen, ohne Ziel Hilfslinien. Rechts stehen die Zahlen und „Oben“ und „Unten“.
    private func drawGround(_ scale: WeekScale, means: [Average], plot: CGFloat, width: CGFloat, in context: GraphicsContext) {
        let text = Self.textSize
        guard let target else {
            for value in scale.grid(spacing: text * 1.6) {
                let y = scale.y(Double(value))
                context.fill(Path(CGRect(x: 0, y: y - 0.5, width: plot, height: 1)), with: .color(Praxis.line))
                context.sideNumber(value, y: y, width: width, text: text)
            }
            return
        }
        let spans = means.map { BarSpan($0, width: bar, target: target, y: scale.y) }
        let zones = GoalZones(target, spans: spans, bottom: height + Self.tail, y: scale.y)
        context.goalZones(zones, from: 0, to: plot)
        // Liegen beide Ziele dicht zusammen, fehlen die Namen, und die Zahlen berühren sich trotzdem nicht.
        let hasNames = zones.lower - zones.upper >= text * 2.4
        let lower = max(zones.lower, zones.upper + text * 1.15)
        for (track, y) in [(Track.upper, zones.upper), (Track.lower, lower)] {
            context.sideNumber(track.limit(target), y: y, width: width, text: text)
            if hasNames { context.sideName(track, y: y + text * 1.2, width: width, text: text) }
        }
    }

    private func drawStrokes(_ scale: WeekScale, plot: CGFloat, in context: GraphicsContext) {
        let cell = plot / CGFloat(max(days.count, 1))
        for (index, day) in days.enumerated() {
            let middle = (CGFloat(index) + 0.5) * cell
            var upper = target.flatMap { Self.missed(day, .upper, target: $0) }
            var lower = target.flatMap { Self.missed(day, .lower, target: $0) }
            for (place, slot) in placed(day, cell: cell).enumerated() {
                guard let mean = slot.mean else { continue }
                let grown = Self.growth(progress, place: min(2 * index + place, Self.places - 1))
                guard grown > 0 else { continue }
                let x = middle + slot.offset
                let span = BarSpan(mean, width: bar, target: target, y: scale.y)
                context.fillStroke(span, x: x - bar / 2, part: slot.part, grown: grown)
                guard grown >= 1 else { continue }
                // Jeder Wert steht je Tag nur einmal da, auch wenn zwei Tageszeiten dasselbe Mittel haben.
                let shown = mean.shown(target)
                if upper == mean {
                    drawValue(shown.systolic, x: x, baseline: span.top - Self.air, cell: cell, plot: plot, in: context)
                    upper = nil
                }
                if lower == mean {
                    let baseline = height + footroom
                    drawValue(shown.diastolic, x: x, baseline: baseline, cell: cell, plot: plot, in: context)
                    lower = nil
                }
            }
        }
    }

    /// Vor der ersten Messung: je Tag zwei kurze blasse Striche, ohne Skala und ohne Ziel.
    private func drawPattern(plot: CGFloat, in context: GraphicsContext) {
        let cell = plot / CGFloat(max(days.count, 1))
        let length = min(GhostBar.open, height)
        for (index, day) in days.enumerated() {
            let middle = (CGFloat(index) + 0.5) * cell
            let open = Self.openParts(day, now: now)
            for slot in placed(day, cell: cell) where open.contains(slot.part) {
                let x = middle + slot.offset - bar / 2
                let rect = CGRect(x: x, y: height - length, width: bar, height: length)
                let color = slot.part.color.opacity(GhostBar.faint)
                context.fill(Path(roundedRect: rect, cornerRadius: bar / 2), with: .color(color))
            }
        }
    }

    /// Ein verfehlter Wert, mittig zu seinem Strich und so klein, dass zwei Tage nebeneinander passen.
    private func drawValue(_ value: Int, x: CGFloat, baseline: CGFloat, cell: CGFloat, plot: CGFloat, in context: GraphicsContext) {
        let text = "\(value)"
        let full = Praxis.width(text, Self.valueSize) * 1.06
        let size = Self.valueSize * min((cell - 4) / max(full, 1), 1)
        let half = Praxis.width(text, size) * 1.06 / 2
        let place = min(max(x, half), max(plot - half, half))
        // Auf der Grundlinie gesetzt: Die Zeile hätte sonst unter den Ziffern Luft.
        let descender = Praxis.lineHeight(size) - Praxis.ascender(size)
        let label = Text(verbatim: text).font(.system(size: size, weight: .semibold)).foregroundColor(Praxis.over)
        context.draw(label, at: CGPoint(x: place, y: baseline + descender), anchor: .bottom)
    }

    private func drawNames(plot: CGFloat, width: CGFloat, in context: GraphicsContext) {
        let y = namesTop
        let cell = plot / CGFloat(max(days.count, 1))
        for (index, day) in days.enumerated() {
            let isToday = marksToday && Calendar.current.isDate(day.day, inSameDayAs: now)
            let label = Text(day.day.weekdayShort).font(.system(size: Self.textSize, weight: isToday ? .semibold : .regular))
                .foregroundColor(isToday ? Praxis.ink : Praxis.mute)
            context.draw(label, at: CGPoint(x: (CGFloat(index) + 0.5) * cell, y: y), anchor: .top)
        }
        guard showsValues else { return }
        let unit = Text(verbatim: "mmHg").font(.system(size: Self.textSize)).foregroundColor(Praxis.mute)
        context.draw(unit, at: CGPoint(x: width, y: y), anchor: .topTrailing)
    }
}

// MARK: Eine Tageszeit über viele Tage

/// Das Diagramm im Bericht: eine Tageszeit in zwei Spuren, je Tag ein Punkt, eine zarte Linie verbindet aufeinanderfolgende Tage.
struct PartTracks: View {
    let means: [Average?]
    let first: Date
    let part: Daypart
    let layout: (CGFloat) -> BandLayout
    /// Höhe einer Spur, wie in `layout`.
    let height: CGFloat
    var target: TargetRange?

    private static var textSize: CGFloat { Praxis.size(15, relativeTo: .footnote, max: 25) }
    private static let gap: CGFloat = 20
    private static let headroom: CGFloat = 8
    private static let dates: CGFloat = TrackLayout.tail + 7

    var body: some View {
        Canvas { context, size in
            draw(layout(size.width - TrackSide.width(Self.textSize)), in: context, width: size.width)
        }
        .frame(height: Self.headroom + 2 * height + Self.gap + Self.dates + ceil(Self.textSize * 1.25))
        .accessibilityHidden(true)
    }

    private func draw(_ plan: BandLayout, in context: GraphicsContext, width: CGFloat) {
        for (index, track) in Track.allCases.enumerated() {
            var field = context
            field.translateBy(x: 0, y: Self.headroom + CGFloat(index) * (height + Self.gap))
            field.trackGround(track, layout: plan.tracks, target: target, plot: plan.width, width: width, text: Self.textSize)
            let dots = means.map { mean in mean.map { plan.tracks.dot($0, track, target: target, radius: plan.radius) } }
            field.stroke(Path(plan.path(dots)), with: .color(part.color.opacity(0.4)),
                         style: StrokeStyle(lineWidth: plan.radius < 2 ? 1 : 1.5, lineCap: .round, lineJoin: .round))
            for (day, dot) in dots.enumerated() {
                guard let dot else { continue }
                field.fillDot(x: plan.x(day), y: dot.y, radius: plan.radius, color: dot.isOver ? Praxis.over : part.color)
            }
        }
        drawDates(plan, width: width, y: Self.headroom + 2 * height + Self.gap + Self.dates, in: context)
    }

    private struct Mark {
        let word: GraphicsContext.ResolvedText
        let from: CGFloat
        let to: CGFloat
    }

    private func mark(_ index: Int, _ text: Text, plan: BandLayout, limit: CGFloat, in context: GraphicsContext) -> Mark {
        let word = context.resolve(text)
        let width = word.measure(in: CGSize(width: 300, height: 100)).width
        // Mittig unter seinem Punkt, aber nie über den Rand hinaus.
        let from = min(max(plan.x(index) - width / 2, 0), max(limit - width, 0))
        return Mark(word: word, from: from, to: from + width)
    }

    private func drawDates(_ plan: BandLayout, width: CGFloat, y: CGFloat, in context: GraphicsContext) {
        func day(_ index: Int) -> Date { Calendar.current.date(byAdding: .day, value: index, to: first) ?? first }
        func plain(_ text: String) -> Text { Text(verbatim: text).font(.system(size: Self.textSize)).foregroundColor(Praxis.mute) }
        var marks: [Mark] = []
        if plan.count <= 7 {
            marks = (0..<plan.count).map { mark($0, plain(day($0).weekdayShort), plan: plan, limit: plan.width, in: context) }
        } else {
            let today = Text(T("report.today")).font(.system(size: Self.textSize, weight: .semibold)).foregroundColor(Praxis.ink)
            let last = mark(plan.count - 1, today, plan: plan, limit: width, in: context)
            // Gleiche Abstände: Passen bei großer Schrift nicht alle Daten, werden es weniger, statt dass mittendrin eines fehlt.
            for wanted in [3, 2, 1] {
                let dates = plan.labelled(wanted).map { index -> Mark in
                    let name = day(index).formatted(.dateTime.day().month(.abbreviated).locale(LanguageChoice.locale))
                    return mark(index, plain(name), plan: plan, limit: width, in: context)
                }
                marks = dates + [last]
                if zip(marks, marks.dropFirst()).allSatisfy({ $0.to + 8 <= $1.from }) { break }
            }
        }
        for mark in marks { context.draw(mark.word, at: CGPoint(x: mark.from, y: y), anchor: .topLeading) }
    }
}
