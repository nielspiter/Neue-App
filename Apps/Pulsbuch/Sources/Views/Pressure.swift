import SwiftUI
import UIKit
import CoreText
import PhotoCore

// Das Zeichen der App: ein Strich vom oberen bis zum unteren Wert. Groß trägt er „Heute“ und das Eintragen, klein die Woche, den
// Verlauf, den Tag, den Bericht, das PDF und die Premium-Seite. Seine Länge ist immer ein echter Wert. Jedes Zeichen heißt überall
// dasselbe: dunkel = morgens, blaugrau = abends, Himbeere = nicht unter dem Ziel, gepunktet = Ziel oder noch leer.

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

    static func weight(_ size: CGFloat, light: Bool) -> UIFont.Weight { light || size > 90 ? .light : .regular }
    static func kern(_ size: CGFloat) -> CGFloat { -0.025 * size }

    init(_ text: String, size: CGFloat, light: Bool = false) {
        self.init([InkNumber.Piece(text: text, size: size, color: Praxis.ink)], light: light)
    }

    /// Mehrere Stücke auf einer Grundlinie. Das erste ist das größte, seine Ziffern bestimmen die Höhe.
    init(_ pieces: [InkNumber.Piece], light: Bool = false) {
        let size = pieces.first?.size ?? 17
        let font = UIFont.systemFont(ofSize: size, weight: Self.weight(size, light: light))
        let string = NSMutableAttributedString()
        for piece in pieces {
            let own = UIFont.systemFont(ofSize: piece.size, weight: Self.weight(size, light: light))
            string.append(NSAttributedString(string: piece.text, attributes: [.font: own, .kern: Self.kern(piece.size)]))
        }
        let line: NSAttributedString = string
        let box = CTLineGetBoundsWithOptions(CTLineCreateWithAttributedString(line as CFAttributedString), .useGlyphPathBounds)
        left = box.isNull || box.isEmpty ? 0 : box.minX
        width = box.isNull || box.isEmpty ? 0 : box.width
        height = font.capHeight
        ascender = font.ascender
    }
}

/// Eine Zahl, deren Rahmen genau die sichtbaren Ziffern umschließt.
struct InkNumber: View {
    /// Zeichen mit eigener Größe und Farbe.
    struct Piece {
        var text: String
        var size: CGFloat
        var color: Color
    }

    private let pieces: [Piece]
    private let light: Bool

    init(_ text: String, size: CGFloat, color: Color = Praxis.ink, light: Bool = false) {
        pieces = [Piece(text: text, size: size, color: color)]
        self.light = light
    }

    init(_ value: Int, size: CGFloat, isOver: Bool = false) {
        self.init("\(value)", size: size, color: isOver ? Praxis.over : Praxis.ink)
    }

    /// Eine Zahl eines Mittels, die Stelle hinter dem Komma kleiner.
    init(_ value: Double, size: CGFloat, isOver: Bool) {
        pieces = Self.pieces(value, size: size, color: isOver ? Praxis.over : Praxis.ink)
        light = false
    }

    /// „141/88“: nur die Zahl, die nicht unter dem Ziel liegt, steht in `over`.
    init(_ mean: ShownMean, check: TargetCheck, size: CGFloat) {
        pieces = Self.pieces(mean.systolic, size: size, color: check.isUpperOver ? Praxis.over : Praxis.ink)
            + [Piece(text: "/", size: size, color: Praxis.ink)]
            + Self.pieces(mean.diastolic, size: size, color: check.isLowerOver ? Praxis.over : Praxis.ink)
        light = false
    }

    static func pieces(_ value: Double, size: CGFloat, color: Color) -> [Piece] {
        let text = Insights.number(value)
        let whole = String(text.prefix { $0.isNumber })
        let rest = String(text.dropFirst(whole.count))
        let first = Piece(text: whole, size: size, color: color)
        return rest.isEmpty ? [first] : [first, Piece(text: rest, size: size * 0.6, color: color)]
    }

    var body: some View {
        let ink = InkMetrics(pieces, light: light)
        joined
            .lineLimit(1)
            .fixedSize()
            .offset(x: -ink.left, y: ink.height - ink.ascender)
            .frame(width: ink.width, height: ink.height, alignment: .topLeading)
    }

