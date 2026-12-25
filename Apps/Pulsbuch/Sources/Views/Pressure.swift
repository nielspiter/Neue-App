import SwiftUI
import UIKit
import CoreText
import PhotoCore

// Das Zeichen der App: ein Strich vom oberen bis zum unteren Wert, seine Länge ist immer ein echter Wert. Jedes Zeichen heißt überall
// dasselbe: dunkel = morgens, blaugrau = abends, ein abgesetztes Ende in Himbeere = genau dieser Wert ist nicht im Ziel (oben der
// obere, unten der untere), gepunktet = Ziel, kleiner leerer Umriss = noch offen, kurzer Querstrich = keine Messung.

extension Daypart {
    var color: Color {
        switch self {
        case .morning: return Praxis.data
        case .evening: return Praxis.dusk
        case .daytime, .night: return Praxis.faint
        }
    }

}

// MARK: Bausteine

/// Maße der sichtbaren Ziffern, damit ihre Kanten genau an Linien und am Satz darunter stehen.
struct InkMetrics {
    let left: CGFloat
    let width: CGFloat
    let height: CGFloat
    let ascender: CGFloat

    /// Große Zahlen sind leicht, kleine normal.
    static func weight(_ size: CGFloat) -> UIFont.Weight { size >= 36 ? .light : .regular }
    static func kern(_ size: CGFloat) -> CGFloat { -0.025 * size }

    init(_ text: String, size: CGFloat) {
        let font = UIFont.systemFont(ofSize: size, weight: Self.weight(size))
        let string = NSAttributedString(string: text, attributes: [.font: font, .kern: Self.kern(size)])
        let box = CTLineGetBoundsWithOptions(CTLineCreateWithAttributedString(string as CFAttributedString), .useGlyphPathBounds)
        left = box.isNull || box.isEmpty ? 0 : box.minX
        width = box.isNull || box.isEmpty ? 0 : box.width
        height = font.capHeight
        ascender = font.ascender
    }

    /// Größe, mit der alle diese Zahlen in die Breite passen, höchstens `size`.
    static func fitting(_ texts: [String], size: CGFloat, width: CGFloat) -> CGFloat {
        let widest = texts.map { InkMetrics($0, size: size).width }.max() ?? 0
        return widest <= width || widest == 0 ? size : max(size * width / widest, 12)
    }
}

/// Eine Zahl, deren Rahmen genau die sichtbaren Ziffern umschließt.
struct InkNumber: View {
    private let text: String
    private let size: CGFloat
    private let label: Text

    init(_ text: String, size: CGFloat, color: Color = Praxis.ink) {
        self.text = text
        self.size = size
        label = Text(verbatim: text).foregroundColor(color)
    }

    init(_ value: Int, size: CGFloat, isOver: Bool = false) {
        self.init("\(value)", size: size, color: isOver ? Praxis.over : Praxis.ink)
    }

    /// „140/88“. In Himbeere steht nur die Zahl, die nicht im Ziel ist.
    init(_ mean: ShownMean, size: CGFloat, check: TargetCheck) {
        text = mean.text
        self.size = size
        label = PairText.make(mean, check: check)
    }

    var body: some View {
        let ink = InkMetrics(text, size: size)
        label
            .font(.system(size: size, weight: size >= 36 ? .light : .regular))
            .kerning(InkMetrics.kern(size))
            .lineLimit(1)
            .fixedSize()
            .offset(x: -ink.left, y: ink.height - ink.ascender)
            .frame(width: ink.width, height: ink.height, alignment: .topLeading)
    }
}

/// „140/88“ als Text, jede Zahl für sich gefärbt.
enum PairText {
    static func make(_ mean: ShownMean, check: TargetCheck, color: Color = Praxis.ink) -> Text {
        let upper = Text(verbatim: "\(mean.systolic)").foregroundColor(check.isUpperOver ? Praxis.over : color)
        let lower = Text(verbatim: "\(mean.diastolic)").foregroundColor(check.isLowerOver ? Praxis.over : color)
        return upper + Text(verbatim: "/").foregroundColor(color) + lower
    }
}

/// Text, der mit seiner Grundlinie auf einer bestimmten Höhe steht.
struct BaseText: View {
    let text: String
    let size: CGFloat
    var weight: Font.Weight = .regular
    var color: Color = Praxis.mute
    let x: CGFloat
    let baseline: CGFloat

