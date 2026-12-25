import SwiftUI
import UIKit
import CoreText
import PhotoCore

// Das Zeichen der App: ein Strich vom oberen bis zum unteren Wert. Groß trägt er „Heute“ und das Eintragen, klein die Woche, den
// Verlauf, den Tag, den Bericht, das PDF und die Premium-Seite. Seine Länge ist immer ein echter Wert. Jedes Zeichen heißt überall
// dasselbe: dunkel = morgens, blaugrau = abends, Himbeere mit Pfeil = nicht im Ziel (der ganze Strich, nur beim einen großen auf
// „Heute“ genau das Ende, das über seiner Grenze liegt),
// gepunktet = Ziel,
// leerer Umriss = noch offen, kurzer Strich = keine Messung.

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
    private let color: Color

    init(_ text: String, size: CGFloat, color: Color = Praxis.ink) {
        self.text = text
        self.size = size
        self.color = color
    }

    init(_ value: Int, size: CGFloat, isOver: Bool = false) {
        self.init("\(value)", size: size, color: isOver ? Praxis.over : Praxis.ink)
    }

    /// „140/88“. Nicht im Ziel ist immer das Paar.
    init(_ mean: ShownMean, size: CGFloat, isOver: Bool) {
        self.init(mean.text, size: size, color: isOver ? Praxis.over : Praxis.ink)
    }

    var body: some View {
        let ink = InkMetrics(text, size: size)
        Text(verbatim: text)
            .font(.system(size: size, weight: size >= 36 ? .light : .regular))
            .kerning(InkMetrics.kern(size))
            .foregroundStyle(color)
            .lineLimit(1)
            .fixedSize()
            .offset(x: -ink.left, y: ink.height - ink.ascender)
            .frame(width: ink.width, height: ink.height, alignment: .topLeading)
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

/// Wo ein Strich beginnt und wie lang er ist, immer im Maßstab. Er behält die Farbe seiner Tageszeit. Himbeere ist nur das Ende, das
/// nicht im Ziel ist: oben das Stück über der oberen Grenze, unten ein ebenso gemessenes Stück für den unteren Wert.
struct BarSpan: Equatable {
    var top: CGFloat
    var height: CGFloat
    var isOver = false
    /// Höhen der Ziel-Linien, die über den Strich laufen, vom oberen Ende gemessen. Dort bleibt die Linie hell zu sehen.
    var notches: [CGFloat] = []
    /// Länge des Stücks am oberen und am unteren Ende, das nicht im Ziel ist.
    var overTop: CGFloat = 0
    var overBottom: CGFloat = 0

    init(top: CGFloat, bottom: CGFloat, width: CGFloat, isOver: Bool = false, goals: [CGFloat] = []) {
        self.top = top
        height = max(bottom - top, width)
        self.isOver = isOver
        let end = top + height
        notches = goals.filter { $0 > top + 2 && $0 < end - 1 }.map { $0 - top }
    }

    /// Ein Strich für ein Mittel, Lage und Regel ungerundet.
    init(_ mean: Average, width: CGFloat, target: TargetRange?, y: (Double) -> CGFloat) {
        let goals = target.map { [y(Double($0.systolicBelow)), y(Double($0.diastolicBelow))] } ?? []
        self.init(top: y(mean.exactSystolic), bottom: y(mean.exactDiastolic), width: width,
                  isOver: target.map { !$0.check(mean).isUnder } ?? false, goals: goals)
        guard let target else { return }
        let check = target.check(mean)
        // Mindestens die Rundung, sonst wäre „genau 135“ nicht zu sehen; beide Stücke zusammen nie mehr als der Strich.
        func piece(_ length: CGFloat) -> CGFloat { min(max(length, width * 0.5), height / 2) }
        if check.isUpperOver { overTop = piece(goals[0] - top) }
        if check.isLowerOver { overBottom = piece(goals[1] - y(mean.exactDiastolic)) }
    }

    /// Ein Strich für eine einzelne Messung.
    init(systolic: Int, diastolic: Int, width: CGFloat, target: TargetRange?, y: (Double) -> CGFloat) {
        self.init(Average(systolic: systolic, diastolic: diastolic), width: width, target: target, y: y)
    }
}

extension BarSpan {
    /// So schmal, dass die gepunktete Linie auf dem Strich nur aus zwei verlorenen Punkten bestünde.
    static func isSmall(_ width: CGFloat) -> Bool { width < 20 }
}

extension GraphicsContext {
    /// Der Strich in der Farbe seiner Tageszeit, die Enden über der Grenze in Himbeere.
    /// `exact`: nur für den großen Strich mit Skala. Klein sahen winzige rote Enden neben der roten Zahl aus wie ein Fehler.
    func fillStroke(_ rect: CGRect, span: BarSpan, part: Daypart, exact: Bool = false) {
        let shape = Path(roundedRect: rect, cornerRadius: rect.width / 2)
        guard span.isOver else { return fill(shape, with: .color(part.color)) }
        guard exact else { return fill(shape, with: .color(Praxis.over)) }
        fill(shape, with: .color(part.color))
        var inside = self
        inside.clip(to: shape)
        for (y, height) in [(rect.minY, span.overTop), (rect.maxY - span.overBottom, span.overBottom)] where height > 0 {
            inside.fill(Path(CGRect(x: rect.minX, y: y, width: rect.width, height: height)), with: .color(Praxis.over))
        }
    }
}

struct StrokeBar: View {
    let span: BarSpan
    let width: CGFloat
    let part: Daypart

    var body: some View {
        let isSmall = BarSpan.isSmall(width)
        Rectangle().fill(span.isOver ? Praxis.over : part.color)
            .clipShape(Capsule())
            .overlay(alignment: .top) {
                ZStack(alignment: .top) {
                    ForEach(isSmall ? [] : span.notches, id: \.self) { height in
                        DashedLine().stroke(Praxis.paper, style: Praxis.dots).frame(height: 2).padding(.horizontal, 2).offset(y: height - 1)
                    }
                }
            }
            .frame(width: width, height: span.height)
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
            StrokeBar(span: span, width: width, part: part)
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top, spacing: 7) {
                    InkNumber(shown.systolic, size: size, isOver: span.overTop > 0)
                    if span.isOver { OverArrow(size: size * 0.24) }
                }
                Spacer(minLength: 0)
                InkNumber(shown.diastolic, size: size, isOver: span.overBottom > 0)
            }
        }
        .frame(height: height)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(MeasureColumn.spokenMean(mean, target: target, meta: ""))
    }
}