    private var joined: Text {
        let isLight = light || (pieces.first?.size ?? 0) > 90
        func text(_ piece: Piece) -> Text {
            Text(verbatim: piece.text)
                .font(.system(size: piece.size, weight: isLight ? .light : .regular))
                .kerning(InkMetrics.kern(piece.size))
                .foregroundColor(piece.color)
        }
        guard let first = pieces.first else { return Text(verbatim: "") }
        return pieces.dropFirst().reduce(text(first)) { $0 + text($1) }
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

/// Wo ein Strich beginnt, wie lang er ist und was das eigene Ziel verfehlt. Beide Enden zeigen es gleich: eine gefärbte Kappe am Strich
/// selbst, oben der Teil über der oberen Ziel-Linie, unten vom Ende aus nach oben. Unter dem Strich steht nie Farbe, das sähe aus wie
/// „zu wenig“.
struct BarSpan: Equatable {
    var top: CGFloat
    var height: CGFloat
    /// Länge des oberen Endes in `over`, 0 = unter dem Ziel.
    var over: CGFloat
    /// Länge des unteren Endes in `over`, so lang wie der Abstand zur unteren Ziel-Linie, 0 = unter dem Ziel.
    var low: CGFloat = 0

    /// So weit bleibt ein Ende mindestens neben der Ziel-Linie. Sonst sähe 84 bei „unter 85“ aus wie 85.
    static let clearance: CGFloat = 3
    private static let tip: CGFloat = 4

    var isMarked: Bool { over > 0 || low > 0 }

    /// - Parameter goal: Höhe der oberen Ziel-Linie. Liegt der Wert auf oder über dem Ziel, ragt der Strich mindestens 4 darüber
    ///   hinaus, damit man es sieht. `lowerGoal` ebenso für die untere: Der Strich endet erkennbar davor oder dahinter.
    init(top: CGFloat, bottom: CGFloat, width: CGFloat, goal: CGFloat?, isOver: Bool, lowerGoal: CGFloat? = nil, isLowerOver: Bool = false) {
        var start = top
        var end = bottom
        var upperTip: CGFloat = 0
        if let goal {
            start = isOver ? min(top, goal - Self.tip) : max(top, goal + Self.clearance)
            if isOver { upperTip = goal - start }
        }
        if let lowerGoal {
            end = isLowerOver ? min(bottom, lowerGoal - Self.tip) : max(bottom, lowerGoal + Self.clearance)
        }
        self.top = start
        height = max(end - start, width)
        over = min(upperTip, height)
        if let lowerGoal, isLowerOver {
            // Mindestens die ganze Rundung, höchstens die halbe Länge, und nie über das obere gefärbte Ende.
            let cap = max(lowerGoal - end, width / 2, Self.tip)
            low = min(cap, height / 2, height - over)
        }
    }

    /// Ein Strich für diese Werte: Lage aus `y`, Enden nach der Regel des Ziels.
    init(systolic: Int, diastolic: Int, width: CGFloat, target: TargetRange?, y: (Int) -> CGFloat) {
        let check = target?.check(systolic: systolic, diastolic: diastolic) ?? TargetCheck()
        self.init(top: y(systolic), bottom: y(diastolic), width: width,
                  goal: target.map { y($0.systolicBelow) }, isOver: check.isUpperOver,
                  lowerGoal: target.map { y($0.diastolicBelow) }, isLowerOver: check.isLowerOver)
    }

    /// Ein Strich für ein Mittel, Lage und Regel ungerundet.
    init(_ mean: Average, width: CGFloat, target: TargetRange?, y: (Double) -> CGFloat) {
        let check = target?.check(mean) ?? TargetCheck()
        self.init(top: y(mean.exactSystolic), bottom: y(mean.exactDiastolic), width: width,
                  goal: target.map { y(Double($0.systolicBelow)) }, isOver: check.isUpperOver,
                  lowerGoal: target.map { y(Double($0.diastolicBelow)) }, isLowerOver: check.isLowerOver)
    }
}

struct StrokeBar: View {
    let width: CGFloat
    let height: CGFloat
    let color: Color
    var over: CGFloat = 0
    var low: CGFloat = 0

    init(width: CGFloat, height: CGFloat, color: Color) {
        self.width = width
        self.height = height
        self.color = color
    }

    init(_ span: BarSpan, width: CGFloat, color: Color) {
        self.init(width: width, height: span.height, color: color)
        over = span.over
        low = span.low
    }

    var body: some View {
        Rectangle().fill(color)
            .overlay(alignment: .top) { if over > 0 { Rectangle().fill(Praxis.over).frame(height: over) } }
            .overlay(alignment: .bottom) { if low > 0 { Rectangle().fill(Praxis.over).frame(height: low) } }
            .frame(width: width, height: max(height, width))
            .clipShape(Capsule())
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
    let color: Color
    var target: TargetRange?

    var body: some View {
        let span = BarSpan(mean, width: width, target: target) { CGFloat(mean.exactSystolic - $0) * unit }
        let shown = mean.shown(target)
        HStack(alignment: .center, spacing: gap) {
            StrokeBar(span, width: width, color: color)
            VStack(alignment: .leading, spacing: 0) {
                number(shown.systolic, isOver: check.isUpperOver)
                Spacer(minLength: 0)
                number(shown.diastolic, isOver: check.isLowerOver)
            }
        }
        .frame(height: height)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(target == nil ? shown.text : MeasureColumn.spokenMean(mean, target: target, meta: ""))
    }

    private var check: TargetCheck { target?.check(mean) ?? TargetCheck() }

    private func number(_ value: Double, isOver: Bool) -> some View {
        HStack(alignment: .top, spacing: 7) {
            InkNumber(value, size: size, isOver: isOver)
            if isOver { OverArrow(size: size * 0.24) }
        }
    }
}

extension SpanNumbers {
    /// Eine einzelne Messung oder ein Zielpaar.
    init(systolic: Int, diastolic: Int, size: CGFloat, height: CGFloat, width: CGFloat, gap: CGFloat, unit: CGFloat, color: Color,
         target: TargetRange? = nil) {
        self.init(mean: Average(systolic: systolic, diastolic: diastolic), size: size, height: height, width: width, gap: gap, unit: unit,
                  color: color, target: target)
    }
}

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
        DashedLine().stroke(Praxis.ink, style: Praxis.dots).frame(height: 2)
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

/// Pfeil nach oben: Diese Zahl liegt nicht unter dem Ziel.
struct OverArrow: View {
    let size: CGFloat
    var color: Color = Praxis.over

    var body: some View {
        ArrowShape()
            .stroke(color, style: StrokeStyle(lineWidth: max(size * 0.14, 1.8), lineCap: .round, lineJoin: .round))
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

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

/// Gefüllter Kreis: Haken = unter dem eigenen Ziel, Pfeil = nicht darunter. Kein Lob, kein Tadel, keine Stufen.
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

// MARK: Die große Messung

/// Rechnet, wo der große Strich und beide Ziel-Linien liegen, alles in einem Maßstab. Die Zahlen selbst haben feste Plätze.
struct ColumnLayout: Equatable {
    enum Goal: Equatable {
        /// Neben, über oder unter der Zahl: Linie über die ganze Breite.
        case line(CGFloat)
        /// Mitten im Feld, wo der Satz steht: nur eine kurze Linie am Strich, das Ziel steht im Satz.
        case tick(CGFloat)
    }

    let unit: CGFloat
    let top: CGFloat
    let bottom: CGFloat
    let goalY: CGFloat?
    let goal: Goal?
    let lowerGoalY: CGFloat?
    let lowerGoal: Goal?
    /// So weit dürfen die Ziel-Linien oben und unten über das Feld hinausragen.
    static let headroom: CGFloat = 32
    static let footroom: CGFloat = 14

    init(systolic: Int, diastolic: Int, goal target: Int?, lowerGoal lowerTarget: Int? = nil, height: CGFloat, digit: CGFloat) {
        let span = CGFloat(max(systolic - diastolic, 1))
        // Abstand der Ziele jenseits der Enden, in mmHg.
        let above = CGFloat(max((target ?? systolic) - systolic, 0))
        let below = CGFloat(max(diastolic - (lowerTarget ?? diastolic), 0))
        let upperFit: CGFloat = (height + Self.headroom) / (span + above)
        let lowerFit: CGFloat = (height + Self.footroom) / (span + below)
        let bothFit: CGFloat = (height + Self.headroom + Self.footroom) / (span + above + below)
        let scale: CGFloat = min(height / 48, height / span, min(upperFit, lowerFit, bothFit))
        let highest: CGFloat = max(0, above * scale - Self.headroom)
        let lowest: CGFloat = min(height, height + Self.footroom - below * scale) - span * scale
        let start = max(min((height - span * scale) / 2, lowest), highest)
        unit = scale
        top = start
        bottom = start + span * scale
        if let target {
            let line = start + CGFloat(systolic - target) * scale
            goalY = line
            goal = line <= digit + 3 ? .line(line) : .tick(line)
        } else {
            goalY = nil
            goal = nil
        }
        if let lowerTarget {
            let line = start + CGFloat(systolic - lowerTarget) * scale
            lowerGoalY = line
            lowerGoal = line >= height - digit - 3 ? .line(line) : .tick(line)
        } else {
            lowerGoalY = nil
            lowerGoal = nil
        }
    }

    func y(_ value: Int, systolic: Int) -> CGFloat { top + CGFloat(systolic - value) * unit }
}

/// Die große Messung: der Strich, daneben oben und unten die Zahl, dazwischen der eine Satz zum eigenen Ziel. Eine neue Messung wächst
/// einmal von oben nach unten.
struct MeasureColumn: View {
    struct Stroke: Equatable {
        var systolic: Int
        var diastolic: Int
    }

    let value: Stroke
    var daypart: Daypart = .morning
    var target: TargetRange?
    /// „Heute 7:40 · Puls 68“
    var meta = ""
    /// Wechselt dieser Wert, wächst der Strich neu.
    var trigger: Date?
    var height: CGFloat = 278
    /// Größte Schrift: „Oben“ und „Unten“ stehen nur für VoiceOver, Zeit und Puls stehen unter dem Feld.
    var isLarge = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var grown: CGFloat = 1
    @State private var shown: Double = 1

    /// Skala für Diagramme: mindestens 60 bis 180, bei höheren oder tieferen Werten weiter.
    static func scale(_ strokes: [Stroke]) -> ClosedRange<Int> {
        let top = strokes.map(\.systolic).max() ?? 180
        let bottom = strokes.map(\.diastolic).min() ?? 60
        let high = max(180, (top + 19) / 20 * 20)
        let low = min(60, bottom / 20 * 20)
        return low...high
    }

    private var size: CGFloat { isLarge ? (height < 290 ? 108 : 124) : (height < 255 ? 100 : 112) }
    private var numbersX: CGFloat { isLarge ? 42 : 46 }
    private var check: TargetCheck { target?.check(systolic: value.systolic, diastolic: value.diastolic) ?? TargetCheck() }
    private var labelSize: CGFloat { Praxis.size(17, max: 26) }
    private var goalSize: CGFloat { Praxis.size(15, relativeTo: .footnote, max: 24) }

    var body: some View {
        GeometryReader { geo in
            let upper = InkMetrics("\(value.systolic)", size: size)
            let lower = InkMetrics("\(value.diastolic)", size: size)
            let layout = ColumnLayout(systolic: value.systolic, diastolic: value.diastolic, goal: target?.systolicBelow,
                                      lowerGoal: target?.diastolicBelow, height: height, digit: upper.height)
            let foot = footPlan(lower, width: geo.size.width)
            ZStack(alignment: .topLeading) {
                upperGoal(layout, digits: upper, width: geo.size.width)
                lowerGoal(layout, digits: lower, plan: foot, width: geo.size.width)
                bar(layout)
                InkNumber(value.systolic, size: size, isOver: check.isUpperOver).offset(x: numbersX)
                InkNumber(value.diastolic, size: size, isOver: check.isLowerOver).offset(x: numbersX, y: height - lower.height)
                side(T("value.top"), x: numbersX + upper.width + 12, baseline: upper.height, digit: upper.height, isOver: check.isUpperOver,
                     limit: geo.size.width)
                side(T("value.bottom"), x: numbersX + lower.width + 12, baseline: height, digit: lower.height, isOver: check.isLowerOver,
                     limit: foot.showsName ? geo.size.width : 0)
                middle(layout)
                    .frame(width: max(geo.size.width - numbersX, 0), height: max(height - 2 * upper.height, 0), alignment: .leading)
                    .offset(x: numbersX, y: upper.height)
            }
        }
        .frame(height: height)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Self.spoken(value, target: target, meta: meta))
        .onChange(of: trigger) { _, new in
            guard new != nil else { return }
            if reduceMotion {
                shown = 0
                withAnimation(.easeOut(duration: 0.3).delay(0.35)) { shown = 1 }
            } else {
                grown = 0
                withAnimation(.easeOut(duration: 0.6).delay(0.35)) { grown = 1 }
            }
        }
    }

    /// „Oben 139, nicht unter Ziel 135. Unten 87, nicht unter Ziel 85. Heute 7:41 · Puls 71“
    static func spoken(_ value: Stroke, target: TargetRange?, meta: String) -> String {
        spokenMean(Average(systolic: value.systolic, diastolic: value.diastolic), target: target, meta: meta)
    }

    static func spokenMean(_ mean: Average, target: TargetRange?, meta: String) -> String {
        let check = target?.check(mean) ?? TargetCheck()
        let shown = mean.shown(target)
        func part(_ name: String, _ value: Double, _ goal: Int?, _ isOver: Bool) -> String {
            let number = Insights.number(value)
            guard let goal else { return "\(name) \(number)" }
            return "\(name) \(number), " + (isOver ? T("spoken.notunder", goal) : T("spoken.under", goal))
        }
        let parts = [part(T("value.top"), shown.systolic, target?.systolicBelow, check.isUpperOver),
                     part(T("value.bottom"), shown.diastolic, target?.diastolicBelow, check.isLowerOver), meta]
        return parts.filter { !$0.isEmpty }.joined(separator: ". ")
    }

    private func bar(_ layout: ColumnLayout) -> some View {
        let span = BarSpan(systolic: value.systolic, diastolic: value.diastolic, width: 22, target: target) {
            layout.y($0, systolic: value.systolic)
        }
        return StrokeBar(span, width: 22, color: daypart.color)
            .scaleEffect(x: 1, y: grown, anchor: .top)
            .opacity(shown)
            .offset(y: span.top)
    }

    /// Hinter der Zahl: der Name auf der Grundlinie, darüber der Pfeil, wenn die Zahl nicht unter dem Ziel liegt.
    @ViewBuilder
    private func side(_ name: String, x: CGFloat, baseline: CGFloat, digit: CGFloat, isOver: Bool, limit: CGFloat) -> some View {
        if isOver { OverArrow(size: 22).offset(x: x, y: baseline - digit) }
        if !isLarge, x + Praxis.width(name, labelSize) <= limit {
            BaseText(text: name, size: labelSize, x: x, baseline: baseline)
        }
    }

    // MARK: Ziel-Linien

    private func goalText(_ goal: Int) -> String { isLarge ? T("target.below", "\(goal)") : T("goal.below", goal) }

    /// Schriftgröße, mit der der Text neben die Zahl passt.
    private func fitting(_ text: String, _ available: CGFloat) -> CGFloat {
        let full = Praxis.width(text, goalSize)
        return full <= available ? goalSize : max(goalSize * available / full, 11)
    }

    @ViewBuilder
    private func upperGoal(_ layout: ColumnLayout, digits: InkMetrics, width: CGFloat) -> some View {
        if let target, let goal = layout.goal {
            switch goal {
            case .line(let y):
                let text = goalText(target.systolicBelow)
                let crosses = y > -3
                let after = numbersX + digits.width + (check.isUpperOver ? 44 : 12)
                let size = crosses ? fitting(text, width - after) : goalSize
                // Unter der Linie, außer dort steht schon „Oben“ oder der Pfeil.
                let below = max(y + 4, check.isUpperOver && y < 22 ? 24 : -100)
                let collides = below + size * 1.2 > digits.height - labelSize
                if crosses {
                    GoalLine().frame(width: numbersX - 8).offset(y: y - 1)
                    GoalLine().frame(width: max(width - after, 0)).offset(x: after, y: y - 1)
                } else {
                    GoalLine().frame(width: width).offset(y: y - 1)
                }
                BaseText(text: text, size: size, x: width - Praxis.width(text, size),
                         baseline: collides ? y - 9 : below + Praxis.ascender(size))
            case .tick(let y):
                GoalLine().frame(width: numbersX - 8).offset(y: y - 1)
            }
        }
    }

    /// Neben der unteren Zahl stehen „Unten“ und das Ziel in einer Reihe. Passt beides nicht, entfällt der Name (VoiceOver nennt ihn).
    private struct FootPlan {
        var showsName = false
        /// Ab hier ist rechts Platz für das Ziel.
        var free: CGFloat = 0
    }

    private func footPlan(_ digits: InkMetrics, width: CGFloat) -> FootPlan {
        let start = numbersX + digits.width + 12
        let named = start + Praxis.width(T("value.bottom"), labelSize)
        let needed = target.map { Praxis.width(goalText($0.diastolicBelow), goalSize) * 0.85 + 12 } ?? 0
        let showsName = !isLarge && named + needed <= width
        return FootPlan(showsName: showsName, free: showsName ? named + 12 : start)
    }

    /// Untere Ziel-Linie im selben Maßstab: Der Strich reicht darunter, wenn der untere Wert unter dem Ziel liegt, sonst endet er davor.
    @ViewBuilder
    private func lowerGoal(_ layout: ColumnLayout, digits: InkMetrics, plan: FootPlan, width: CGFloat) -> some View {
        if let target, let goal = layout.lowerGoal {
            switch goal {
            case .line(let y):
                let text = goalText(target.diastolicBelow)
                let size = fitting(text, width - plan.free)
                let besideDigits = numbersX + digits.width + (check.isLowerOver && y < height - digits.height + 26 ? 44 : 12)
                let after = plan.showsName && y > height - labelSize ? plan.free : besideDigits
                if y < height + 4 {
                    GoalLine().frame(width: numbersX - 8).offset(y: y - 1)
                    GoalLine().frame(width: max(width - after, 0)).offset(x: after, y: y - 1)
                } else {
                    GoalLine().frame(width: width).offset(y: y - 1)
                }
                // Über der Linie; liegt sie weit oben an der Zahl, darunter, damit der Satz frei bleibt.
                BaseText(text: text, size: size, x: width - Praxis.width(text, size),
                         baseline: y < height - 40 ? y + 4 + Praxis.ascender(size) : min(y - 8, height))
            case .tick(let y):
                GoalLine().frame(width: numbersX - 8).offset(y: y - 1)
            }
        }
    }

    // MARK: Der Satz

    private func middle(_ layout: ColumnLayout) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            if let target { GoalSentence(isUnder: check.isUnder, goal: isTick(layout) ? target : nil) }
            if !isLarge, !meta.isEmpty {
                Text(meta).font(Praxis.text(17, max: 26)).foregroundStyle(Praxis.mute).lineLimit(2).minimumScaleFactor(0.8)
            }
        }
    }

    private func isTick(_ layout: ColumnLayout) -> Bool {
        if case .tick? = layout.goal { return true }
        if case .tick? = layout.lowerGoal { return true }
        return false
    }
}

/// „Unter Ihrem Ziel“ oder „Nicht unter Ihrem Ziel“. Verglichen wird nur mit dem selbst eingetragenen Ziel.
struct GoalSentence: View {
    let isUnder: Bool
    /// Steht im Satz, wenn die Linie im Bild keinen Platz für ihre Zahl hat.
    var goal: TargetRange?

    var body: some View {
        let size = Praxis.size(26, relativeTo: .title2, max: 36)
        let text = isUnder ? T("today.under") : T("today.notunder")
        HStack(alignment: .top, spacing: 9) {
            StatusMark(isUnder: isUnder, size: size).padding(.top, size * 0.1)
            Text(goal.map { "\(text) \($0.systolicBelow)/\($0.diastolicBelow)" } ?? text)
                .font(.system(size: size, weight: .semibold))
                .kerning(-0.3)
                .foregroundStyle(Praxis.ink)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
        }
    }
}

/// Noch keine Messung: gepunkteter Umriss, „Oben“ und „Unten“ an den Plätzen der Zahlen.
struct EmptyColumn<Content: View>: View {
    let height: CGFloat
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            InkNumber(T("value.top"), size: 54, color: Praxis.mute, light: true).accessibilityHidden(true)
            Spacer(minLength: 12)
            content
            Spacer(minLength: 12)
            InkNumber(T("value.bottom"), size: 54, color: Praxis.mute, light: true).accessibilityHidden(true)
        }
        .frame(minHeight: height)
        .padding(.leading, 46)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(alignment: .leading) { GhostBar(width: 22) }
    }
}

