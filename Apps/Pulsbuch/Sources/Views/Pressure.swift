import SwiftUI
import UIKit
import CoreText
import PhotoCore

// Das Zeichen der App: ein Strich vom oberen bis zum unteren Wert, seine Länge ist immer ein echter Wert. Jedes Zeichen heißt überall
// dasselbe: dunkel = morgens, blaugrau = abends, zarte Fläche = Ziel, je eine nur um das obere und nur um das untere Strichende, Himbeere =
// dieses Ende liegt außerhalb seiner Fläche, kleiner blasser Strich = noch offen, kurzer Querstrich = keine Messung.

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

/// Die zwei Zielzonen in einer Zeichnung, klar voneinander getrennt: eine nur um das obere Strichende unter der oberen Grenze, eine nur um
/// das untere Strichende unter der unteren Grenze. Die Oberkante ist die Grenze. Nach unten laufen beide aus, denn eine Untergrenze nennt
/// das eigene Ziel nicht. Himbeere liegt nie in einer Zone. Dieselbe Rechnung in Heute, Tag, Bericht, Messwoche und PDF.
struct GoalZones: Equatable {
    /// So weit reicht die untere Zone unter das Feld, damit auch ein Wert knapp darunter sichtbar in ihr endet.
    static let tail: CGFloat = 10
    static let edge: CGFloat = 1.2
    /// Luft zwischen einem Strichende und dem Ende der oberen Zone.
    static let margin: CGFloat = 4
    /// Höchstens dieser Anteil des Abstands beider Grenzen gehört zur oberen Zone, der Rest bleibt frei.
    static let share: CGFloat = 0.7
    /// Bis hierhin ist die Zone voll getönt, darunter läuft sie aus.
    static let solid: CGFloat = 0.5
    /// Oberkante und Ende der oberen Zone.
    let upper: CGFloat
    let upperEnd: CGFloat
    /// Oberkante und Ende der unteren Zone.
    let lower: CGFloat
    let bottom: CGFloat

    /// `spans`: alle Striche im Bild, in derselben Lage. Die obere Zone nimmt jedes Ende auf, das im Ziel ist, und hört auf, bevor ein
    /// unteres Ende in Himbeere kommt.
    init(_ target: TargetRange, spans: [BarSpan] = [], bottom: CGFloat, y: (Double) -> CGFloat) {
        let upper = y(Double(target.systolicBelow))
        let lower = y(Double(target.diastolicBelow))
        let bottom = max(bottom, lower + 6)
        let reach = spans.filter { !$0.check.isUpperOver }.map(\.top).max() ?? upper
        var end = max(upper + bottom - lower, reach + Self.margin)
        end = min(end, upper + (lower - upper) * Self.share)
        if let red = spans.compactMap(\.lowerMark).min() { end = min(end, red - Self.margin) }
        self.upper = upper
        upperEnd = max(end, upper)
        self.lower = lower
        self.bottom = bottom
    }
}

/// Wo ein Strich beginnt und wie lang er ist, immer im Maßstab. Er reicht genau vom oberen bis zum unteren Wert, darunter steht nichts.
/// Er behält die Farbe seiner Tageszeit. Himbeere ist nur ein Ende, das seinen Zielbereich verlässt: oben das Stück über der Oberkante,
/// unten der Endpunkt, der über der unteren Zone stehen bleibt. Eine Fuge trennt es vom Strich; auf einem Schwarzweiß-Ausdruck trägt
/// sie das Zeichen.
struct BarSpan: Equatable {
    /// Ein Stück des Strichs, von seinem oberen Ende gemessen.
    struct Piece: Equatable {
        var top: CGFloat
        var height: CGFloat
        var isOver: Bool
    }

    /// So hoch ist ein Stück in Himbeere mindestens, damit auch ein Wert genau auf der Grenze zu sehen ist. Oben steht es dann auf der
    /// Linie und ragt um diese Höhe darüber hinaus, nie darunter. Das betrifft nur die Zeichnung, nicht den Wert.
    static let least: CGFloat = 3

    var top: CGFloat
    /// Vom oberen bis zum unteren Wert.
    var height: CGFloat
    let width: CGFloat
    /// Mindesthöhe für dieses Bild; der Kreis braucht mehr, sonst bliebe nur ein Haarstrich.
    let minimum: CGFloat
    var check = TargetCheck()
    /// Oberkanten der zwei Zielbereiche in derselben Zeichnung.
    var upperLine: CGFloat?
    var lowerLine: CGFloat?

    var isOver: Bool { !check.isUnder }

    init(top: CGFloat, bottom: CGFloat, width: CGFloat, minimum: CGFloat = BarSpan.least) {
        self.top = top
        self.minimum = minimum
        height = max(bottom - top, width)
        self.width = width
    }

    /// Ein Strich für ein Mittel, Lage und Regel ungerundet.
    init(_ mean: Average, width: CGFloat, target: TargetRange?, minimum: CGFloat = BarSpan.least, y: (Double) -> CGFloat) {
        self.init(top: y(mean.exactSystolic), bottom: y(mean.exactDiastolic), width: width, minimum: minimum)
        guard let target else { return }
        let line = y(Double(target.systolicBelow))
        check = target.check(mean)
        upperLine = line
        lowerLine = y(Double(target.diastolicBelow))
        // Genau auf der Grenze oder knapp darüber: Die Kappe beginnt an der Linie und wächst nach oben, nicht in die Zone hinein.
        let lift = check.isUpperOver ? max(minimum - (line - top), 0) : 0
        top -= lift
        height += lift
    }

    /// Ein Strich für eine einzelne Messung.
    init(systolic: Int, diastolic: Int, width: CGFloat, target: TargetRange?, y: (Double) -> CGFloat) {
        self.init(Average(systolic: systolic, diastolic: diastolic), width: width, target: target, y: y)
    }