    var body: some View {
        Text(verbatim: text)
            .font(.system(size: size, weight: weight))
            .foregroundStyle(color)
            .lineLimit(1)
            .fixedSize()
            .offset(x: x, y: baseline - Praxis.ascender(size))
    }
}

/// Wo ein Strich beginnt und wie lang er ist, immer im Maßstab. Er behält die Farbe seiner Tageszeit. Ist der obere oder der untere Wert
/// nicht im Ziel, ist dieses Ende abgesetzt und in Himbeere. Auf einem Schwarzweiß-Ausdruck trägt die Fuge das Zeichen.
struct BarSpan: Equatable {
    /// Ein Stück des Strichs, von seinem oberen Ende gemessen.
    struct Piece: Equatable {
        var top: CGFloat
        var height: CGFloat
        var isOver: Bool
    }

    var top: CGFloat
    var height: CGFloat
    let width: CGFloat
    var check = TargetCheck()

    var isOver: Bool { !check.isUnder }

    init(top: CGFloat, bottom: CGFloat, width: CGFloat) {
        self.top = top
        height = max(bottom - top, width)
        self.width = width
    }

    /// Ein Strich für ein Mittel, Lage und Regel ungerundet.
    init(_ mean: Average, width: CGFloat, target: TargetRange?, y: (Double) -> CGFloat) {
        self.init(top: y(mean.exactSystolic), bottom: y(mean.exactDiastolic), width: width)
        check = target?.check(mean) ?? TargetCheck()
    }

    /// Ein Strich für eine einzelne Messung.
    init(systolic: Int, diastolic: Int, width: CGFloat, target: TargetRange?, y: (Double) -> CGFloat) {
        self.init(Average(systolic: systolic, diastolic: diastolic), width: width, target: target, y: y)
    }

    /// Fuge zwischen Ende und Strich. Bei sehr dünnen Strichen (90 Tage und mehr) bleibt nur die Farbe.
    static func gap(_ width: CGFloat) -> CGFloat { width < 2 ? 0 : (width < 14 ? 1.6 : 2) }

    /// Länge eines Endes: außen rund, darum bei schmalen Strichen etwas länger als breit.
    static func end(_ width: CGFloat) -> CGFloat { width < 11.6 ? width + 2.4 : width * 0.62 }

    /// Die Stücke von oben nach unten. Zusammen mit den Fugen sind sie immer so lang wie der echte Wert.
    var pieces: [Piece] {
        let gap = Self.gap(width)
        let count: CGFloat = (check.isUpperOver ? 1 : 0) + (check.isLowerOver ? 1 : 0)
        guard count > 0 else { return [Piece(top: 0, height: height, isOver: false)] }
        // Sehr kurzer Strich: Die Enden nehmen zusammen höchstens zwei Drittel.
        let end = min(Self.end(width), max(height * 2 / 3 / count - gap, 0.5))
        let first = check.isUpperOver ? end + gap : 0
        let last = check.isLowerOver ? end + gap : 0
        var result: [Piece] = []
        if check.isUpperOver { result.append(Piece(top: 0, height: end, isOver: true)) }
        result.append(Piece(top: first, height: max(height - first - last, 0), isOver: false))
        if check.isLowerOver { result.append(Piece(top: height - end, height: end, isOver: true)) }
        return result
    }
}

extension GraphicsContext {
    /// Der Strich in der Farbe seiner Tageszeit mit seinen abgesetzten Enden. `grown` unter 1: Er wächst noch, die Enden kommen zuletzt.
    func fillStroke(_ span: BarSpan, x: CGFloat, part: Daypart, grown: CGFloat = 1) {
        let width = span.width
        guard grown >= 1 else {
            guard grown > 0 else { return }
            let rect = CGRect(x: x, y: span.top, width: width, height: max(span.height * grown, width))
            return fill(Path(roundedRect: rect, cornerRadius: width / 2), with: .color(part.color))
        }
        let shape = Path(roundedRect: CGRect(x: x, y: span.top, width: width, height: span.height), cornerRadius: width / 2)
        for piece in span.pieces {
            var inside = self
            inside.clip(to: Path(CGRect(x: x - 1, y: span.top + piece.top, width: width + 2, height: piece.height)))
            inside.fill(shape, with: .color(piece.isOver ? Praxis.over : part.color))
        }
    }

