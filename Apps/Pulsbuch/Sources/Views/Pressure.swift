import SwiftUI
import UIKit
import CoreText
import PhotoCore

// Das Zeichen für EIN Wertepaar: ein Strich vom oberen bis zum unteren Wert, mit seinen zwei Zahlen daneben. Mehrere Tage stehen als Punkte
// in zwei Spuren (`Tracks.swift`). Jedes Zeichen heißt überall dasselbe: dunkel = morgens, blaugrau = abends, zarte Fläche = Ziel, je eine
// nur um das obere und nur um das untere Strichende, Himbeere = nicht im Ziel, am Strich genau die Strecke zwischen Wert und Ziellinie,
// klein und blass = noch offen.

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
/// das eigene Ziel nicht. Himbeere liegt nie in einer Zone. Dieselbe Rechnung überall, wo ein Strich steht: Heute, Eintragen, Tag, Vergleich.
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

/// Wo ein Strich beginnt und wie lang er ist, immer im Maßstab. Er reicht genau vom oberen bis zum unteren Wert und behält die Farbe seiner
/// Tageszeit. Himbeere ist nur die Strecke zwischen einem Wert und seiner Ziellinie: oben das Stück des Strichs über der Linie, unten ein
/// zartes Stück vom Strichende hinab zur Linie, gerade angesetzt wie oben und erst an der Linie rund. So weit fehlt es bis zum Ziel.
struct BarSpan: Equatable {
    /// Ein Stück des Strichs, von seinem oberen Ende gemessen.
    struct Piece: Equatable {
        var top: CGFloat
        var height: CGFloat
        var isOver: Bool
    }

    /// So hoch ist die Strecke in Himbeere mindestens, damit auch ein Wert genau auf der Grenze zu sehen ist. Oben ragt sie dann um diese Höhe
    /// über die Linie, unten endet der Strich um sie darüber. Das betrifft nur die Zeichnung, nicht den Wert.
    static let least: CGFloat = 3

    var top: CGFloat
    /// Vom oberen bis zum unteren Wert.
    var height: CGFloat
    let width: CGFloat
    var check = TargetCheck()
    /// Oberkanten der zwei Zielbereiche in derselben Zeichnung.
    var upperLine: CGFloat?
    var lowerLine: CGFloat?

    var isOver: Bool { !check.isUnder }

    init(top: CGFloat, bottom: CGFloat, width: CGFloat) {
        self.top = top
        height = max(bottom - top, width)
        self.width = width
    }

    /// Ein Strich für ein Mittel, Lage und Regel ungerundet.
    init(_ mean: Average, width: CGFloat, target: TargetRange?, y: (Double) -> CGFloat) {
        self.init(top: y(mean.exactSystolic), bottom: y(mean.exactDiastolic), width: width)
        guard let target else { return }
        let line = y(Double(target.systolicBelow))
        check = target.check(mean)
        upperLine = line
        lowerLine = y(Double(target.diastolicBelow))
        // Genau auf der Grenze oder knapp darüber: Die Kappe beginnt an der Linie und wächst nach oben, nicht in die Zone hinein.
        let lift = check.isUpperOver ? max(Self.least - (line - top), 0) : 0
        top -= lift
        height += lift
        // Unten bleibt zwischen Strichende und Linie immer Platz für die Verbindung.
        if check.isLowerOver, let lowerLine { height = max(min(height, lowerLine - top - Self.least), Self.least) }
    }

    /// Ein Strich für eine einzelne Messung.
    init(systolic: Int, diastolic: Int, width: CGFloat, target: TargetRange?, y: (Double) -> CGFloat) {
        self.init(Average(systolic: systolic, diastolic: diastolic), width: width, target: target, y: y)
    }

    /// Die Stücke von oben nach unten, ohne Lücke. Zusammen sind sie genau so lang wie der Strich.
    var pieces: [Piece] {
        guard check.isUpperOver else { return [Piece(top: 0, height: height, isOver: false)] }
        let excess = max((upperLine ?? top) - top, Self.least)
        // Sehr kurzer Strich: Es bleibt immer ein Stück in der Farbe der Tageszeit stehen.
        let cap = min(excess, height * 5 / 6)
        return [Piece(top: 0, height: cap, isOver: true), Piece(top: cap, height: height - cap, isOver: false)]
    }