    /// Das Muster für die Legenden: beide Werte nicht im Ziel.
    static func sample(top: CGFloat, bottom: CGFloat, width: CGFloat) -> BarSpan {
        var span = BarSpan(top: top, bottom: bottom, width: width)
        span.check = TargetCheck(isUpperOver: true, isLowerOver: true)
        span.upperLine = top + min(width, (bottom - top) / 3)
        return span
    }

    /// Fuge zwischen Himbeere und Strich. Bei sehr dünnen Strichen (90 Tage und mehr) bleibt nur die Farbe.
    static func gap(_ width: CGFloat) -> CGFloat { width < 2 ? 0 : (width < 14 ? 1.6 : 2) }

    /// Die Stücke von oben nach unten. Zusammen mit den Fugen sind sie genau so lang wie der Strich.
    var pieces: [Piece] {
        guard isOver else { return [Piece(top: 0, height: height, isOver: false)] }
        let gap = Self.gap(width)
        // Der untere Endpunkt ist so hoch wie breit. Er endet genau am Wert und ragt nie in den Zielbereich darunter.
        let point: CGFloat = check.isLowerOver ? min(max(width, minimum), height / 3) : 0
        let taken: CGFloat = check.isLowerOver ? point + gap : 0
        let excess = max((upperLine ?? top) - top, minimum)
        // Sehr kurzer Strich: Es bleibt immer eine Mitte stehen.
        let cap: CGFloat = check.isUpperOver ? max(min(excess, height * 5 / 6 - taken - gap), 0.5) : 0
        let above: CGFloat = check.isUpperOver ? cap + gap : 0
        var result: [Piece] = []
        if check.isUpperOver { result.append(Piece(top: 0, height: cap, isOver: true)) }
        result.append(Piece(top: above, height: max(height - above - taken, 0), isOver: false))
        if check.isLowerOver { result.append(Piece(top: height - point, height: point, isOver: true)) }
        return result
    }

    /// Oberkante des unteren Endes in Himbeere, falls es eines gibt.
    var lowerMark: CGFloat? { check.isLowerOver ? pieces.last.map { top + $0.top } : nil }

    /// Die Umrisse der Stücke: außen rund, an der Fuge gerade. Ein niedriges Stück ist flacher gerundet und behält so die volle Breite.
    func outlines(x: CGFloat) -> [(path: CGPath, isOver: Bool)] {
        let all = pieces
        return all.enumerated().map { index, piece in
            let rect = CGRect(x: x, y: top + piece.top, width: width, height: piece.height)
            return (path: Self.outline(rect, isTopRound: index == 0, isBottomRound: index == all.count - 1), isOver: piece.isOver)
        }
    }

    private static func outline(_ rect: CGRect, isTopRound: Bool, isBottomRound: Bool) -> CGPath {
        let half = rect.width / 2
        let curve = min(half, isTopRound && isBottomRound ? rect.height / 2 : rect.height)
        let upper = isTopRound ? curve : 0
        let lower = isBottomRound ? curve : 0
        // Anteil, mit dem eine Bézierkurve eine Viertelellipse nachzeichnet.
        let bend: CGFloat = 0.5523
        let side = half * (1 - bend)
        let path = CGMutablePath()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY + upper))
        if isTopRound {
            path.addCurve(to: CGPoint(x: rect.midX, y: rect.minY), control1: CGPoint(x: rect.minX, y: rect.minY + upper * (1 - bend)),
                          control2: CGPoint(x: rect.minX + side, y: rect.minY))
            path.addCurve(to: CGPoint(x: rect.maxX, y: rect.minY + upper), control1: CGPoint(x: rect.maxX - side, y: rect.minY),
                          control2: CGPoint(x: rect.maxX, y: rect.minY + upper * (1 - bend)))
        } else {
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        }
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - lower))
        if isBottomRound {
            path.addCurve(to: CGPoint(x: rect.midX, y: rect.maxY), control1: CGPoint(x: rect.maxX, y: rect.maxY - lower * (1 - bend)),
                          control2: CGPoint(x: rect.maxX - side, y: rect.maxY))
            path.addCurve(to: CGPoint(x: rect.minX, y: rect.maxY - lower), control1: CGPoint(x: rect.minX + side, y: rect.maxY),
                          control2: CGPoint(x: rect.minX, y: rect.maxY - lower * (1 - bend)))
        } else {
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        }
        path.closeSubpath()
        return path
    }
}

extension GraphicsContext {
    /// Der Strich in der Farbe seiner Tageszeit, ein Ende außerhalb seiner Zielzone in Himbeere. `grown` unter 1: Er wächst noch, Himbeere kommt zuletzt.
    func fillStroke(_ span: BarSpan, x: CGFloat, part: Daypart, grown: CGFloat = 1) {
        let width = span.width
        guard grown >= 1 else {
            guard grown > 0 else { return }
            let rect = CGRect(x: x, y: span.top, width: width, height: max(span.height * grown, width))
            return fill(Path(roundedRect: rect, cornerRadius: width / 2), with: .color(part.color))
        }
        for piece in span.outlines(x: x) {
            fill(Path(piece.path), with: .color(piece.isOver ? Praxis.over : part.color))
        }
    }

    /// Zwei getrennte zarte Flächen: das eigene Ziel, eine oben, eine unten.
    func goalZones(_ zones: GoalZones, from: CGFloat, to: CGFloat) {
        goalZone(from: from, to: to, top: zones.upper, bottom: zones.upperEnd)
        goalZone(from: from, to: to, top: zones.lower, bottom: zones.bottom)
    }