    /// Gepunktete Linie: das eigene Ziel.
    func goalLine(from: CGFloat, to: CGFloat, y: CGFloat) {
        var path = Path()
        path.move(to: CGPoint(x: from + 1, y: y))
        path.addLine(to: CGPoint(x: to - 1, y: y))
        stroke(path, with: .color(Praxis.goal), style: Praxis.dots)
    }
}

struct StrokeBar: View {
    let span: BarSpan
    let part: Daypart

    var body: some View {
        Canvas { context, _ in
            var own = span
            own.top = 0
            context.fillStroke(own, x: 0, part: part)
        }
        .frame(width: span.width, height: span.height)
    }
}

/// Strich mit beiden Zahlen daneben. `unit` = Punkte je mmHg, damit Striche nebeneinander dieselbe Skala haben.
struct SpanNumbers: View {
    let mean: Average
    let size: CGFloat
    let height: CGFloat
    let width: CGFloat
    let gap: CGFloat
    let unit: CGFloat
    let part: Daypart
    var target: TargetRange?

    var body: some View {
        let span = BarSpan(mean, width: width, target: target) { CGFloat(mean.exactSystolic - $0) * unit }
        let shown = mean.shown(target)
        HStack(alignment: .center, spacing: gap) {
            StrokeBar(span: span, part: part)
            VStack(alignment: .leading, spacing: 0) {
                InkNumber(shown.systolic, size: size, isOver: span.check.isUpperOver)
                Spacer(minLength: 0)
                InkNumber(shown.diastolic, size: size, isOver: span.check.isLowerOver)
            }
        }
        .frame(height: height)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Spoken.mean(mean, target: target))
    }
}

/// Was VoiceOver zu einem Wert sagt.
enum Spoken {
    /// „Oben 139, nicht unter Ziel 135. Unten 87, nicht unter Ziel 85. 7:41, Puls 71“
    static func mean(_ mean: Average, target: TargetRange?, meta: String = "") -> String {
        let check = target?.check(mean) ?? TargetCheck()
        let shown = mean.shown(target)
        func part(_ name: String, _ value: Int, _ goal: Int?, _ isOver: Bool) -> String {
            guard let goal else { return "\(name) \(value)" }
            return "\(name) \(value), " + (isOver ? T("spoken.notunder", goal) : T("spoken.under", goal))
        }
        let parts = [part(T("value.top"), shown.systolic, target?.systolicBelow, check.isUpperOver),
                     part(T("value.bottom"), shown.diastolic, target?.diastolicBelow, check.isLowerOver), meta]
        return parts.filter { !$0.isEmpty }.joined(separator: ". ")
    }
}

/// Leerer Umriss: hier kommt noch eine Messung hin.
struct GhostBar: View {
    /// Höhe, wo eine einzelne Messung noch aussteht: klein, damit sie nicht wie ein Wert aussieht.
    static let open: CGFloat = 24
    let width: CGFloat
    /// `nil` = so hoch wie der Platz.
    var height: CGFloat?

    var body: some View {
        Capsule().inset(by: 1).stroke(Praxis.dusk, style: Praxis.ghost).frame(width: width, height: height)
    }
}

/// Gepunktete Linie: das eigene Ziel.
struct GoalLine: View {
    var body: some View {
        DashedLine().stroke(Praxis.goal, style: Praxis.dots).frame(height: 2)
    }
}

struct DashedLine: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return path
    }
}

/// Eine Obergrenze: gepunktete Linie, die Zahl steht darunter, so wie die Messung darunter liegen soll.
struct GoalLimit: View {
    let value: Int
    let size: CGFloat
    var name: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 11) {
            GoalLine()
            HStack(alignment: .bottom, spacing: 12) {
                InkNumber(value, size: size)
                if let name {
                    Text(name).font(Praxis.text(17, max: 26)).foregroundStyle(Praxis.mute)
                        .lineLimit(1).minimumScaleFactor(0.7)
                        .alignmentGuide(.bottom) { $0[.lastTextBaseline] }
                }
            }
        }
    }
}

/// Pfeil nach oben, nur im Kreis neben „Nicht im Ziel“.
private struct ArrowShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.minY))
        path.move(to: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.45))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.45))
        return path
    }
}

private struct CheckShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.55))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.35, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        return path
    }
}