/// Leerer Umriss: hier kommt noch eine Messung hin.
struct GhostBar: View {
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

/// Pfeil nach oben: nicht im Ziel.
struct OverArrow: View {
    let size: CGFloat
    var color: Color = Praxis.over

    var body: some View {
        ArrowShape()
            .stroke(color, style: ArrowShape.style(size))
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

struct ArrowShape: Shape {
    static func style(_ size: CGFloat) -> StrokeStyle {
        StrokeStyle(lineWidth: max(size * 0.14, 1.8), lineCap: .round, lineJoin: .round)
    }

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

// MARK: Der große Strich mit Skala

/// Das Feld reicht vom höheren aus Wert und Ziel bis zum tieferen aus Wert und Ziel, alles in einem Maßstab.
struct ScaleLayout: Equatable {
    struct Tick: Equatable {
        let value: Int
        /// Langer Teilstrich mit Zahl.
        let isMajor: Bool
    }

    let top: Double
    let bottom: Double
    let height: CGFloat

    init(mean: Average?, target: TargetRange?, height: CGFloat) {
        let highs = [mean?.exactSystolic, target.map { Double($0.systolicBelow) }].compactMap { $0 }
        let lows = [mean?.exactDiastolic, target.map { Double($0.diastolicBelow) }].compactMap { $0 }
        let highest = highs.max() ?? 140
        top = highest
        bottom = min(lows.min() ?? 80, highest - 10)
        self.height = height
    }

    var unit: CGFloat { height / CGFloat(top - bottom) }
    func y(_ value: Double) -> CGFloat { CGFloat(top - value) * unit }

    /// Teilstriche alle 10 mmHg, bei weiter Spanne alle 20. Wo das Wort eines Ziels steht, bleibt Platz.
    func ticks(target: TargetRange?, label: CGFloat) -> [Tick] {
        let step = unit * 10 >= 11 ? 10 : 20
        let goals = target.map { [y(Double($0.systolicBelow)), y(Double($0.diastolicBelow))] } ?? []
        let first = Int((bottom / Double(step)).rounded(.up)) * step
        return stride(from: first, through: Int(top.rounded(.down)), by: step).compactMap { value in
            let place = y(Double(value))
            let isBlocked = goals.contains { place - $0 > -label * 0.8 && place - $0 < label * 2 }
            return isBlocked ? nil : Tick(value: value, isMajor: value % (step * 2) == 0)
        }
    }
}

/// Strich, Teilstriche und die zwei Obergrenzen. Das Wort „unter 135“ steht unter seiner Linie, dort, wo die Messung liegen soll.
struct ScaleStroke: View, Animatable {
    /// `nil`: noch keine Messung, nur Skala und Ziel.
    let mean: Average?
    var part: Daypart = .morning
    let target: TargetRange?
    let height: CGFloat
    /// Größte Schrift: breiterer Strich, keine Teilstriche; die Wörter stehen außerhalb.
    var isLarge = false
    /// 0 bis 1: Der Strich wächst von oben nach unten.
    var progress: CGFloat = 1

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    static let width: CGFloat = 118
    static let largeWidth: CGFloat = 54
    /// So weit ragt die Zeichnung oben und unten über das Feld hinaus.
    static let headroom: CGFloat = 12
    static let footroom: CGFloat = 26
    private static let barX: CGFloat = 11

    private var bar: CGFloat { isLarge ? 32 : 24 }

    var body: some View {
        Canvas { context, size in
            var field = context
            field.translateBy(x: 0, y: Self.headroom)
            draw(in: field, width: size.width)
        }
        .frame(width: isLarge ? Self.largeWidth : Self.width, height: height + Self.headroom + Self.footroom)
        .accessibilityHidden(true)
    }

    private func draw(in context: GraphicsContext, width: CGFloat) {
        let layout = ScaleLayout(mean: mean, target: target, height: height)
        let label = Praxis.size(15, relativeTo: .footnote, max: 19)
        if !isLarge { drawTicks(layout, label: label, in: context, width: width) }
        let goals = target.map { [$0.systolicBelow, $0.diastolicBelow] } ?? []
        for goal in goals {
            line(from: 0, to: width, y: layout.y(Double(goal)), color: Praxis.goal, in: context)
        }
        if let mean, progress > 0 {
            let span = BarSpan(mean, width: bar, target: target, y: layout.y)
            let rect = CGRect(x: Self.barX, y: span.top, width: bar, height: max(span.height * progress, bar))
            // Liegt der untere Wert zu hoch, zeigt das blasse Stück bis zur Linie, wie viel fehlt. Sonst sähe „zu hoch“ aus wie „zu kurz“.
            if span.overBottom > 0, progress >= 1, let limit = goals.last {
                let missing = CGRect(x: Self.barX, y: rect.maxY - bar / 2, width: bar, height: max(layout.y(Double(limit)) - rect.maxY + bar / 2, 0))
                let round = RectangleCornerRadii(bottomLeading: bar / 2, bottomTrailing: bar / 2)
                context.fill(Path(roundedRect: missing, cornerRadii: round), with: .color(Praxis.over.opacity(0.2)))
            }
            context.fillStroke(rect, span: span, part: part, exact: true)
            for notch in span.notches where notch < rect.height {
                line(from: Self.barX + 3, to: Self.barX + bar - 2, y: span.top + notch, color: Praxis.paper, in: context)
            }
        }
        guard !isLarge else { return }
        let isTight = goals.count == 2 && layout.y(Double(goals[1])) - layout.y(Double(goals[0])) < label * 1.4
        for (index, goal) in goals.enumerated() {
            let y = layout.y(Double(goal))
            // Liegen beide Ziele dicht zusammen, steht das obere Wort ausnahmsweise über seiner Linie.
            let isAbove = isTight && index == 0
            word(T("goal.short", goal), size: label, weight: .medium, color: Praxis.ink,
                 at: CGPoint(x: width, y: isAbove ? y - 2 : y + 3), anchor: isAbove ? .bottomTrailing : .topTrailing, in: context)
        }
    }

    private func drawTicks(_ layout: ScaleLayout, label: CGFloat, in context: GraphicsContext, width: CGFloat) {
        let start = Self.barX + bar + 9
        for tick in layout.ticks(target: target, label: label) {
            let y = layout.y(Double(tick.value))
            var path = Path()
            path.move(to: CGPoint(x: start, y: y))
            path.addLine(to: CGPoint(x: start + (tick.isMajor ? 12 : 7), y: y))
            context.stroke(path, with: .color(Praxis.tick), style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
            if tick.isMajor {
                word("\(tick.value)", size: label, weight: .regular, color: Praxis.mute, at: CGPoint(x: width, y: y), anchor: .trailing, in: context)
            }
        }
    }

    private func line(from: CGFloat, to: CGFloat, y: CGFloat, color: Color, in context: GraphicsContext) {
        var path = Path()
        path.move(to: CGPoint(x: from + 1, y: y))
        path.addLine(to: CGPoint(x: to - 1, y: y))
        context.stroke(path, with: .color(color), style: Praxis.dots)
    }

    /// Text rechts neben dem Strich. Ist er zu lang (große Schrift, lange Sprache), wird er kleiner.
    private func word(_ text: String, size: CGFloat, weight: Font.Weight, color: Color, at point: CGPoint, anchor: UnitPoint,
                      in context: GraphicsContext) {
        let room = Self.width - Self.barX - bar - 5
        let full = Praxis.width(text, size) * 1.05
        let own = full <= room ? size : size * room / full
        context.draw(Text(verbatim: text).font(.system(size: own, weight: weight)).foregroundColor(color), at: point, anchor: anchor)
    }
}

/// Die große Messung: beide Zahlen direkt untereinander, rechts der Strich auf seiner Skala mit den zwei Obergrenzen.
/// Eine neue Messung wächst einmal von oben nach unten.
struct MeasureColumn: View {
    struct Stroke: Equatable {
        var systolic: Int
        var diastolic: Int
    }

    let mean: Average
    var part: Daypart = .morning
    var target: TargetRange?
    /// Wechselt dieser Wert, wächst der Strich neu.
    var trigger: Date?
    var height: CGFloat = 200
    /// Größte Schrift: Namen über den Zahlen, breiterer Strich.
    var isLarge = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var grown: CGFloat = 1
    @State private var opacity: Double = 1

    /// Skala für Diagramme: mindestens 60 bis 180, bei höheren oder tieferen Werten weiter.
    static func scale(_ strokes: [Stroke]) -> ClosedRange<Int> {
        let top = strokes.map(\.systolic).max() ?? 180
        let bottom = strokes.map(\.diastolic).min() ?? 60
        let high = max(180, (top + 19) / 20 * 20)
        let low = min(60, bottom / 20 * 20)
        return low...high
    }

    /// Abstand zwischen den beiden Zahlen.
    static let gap: CGFloat = 24

    /// Je Zahl: Nur die, die nicht unter ihrer Grenze liegt, steht in Himbeere.
    private var isOver: [Bool] { target.map { [$0.check(mean).isUpperOver, $0.check(mean).isLowerOver] } ?? [false, false] }
    private var shown: ShownMean { mean.shown(target) }
    private var texts: [String] { ["\(shown.systolic)", "\(shown.diastolic)"] }

    var body: some View {
        Group {
            if isLarge { large } else { normal }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Self.spokenMean(mean, target: target, meta: ""))
        .onChange(of: trigger) { _, new in
            guard new != nil else { return }
            if reduceMotion {
                opacity = 0
                withAnimation(.easeOut(duration: 0.3).delay(0.35)) { opacity = 1 }
            } else {
                grown = 0
                withAnimation(.easeOut(duration: 0.6).delay(0.35)) { grown = 1 }
            }
        }
    }

    /// „Oben 139, nicht unter Ziel 135. Unten 87, nicht unter Ziel 85. 7:41, Puls 71“
    static func spoken(_ value: Stroke, target: TargetRange?, meta: String) -> String {
        spokenMean(Average(systolic: value.systolic, diastolic: value.diastolic), target: target, meta: meta)
    }

    static func spokenMean(_ mean: Average, target: TargetRange?, meta: String) -> String {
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

    // MARK: Normale Schrift

    private var normal: some View {
        GeometryReader { geo in
            let label = Praxis.size(17, max: 21)
            let names = max(Praxis.width(T("value.top"), label), Praxis.width(T("value.bottom"), label), Praxis.width("mmHg", 15))
            let room = geo.size.width - ScaleStroke.width - names - 16
            let tall = min((height - Self.gap) / 2 / InkMetrics("0", size: 100).height * 100, 124)
            let size = InkMetrics.fitting(texts, size: tall, width: room)
            let digit = InkMetrics("0", size: size).height
            ZStack(alignment: .topLeading) {
                figure(0, name: T("value.top"), size: size, label: label, baseline: digit)
                figure(1, name: T("value.bottom"), size: size, label: label, baseline: height)
                stroke(height).offset(x: geo.size.width - ScaleStroke.width, y: -ScaleStroke.headroom)
            }
        }
        .frame(height: height)
    }

    private func stroke(_ height: CGFloat) -> some View {
        ScaleStroke(mean: mean, part: part, target: target, height: height, isLarge: isLarge, progress: grown).opacity(opacity)
    }

    /// Eine Zahl, dahinter ihr Name und die Einheit.
    @ViewBuilder
    private func figure(_ index: Int, name: String, size: CGFloat, label: CGFloat, baseline: CGFloat) -> some View {
        let ink = InkMetrics(texts[index], size: size)
        InkNumber(texts[index], size: size, color: isOver[index] ? Praxis.over : Praxis.ink).offset(y: baseline - ink.height)
        BaseText(text: "mmHg", size: 15, x: ink.width + 10, baseline: baseline)
        BaseText(text: name, size: label, x: ink.width + 10, baseline: baseline - 21)
    }

    // MARK: Größte Schrift

    /// Maße der großen Fassung: erst der Name, dann die Zahl, das Ganze zweimal.
    private struct Large {
        let word = Praxis.size(17, max: 53)
        let goal = Praxis.size(15, relativeTo: .footnote, max: 34)
        let digit = InkMetrics("0", size: 150).height
        var line: CGFloat { ceil(word * 1.17) }
        var height: CGFloat { 2 * (line + digit) + 22 }
        var full: CGFloat { height + goal * 1.3 + 8 }
    }

    private var large: some View {
        let plan = Large()
        return GeometryReader { geo in
            let width = geo.size.width
            let size = InkMetrics.fitting(texts, size: 150, width: width - ScaleStroke.largeWidth - 14)
            let digit = InkMetrics("0", size: size).height
            let first = plan.line + plan.digit
            let unitX = InkMetrics(texts[1], size: size).width + 10
            ZStack(alignment: .topLeading) {
                BaseText(text: T("value.top"), size: plan.word, x: 0, baseline: plan.line - 12)
                InkNumber(texts[0], size: size, color: isOver[0] ? Praxis.over : Praxis.ink).offset(y: first - digit)
                BaseText(text: T("value.bottom"), size: plan.word, x: 0, baseline: first + 22 + plan.line - 12)
                InkNumber(texts[1], size: size, color: isOver[1] ? Praxis.over : Praxis.ink).offset(y: plan.height - digit)
                if unitX + Praxis.width("mmHg", 28) < width - ScaleStroke.largeWidth - 4 {
                    BaseText(text: "mmHg", size: 28, x: unitX, baseline: plan.height)
                }
                stroke(plan.height - plan.line).offset(x: width - ScaleStroke.largeWidth, y: plan.line - ScaleStroke.headroom)
                if let target {
                    let room = width - Praxis.width(T("value.top"), plan.word) - 14
                    limit(target.systolicBelow, size: plan.goal, room: room, width: width, baseline: plan.line - 12)
                    limit(target.diastolicBelow, size: plan.goal, room: width, width: width, baseline: plan.height + 6 + plan.goal)
                }
            }
        }
        .frame(height: plan.full)
    }

    private func limit(_ goal: Int, size: CGFloat, room: CGFloat, width: CGFloat, baseline: CGFloat) -> some View {
        let text = T("goal.short", goal)
        let full = Praxis.width(text, size)
        let own = full <= room ? size : size * room / full
        return BaseText(text: text, size: own, color: Praxis.ink, x: width - Praxis.width(text, own), baseline: baseline)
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

/// Sieben Tage nebeneinander, je Tageszeit EIN Strich, das Mittel: links morgens, rechts abends. Nicht im Ziel: in
/// Himbeere, Pfeil darüber. Noch offen: Umriss. Ausgelassen: kurzer Strich. Gepunktet laufen beide Ziele durch.
struct WeekStrokes: View {
    let days: [WeekColumn]
    var height: CGFloat = 98
    var target: TargetRange?
    /// Beide Ziele mit Worten am rechten Rand.
    var showsGoals = false
    /// Jetzt. Dieser Tag steht kräftig; was danach kommt, ist noch offen.
    var now: Date = AppClock.now
    var labelSize: CGFloat = 15

    /// Platz über den Strichen für den Pfeil.
    private static let headroom: CGFloat = 14
    private static let block: CGFloat = 26

    /// Ganze Höhe mit Pfeil und Wochentagen.
    static func height(_ plot: CGFloat, labelSize: CGFloat) -> CGFloat { headroom + plot + 8 + ceil(textSize(labelSize) * 1.25) }
    private static func textSize(_ size: CGFloat) -> CGFloat { Praxis.size(size, relativeTo: .footnote, max: 26) }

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

    /// Skala: alle Mittel und das Ziel.
    private var range: ClosedRange<Double> {
        let all: [Average] = days.flatMap { Self.slots($0) }.compactMap { $0.mean }
        var highs: [Double] = all.map(\.exactSystolic)
        var lows: [Double] = all.map(\.exactDiastolic)
        if let target {
            highs.append(Double(target.systolicBelow))
            lows.append(Double(target.diastolicBelow))
        }
        let top = highs.max() ?? 134
        let bottom = lows.min() ?? 81
        return min(bottom, top - 1) - 1...top + 1
    }

    var body: some View {
        let range = self.range
        Canvas { context, size in
            var field = context
            field.translateBy(x: 0, y: Self.headroom)
            draw(in: field, width: size.width, range: range)
        }
        .frame(height: Self.height(height, labelSize: labelSize))
    }

    private func draw(in context: GraphicsContext, width: CGFloat, range: ClosedRange<Double>) {
        func y(_ value: Double) -> CGFloat { height * CGFloat((range.upperBound - value) / (range.upperBound - range.lowerBound)) }
        let goals = target.map { [$0.systolicBelow, $0.diastolicBelow] } ?? []
        let words = goals.map { T("goal.short", $0) }
        let reserved = showsGoals ? (words.map { Praxis.width($0, 15) * 1.05 }.max() ?? 0) + (goals.isEmpty ? 0 : 10) : 0
        let plot = width - reserved
        for (index, goal) in goals.enumerated() {
            let place = y(Double(goal))
            Self.dots(from: 0, to: showsGoals ? width : plot, y: place, color: Praxis.goal, in: context)
            guard showsGoals else { continue }
            let word = Text(verbatim: words[index]).font(.system(size: 15, weight: .medium)).foregroundColor(Praxis.ink)
            // Der untere Grenzwert steht über seiner Linie, sonst läse er sich wie ein Wort der Wochentagszeile.
            let isLast = index == goals.count - 1
            context.draw(word, at: CGPoint(x: width, y: place + (isLast ? -3 : 3)), anchor: isLast ? .bottomTrailing : .topTrailing)
        }
        let step = max((plot - Self.block) / CGFloat(max(days.count - 1, 1)), 0)
        for (index, day) in days.enumerated() {
            let left = CGFloat(index) * step
            drawDay(day, left: left, y: y, in: context)
            let isToday = Calendar.current.isDate(now, inSameDayAs: day.day)
            let label = Text(day.day.weekdayShort)
                .font(.system(size: Self.textSize(labelSize), weight: isToday ? .semibold : .regular))
                .foregroundColor(isToday ? Praxis.ink : Praxis.mute)
            // Große Schrift: Der erste und der letzte Tag rücken nach innen, statt am Rand abgeschnitten zu werden.
            let word = context.resolve(label)
            let half = word.measure(in: CGSize(width: 200, height: 100)).width / 2
            let middle = min(max(left + Self.block / 2, half), max(plot - half, half))
            context.draw(word, at: CGPoint(x: middle, y: height + 8), anchor: .top)
        }
    }

    private func drawDay(_ day: WeekColumn, left: CGFloat, y: (Double) -> CGFloat, in context: GraphicsContext) {
        let slots = Self.slots(day)
        // Mehr als zwei Tageszeiten: Die Striche werden schmaler, der Tag bleibt gleich breit.
        let isPair = slots.count <= 2
        let pitch = isPair ? 16 : (Self.block + 2) / CGFloat(slots.count)
        let bar = isPair ? 10 : pitch - 2
        for (position, slot) in slots.enumerated() {
            let x = left + CGFloat(position) * pitch
            guard let mean = slot.mean else {
                drawGap(isOpen: Insights.isOpen(slot.part, on: day.day, now: now), x: x, bar: bar, in: context)
                continue
            }
            let span = BarSpan(mean, width: bar, target: target, y: y)
            let rect = CGRect(x: x, y: span.top, width: bar, height: span.height)
            context.fillStroke(rect, span: span, part: slot.part)
            if span.isOver {
                let arrow = ArrowShape().path(in: CGRect(x: x + bar / 2 - 4, y: span.top - 12, width: 8, height: 8))
                context.stroke(arrow, with: .color(Praxis.over), style: ArrowShape.style(8))
            }
        }
    }

    private func drawGap(isOpen: Bool, x: CGFloat, bar: CGFloat, in context: GraphicsContext) {
        if isOpen {
            let rect = CGRect(x: x + 1, y: height * 0.1, width: bar - 2, height: height * 0.84)
            context.stroke(Path(roundedRect: rect, cornerRadius: rect.width / 2), with: .color(Praxis.dusk), style: Praxis.ghost)
        } else {
            var path = Path()
            path.move(to: CGPoint(x: x + 1, y: height * 0.52))
            path.addLine(to: CGPoint(x: x + bar - 1, y: height * 0.52))
            context.stroke(path, with: .color(Praxis.dusk), style: StrokeStyle(lineWidth: 2, lineCap: .round))
        }
    }

    private static func dots(from: CGFloat, to: CGFloat, y: CGFloat, color: Color, in context: GraphicsContext) {
        var path = Path()
        path.move(to: CGPoint(x: from + 1, y: y))
        path.addLine(to: CGPoint(x: to - 1, y: y))
        context.stroke(path, with: .color(color), style: Praxis.dots)
    }
}

/// „Nicht im Ziel“: Strich in Himbeere und der Pfeil, so wie sie im Bild vorkommen.
struct OverKey: View {
    /// Im Diagramm über 30 Tage und länger ist für Pfeile kein Platz, dann nennt die Legende auch keinen.
    var hasArrow = true
    /// Der Strich wächst mit dem Wort daneben.
    @ScaledMetric(relativeTo: .footnote) private var mark: CGFloat = 16

    var body: some View {
        HStack(spacing: 7) {
            HStack(spacing: 4) {
                Capsule().fill(Praxis.over).frame(width: mark * 0.375, height: mark)
                if hasArrow { OverArrow(size: mark * 0.69) }
            }
            Text(T("today.notunder")).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.ink)
        }
        .accessibilityElement(children: .combine)
    }
}

/// „····· Ziel unter 135/85“
struct GoalKey: View {
    let target: TargetRange

    var body: some View {
        HStack(spacing: 7) {
            GoalLine().frame(width: 22)
            Text(T("people.goal", "\(target.systolicBelow)/\(target.diastolicBelow)"))
                .font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Beide Schlüssel in einer Zeile, sonst untereinander.
struct GoalLegend: View {
    let target: TargetRange
    var hasArrow = true
    /// Steht das Ziel schon an den Linien, erklärt die Zeile stattdessen, was ein Strich ist.
    var note: String?

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                OverKey(hasArrow: hasArrow).lineLimit(1)
                Spacer(minLength: 0)
                second.lineLimit(1)
            }
            VStack(alignment: .leading, spacing: 4) {
                OverKey(hasArrow: hasArrow)
                second
            }
        }
    }

    @ViewBuilder private var second: some View {
        if let note {
            Text(note).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
        } else {
            GoalKey(target: target)
        }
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

/// Legende unter Woche und Kranz in einer Zeile. Passt sie nicht, bricht sie um.
struct StrokeLegend: View {
    let hasTarget: Bool
    /// Auch Messungen tagsüber oder nachts im Bild.
    var hasOther = false
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        if dynamicTypeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 12) { keys }
        } else {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 0) {
                    PartKey(part: .morning)
                    Spacer(minLength: 12)
                    PartKey(part: .evening)
                    if hasOther { Spacer(minLength: 12); other }
                    Spacer(minLength: 12)
                    if hasTarget { OverKey() }
                }
                .lineLimit(1)
                FlowLayout(spacing: 18) { keys }
            }
        }
    }

    @ViewBuilder
    private var keys: some View {
        PartKey(part: .morning)
        PartKey(part: .evening)
        if hasOther { other }
        if hasTarget { OverKey() }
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