    private func goalZone(from: CGFloat, to: CGFloat, top: CGFloat, bottom: CGFloat) {
        let rect = CGRect(x: from, y: top, width: max(to - from, 0), height: max(bottom - top, 0))
        fill(Path(rect), with: .linearGradient(Gradient(stops: [.init(color: Praxis.zone, location: 0), .init(color: Praxis.zone, location: GoalZones.solid),
                                                                          .init(color: Praxis.zone.opacity(0), location: 1)]),
                                               startPoint: CGPoint(x: 0, y: top), endPoint: CGPoint(x: 0, y: bottom)))
        fill(Path(CGRect(x: from, y: top, width: rect.width, height: GoalZones.edge)), with: .color(Praxis.goal))
    }
}

/// Dieselben zwei Flächen als Grund hinter Ansichten.
struct GoalZonesView: View {
    let zones: GoalZones?

    var body: some View {
        Canvas { context, size in
            guard let zones else { return }
            context.goalZones(zones, from: 0, to: size.width)
        }
        .accessibilityHidden(true)
    }
}

struct StrokeBar: View {
    let span: BarSpan
    let part: Daypart

    var body: some View {
        Color.clear
            .frame(width: span.width, height: span.height)
            .overlay(alignment: .top) {
                Canvas { context, _ in
                    context.translateBy(x: 0, y: -span.top)
                    context.fillStroke(span, x: 0, part: part)
                }
                .frame(width: span.width, height: span.height)
            }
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

/// Kleiner blasser Strich in der Farbe seiner Tageszeit: hier kommt noch eine Messung hin. Gefüllt, denn zwei Umrisse nebeneinander läsen sich wie „00“.
struct GhostBar: View {
    static let faint = 0.3
    /// Höhe, wo eine einzelne Messung noch aussteht: klein, damit sie nicht wie ein Wert aussieht.
    static let open: CGFloat = 24
    let width: CGFloat
    /// `nil` = so hoch wie der Platz.
    var height: CGFloat?
    /// Die Farbe der Tageszeit, die noch fehlt.
    var color: Color = Praxis.dusk

    var body: some View {
        Capsule().fill(color.opacity(Self.faint)).frame(width: width, height: height)
    }
}

/// Eine Obergrenze: die Zielzone unter seiner Oberkante, die Zahl steht darin, so wie die Messung darin liegen soll.
struct GoalLimit: View {
    /// Abstand der Zahl vom Rand der Zone.
    static let inset: CGFloat = 10
    let value: Int
    let size: CGFloat
    var name: String?

    var body: some View {
        HStack(alignment: .bottom, spacing: 12) {
            InkNumber(value, size: size)
            if let name {
                Text(name).font(Praxis.text(17, max: 26)).foregroundStyle(Praxis.mute)
                    .lineLimit(1).minimumScaleFactor(0.7)
                    .alignmentGuide(.bottom) { $0[.lastTextBaseline] }
            }
        }
        .padding(.horizontal, Self.inset)
        .padding(.top, 13)
        .padding(.bottom, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            LinearGradient(colors: [Praxis.zone, Praxis.zone.opacity(0)], startPoint: .top, endPoint: .bottom)
                .overlay(alignment: .top) { Rectangle().fill(Praxis.goal).frame(height: GoalZones.edge) }
        }
    }
}

/// Pfeil nach oben: im Kreis neben „Nicht im Ziel“ und neben der Zahl, die es verfehlt.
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

// MARK: Der Strich auf seiner Skala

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

/// Strich und die zwei Zielzonen. Das Wort „unter 135“ steht in seiner Zone, dort, wo die Messung liegen soll.
struct ScaleStroke: View, Animatable {
    /// `nil`: noch keine Messung, nur Skala und Ziel.
    let mean: Average?
    var part: Daypart = .morning
    let target: TargetRange?
    let height: CGFloat
    /// Größte Schrift: breiterer Strich, keine Teilstriche; die Wörter stehen außerhalb.
    var isLarge = false
    /// Teilstriche helfen beim Eintragen. Auf „Heute“ stehen die Zahlen groß daneben, dort fehlen sie.
    var showsTicks = true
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
    /// Luft zwischen einem Wort und dem Rand des Bereichs.
    private static let inset: CGFloat = 6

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
        let span = mean.map { BarSpan($0, width: bar, target: target, y: layout.y) }
        if let target {
            // Bei größter Schrift steht das Wort unter dem Feld, die Zone hört darüber auf.
            let bottom = height + (isLarge ? 14 : Self.footroom - 2)
            context.goalZones(GoalZones(target, spans: span.map { [$0] } ?? [], bottom: bottom, y: layout.y), from: 0, to: width)
        }
        if !isLarge, showsTicks { drawTicks(layout, label: label, in: context, width: width) }
        let goals = target.map { [$0.systolicBelow, $0.diastolicBelow] } ?? []
        if let span, progress > 0 {
            context.fillStroke(span, x: Self.barX, part: part, grown: progress)
        }
        guard !isLarge else { return }
        let isTight = goals.count == 2 && layout.y(Double(goals[1])) - layout.y(Double(goals[0])) < label * 1.4
        for (index, goal) in goals.enumerated() {
            let y = layout.y(Double(goal))
            // Liegen beide Ziele dicht zusammen, steht das obere Wort ausnahmsweise über seiner Linie.
            let isAbove = isTight && index == 0
            word(T("goal.limit", goal), size: label, weight: .medium, color: Praxis.ink,
                 at: CGPoint(x: width - Self.inset, y: isAbove ? y - 2 : y + 4), anchor: isAbove ? .bottomTrailing : .topTrailing, in: context)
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
                word("\(tick.value)", size: label, weight: .regular, color: Praxis.mute, at: CGPoint(x: width - Self.inset, y: y), anchor: .trailing, in: context)
            }
        }
    }