/// Gefüllter Kreis: Haken = im Ziel, Pfeil = nicht im Ziel. Kein Lob, kein Tadel, keine Stufen.
struct StatusMark: View {
    let isUnder: Bool
    let size: CGFloat

    var body: some View {
        Circle().fill(isUnder ? Praxis.data : Praxis.over)
            .overlay {
                if isUnder {
                    CheckShape()
                        .stroke(Praxis.paper, style: StrokeStyle(lineWidth: size * 0.092, lineCap: .round, lineJoin: .round))
                        .frame(width: size * 0.42, height: size * 0.32)
                } else {
                    ArrowShape()
                        .stroke(Praxis.paper, style: StrokeStyle(lineWidth: size * 0.092, lineCap: .round, lineJoin: .round))
                        .frame(width: size * 0.40, height: size * 0.46)
                }
            }
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

/// „Im Ziel“ oder „Nicht im Ziel“. Verglichen wird nur mit dem selbst eingetragenen Ziel.
struct GoalSentence: View {
    let isUnder: Bool
    /// Größe bei normaler Schrift und die Grenze, bis zu der sie wächst.
    var base: CGFloat = 26
    var limit: CGFloat = 53

    var body: some View {
        let size = Praxis.size(base, relativeTo: .title2, max: limit)
        HStack(spacing: size * 0.34) {
            StatusMark(isUnder: isUnder, size: size * 0.92)
            Text(isUnder ? T("today.under") : T("today.notunder"))
                .font(.system(size: size, weight: .semibold))
                .kerning(-0.3)
                .foregroundStyle(Praxis.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
    }
}

/// Noch keine Messung: leerer Umriss an der Stelle des Strichs, „Oben“ und „Unten“ an den Plätzen der Zahlen.
struct EmptyColumn<Content: View>: View {
    let height: CGFloat
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            InkNumber(T("value.top"), size: 54, color: Praxis.mute).accessibilityHidden(true)
            Spacer(minLength: 16)
            content
            Spacer(minLength: 16)
            InkNumber(T("value.bottom"), size: 54, color: Praxis.mute).accessibilityHidden(true)
        }
        .frame(minHeight: height)
        .padding(.trailing, 44)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(alignment: .trailing) { GhostBar(width: 24) }
    }
}

// MARK: Die Woche

/// Sieben Tage nebeneinander, je Tageszeit EIN Strich, das Mittel: links morgens, rechts abends. Dieselbe Zeichnung auf „Heute“ und nach
/// der Messwoche. Gepunktet laufen beide Ziele durch, ihre Zahl steht am rechten Rand. Ist ein Mittel nicht im Ziel, stehen seine zwei
/// Zahlen darüber. Noch offen: kleiner Umriss. Ausgelassen: kurzer Querstrich.
struct WeekStrokes: View, Animatable {
    let days: [WeekColumn]
    /// Höhe vom höchsten bis zum tiefsten Wert.
    var height: CGFloat = 190
    var target: TargetRange?
    /// Diese Tageszeit von heute steht groß auf der Seite: Ihr Strich ist breiter.
    var accent: Daypart?
    /// Jetzt. Was danach kommt, ist noch offen.
    var now: Date = AppClock.now
    var showsPairs = true
    /// 0 bis 1: Die Striche wachsen einer nach dem anderen von links nach rechts, mit `accent` nur dieser eine.
    var progress: CGFloat = 1

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    private static let bar: CGFloat = 11
    private static let accentBar: CGFloat = 20
    private static let gap: CGFloat = 5
    private static let block = 2 * bar + gap
    private static var textSize: CGFloat { Praxis.size(15, relativeTo: .footnote, max: 25) }

    // MARK: Wachsen

    static let places = 14
    private static let stagger = 0.09
    private static let single = 0.5
    /// Dauer des ganzen Wachsens.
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
    }

    /// Zwei Plätze je Tag. Messungen nachts und tagsüber bekommen einen eigenen dazu, keine fällt weg.
    private static func slots(_ day: WeekColumn) -> [Slot] {
        [Daypart.night, .morning, .daytime, .evening].compactMap { part in
            let mean = Insights.average(day.readings, part)
            return mean == nil && (part == .night || part == .daytime) ? nil : Slot(part: part, mean: mean)
        }
    }

    private var means: [Average] { days.flatMap { Self.slots($0) }.compactMap(\.mean) }
    private var hasOver: Bool { target.map { goal in means.contains { !goal.check($0).isUnder } } ?? false }

    /// Skala: alle Mittel und das Ziel.
    private var range: ClosedRange<Double> {
        var highs: [Double] = means.map(\.exactSystolic)
        var lows: [Double] = means.map(\.exactDiastolic)
        if let target {
            highs.append(Double(target.systolicBelow))
            lows.append(Double(target.diastolicBelow))
        }
        let top = highs.max() ?? 135
        return min(lows.min() ?? 85, top - 30)...top
    }

    /// Platz über den Strichen für die Zahlen.
    private var headroom: CGFloat { showsPairs && hasOver ? ceil(Self.textSize * 1.5) : ceil(Self.textSize * 0.65) }

    var body: some View {
        Canvas { context, size in
            var field = context
            field.translateBy(x: 0, y: headroom)
            draw(in: field, width: size.width)
        }
        .frame(height: headroom + height + 8 + ceil(Self.textSize * 1.25))
    }

    private func draw(in context: GraphicsContext, width: CGFloat) {
        let range = self.range
        func y(_ value: Double) -> CGFloat { height * CGFloat((range.upperBound - value) / (range.upperBound - range.lowerBound)) }
        let size = Self.textSize
        let goals = target.map { [$0.systolicBelow, $0.diastolicBelow] } ?? []
        let plot = goals.isEmpty ? width : width - Praxis.width("135", size) - 18
        for goal in goals {
            let place = y(Double(goal))
            context.goalLine(from: 0, to: plot, y: place)
            context.draw(Text(verbatim: "\(goal)").font(.system(size: size)).foregroundColor(Praxis.mute), at: CGPoint(x: width, y: place), anchor: .trailing)
        }
        // Breiter Strich nur, wenn heute der letzte Tag im Bild ist und zwei Plätze hat.
        let wide = accent.flatMap { part -> Daypart? in
            guard let last = days.last, Calendar.current.isDate(last.day, inSameDayAs: now), Self.slots(last).count == 2 else { return nil }
            return part
        }
        let last = wide == nil ? Self.block : Self.block + Self.accentBar - Self.bar
        let step = max((plot - last) / CGFloat(max(days.count - 1, 1)), 0)
        // Von heute zurück; ein Paar, das ein neueres berühren würde, entfällt.
        var free = CGFloat.infinity
        for (index, day) in days.enumerated().reversed() {
            let left = CGFloat(index) * step
            let own = index == days.count - 1 ? wide : nil
            drawDay(day, index: index, left: left, accent: own, y: y, in: context)
            let middle = left + (own == nil ? Self.block : last) / 2
            drawName(day.day, isAccent: own != nil, middle: middle, plot: plot, size: size, in: context)
            guard showsPairs, let target, let over = Self.slots(day).compactMap(\.mean).first(where: { !target.check($0).isUnder }) else { continue }
            let shown = over.shown(target)
            let half = Praxis.width(shown.text, size) / 2
            let x = min(max(middle, half), max(width - half, half))
            guard x + half + 6 <= free else { continue }
            free = x - half
            let label = PairText.make(shown, check: target.check(over), color: Praxis.mute).font(.system(size: size, weight: .medium))
            context.draw(label, at: CGPoint(x: x, y: y(over.exactSystolic) - 3), anchor: .bottom)
        }
    }

    private func drawName(_ day: Date, isAccent: Bool, middle: CGFloat, plot: CGFloat, size: CGFloat, in context: GraphicsContext) {
        let label = Text(day.weekdayShort).font(.system(size: size, weight: isAccent ? .semibold : .regular))
            .foregroundColor(isAccent ? Praxis.ink : Praxis.mute)
        // Große Schrift: Der erste und der letzte Tag rücken nach innen, statt am Rand abgeschnitten zu werden.
        let word = context.resolve(label)
        let half = word.measure(in: CGSize(width: 200, height: 100)).width / 2
        context.draw(word, at: CGPoint(x: min(max(middle, half), max(plot - half, half)), y: height + 8), anchor: .top)
    }

    private func drawDay(_ day: WeekColumn, index: Int, left: CGFloat, accent: Daypart?, y: (Double) -> CGFloat, in context: GraphicsContext) {
        let slots = Self.slots(day)
        // Mehr als zwei Tageszeiten: Die Striche werden schmaler, der Tag bleibt gleich breit.
        let isPair = slots.count <= 2
        let gap = isPair ? Self.gap : 2
        let narrow = isPair ? Self.bar : (Self.block - gap * CGFloat(slots.count - 1)) / CGFloat(slots.count)
        var x = left
        for (position, slot) in slots.enumerated() {
            let isAccent = slot.part == accent
            let bar = isAccent ? Self.accentBar : narrow
            if let mean = slot.mean {
                let grown = self.accent == nil ? Self.growth(progress, place: min(2 * index + position, Self.places - 1)) : (isAccent ? progress : 1)
                context.fillStroke(BarSpan(mean, width: bar, target: target, y: y), x: x, part: slot.part, grown: grown)
            } else {
                drawGap(isOpen: Insights.isOpen(slot.part, on: day.day, now: now), x: x, bar: bar, in: context)
            }
            x += bar + gap
        }
    }

    /// Noch offen: ein kleiner Umriss in der Mitte, nie so hoch wie ein Wert.
    private func drawGap(isOpen: Bool, x: CGFloat, bar: CGFloat, in context: GraphicsContext) {
        if isOpen {
            let rect = CGRect(x: x + 0.75, y: height / 2 - GhostBar.open / 2, width: bar - 1.5, height: GhostBar.open)
            context.stroke(Path(roundedRect: rect, cornerRadius: rect.width / 2), with: .color(Praxis.dusk), style: Praxis.ghost)
        } else {
            var path = Path()
            path.move(to: CGPoint(x: x + 1, y: height / 2))
            path.addLine(to: CGPoint(x: x + bar - 1, y: height / 2))
            context.stroke(path, with: .color(Praxis.rest), style: StrokeStyle(lineWidth: 2, lineCap: .round))
        }
    }
}

// MARK: Ein Band über viele Tage

/// Eine Tageszeit über 7, 30, 90 Tage oder länger: je Tag ein Strich. Dieselben Maße auf dem Bildschirm und im PDF.
struct BandLayout: Equatable {
    let high: Double
    let low: Double
    let height: CGFloat
    let width: CGFloat
    let count: Int

