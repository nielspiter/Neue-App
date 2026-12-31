import SwiftUI
import PhotoCore

// Der Verlauf über mehrere Tage: zwei Spuren, der obere und der untere Wert je für sich, jede mit ihrer eigenen Grenze. Ein Punkt ist das
// Mittel einer Tageszeit. Unter der Linie, in der getönten Fläche = im Ziel; darüber und in Himbeere = nicht im Ziel. Dieselbe Rechnung in
// Woche, Messwoche, Bericht und PDF. Der Strich (`BarSpan`) gehört dagegen immer zu einem einzelnen Wertepaar mit seinen zwei Zahlen.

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

    init(_ means: [Average], target: TargetRange?, height: CGFloat, leastBelow: Double = TrackLayout.leastBelow) {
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
        below = max(reach(-1, upperLine, lowerLine), leastBelow)
    }

    var unit: CGFloat { height / CGFloat(above + below) }
    /// Höhe der Grenze, in beiden Spuren gleich.
    var line: CGFloat { CGFloat(above) * unit }

    private func reference(_ track: Track) -> Double { track == .upper ? upperLine : lowerLine }
    func y(_ value: Double, _ track: Track) -> CGFloat { CGFloat(above - (value - reference(track))) * unit }

    /// `clear`: so viel Luft bleibt mindestens zwischen Punkt und Linie.
    /// Farbe und Seite der Linie sagen immer dasselbe: Ein Wert genau auf der Grenze steht auf der Linie, einer knapp darunter hängt an ihr.
    func dot(_ mean: Average, _ track: Track, target: TargetRange?, radius: CGFloat, clear: CGFloat = 0) -> Dot {
        let place = y(track.value(mean), track)
        guard let target else { return Dot(y: place, isOver: false) }
        let isOver = track.isOver(target.check(mean))
        return Dot(y: isOver ? min(place, line - radius - clear) : max(place, line + radius + GoalZones.edge + clear), isOver: isOver)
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
    init(_ means: [Average], target: TargetRange?, count: Int, width: CGFloat, height: CGFloat, dot: CGFloat = 5, share: CGFloat = 0.35) {
        tracks = TrackLayout(means, target: target, height: height)
        self.width = width
        self.count = max(count, 1)
        radius = min(max(width / CGFloat(max(count, 1)) * share, 1.2), dot)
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
    func trackGround(_ track: Track, layout: TrackLayout, target: TargetRange?, plot: CGFloat, width: CGFloat, text: CGFloat,
                     zone: Color = Praxis.zone) {
        if let target {
            goalZone(from: 0, to: plot, top: layout.line, bottom: layout.height + TrackLayout.tail, color: zone)
            sideNumber(track.limit(target), y: layout.line, width: width, text: text)
        } else {
            for value in layout.grid(track, spacing: text * 2.6) {
                let y = layout.y(Double(value), track)
                fill(Path(CGRect(x: 0, y: y - 0.5, width: plot, height: 1)), with: .color(Praxis.line))
                sideNumber(value, y: y, width: width, text: text)
            }
        }
        let full = Praxis.width(track.name, text)
        let room = TrackSide.width(text) - 9
        let size = full <= room ? text : text * room / full
        draw(Text(verbatim: track.name).font(.system(size: size)).foregroundColor(Praxis.mute),
             at: CGPoint(x: width, y: layout.line + text * 1.2), anchor: .trailing)
    }

    private func sideNumber(_ value: Int, y: CGFloat, width: CGFloat, text: CGFloat) {
        draw(Text(verbatim: "\(value)").font(.system(size: text, weight: .medium)).foregroundColor(Praxis.ink), at: CGPoint(x: width, y: y), anchor: .trailing)
    }
}

// MARK: Die Woche

/// Sieben Tage nebeneinander in zwei Spuren, je Tag links der Morgen, rechts der Abend. Über einem Punkt, der nicht im Ziel ist, steht sein
/// Wert. Noch offen: kleiner blasser Punkt in der Farbe seiner Tageszeit, auch an kommenden Tagen. Ausgelassen: Der Platz bleibt leer.
struct WeekTracks: View, Animatable {
    let days: [WeekColumn]
    /// Höhe beider Spuren mit dem Abstand dazwischen.
    var height: CGFloat = 110
    var target: TargetRange?
    /// Grenzen, Namen und Werte. Ohne sie bleibt nur das Muster der sieben Tage, bevor es eine Messung gibt.
    var showsValues = false
    /// Jetzt. Was danach kommt, ist noch offen.
    var now: Date = AppClock.now
    /// Zum Abschluss der Messwoche ist kein Tag hervorgehoben.
    var marksToday = true
    /// Farbe der Zielflächen, passend zum Grund der Seite.
    var zone: Color = Praxis.zone
    /// Neue Gestaltung: kleinere Punkte und mehr Punkte je mmHg, damit 137, 138 und 140 sichtbar verschieden hoch liegen.
    var isAiry = false
    /// 0 bis 1: Die Punkte erscheinen einer nach dem anderen.
    var progress: CGFloat = 1

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    private static var textSize: CGFloat { Praxis.size(15, relativeTo: .footnote, max: 25) }
    private static var valueSize: CGFloat { Praxis.size(16, relativeTo: .footnote, max: 18) }
    /// Platz zwischen den Spuren: Auslauf der oberen Zielfläche und die Werte der unteren Spur.
    static let gap: CGFloat = 28

    static let airyRadius: CGFloat = 4.5
    /// So viele mmHg unter der Linie zeigt die neue Gestaltung mindestens.
    static let airyBelow: Double = 8

    private var between: CGFloat { isAiry ? 30 : Self.gap }
    private var clear: CGFloat { isAiry ? Self.airyClear(track) : 0 }

    /// Luft zwischen Punkt und Ziellinie, damit kein Punkt an ihr klebt: mehr, wo die Spur hoch genug dafür ist.
    nonisolated static func airyClear(_ track: CGFloat) -> CGFloat { min(max((track - 32) * 0.25, 1), 4) }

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

    private var track: CGFloat { max((height - between) / 2, 1) }
    private var radius: CGFloat {
        if isAiry { return Self.airyRadius }
        if track < 30 { return 4 }
        if track < 44 { return 5 }
        return track < 70 ? 6 : 6.5
    }
    private var headroom: CGFloat { showsValues ? radius + 5 + ceil(Self.valueSize * 0.76) : radius }

    /// Zwei Plätze je Tag. Messungen nachts und tagsüber bekommen einen eigenen dazu, keine fällt weg.
    private static func slots(_ day: WeekColumn) -> [Slot] {
        [Daypart.night, .morning, .daytime, .evening].compactMap { part in
            let mean = Insights.average(day.readings, part)
            return mean == nil && (part == .night || part == .daytime) ? nil : Slot(part: part, mean: mean)
        }
    }

    private func placed(_ day: WeekColumn, cell: CGFloat) -> [Slot] {
        let slots = Self.slots(day)
        // Morgen und Abend eines Tages stehen enger zusammen als zwei Tage: So sieht man sieben Paare.
        let wanted: CGFloat = slots.count <= 2 ? radius * 2 + 5 : radius * 2 + 2
        let step = min(wanted, (cell - 2 * radius) / CGFloat(max(slots.count - 1, 1)))
        return slots.enumerated().map { index, slot in
            Slot(part: slot.part, mean: slot.mean, offset: (CGFloat(index) - CGFloat(slots.count - 1) / 2) * step)
        }
    }

    /// Welche Tageszeiten eines Tages noch kommen, jede bekommt ihr Zeichen.
    static func openParts(_ day: WeekColumn, now: Date) -> [Daypart] {
        slots(day).filter { $0.mean == nil && Insights.isOpen($0.part, on: day.day, now: now) }.map(\.part)
    }

    /// Das höchste Mittel des Tages in dieser Spur, das nicht im Ziel ist. Sein Wert steht über seinem Punkt.
    static func missed(_ day: WeekColumn, _ track: Track, target: TargetRange) -> Average? {
        slots(day).compactMap(\.mean).filter { track.isOver(target.check($0)) }.max { track.value($0) < track.value($1) }
    }

    // MARK: Zeichnen

    var body: some View {
        Canvas { context, size in draw(in: context, width: size.width) }
            .frame(height: headroom + height + TrackLayout.tail + 6 + ceil(Self.textSize * 1.25))
    }

    private func draw(in context: GraphicsContext, width: CGFloat) {
        let means = days.flatMap { Self.slots($0) }.compactMap(\.mean)
        let layout = TrackLayout(means, target: target, height: track, leastBelow: isAiry ? Self.airyBelow : TrackLayout.leastBelow)
        let plot = showsValues ? width - TrackSide.width(Self.textSize) : width
        for (index, track) in Track.allCases.enumerated() {
            var field = context
            field.translateBy(x: 0, y: headroom + CGFloat(index) * (self.track + between))
            if showsValues { field.trackGround(track, layout: layout, target: target, plot: plot, width: width, text: Self.textSize, zone: zone) }
            drawDots(track, layout: layout, plot: plot, in: field)
        }
        drawNames(plot: plot, width: width, in: context)
    }

    private func drawDots(_ track: Track, layout: TrackLayout, plot: CGFloat, in context: GraphicsContext) {
        let cell = plot / CGFloat(max(days.count, 1))
        for (index, day) in days.enumerated() {
            let middle = (CGFloat(index) + 0.5) * cell
            let missed = target.flatMap { Self.missed(day, track, target: $0) }
            for (place, slot) in placed(day, cell: cell).enumerated() {
                let x = middle + slot.offset
                guard let mean = slot.mean else {
                    if Insights.isOpen(slot.part, on: day.day, now: now) {
                        context.fillDot(x: x, y: (layout.line + layout.height) / 2, radius: radius - 1.5, color: slot.part.color.opacity(GhostBar.faint))
                    }
                    continue
                }
                let grown = Self.growth(progress, place: min(2 * index + place, Self.places - 1))
                guard grown > 0 else { continue }
                let dot = layout.dot(mean, track, target: target, radius: radius, clear: clear)
                context.fillDot(x: x, y: dot.y, radius: radius * grown, color: dot.isOver ? Praxis.over : slot.part.color)
                if showsValues, grown >= 1, let target, missed == mean {
                    drawValue(track.number(mean.shown(target)), x: x, y: dot.y - radius - 3, cell: cell, plot: plot, in: context)
                }
            }
        }
    }

    /// Der Wert über seinem Punkt, so klein, dass zwei Tage nebeneinander passen.
    private func drawValue(_ value: Int, x: CGFloat, y: CGFloat, cell: CGFloat, plot: CGFloat, in context: GraphicsContext) {
        let text = "\(value)"
        let size = Self.valueSize * min((cell - 4) / max(Praxis.width(text, Self.valueSize) * 1.06, 1), 1)
        let half = Praxis.width(text, size) * 1.06 / 2
        // Auf der Grundlinie gesetzt: Die Zeile hätte sonst unter den Ziffern Luft.
        let descender = Praxis.lineHeight(size) - Praxis.ascender(size)
        context.draw(Text(verbatim: text).font(.system(size: size, weight: .semibold)).foregroundColor(Praxis.over),
                     at: CGPoint(x: min(max(x, half), max(plot - half, half)), y: y + descender), anchor: .bottom)
    }

    private func drawNames(plot: CGFloat, width: CGFloat, in context: GraphicsContext) {
        let y = headroom + height + TrackLayout.tail + 6
        let cell = plot / CGFloat(max(days.count, 1))
        for (index, day) in days.enumerated() {
            let isToday = marksToday && Calendar.current.isDate(day.day, inSameDayAs: now)
            let label = Text(day.day.weekdayShort).font(.system(size: Self.textSize, weight: isToday ? .semibold : .regular))
                .foregroundColor(isToday ? Praxis.ink : Praxis.mute)
            context.draw(label, at: CGPoint(x: (CGFloat(index) + 0.5) * cell, y: y), anchor: .top)
        }
        guard showsValues else { return }
        context.draw(Text(verbatim: "mmHg").font(.system(size: Self.textSize)).foregroundColor(Praxis.mute), at: CGPoint(x: width, y: y), anchor: .topTrailing)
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
    /// Platz über jeder Spur, auch für den beschrifteten Ausreißer.
    private static var headroom: CGFloat { ceil(textSize) + 10 }
    private static var gap: CGFloat { max(20, headroom) }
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
            // Oben wie unten steht der höchste Wert an seinem Punkt, rot nur, wenn er über dem Ziel liegt.
            if let target, let day = Self.highest(means, track), let dot = dots[day], let mean = means[day] {
                label(track.number(mean.shown(target)), x: plan.x(day), y: dot.y - plan.radius - 2, limit: plan.width,
                      color: dot.isOver ? Praxis.over : Praxis.ink, in: field)
            }
        }
        drawDates(plan, width: width, y: Self.headroom + 2 * height + Self.gap + Self.dates, in: context)
    }

    /// Tag mit dem höchsten Wert dieser Spur, bei Gleichstand der jüngste. `nil`: keine Messung.
    static func highest(_ means: [Average?], _ track: Track) -> Int? {
        var found: (day: Int, value: Double)?
        for (day, mean) in means.enumerated() {
            guard let mean else { continue }
            let value = track.value(mean)
            if value >= (found?.value ?? 0) { found = (day, value) }
        }
        return found?.day
    }

    private func label(_ value: Int, x: CGFloat, y: CGFloat, limit: CGFloat, color: Color, in context: GraphicsContext) {
        let text = "\(value)"
        let half = Praxis.width(text, Self.textSize) * 1.08 / 2
        context.draw(Text(verbatim: text).font(.system(size: Self.textSize, weight: .semibold)).foregroundColor(color),
                     at: CGPoint(x: min(max(x, half), max(limit - half, half)), y: y), anchor: .bottom)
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
                    let name = day(index).dayMonthShort
                    return mark(index, plain(name), plan: plan, limit: width, in: context)
                }
                marks = dates + [last]
                if zip(marks, marks.dropFirst()).allSatisfy({ $0.to + 8 <= $1.from }) { break }
            }
        }
        for mark in marks { context.draw(mark.word, at: CGPoint(x: mark.from, y: y), anchor: .topLeading) }
    }
}