    /// Text rechts neben dem Strich. Ist er zu lang (große Schrift, lange Sprache), wird er kleiner.
    private func word(_ text: String, size: CGFloat, weight: Font.Weight, color: Color, at point: CGPoint, anchor: UnitPoint,
                      in context: GraphicsContext) {
        let room = Self.width - Self.barX - bar - 5 - Self.inset
        let full = Praxis.width(text, size) * 1.05
        let own = full <= room ? size : size * room / full
        context.draw(Text(verbatim: text).font(.system(size: own, weight: weight)).foregroundColor(color), at: point, anchor: anchor)
    }
}

/// „Heute“ bei normaler Schrift: die zwei Zahlen groß untereinander, dahinter ihr Name, die Einheit einmal, rechts ihr Strich zwischen beiden Grenzen.
/// Dieselben Plätze wie beim Eintragen. Neben einer Zahl, die nicht im Ziel ist, zeigt ein Pfeil nach oben: Sie ist zu hoch, auch die untere.
struct MeasureFigure: View {
    let mean: Average
    let part: Daypart
    let target: TargetRange?
    /// Vom höheren aus Wert und Ziel bis zum tieferen.
    let height: CGFloat
    /// 0 bis 1: Der Strich wächst von oben nach unten.
    var progress: CGFloat = 1

    private static let gap: CGFloat = 26

    var body: some View {
        let shown = mean.shown(target)
        let texts = ["\(shown.systolic)", "\(shown.diastolic)"]
        let check = target?.check(mean) ?? TargetCheck()
        let label = Praxis.size(17, max: 21)
        let unit = Praxis.size(15, relativeTo: .footnote, max: 19)
        let names = max(Praxis.width(T("value.top"), label), Praxis.width(T("value.bottom"), label), Praxis.width("mmHg", unit))
        let tall = (height - Self.gap) / 2 / InkMetrics("0", size: 100).height * 100
        return GeometryReader { geo in
            let room = geo.size.width - ScaleStroke.width - names - 24
            let size = InkMetrics.fitting(texts, size: min(tall, 124), width: room)
            let digit = InkMetrics("0", size: size).height
            // Beide Namen beginnen auf derselben Höhe, hinter der breiteren Zahl.
            let x = (texts.map { InkMetrics($0, size: size).width }.max() ?? 0) + 14
            ZStack(alignment: .topLeading) {
                figure(texts[0], name: T("value.top"), isOver: check.isUpperOver, showsUnit: false, size: size, x: x, top: 0)
                figure(texts[1], name: T("value.bottom"), isOver: check.isLowerOver, showsUnit: true, size: size, x: x, top: height - digit)
                ScaleStroke(mean: mean, part: part, target: target, height: height, showsTicks: false, progress: progress)
                    .offset(x: geo.size.width - ScaleStroke.width, y: -ScaleStroke.headroom)
            }
        }
        // Unten steht noch „unter 85“.
        .frame(height: height + (target == nil ? 4 : unit * 1.4))
    }

    @ViewBuilder
    private func figure(_ text: String, name: String, isOver: Bool, showsUnit: Bool, size: CGFloat, x: CGFloat, top: CGFloat) -> some View {
        let digit = InkMetrics("0", size: size).height
        let label = Praxis.size(17, max: 21)
        let unit = Praxis.size(15, relativeTo: .footnote, max: 19)
        InkNumber(text, size: size, color: isOver ? Praxis.over : Praxis.ink).offset(y: top)
        // Auf sehr kleinen iPhones ist über dem Namen kein Platz für den Pfeil, dort bleibt es bei der Farbe.
        if isOver, digit > label * 0.72 + unit * 1.4 + 18 {
            ArrowShape()
                .stroke(Praxis.over, style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round))
                .frame(width: 13, height: 15)
                .offset(x: x + 1, y: top + 1)
        }
        BaseText(text: name, size: label, x: x, baseline: top + digit - (showsUnit ? unit * 1.4 : 0))
        if showsUnit { BaseText(text: "mmHg", size: unit, x: x, baseline: top + digit) }
    }
}

/// Größte Schrift auf „Heute“: erst der Name, dann die Zahl, das Ganze zweimal, rechts der Strich zwischen seinen zwei Grenzen.
struct LargeMeasure: View {
    static let number: CGFloat = 128
    let mean: Average
    let part: Daypart
    let target: TargetRange?
    /// 0 bis 1: Der Strich wächst von oben nach unten.
    var progress: CGFloat = 1

    private struct Sizes {
        let word = Praxis.size(17, max: 53)
        let goal = Praxis.size(15, relativeTo: .footnote, max: 34)
        let digit = InkMetrics("0", size: LargeMeasure.number).height
        /// „mmHg“ an beiden Zahlen gleich groß.
        var unit: CGFloat { min(goal, 28) }
        var line: CGFloat { ceil(word * 1.17) }
        var height: CGFloat { 2 * (line + digit) + 22 }
        var full: CGFloat { height + goal * 1.3 + 16 }
    }