    /// Alle Bänder einer Seite liegen auf derselben Skala. Das Ziel gehört dazu.
    init(_ means: [Average], target: TargetRange?, count: Int, width: CGFloat, height: CGFloat) {
        let highs = means.map(\.exactSystolic) + (target.map { [Double($0.systolicBelow)] } ?? [])
        let lows = means.map(\.exactDiastolic) + (target.map { [Double($0.diastolicBelow)] } ?? [])
        let top = highs.max() ?? 135
        high = top
        low = min(lows.min() ?? 85, top - 30)
        self.height = height
        self.width = width
        self.count = max(count, 1)
    }

    /// Strich und Lücke etwa gleich breit.
    var bar: CGFloat { min(max(width / CGFloat(count) * 0.47, 0.8), 12) }
    private var step: CGFloat { count > 1 ? (width - bar) / CGFloat(count - 1) : 0 }

    func x(_ index: Int) -> CGFloat { CGFloat(index) * step }
    func y(_ value: Double) -> CGFloat { height * CGFloat((high - value) / (high - low)) }

    /// Ohne Ziel: Linien alle 20 mmHg, damit man die Höhe ablesen kann.
    var grid: [Int] { Array(stride(from: Int((low / 20).rounded(.up)) * 20, through: Int(high.rounded(.down)), by: 20)) }