// MARK: Die Woche

/// Sieben Tage nebeneinander, jede Messung ein Strich: morgens dunkel, abends blaugrau. Ein kleiner Ring steht, wo noch eine der zwei
/// Messungen fehlt. Gepunktet laufen beide eigenen Ziele durch, im Bericht mit Zahlen.
struct WeekStrokes: View, Animatable {
    let days: [WeekColumn]
    var height: CGFloat = 78
    var target: TargetRange?
    /// Beide Ziel-Linien mit Zahlen am rechten Rand.
    var showsNumbers = false
    /// Dieser Tag steht kräftig.
    var today: Date?
    var pitch: CGFloat = 8
    var width: CGFloat = 4.5
    var labelSize: CGFloat = 15
    /// 0 bis 1: Die Striche wachsen einer nach dem anderen.
    var progress: CGFloat = 1

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    private static let eveningGap: CGFloat = 3
    private var textSize: CGFloat { Self.textSize(labelSize) }

    /// Skala: alle Werte und das Ziel, mit etwas Luft für Enden, die knapp neben einer Ziel-Linie liegen.
    private var range: ClosedRange<Double> {
        let all = days.flatMap(\.readings)
        let top = max(all.map(\.systolic).max() ?? 0, target?.systolicBelow ?? 0)
        let bottom = min(all.map(\.diastolic).min() ?? 999, target?.diastolicBelow ?? 999)
        guard top > bottom else { return 80...135 }
        return Double(bottom - 3)...Double(top + 4)
    }