    /// Die Verbindung vom unteren Strichende zu seiner Ziellinie, vom oberen Ende des Strichs gemessen. `nil`, wenn der untere Wert im Ziel ist.
    var link: Piece? {
        guard check.isLowerOver, let lowerLine else { return nil }
        return Piece(top: height, height: max(lowerLine - top - height, 0), isOver: true)
    }

    /// Das untere Strichende, wenn es nicht im Ziel ist. Darüber endet die obere Zone.
    var lowerMark: CGFloat? { check.isLowerOver ? top + height - width / 2 : nil }

    /// Platz der Verbindung: Sie beginnt am geraden Strichende, einen Hauch darunter geschoben, damit keine Naht zu sehen ist, und endet auf der Linie.
    func linkRect(x: CGFloat) -> CGRect? {
        guard let link else { return nil }
        let hidden = min(0.5, height)
        return CGRect(x: x, y: top + link.top - hidden, width: width, height: link.height + hidden)
    }

    /// Umriss der Verbindung: oben gerade am Strich, unten rund. Strich und Verbindung sind zusammen eine Form ohne vorstehende Ecken.
    func linkOutline(x: CGFloat) -> CGPath? {
        linkRect(x: x).map { Self.outline($0, isTopRound: false, isBottomRound: true) }
    }