    /// Tage mit Datum darunter: jeder in einer Woche, sonst in gleichen Abständen. Der letzte Tag heißt „heute“ und braucht Platz.
    func labelled(_ wanted: Int) -> [Int] {
        guard count > 7 else { return Array(0..<count) }
        let every = max(count / wanted, 1)
        return Array(stride(from: 0, to: count, by: every)).filter { count - $0 > every / 2 }
    }
}

struct PartBand: View {
    let means: [Average?]
    let first: Date
    let part: Daypart
    let layout: (CGFloat) -> BandLayout
    let height: CGFloat
    var target: TargetRange?
    /// Unter dem letzten Band stehen die Daten.
    var showsDates = false

    private static var textSize: CGFloat { Praxis.size(15, relativeTo: .footnote, max: 25) }
    /// Platz rechts für die Zahlen der Ziele.
    private static var side: CGFloat { Praxis.width("135", textSize) + 9 }

    var body: some View {
        // Oben und unten eine halbe Zeile Luft, damit die Zahlen der Ziele ganz im Bild sind.
        let edge = ceil(Self.textSize * 0.65)
        return Canvas { context, size in
            var field = context
            field.translateBy(x: 0, y: edge)
            draw(layout(size.width - Self.side), in: field, size: size)
        }
        .frame(height: edge + height + (showsDates ? 10 + ceil(Self.textSize * 1.25) : edge))
        .accessibilityHidden(true)
    }