    var body: some View {
        Canvas { context, size in
            let hasNumbers = showsNumbers && target != nil
            let block = 3 * pitch + width + Self.eveningGap
            let step = max((size.width - (hasNumbers ? 46 : 0) - block) / CGFloat(max(days.count - 1, 1)), 0)
            if let target { drawGoals(target, in: context, width: size.width, hasNumbers: hasNumbers) }
            for (index, day) in days.enumerated() {
                let left = CGFloat(index) * step
                drawDay(day, index: index, left: left, block: block, in: context)
                let isToday = today.map { Calendar.current.isDate($0, inSameDayAs: day.day) } ?? false
                let label = Text(day.day.weekdayShort)
                    .font(.system(size: textSize, weight: isToday ? .semibold : .regular))
                    .foregroundColor(isToday ? Praxis.ink : Praxis.mute)
                context.draw(label, at: CGPoint(x: left + block / 2, y: height + 10), anchor: .top)
            }
        }
        .frame(height: Self.height(height, labelSize: labelSize))
    }

    /// Ganze Höhe mit den Wochentagen darunter.
    static func height(_ plot: CGFloat, labelSize: CGFloat) -> CGFloat { plot + 10 + ceil(textSize(labelSize) * 1.25) }
    private static func textSize(_ size: CGFloat) -> CGFloat { Praxis.size(size, relativeTo: .footnote, max: 26) }