    var body: some View {
        let plan = Sizes()
        let shown = mean.shown(target)
        let texts = ["\(shown.systolic)", "\(shown.diastolic)"]
        let check = target?.check(mean) ?? TargetCheck()
        return GeometryReader { geo in
            let width = geo.size.width
            // Neben der breiteren Zahl bleibt Platz für „mmHg“ und Luft bis zum Strich.
            let room = width - ScaleStroke.largeWidth - Praxis.width("mmHg", plan.unit) - 24
            let size = InkMetrics.fitting(texts, size: Self.number, width: room)
            let digit = InkMetrics("0", size: size).height
            let unitX = (texts.map { InkMetrics($0, size: size).width }.max() ?? 0) + 12
            let first = plan.line + plan.digit
            ZStack(alignment: .topLeading) {
                BaseText(text: T("value.top"), size: plan.word, x: 0, baseline: plan.line - 12)
                InkNumber(texts[0], size: size, color: check.isUpperOver ? Praxis.over : Praxis.ink).offset(y: first - digit)
                BaseText(text: T("value.bottom"), size: plan.word, x: 0, baseline: first + 22 + plan.line - 12)
                InkNumber(texts[1], size: size, color: check.isLowerOver ? Praxis.over : Praxis.ink).offset(y: plan.height - digit)
                BaseText(text: "mmHg", size: plan.unit, x: unitX, baseline: first)
                BaseText(text: "mmHg", size: plan.unit, x: unitX, baseline: plan.height)
                ScaleStroke(mean: mean, part: part, target: target, height: plan.height - plan.line, isLarge: true, progress: progress)
                    .offset(x: width - ScaleStroke.largeWidth, y: plan.line - ScaleStroke.headroom)
                if let target {
                    let room = width - Praxis.width(T("value.top"), plan.word) - 14
                    limit(target.systolicBelow, size: plan.goal, room: room, width: width, baseline: plan.line - 12)
                    limit(target.diastolicBelow, size: plan.goal, room: width, width: width, baseline: plan.height + 14 + plan.goal)
                }
            }
        }
        .frame(height: plan.full)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Spoken.mean(mean, target: target))
    }

    private func limit(_ goal: Int, size: CGFloat, room: CGFloat, width: CGFloat, baseline: CGFloat) -> some View {
        let text = T("goal.limit", goal)
        let full = Praxis.width(text, size)
        let own = full <= room ? size : size * room / full
        return BaseText(text: text, size: own, color: Praxis.ink, x: width - Praxis.width(text, own), baseline: baseline)
    }
}

// MARK: Die Woche

/// Sieben Tage nebeneinander, je Tageszeit EIN Strich, das Mittel: links morgens, rechts abends. Dahinter laufen beide Zielzonen durch.
/// Mit `showsValues` stehen beide Grenzen an ihren Oberkanten und in einer Reihe über den Tagen die Werte, die nicht im Ziel sind.
/// Noch offen: immer derselbe kleine blasse Strich in der Farbe seiner Tageszeit, auch an kommenden Tagen morgens und abends. Ausgelassen: kurzer Querstrich.
struct WeekStrokes: View {
    let days: [WeekColumn]
    /// Höhe vom höchsten bis zum tiefsten Wert.
    var height: CGFloat = 100
    var target: TargetRange?
    var showsValues = false
    /// Jetzt. Was danach kommt, ist noch offen.
    var now: Date = AppClock.now

    private static let bar: CGFloat = 11
    private static let gap: CGFloat = 5
    private static let block = 2 * bar + gap
    private static var textSize: CGFloat { Praxis.size(15, relativeTo: .footnote, max: 25) }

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

    /// Platz am oberen Rand, mit Werten auch für deren Zeile.
    private var headroom: CGFloat { showsValues ? 26 : 4 }
    /// Ohne Ziel gibt es keinen Bereich, der unter das Feld reicht.
    private var tail: CGFloat { target == nil ? 0 : GoalZones.tail }
    private static var valueSize: CGFloat { Praxis.size(13, relativeTo: .footnote, max: 15) }

    var body: some View {
        Canvas { context, size in
            var field = context
            field.translateBy(x: 0, y: headroom)
            draw(in: field, width: size.width)
        }
        .frame(height: headroom + height + tail + 6 + ceil(Self.textSize * 1.25))
    }

    private func draw(in context: GraphicsContext, width: CGFloat) {
        let range = self.range
        func y(_ value: Double) -> CGFloat { height * CGFloat((range.upperBound - value) / (range.upperBound - range.lowerBound)) }
        let goals = target.map { [$0.systolicBelow, $0.diastolicBelow] } ?? []
        let plot = showsValues && !goals.isEmpty ? width - Praxis.width("135", Self.textSize) - 9 : width
        if let target {
            // Etwas über den letzten Strich hinaus, damit die Zone nicht unter ihm endet.
            let spans = means.map { BarSpan($0, width: Self.bar, target: target, y: y) }
            context.goalZones(GoalZones(target, spans: spans, bottom: height + tail, y: y), from: 0, to: showsValues ? plot + 5 : plot)
        }
        for goal in goals where showsValues {
            context.draw(Text(verbatim: "\(goal)").font(.system(size: Self.textSize)).foregroundColor(Praxis.mute),
                         at: CGPoint(x: width, y: y(Double(goal))), anchor: .trailing)
        }
        let step = max((plot - Self.block) / CGFloat(max(days.count - 1, 1)), 0)
        for (index, day) in days.enumerated() {
            let left = CGFloat(index) * step
            for bar in Self.bars(day, left: left) { drawBar(bar, day: day.day, y: y, in: context) }
            drawName(day.day, isToday: Calendar.current.isDate(day.day, inSameDayAs: now), middle: left + Self.block / 2, plot: plot, in: context)
        }
        if showsValues, let target { drawValues(target, step: step, width: width, in: context) }
    }

    /// Über jedem Tag, der das Ziel verfehlt, auch über heute, sein Wert, alle auf einer Höhe. So klein, dass zwei Tage nebeneinander passen.
    private func drawValues(_ target: TargetRange, step: CGFloat, width: CGFloat, in context: GraphicsContext) {
        let missed: [(index: Int, mean: Average)] = days.enumerated().compactMap { index, day in
            Self.slots(day).compactMap(\.mean).first { !target.check($0).isUnder }.map { (index: index, mean: $0) }
        }
        func word(_ mean: Average, _ size: CGFloat) -> GraphicsContext.ResolvedText {
            context.resolve(PairText.make(mean.shown(target), check: target.check(mean), color: Praxis.mute).font(.system(size: size, weight: .medium)))
        }
        func room(_ word: GraphicsContext.ResolvedText) -> CGFloat { word.measure(in: CGSize(width: 200, height: 100)).width }
        let widest = missed.map { room(word($0.mean, Self.valueSize)) }.max() ?? 0
        let size = Self.valueSize * min((step - 4) / max(widest, 1), 1)
        for item in missed {
            let text = word(item.mean, size)
            context.draw(text, at: CGPoint(x: min(CGFloat(item.index) * step, width - room(text)), y: -9), anchor: .bottomLeading)
        }
    }