    private func draw(_ plan: BandLayout, in context: GraphicsContext, size: CGSize) {
        let text = Self.textSize
        let goals = target.map { [$0.systolicBelow, $0.diastolicBelow] } ?? []
        for goal in goals.isEmpty ? plan.grid : goals {
            let y = plan.y(Double(goal))
            if goals.isEmpty {
                context.fill(Path(CGRect(x: 0, y: y - 0.5, width: plan.width, height: 1)), with: .color(Praxis.line))
            } else {
                context.goalLine(from: 0, to: plan.width, y: y)
            }
            context.draw(Text(verbatim: "\(goal)").font(.system(size: text)).foregroundColor(Praxis.mute), at: CGPoint(x: size.width, y: y), anchor: .trailing)
        }
        for (index, mean) in means.enumerated() {
            guard let mean else { continue }
            context.fillStroke(BarSpan(mean, width: plan.bar, target: target, y: plan.y), x: plan.x(index), part: part)
        }
        if showsDates { drawDates(plan, size: text, in: context) }
    }

    private func drawDates(_ plan: BandLayout, size: CGFloat, in context: GraphicsContext) {
        let isWeek = plan.count <= 7
        let today = context.resolve(Text(isWeek ? "" : T("report.today")).font(.system(size: size, weight: .semibold)).foregroundColor(Praxis.ink))
        let end = plan.width - (isWeek ? 0 : today.measure(in: CGSize(width: 200, height: 100)).width)
        var free: CGFloat = 0
        for index in plan.labelled(3) {
            guard let day = Calendar.current.date(byAdding: .day, value: index, to: first) else { continue }
            let name = isWeek ? day.weekdayShort : day.formatted(.dateTime.day().month(.abbreviated).locale(LanguageChoice.locale))
            let word = context.resolve(Text(name).font(.system(size: size)).foregroundColor(Praxis.mute))
            let width = word.measure(in: CGSize(width: 300, height: 100)).width
            let x = isWeek ? max(min(plan.x(index) + plan.bar / 2 - width / 2, plan.width - width), 0) : plan.x(index)
            // Ein Datum, das ein anderes oder „heute“ berühren würde, entfällt.
            guard x >= free, x + width <= (isWeek ? plan.width + 1 : end - 8) else { continue }
            context.draw(word, at: CGPoint(x: x, y: height + 10), anchor: .topLeading)
            free = x + width + 8
        }
        if !isWeek { context.draw(today, at: CGPoint(x: plan.width, y: height + 10), anchor: .topTrailing) }
    }
}

// MARK: Legenden

/// Kleiner Strich mit beiden Enden in Himbeere und die Grenze in Worten: „Nicht im Ziel: ab 135 oder ab 85“.
struct OverKey: View {
    let target: TargetRange
    /// Der Strich wächst mit dem Wort daneben.
    @ScaledMetric(relativeTo: .footnote) private var mark: CGFloat = 6

    var body: some View {
        HStack(alignment: .top, spacing: 7) {
            sample.frame(width: mark, height: mark * 4.4)
            Text(T("legend.over", target.systolicBelow, target.diastolicBelow)).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, mark * 0.4)
        }
        .accessibilityElement(children: .combine)
    }

    private var sample: some View {
        Canvas { context, size in
            var span = BarSpan(top: 0, bottom: size.height, width: size.width)
            span.check = TargetCheck(isUpperOver: true, isLowerOver: true)
            context.fillStroke(span, x: 0, part: .night)
        }
        .accessibilityHidden(true)
    }
}

struct PartKey: View {
    let part: Daypart
    @ScaledMetric(relativeTo: .footnote) private var mark: CGFloat = 16