    private func y(_ value: Int) -> CGFloat {
        let share = (Double(value) - range.lowerBound) / (range.upperBound - range.lowerBound)
        return height * CGFloat(1 - share)
    }

    private func drawGoals(_ target: TargetRange, in context: GraphicsContext, width: CGFloat, hasNumbers: Bool) {
        for goal in [target.systolicBelow, target.diastolicBelow] {
            var path = Path()
            path.move(to: CGPoint(x: 0, y: y(goal)))
            path.addLine(to: CGPoint(x: width - (hasNumbers ? 34 : 0), y: y(goal)))
            context.stroke(path, with: .color(Praxis.ink), style: Praxis.dots)
            guard hasNumbers else { continue }
            let number = Text(verbatim: "\(goal)").font(.system(size: 15, weight: .medium)).foregroundColor(Praxis.ink)
            context.draw(number, at: CGPoint(x: width, y: y(goal)), anchor: .trailing)
        }
    }

    private struct Slot {
        var reading: ReadingValue?
        var isLate: Bool
    }

    /// Vier Plätze je Tag: zwei morgens, zwei abends. Jede weitere Messung bekommt einen eigenen Platz, keine fällt weg.
    private func slots(_ day: WeekColumn) -> [Slot] {
        var result: [Slot] = []
        func add(_ part: Daypart, wanted: Int, isLate: Bool) {
            let found = day.readings.filter { $0.daypart == part }
            result += found.map { Slot(reading: $0, isLate: isLate) }
            result += (0..<max(wanted - found.count, 0)).map { _ in Slot(reading: nil, isLate: isLate) }
        }
        add(.night, wanted: 0, isLate: false)
        add(.morning, wanted: 2, isLate: false)
        add(.daytime, wanted: 0, isLate: false)
        add(.evening, wanted: 2, isLate: true)
        return result
    }