    /// Die Umrisse der Stücke: außen rund, dazwischen und zur Verbindung hin gerade. Ein niedriges Stück ist flacher gerundet und behält so die volle Breite.
    func outlines(x: CGFloat) -> [(path: CGPath, isOver: Bool)] {
        let all = pieces
        let isEndRound = link == nil
        return all.enumerated().map { index, piece in
            let rect = CGRect(x: x, y: top + piece.top, width: width, height: piece.height)
            let isLast = index == all.count - 1
            return (path: Self.outline(rect, isTopRound: index == 0, isBottomRound: isLast && isEndRound), isOver: piece.isOver)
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
    /// Der Strich in der Farbe seiner Tageszeit, die Strecke bis zum Ziel in Himbeere. `grown` unter 1: Er wächst noch, Himbeere kommt zuletzt.
    func fillStroke(_ span: BarSpan, x: CGFloat, part: Daypart, grown: CGFloat = 1) {
        let width = span.width
        guard grown >= 1 else {
            guard grown > 0 else { return }
            let rect = CGRect(x: x, y: span.top, width: width, height: max(span.height * grown, width))
            return fill(Path(roundedRect: rect, cornerRadius: width / 2), with: .color(part.color))
        }
        if let link = span.linkOutline(x: x) {
            fill(Path(link), with: .color(Praxis.overSoft))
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

    func goalZone(from: CGFloat, to: CGFloat, top: CGFloat, bottom: CGFloat, color: Color = Praxis.zone) {
        let rect = CGRect(x: from, y: top, width: max(to - from, 0), height: max(bottom - top, 0))
        fill(Path(rect), with: .linearGradient(Gradient(stops: [.init(color: color, location: 0), .init(color: color, location: GoalZones.solid),
                                                                          .init(color: color.opacity(0), location: 1)]),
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
                // Die Verbindung zur Ziellinie ragt unter das Strichende hinaus.
                .frame(width: span.width, height: span.height + (span.link?.height ?? 0))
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
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(alignment: .bottom, spacing: 12) {
            // Stellt man das Ziel um, läuft die Zahl zum neuen Wert.
            InkNumber(value, size: size)
                .contentTransition(reduceMotion ? .opacity : .numericText(value: Double(value)))
                .animation(.easeOut(duration: 0.2), value: value)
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

/// Pfeil nach oben: im Kreis neben „Nicht im Ziel“.
enum ArrowPath {
    static func make(_ rect: CGRect) -> CGPath {
        let path = CGMutablePath()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.minY))
        path.move(to: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.45))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.45))
        return path
    }
}

private struct ArrowShape: Shape {
    func path(in rect: CGRect) -> Path { Path(ArrowPath.make(rect)) }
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

/// So viele mmHg liegen die gezeigten Zahlen über ihrer Grenze. Null: im Ziel oder genau auf der Grenze, dann genügt die Farbe der Zahl.
struct Excess: Equatable {
    let upper: Int
    let lower: Int

    init(_ mean: Average, target: TargetRange) {
        let shown = mean.shown(target)
        let check = target.check(mean)
        upper = check.isUpperOver ? max(shown.systolic - target.systolicBelow, 0) : 0
        lower = check.isLowerOver ? max(shown.diastolic - target.diastolicBelow, 0) : 0
    }

    /// Größte Schrift, als eigene Zeilen: „Unten 3 über Ziel“.
    var lines: [String] {
        var result: [String] = []
        if upper > 0 { result.append(T("goal.over.named", T("value.top"), upper)) }
        if lower > 0 { result.append(T("goal.over.named", T("value.bottom"), lower)) }
        return result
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

    /// Teilstriche alle 10 mmHg, bei weiter Spanne alle 20. Wo das Wort eines Ziels steht, bleibt Platz, mit `isOver` auch darüber für „3 über Ziel“.
    func ticks(target: TargetRange?, label: CGFloat, isOver: Bool = false) -> [Tick] {
        let above: CGFloat = label * (isOver ? 2 : 0.8)
        let step = unit * 10 >= 11 ? 10 : 20
        let goals = target.map { [y(Double($0.systolicBelow)), y(Double($0.diastolicBelow))] } ?? []
        let first = Int((bottom / Double(step)).rounded(.up)) * step
        return stride(from: first, through: Int(top.rounded(.down)), by: step).compactMap { value in
            let place = y(Double(value))
            let isBlocked = goals.contains { place - $0 > -above && place - $0 < label * 2 }
            return isBlocked ? nil : Tick(value: value, isMajor: value % (step * 2) == 0)
        }
    }
}

/// Strich und die zwei Zielzonen. Das Wort „unter 135“ steht in seiner Zone, dort, wo die Messung liegen soll. Liegt ein Wert darüber, steht
/// über derselben Linie, wie weit: „3 über Ziel“.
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
    static let headroom: CGFloat = 22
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
        if progress >= 1 { drawExcess(layout, label: label, in: context, width: width) }
    }

    /// „3 über Ziel“ in Himbeere, genau über der Linie, die verfehlt ist. Liegen beide Ziele dicht zusammen, fehlt der Platz.
    private func drawExcess(_ layout: ScaleLayout, label: CGFloat, in context: GraphicsContext, width: CGFloat) {
        guard let mean, let target else { return }
        let upper = layout.y(Double(target.systolicBelow))
        let lower = layout.y(Double(target.diastolicBelow))
        guard lower - upper >= label * 3 else { return }
        let excess = Excess(mean, target: target)
        for (value, line) in [(excess.upper, upper), (excess.lower, lower)] {
            guard value > 0 else { continue }
            word(T("goal.over", value), size: label, weight: .medium, color: Praxis.over,
                 at: CGPoint(x: width - Self.inset, y: line - 3), anchor: .bottomTrailing, in: context)
        }
    }

    private func drawTicks(_ layout: ScaleLayout, label: CGFloat, in context: GraphicsContext, width: CGFloat) {
        let start = Self.barX + bar + 9
        let isOver = target.flatMap { goal in mean.map { !goal.check($0).isUnder } } ?? false
        for tick in layout.ticks(target: target, label: label, isOver: isOver) {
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

/// „Heute“ bei normaler Schrift: die zwei Zahlen groß untereinander, dahinter je ihr Name und die Einheit, rechts ihr Strich zwischen beiden Grenzen.
/// Dieselben Plätze wie beim Eintragen. Eine Zahl, die nicht im Ziel ist, steht in Himbeere; wohin sie abweicht, zeigt der Strich daneben.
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
                figure(texts[0], name: T("value.top"), isOver: check.isUpperOver, size: size, x: x, top: 0)
                figure(texts[1], name: T("value.bottom"), isOver: check.isLowerOver, size: size, x: x, top: height - digit)
                ScaleStroke(mean: mean, part: part, target: target, height: height, showsTicks: false, progress: progress)
                    .offset(x: geo.size.width - ScaleStroke.width, y: -ScaleStroke.headroom)
            }
        }
        // Unten steht noch „unter 85“.
        .frame(height: height + (target == nil ? 4 : unit * 1.4))
    }

    @ViewBuilder
    private func figure(_ text: String, name: String, isOver: Bool, size: CGFloat, x: CGFloat, top: CGFloat) -> some View {
        let digit = InkMetrics("0", size: size).height
        let label = Praxis.size(17, max: 21)
        let unit = Praxis.size(15, relativeTo: .footnote, max: 19)
        InkNumber(text, size: size, color: isOver ? Praxis.over : Praxis.ink).offset(y: top)
        BaseText(text: name, size: label, x: x, baseline: top + digit - unit * 1.4)
        BaseText(text: "mmHg", size: unit, x: x, baseline: top + digit)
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

    /// So viel Höhe ist bis zum festen Knopf frei. Auf kurzen iPhones werden Zahlen und Namen kleiner, damit beide Werte ohne Rollen zu sehen sind.
    var room: CGFloat = .infinity

    struct Sizes {
        let number: CGFloat
        let word: CGFloat
        let digit: CGFloat
        let goal = Praxis.size(15, relativeTo: .footnote, max: 34)

        init(number: CGFloat, word: CGFloat) {
            self.number = number
            self.word = Praxis.size(17, max: word)
            digit = InkMetrics("0", size: number).height
        }

        /// Die größte Stufe, die in die Höhe passt, sonst die kleinste.
        static func fitting(_ room: CGFloat) -> Sizes {
            let steps: [(number: CGFloat, word: CGFloat)] = [(LargeMeasure.number, 53), (112, 46), (96, 42), (88, 40), (80, 38)]
            for step in steps {
                let plan = Sizes(number: step.number, word: step.word)
                if plan.height <= room { return plan }
            }
            return Sizes(number: 72, word: 34)
        }

        /// „mmHg“ an beiden Zahlen gleich groß.
        var unit: CGFloat { min(goal, 28) }
        var line: CGFloat { ceil(word * 1.17) }
        var height: CGFloat { 2 * (line + digit) + 22 }
        var full: CGFloat { height + goal * 1.3 + 16 }
    }

    var body: some View {
        let plan = Sizes.fitting(room)
        let shown = mean.shown(target)
        let texts = ["\(shown.systolic)", "\(shown.diastolic)"]
        let check = target?.check(mean) ?? TargetCheck()
        return GeometryReader { geo in
            let width = geo.size.width
            // Neben der breiteren Zahl bleibt Platz für „mmHg“ und Luft bis zum Strich.
            let room = width - ScaleStroke.largeWidth - Praxis.width("mmHg", plan.unit) - 24
            let size = InkMetrics.fitting(texts, size: plan.number, width: room)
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

// MARK: Legenden

/// Der Punkt einer Tageszeit oder in Himbeere, so groß wie die Schrift daneben es braucht.
struct DotMark: View {
    let color: Color
    @ScaledMetric(relativeTo: .footnote) private var size: CGFloat = 11

    var body: some View {
        Circle().fill(color).frame(width: size, height: size).accessibilityHidden(true)
    }
}

/// Zeichen einer Tageszeit über ihrem Mittel. In der neuen Gestaltung der Körper von „Heute“ im Kleinen, sonst der Punkt.
struct PartMark: View {
    let part: Daypart
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @ScaledMetric(relativeTo: .footnote) private var length: CGFloat = 18

    var body: some View {
        if LookVariant.shown(lookRaw) == .bold {
            Capsule()
                .fill(LinearGradient(gradient: BoldSky.light(BoldSky.body(part)), startPoint: .leading, endPoint: .trailing))
                .frame(width: length * 0.45, height: length)
                .accessibilityHidden(true)
        } else {
            DotMark(color: part.color)
        }
    }
}

/// Punkt in Himbeere und die Grenzen in Worten: „Nicht im Ziel: oben ab 135 oder unten ab 85“.
struct OverKey: View {
    let target: TargetRange
    /// Bericht, neue Gestaltung: kurz mit Einheit in einer Zeile, „ab 135 / 85 mmHg“.
    var isShort = false
    /// Verlauf, neue Gestaltung: in einer Zeile, in langen Sprachen etwas kleiner. Reicht auch das nicht, volle Größe in zwei Zeilen.
    var prefersLine = false

    /// Eine Zahl bricht nie allein um: „ab 85“ bleibt zusammen.
    private var text: String {
        if isShort {
            let line: String = T("legend.over.short", target.systolicBelow, target.diastolicBelow)
            let values: String = "\(target.systolicBelow) / \(target.diastolicBelow) mmHg"
            return line.replacingOccurrences(of: values, with: values.replacingOccurrences(of: " ", with: "\u{00A0}"))
        }
        return [target.systolicBelow, target.diastolicBelow].reduce(T("legend.over", target.systolicBelow, target.diastolicBelow)) {
            $0.replacingOccurrences(of: " \($1)", with: "\u{00A0}\($1)")
        }
    }

    var body: some View {
        if prefersLine {
            ViewThatFits(in: .horizontal) {
                line(15)
                line(13)
                line(15)
            }
        } else {
            line(15)
        }
    }

    private func line(_ size: CGFloat) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 7) {
            DotMark(color: Praxis.over)
            Text(text).font(Praxis.text(size, relativeTo: .footnote)).foregroundStyle(Praxis.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Auf „Heute“ unter der Woche in einer Zeile: „Im Ziel: morgens 5 von 7, abends 5 von 5“, vor jeder Tageszeit ihr Zeichen. Lange Sprachen werden kleiner statt zweizeilig.
struct WeekLine: View {
    let readings: [ReadingValue]
    let target: TargetRange?

    var body: some View {
        let parts = Self.parts(readings)
        let lead = Text(verbatim: target == nil ? "" : T("week.inTarget") + " ")
        parts.reduce(lead) { line, part in
            let gap: String = part == parts.first ? "" : "   "
            let start: Text = line + Text(verbatim: gap) + mark(part)
            return start + words(part)
        }
        .font(Praxis.text(17, relativeTo: .footnote)).foregroundColor(Praxis.ink)
        .lineLimit(1).minimumScaleFactor(0.65)
        .accessibilityLabel(parts.map { WeekSentences.text(readings, $0, target: target) ?? $0.title }.joined(separator: ", "))
    }

    /// Der Name leise, die Zählung kräftig: Sie ist die Aussage.
    private func words(_ part: Daypart) -> Text {
        let name: Text = Text(verbatim: "\u{00A0}" + Self.name(part, target: target))
        guard let target else { return name }
        let count: Text = Text(verbatim: Self.count(readings, part, target: target)).font(Praxis.text(17, .semibold, relativeTo: .footnote))
        return name + Text(verbatim: " ") + count
    }

    private func mark(_ part: Daypart) -> Text {
        Text(Image(systemName: "circle.fill")).font(Praxis.text(11, relativeTo: .footnote)).foregroundColor(part.color)
    }

    /// Morgens und abends, dazu tagsüber und nachts, wenn dann gemessen wurde.
    static func parts(_ readings: [ReadingValue]) -> [Daypart] {
        [Daypart.morning, .evening, .daytime, .night].filter { part in readings.contains { $0.daypart == part } }
    }

    /// „morgens 5 von 7“, gezählt wie im Bericht. Ohne Ziel nur der Name.
    static func text(_ readings: [ReadingValue], _ part: Daypart, target: TargetRange?) -> String {
        guard let target else { return name(part, target: nil) }
        return name(part, target: target) + " " + count(readings, part, target: target)
    }

    private static func name(_ part: Daypart, target: TargetRange?) -> String {
        target == nil ? part.title : part.title.lowercased(with: LanguageChoice.locale)
    }

    private static func count(_ readings: [ReadingValue], _ part: Daypart, target: TargetRange) -> String {
        let found = Insights.daysInTarget(readings, part, target: target)
        return T("week.hits", found.hits, found.days)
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
                    DotMark(color: line.color)
                    Text(line.text).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
            }
        }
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

/// Die Woche in größter Schrift: je Tag eine Zeile mit seinen Werten, neuester Tag zuerst. Das Diagramm wäre dort nicht zu
/// lesen. Tage, die noch kommen, fehlen.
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
    /// Punkt und Abstand vor der Zahl.
    private static let lead: CGFloat = 21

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
        // Eine Regel wie im Verlauf: Der Punkt einer Tageszeit, die nicht im Ziel ist, ist Himbeere.
        let isOver = target.map { mean != nil && !Insights.isInTarget(day.readings.filter { $0.daypart == part }, target: $0) } ?? false
        let spoken = mean.map { Spoken.mean($0, target: target) } ?? missing
        return HStack(spacing: 9) {
            if let mean {
                Circle().fill(isOver ? Praxis.over : part.color).frame(width: 12, height: 12)
                value(mean)
            } else {
                Circle().fill(part.color.opacity(isOpen ? GhostBar.faint : 0)).frame(width: 12, height: 12)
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