    var body: some View {
        HStack(spacing: 7) {
            Capsule().fill(part.color).frame(width: mark * 0.375, height: mark)
            Text(part.title).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.ink)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Legende unter der Woche: die Tageszeiten in einer Zeile, darunter, was ein rotes Ende heißt. Diese Zeile steht nur da, wenn ein
/// solcher Strich im Bild ist.
struct StrokeLegend: View {
    /// Das Ziel, wenn ein Mittel im Bild es verfehlt.
    var missed: TargetRange?
    /// Auch Messungen tagsüber oder nachts im Bild.
    var hasOther = false
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    init(_ days: [WeekColumn], target: TargetRange?) {
        let sittings = days.flatMap { Insights.dayparts($0.readings) }
        hasOther = sittings.contains { $0.part == .daytime || $0.part == .night }
        guard let target else { return }
        let means = sittings.compactMap { Insights.average($0.readings) }
        missed = means.contains { !target.check($0).isUnder } ? target : nil
    }

    var body: some View {
        VStack(alignment: .leading, spacing: dynamicTypeSize.isAccessibilitySize ? 12 : 3) {
            if dynamicTypeSize.isAccessibilitySize { keys } else { FlowLayout(spacing: 20) { keys } }
            if let missed { OverKey(target: missed) }
        }
    }

    @ViewBuilder
    private var keys: some View {
        PartKey(part: .morning)
        PartKey(part: .evening)
        if hasOther { other }
    }

    private var other: some View {
        HStack(spacing: 7) {
            Capsule().fill(Praxis.faint).frame(width: 6, height: 16)
            Text(T("daypart.other")).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.ink)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Kleine Striche als Zeichen: in der Leiste, der Legende und auf der Planseite.
struct StrokeGlyph: View {
    enum Kind { case today, history, report, pair, single, empty, week }
    let kind: Kind
    var color: Color = Praxis.data

    var body: some View {
        Group {
            switch kind {
            case .today: line(6, 22)
            case .history: row([(15, 4), (15, 0), (14, 3), (14, 6)])
            case .report:
                HStack(alignment: .top, spacing: 2) { line(3, 11); line(3, 9).padding(.top, 2) }
                    .frame(width: 18, height: 22)
                    .overlay { RoundedRectangle(cornerRadius: 4).strokeBorder(color, lineWidth: 2) }
            case .pair: HStack(spacing: 3) { line(4.5, 18); line(4.5, 18) }
            case .single: line(5, 18)
            case .empty:
                Capsule().strokeBorder(color, lineWidth: 1.4).frame(width: 7, height: 18)
            case .week: HStack(spacing: 3) { ForEach(0..<7, id: \.self) { _ in line(3, 18) } }
            }
        }
        .accessibilityHidden(true)
    }

    private func line(_ width: CGFloat, _ height: CGFloat) -> some View {
        Capsule().fill(color).frame(width: width, height: height)
    }

    private func row(_ items: [(length: CGFloat, top: CGFloat)]) -> some View {
        HStack(alignment: .top, spacing: 2) {
            ForEach(items.indices, id: \.self) { index in
                line(4, items[index].length).padding(.top, items[index].top)
            }
        }
        .frame(height: 22, alignment: .top)
    }
}

/// Ein erreichter Schritt, ruhig oben eingeblendet: zwei Striche, ein Satz.
struct MomentNotice: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let badges: BadgeStore

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .top) {
                if let moment = badges.justUnlocked { notice(moment) }
            }
            .animation(.easeOut(duration: 0.35), value: badges.justUnlocked)
    }

    private func notice(_ moment: Badge) -> some View {
        HStack(spacing: 14) {
            StrokeGlyph(kind: .pair)
            VStack(alignment: .leading, spacing: 2) {
                Text(moment.title).font(Praxis.text(17, .semibold, max: 30)).foregroundStyle(Praxis.ink)
                Text(moment.detail).font(Praxis.text(15, max: 26)).foregroundStyle(Praxis.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(16)
        .background(Praxis.card, in: RoundedRectangle(cornerRadius: Praxis.radius))
        .overlay { RoundedRectangle(cornerRadius: Praxis.radius).strokeBorder(Praxis.line, lineWidth: 1) }
        .padding(.horizontal, 12)
        .transition(reduceMotion ? .opacity : .move(edge: .top).combined(with: .opacity))
        .accessibilityElement(children: .combine)
        .onTapGesture { badges.justUnlocked = nil }
        .task(id: moment.id) {
            try? await Task.sleep(nanoseconds: 4_000_000_000)
            guard !Task.isCancelled else { return }
            badges.justUnlocked = nil
        }
    }
}