    private func drawDay(_ day: WeekColumn, index: Int, left: CGFloat, block: CGFloat, in context: GraphicsContext) {
        let slots = self.slots(day)
        // Mehr als vier Messungen: Die Striche rücken zusammen, der Tag bleibt gleich breit.
        let step = min(pitch, (block - Self.eveningGap - width) / CGFloat(max(slots.count - 1, 1)))
        let bar = min(width, step * 0.7)
        for (position, slot) in slots.enumerated() {
            let x = left + CGFloat(position) * step + (slot.isLate ? Self.eveningGap : 0)
            guard let reading = slot.reading else {
                ring(at: CGPoint(x: x + bar / 2, y: ringY), size: bar - 0.8, in: context)
                continue
            }
            let grown = Self.growth(progress, day: index * Self.places + min(position, Self.places - 1), of: days.count * Self.places)
            guard grown > 0 else { continue }
            let span = BarSpan(systolic: reading.systolic, diastolic: reading.diastolic, width: bar, target: target, y: y)
            let rect = CGRect(x: x, y: span.top, width: bar, height: max(span.height * grown, bar))
            let shape = Path(roundedRect: rect, cornerRadius: bar / 2)
            context.fill(shape, with: .color(reading.daypart.color))
            if span.over > 0 {
                var tip = context
                tip.clip(to: Path(CGRect(x: x, y: span.top, width: bar, height: span.over)))
                tip.fill(shape, with: .color(Praxis.over))
            }
            // Erst wenn der Strich unten angekommen ist, färbt sich sein Ende.
            if span.low > 0, grown > 0.98 {
                var tip = context
                tip.clip(to: Path(CGRect(x: x, y: rect.maxY - span.low, width: bar, height: span.low)))
                tip.fill(shape, with: .color(Praxis.over))
            }
        }
    }