    private func drawName(_ day: Date, isToday: Bool, middle: CGFloat, plot: CGFloat, in context: GraphicsContext) {
        let label = Text(day.weekdayShort).font(.system(size: Self.textSize, weight: isToday ? .semibold : .regular))
            .foregroundColor(isToday ? Praxis.ink : Praxis.mute)
        // Große Schrift: Der erste und der letzte Tag rücken nach innen, statt am Rand abgeschnitten zu werden.
        let word = context.resolve(label)
        let half = word.measure(in: CGSize(width: 200, height: 100)).width / 2
        context.draw(word, at: CGPoint(x: min(max(middle, half), max(plot - half, half)), y: height + tail + 6), anchor: .top)
    }

    /// Ein Platz eines Tages mit seiner Lage im Bild.
    private struct Bar {
        let slot: Slot
        let x: CGFloat
        let width: CGFloat
    }

    private static func bars(_ day: WeekColumn, left: CGFloat) -> [Bar] {
        let slots = Self.slots(day)
        // Mehr als zwei Tageszeiten: Die Striche werden schmaler, der Tag bleibt gleich breit.
        let isPair = slots.count <= 2
        let gap = isPair ? Self.gap : 2
        let narrow = isPair ? Self.bar : (Self.block - gap * CGFloat(slots.count - 1)) / CGFloat(slots.count)
        var x = left
        var result: [Bar] = []
        for slot in slots {
            result.append(Bar(slot: slot, x: x, width: narrow))
            x += narrow + gap
        }
        return result
    }

    private func drawBar(_ bar: Bar, day: Date, y: (Double) -> CGFloat, in context: GraphicsContext) {
        guard let mean = bar.slot.mean else {
            return drawGap(isOpen: Insights.isOpen(bar.slot.part, on: day, now: now), part: bar.slot.part, x: bar.x, bar: bar.width, in: context)
        }
        context.fillStroke(BarSpan(mean, width: bar.width, target: target, y: y), x: bar.x, part: bar.slot.part)
    }

    /// Welche Tageszeiten eines Tages noch kommen, jede bekommt ihr Zeichen.
    static func openParts(_ day: WeekColumn, now: Date) -> [Daypart] {
        slots(day).filter { $0.mean == nil && Insights.isOpen($0.part, on: day.day, now: now) }.map(\.part)
    }

    /// Blasser Strich für „noch offen“, so rund wie das Ende eines Strichs.
    private func drawOpen(_ part: Daypart, x: CGFloat, width: CGFloat, in context: GraphicsContext) {
        let place = CGRect(x: x, y: (height - GhostBar.open) / 2, width: width, height: GhostBar.open)
        context.fill(Path(roundedRect: place, cornerRadius: width / 2), with: .color(part.color.opacity(GhostBar.faint)))
    }

    /// Noch offen: ein kleiner blasser Strich in der Mitte, nie so hoch wie ein Wert. Ausgelassen: ein kurzer Querstrich.
    private func drawGap(isOpen: Bool, part: Daypart, x: CGFloat, bar: CGFloat, in context: GraphicsContext) {
        if isOpen {
            drawOpen(part, x: x, width: bar, in: context)
        } else {
            var path = Path()
            path.move(to: CGPoint(x: x + 1, y: height / 2))
            path.addLine(to: CGPoint(x: x + bar - 1, y: height / 2))
            context.stroke(path, with: .color(Praxis.rest), style: StrokeStyle(lineWidth: 2, lineCap: .round))
        }
    }
}

/// Der Wochenring klein auf „Heute“, vom ersten Tag an: je Tag zwei Plätze, morgens und abends, im Uhrzeigersinn wie beim Wochenabschluss
/// (`WeekRing`). Er zählt nur, was gemessen ist: Eine Messung füllt ihren Platz halb, zwei füllen ihn ganz. Über das Ziel sagt er nichts.
struct WeekDial: View {
    let days: [WeekColumn]
    var side: CGFloat = 44

    /// Wie weit ein Platz gefüllt ist, 0 bis 1.
    static func filled(_ day: WeekColumn, _ part: Daypart) -> CGFloat {
        let count = day.readings.filter { $0.daypart == part }.count
        return CGFloat(min(count, Insights.readingsPerSitting)) / CGFloat(Insights.readingsPerSitting)
    }

    /// Zwischen zwei Tagen ist die Lücke größer als zwischen Morgen und Abend, in Grad.
    private static let dayGap = 11.0
    private static let partGap = 5.0