    private var ringY: CGFloat {
        if days.allSatisfy(\.readings.isEmpty) { return height / 2 }
        return target.map { y($0.diastolicBelow) - width } ?? height - 2 * width
    }

    private func ring(at center: CGPoint, size: CGFloat, in context: GraphicsContext) {
        let rect = CGRect(x: center.x - size / 2, y: center.y - size / 2, width: size, height: size)
        context.stroke(Path(ellipseIn: rect), with: .color(Praxis.dusk), lineWidth: 1.2)
    }

    /// Plätze je Tag: zwei morgens, zwei abends.
    static let places = 4

    /// Dauer des Wachsens: jeder Strich 0,6 s, der nächste beginnt 0,045 s später.
    static func duration(days: Int) -> Double { 0.6 + 0.045 * Double(max(days - 1, 0)) }

    static func growth(_ progress: CGFloat, day: Int, of days: Int) -> CGFloat {
        let time = Double(progress) * duration(days: days) - 0.045 * Double(day)
        let share = min(max(time / 0.6, 0), 1)
        return CGFloat(1 - (1 - share) * (1 - share))
    }
}

/// Stand einer Tageszeit: kurz zum Lesen, ausführlich für VoiceOver.
struct DayStatus: Equatable {
    let text: String
    let spoken: String
}

/// Legende unter der Woche und zugleich der Stand des Tages, in einer Zeile: „Morgens erledigt“, „Abends 19:30“.
struct WeekLegend: View {
    let morning: DayStatus
    let evening: DayStatus
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        if dynamicTypeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 14) { item(.morning, morning); item(.evening, evening) }
        } else {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 22) { item(.morning, morning).lineLimit(1); item(.evening, evening).lineLimit(1) }
                VStack(alignment: .leading, spacing: 6) { item(.morning, morning); item(.evening, evening) }
            }
        }
    }

    private func item(_ part: Daypart, _ state: DayStatus) -> some View {
        HStack(spacing: 8) {
            StrokeGlyph(kind: .pair, color: part.color)
            (Text(verbatim: part.title + " ").foregroundColor(Praxis.ink) + Text(verbatim: state.text).foregroundColor(Praxis.mute))
                .font(Praxis.text(15, relativeTo: .footnote))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(part.title), \(state.spoken)")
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
                Capsule().strokeBorder(color, style: StrokeStyle(lineWidth: 1.4, lineCap: .round, dash: [0.5, 2.8])).frame(width: 7, height: 18)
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

// MARK: Premium

/// Neunzig Tage, jeder Tag ein Strich: die letzten dreißig hell (gratis), die davor dunkel (neu mit Premium). Gepunktet das eigene
/// obere Ziel, was darüber liegt in `over`, darunter die Monate.
struct LongView: View {
    /// Mittel je Tag, ältester zuerst; `nil` = nicht gemessen.
    let days: [Average?]
    /// Tag des ersten Strichs.
    var start: Date = Insights.start(days: LongView.total)
    var target: TargetRange?
    static let free = 30
    static let total = 90

    private var labelSize: CGFloat { Praxis.size(15, relativeTo: .footnote, max: 24) }

    var body: some View {
        Canvas { context, size in
            let known = days.compactMap { $0 }
            let highest = max(known.map(\.systolic).max() ?? 160, target?.systolicBelow ?? 0)
            let top = Double(highest + 3)
            let bottom = Double((known.map(\.diastolic).min() ?? 70) - 1)
            let plot = max(size.height - ceil(labelSize * 1.25) - 6, 1)
            let step = size.width / CGFloat(max(days.count, 1))
            let width = step * 0.64
            func y(_ value: Double) -> CGFloat { plot * CGFloat((top - value) / (top - bottom)) }
            for (index, item) in days.enumerated() {
                guard let item else { continue }
                let isOver = target?.check(item).isUpperOver ?? false
                let span = BarSpan(top: y(item.exactSystolic), bottom: y(item.exactDiastolic), width: width,
                                   goal: target.map { y(Double($0.systolicBelow)) }, isOver: isOver)
                let x = CGFloat(index) * step
                let shape = Path(roundedRect: CGRect(x: x, y: span.top, width: width, height: span.height), cornerRadius: width / 2)
                context.fill(shape, with: .color(index < days.count - Self.free ? Praxis.data : Praxis.rest))
                if span.over > 0 {
                    var tip = context
                    tip.clip(to: Path(CGRect(x: x, y: span.top, width: width, height: span.over)))
                    tip.fill(shape, with: .color(Praxis.over))
                }
            }
            if let target {
                let goal = y(Double(target.systolicBelow))
                var line = Path()
                line.move(to: CGPoint(x: 0, y: goal))
                line.addLine(to: CGPoint(x: size.width, y: goal))
                context.stroke(line, with: .color(Praxis.ink), style: Praxis.dots)
            }
            var free: CGFloat = 0
            for month in Self.months(from: start, count: days.count) {
                let name = context.resolve(Text(verbatim: month.name).font(.system(size: labelSize)).foregroundColor(Praxis.mute))
                let wide = name.measure(in: size).width
                let x = min(CGFloat(month.index) * step, size.width - wide)
                guard x >= free else { continue }
                context.draw(name, at: CGPoint(x: x, y: plot + 6), anchor: .topLeading)
                free = x + wide + 6
            }
        }
        .accessibilityHidden(true)
    }

    struct Month: Equatable {
        let index: Int
        let name: String
    }

    /// Jeder Monat, der in diesem Zeitraum beginnt, mit dem Platz seines ersten Tages.
    static func months(from start: Date, count: Int, calendar: Calendar = .current) -> [Month] {
        (0..<count).compactMap { index in
            guard let day = calendar.date(byAdding: .day, value: index, to: start), calendar.component(.day, from: day) == 1 else { return nil }
            return Month(index: index, name: day.monthShort)
        }
    }

    /// Eigene Werte, sobald sie weiter zurückreichen als die Gratis-Ansicht. Sonst `nil`, dann zeigt die Seite ein Beispiel.
    static func own(_ readings: [ReadingValue], now: Date = AppClock.now, calendar: Calendar = .current) -> [Average?]? {
        let days = Insights.dailyAverages(readings, days: total, now: now, calendar: calendar)
        let older = days.prefix(total - free).compactMap { $0 }
        return older.count >= 7 ? days : nil
    }

    /// Erfundener Verlauf für alle, die noch keine eigenen langen Reihen haben. Immer als Beispiel gekennzeichnet.
    static let example: [Average?] = (0..<total).map { index in
        if [11, 24, 25, 47, 60].contains(index) { return nil }
        let day = exampleDay(index)
        return Average(systolic: day.systolic, diastolic: day.diastolic, pulse: 0, count: 1)
    }

    static func exampleDay(_ index: Int) -> MeasureColumn.Stroke {
        let day = Double(index)
        let upper = 143 - day * 0.115 + sin(day * 0.55) * 2.6 + sin(day * 1.9) * 2.2
        let lower = upper * 0.625 + sin(day * 0.8) * 1.8
        return MeasureColumn.Stroke(systolic: Int(upper.rounded()), diastolic: Int(lower.rounded()))
    }
}

// MARK: Anfang

/// Bild der Begrüßung: eine Messung und die Woche, zu der sie gehört, mit erfundenen Beispielwerten.
struct WelcomeHero: View {
    private static func sample(now: Date = AppClock.now) -> [WeekColumn] {
        let upper = [136, 133, 131, 134, 138, 135, 130, 128, 133, 131, 127, 129, 137, 134, 132, 130, 131, 129, 126, 128, 137, 136, 129, 126, 135, 132]
        let lower = [86, 84, 82, 85, 87, 85, 81, 80, 84, 83, 79, 81, 88, 85, 84, 82, 82, 81, 79, 80, 87, 86, 83, 79, 86, 84]
        let calendar = Calendar.current
        let first = Insights.start(days: 7, now: now)
        let readings = upper.indices.compactMap { index -> ReadingValue? in
            guard let day = calendar.date(byAdding: .day, value: index / 4, to: first),
                  let date = calendar.date(bySettingHour: index % 4 < 2 ? 7 : 19, minute: 40 + index % 2, second: 0, of: day) else { return nil }
            return ReadingValue(date: date, systolic: upper[index], diastolic: lower[index], pulse: 0)
        }
        return Insights.weekColumns(readings, now: now)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(T("paywall.example")).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
            VStack(spacing: 22) {
                MeasureColumn(value: .init(systolic: 132, diastolic: 84), height: 200)
                WeekStrokes(days: Self.sample())
            }
            .accessibilityHidden(true)
            Text(T("q.welcome.foot")).font(Praxis.text(17)).foregroundStyle(Praxis.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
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