    var body: some View {
        Canvas { context, size in
            let line = side * 0.15
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let step = 360 / Double(max(days.count, 1))
            let length = (step - Self.dayGap - Self.partGap) / 2
            func arc(_ start: Double, _ share: CGFloat) -> Path {
                var path = Path()
                // Null Grad liegt rechts, der erste Tag beginnt oben.
                path.addArc(center: center, radius: (side - line) / 2, startAngle: .degrees(start - 90),
                            endAngle: .degrees(start - 90 + length * Double(share)), clockwise: false)
                return path
            }
            for (index, day) in days.enumerated() {
                let first = Double(index) * step + Self.dayGap / 2
                for (part, start) in [(Daypart.morning, first), (Daypart.evening, first + length + Self.partGap)] {
                    context.stroke(arc(start, 1), with: .color(Praxis.tick.opacity(0.55)), lineWidth: line)
                    let share = Self.filled(day, part)
                    if share > 0 { context.stroke(arc(start, share), with: .color(part.color), lineWidth: line) }
                }
            }
        }
        .frame(width: side, height: side)
        .accessibilityHidden(true)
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

    private static var textSize: CGFloat { Praxis.size(15, relativeTo: .footnote, max: 25) }
    /// Platz rechts für die Zahlen der Ziele.
    private static var side: CGFloat { Praxis.width("135", textSize) + 9 }
    /// Abstand der Daten vom Feld, darüber endet die untere Zielzone.
    private static let dates: CGFloat = GoalZones.tail + 6

    var body: some View {
        // Oben und unten eine halbe Zeile Luft, damit die Zahlen der Ziele ganz im Bild sind.
        let edge = ceil(Self.textSize * 0.65)
        return Canvas { context, size in
            var field = context
            field.translateBy(x: 0, y: edge)
            draw(layout(size.width - Self.side), in: field, size: size)
        }
        .frame(height: edge + height + Self.dates + ceil(Self.textSize * 1.25))
        .accessibilityHidden(true)
    }

    private func draw(_ plan: BandLayout, in context: GraphicsContext, size: CGSize) {
        let text = Self.textSize
        let goals = target.map { [$0.systolicBelow, $0.diastolicBelow] } ?? []
        if let target {
            let spans = means.compactMap { $0 }.map { BarSpan($0, width: plan.bar, target: target, y: plan.y) }
            context.goalZones(GoalZones(target, spans: spans, bottom: plan.height + GoalZones.tail, y: plan.y), from: 0, to: plan.width + 5)
        }
        for goal in goals.isEmpty ? plan.grid : goals {
            let y = plan.y(Double(goal))
            if goals.isEmpty {
                context.fill(Path(CGRect(x: 0, y: y - 0.5, width: plan.width, height: 1)), with: .color(Praxis.line))
            }
            context.draw(Text(verbatim: "\(goal)").font(.system(size: text)).foregroundColor(Praxis.mute), at: CGPoint(x: size.width, y: y), anchor: .trailing)
        }
        for (index, mean) in means.enumerated() {
            guard let mean else { continue }
            context.fillStroke(BarSpan(mean, width: plan.bar, target: target, y: plan.y), x: plan.x(index), part: part)
        }
        drawDates(plan, size: text, in: context)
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
            context.draw(word, at: CGPoint(x: x, y: height + Self.dates), anchor: .topLeading)
            free = x + width + 8
        }
        if !isWeek { context.draw(today, at: CGPoint(x: plan.width, y: height + Self.dates), anchor: .topTrailing) }
    }
}

// MARK: Legenden

/// Kleiner Strich mit beiden Enden in Himbeere und die Grenzen in Worten: „Nicht im Ziel: oben ab 135 oder unten ab 85“.
struct OverKey: View {
    let target: TargetRange
    /// So breit ist die Spalte der Zeichen in den Zeilen darüber, samt ihrem Abstand zum Text; ohne steht das Zeichen dicht am Text.
    var column: (width: CGFloat, spacing: CGFloat)?
    /// Der Strich wächst mit dem Wort daneben.
    @ScaledMetric(relativeTo: .footnote) private var mark: CGFloat = 6

    /// Eine Zahl bricht nie allein um: „ab 85“ bleibt zusammen.
    private var text: String {
        [target.systolicBelow, target.diastolicBelow].reduce(T("legend.over", target.systolicBelow, target.diastolicBelow)) {
            $0.replacingOccurrences(of: " \($1)", with: "\u{00A0}\($1)")
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: column?.spacing ?? 7) {
            sample.frame(width: mark, height: mark * 5).frame(minWidth: column?.width)
            Text(text).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, mark * 0.7)
        }
        .accessibilityElement(children: .combine)
    }

    private var sample: some View {
        Canvas { context, size in
            let span = BarSpan.sample(top: 0, bottom: size.height, width: size.width)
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

/// Im Verlauf unter dem Mittel in einer Zeile: „Im Ziel: morgens 5 von 7, abends 5 von 5“, vor jeder Tageszeit ihr Zeichen. Lange Sprachen werden kleiner statt zweizeilig.
struct WeekLine: View {
    let readings: [ReadingValue]
    let target: TargetRange?

    var body: some View {
        let parts = Self.parts(readings)
        let lead = Text(verbatim: target == nil ? "" : T("week.inTarget") + " ")
        parts.reduce(lead) { line, part in
            let words: String = "\u{00A0}" + Self.text(readings, part, target: target)
            let gap: String = part == parts.first ? "" : "   "
            return line + Text(verbatim: gap) + mark(part) + Text(verbatim: words)
        }
        .font(Praxis.text(15, relativeTo: .footnote)).foregroundColor(Praxis.ink)
        .lineLimit(1).minimumScaleFactor(0.6)
        .accessibilityLabel(parts.map { WeekSentences.text(readings, $0, target: target) ?? $0.title }.joined(separator: ", "))
    }

    private func mark(_ part: Daypart) -> Text {
        Text(Image(systemName: "capsule.portrait.fill")).foregroundColor(part.color)
    }

    /// Morgens und abends, dazu tagsüber und nachts, wenn dann gemessen wurde.
    static func parts(_ readings: [ReadingValue]) -> [Daypart] {
        [Daypart.morning, .evening, .daytime, .night].filter { part in readings.contains { $0.daypart == part } }
    }

    /// „morgens 5 von 7“, gezählt wie im Bericht. Ohne Ziel nur der Name.
    static func text(_ readings: [ReadingValue], _ part: Daypart, target: TargetRange?) -> String {
        guard let target else { return part.title }
        let found = Insights.daysInTarget(readings, part, target: target)
        return part.title.lowercased(with: LanguageChoice.locale) + " " + T("week.hits", found.hits, found.days)
    }
}

/// Größte Schrift: auf „Heute“ und im Verlauf in Klartext, je Tageszeit eine Zeile mit ihrem Zeichen: „5 von 7 Morgen im Ziel“, „5 von 5 Abenden im Ziel“.
/// Die Sätze erklären damit auch die zwei Farben; eine Legende braucht das Bild nicht.
struct WeekSentences: View {
    let readings: [ReadingValue]
    let target: TargetRange?

    private struct Line: Identifiable {
        let id: String
        let color: Color
        let text: String
    }

    private var lines: [Line] {
        var result: [Line] = []
        for part in [Daypart.morning, .evening] {
            guard let text = Self.text(readings, part, target: target) else { continue }
            result.append(Line(id: part.rawValue, color: part.color, text: text))
        }
        if readings.contains(where: { $0.daypart == .daytime || $0.daypart == .night }) {
            result.append(Line(id: "other", color: Praxis.faint, text: T("daypart.other")))
        }
        return result
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            ForEach(lines) { line in
                HStack(alignment: .firstTextBaseline, spacing: 7) {
                    mark(line.color)
                    Text(line.text).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    /// Steht auf der ersten Zeile, auch wenn der Satz umbricht.
    private func mark(_ color: Color) -> some View {
        let height = Praxis.size(15, relativeTo: .footnote)
        return Capsule().fill(color).frame(width: height * 0.4, height: height)
            .alignmentGuide(.firstTextBaseline) { $0[.bottom] - height * 0.13 }
    }

    /// Gezählt wie im Bericht: das Mittel der Tageszeit je Tag. `nil` = in dieser Tageszeit nicht gemessen. Ohne Ziel nur ihr Name.
    static func text(_ readings: [ReadingValue], _ part: Daypart, target: TargetRange?) -> String? {
        guard readings.contains(where: { $0.daypart == part }) else { return nil }
        guard let target else { return part.title }
        let found = Insights.daysInTarget(readings, part, target: target)
        let isOne = Plural(found.days) == .one
        if part == .morning { return T(isOne ? "week.days.morning.one" : "week.days.morning", found.hits, found.days) }
        return T(isOne ? "week.days.evening.one" : "week.days.evening", found.hits, found.days)
    }
}

/// Die Woche in größter Schrift: je Tag eine Zeile mit seinen Werten, neuester Tag zuerst. Ein Kreis oder sieben Doppelstriche wären dort
/// nicht zu lesen. Tage, die noch kommen, fehlen.
struct WeekList: View {
    let days: [WeekColumn]
    let target: TargetRange?
    let now: Date

    static func shown(_ days: [WeekColumn], now: Date) -> [WeekColumn] { days.filter { $0.day <= now }.reversed() }

    /// Zwei Werte nebeneinander, so groß es der Bildschirm zulässt.
    private var room: CGFloat {
        let page = min(UIScreen.main.bounds.width, 600) - 2 * Praxis.gutter
        return (page - Self.gap) / 2 - Self.lead
    }
    private static let gap: CGFloat = 14
    /// Strich und Abstand vor der Zahl.
    private static let lead: CGFloat = 19

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Self.shown(days, now: now)) { row($0) }
        }
    }

    private func row(_ day: WeekColumn) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            name(day.day)
            HStack(spacing: Self.gap) {
                cell(day, .morning)
                cell(day, .evening)
            }
            ForEach([Daypart.night, .daytime], id: \.self) { part in
                if Insights.average(day.readings, part) != nil {
                    Text(part.title).font(Praxis.text(15, relativeTo: .footnote, max: 34)).foregroundStyle(Praxis.mute)
                        .accessibilityHidden(true)
                    cell(day, part)
                }
            }
        }
        .padding(.top, 12)
        .padding(.bottom, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .top) { Rectangle().fill(Praxis.line).frame(height: 1) }
    }

    private func name(_ day: Date) -> some View {
        // Die volle Messwoche kann gestern geendet haben, darum die echte Zeit und nicht `now`.
        let isToday = Calendar.current.isDate(day, inSameDayAs: AppClock.now)
        return HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(isToday ? T("tab.today") : day.weekdayShort).font(Praxis.text(17, .semibold)).foregroundStyle(Praxis.ink)
            if !isToday {
                Text(day.dayMonth(now: now)).font(Praxis.text(15, relativeTo: .footnote, max: 34)).foregroundStyle(Praxis.mute)
            }
        }
        .lineLimit(1).minimumScaleFactor(0.6)
        .accessibilityElement(children: .combine)
    }

    private func cell(_ day: WeekColumn, _ part: Daypart) -> some View {
        let mean = Insights.average(day.readings, part)
        let isOpen = Insights.isOpen(part, on: day.day, now: now)
        let missing = isOpen ? T("today.open") : T("history.nothing")
        let spoken = mean.map { Spoken.mean($0, target: target) } ?? missing
        return HStack(spacing: 9) {
            if let mean {
                Capsule().fill(part.color).frame(width: 10, height: 36)
                value(mean)
            } else {
                gap(isOpen: isOpen, part: part)
                Text(missing).font(Praxis.text(15, relativeTo: .footnote, max: 24)).foregroundStyle(Praxis.mute)
                    .lineLimit(1).minimumScaleFactor(0.6)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 40, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(part.title), \(spoken)")
    }

    private func value(_ mean: Average) -> some View {
        let shown = mean.shown(target)
        let size = InkMetrics.fitting([shown.text], size: 46, width: room)
        return InkNumber(shown, size: size, check: target?.check(mean) ?? TargetCheck())
    }

    @ViewBuilder
    private func gap(isOpen: Bool, part: Daypart) -> some View {
        if isOpen {
            GhostBar(width: 10, height: GhostBar.open, color: part.color)
        } else {
            Capsule().fill(Praxis.rest).frame(width: 10, height: 2.5)
        }
    }
}

/// Kleine Striche als Zeichen: in der Leiste, der Legende und auf der Planseite.
struct StrokeGlyph: View {
    enum Kind { case today, history, report, pair, single, week }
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
