import SwiftUI
import UIKit

// Die Bauchlinie als Zeitleiste (`LookVariant.bold`): Auswahl der Woche, Zeitfenster und Anordnung ohne Oberfläche, in den Tests geprüft.

/// Welche Woche der Griff zeigt: heute, eine gewählte oder die unter dem Finger.
struct WochenWahl: Equatable {
    /// So weit reicht die Zeitleiste.
    static let weeks: ClosedRange<Int> = WeekInfo.first...40

    let todayWeek: Int
    let todayDay: Int
    private(set) var picked: Int?
    /// Woche unter dem Finger, stufenlos.
    private(set) var dragged: Double?

    init(todayWeek: Int, todayDay: Int, picked: Int? = nil) {
        self.todayWeek = todayWeek
        self.todayDay = todayDay
        if let picked { pick(picked) }
    }

    static func clamped(_ week: Int) -> Int { min(max(week, weeks.lowerBound), weeks.upperBound) }

    /// Vollendete Wochen.
    var shown: Int {
        if let dragged { return Self.clamped(Int(dragged + 0.0001)) }
        return picked ?? todayWeek
    }

    var isToday: Bool { shown == todayWeek }

    /// Wo der Griff steht, bevor gezogen wird. Heute zählt der Tag mit, damit beim Anfassen nichts springt.
    private var resting: Double {
        if let picked { return Double(picked) }
        return Double(todayWeek) + Double(todayDay) / 7
    }

    var girth: CGFloat { Growing.share(week: dragged ?? resting) }

    mutating func drag(by weeks: Double) {
        let from: Double = min(max(resting, Double(Self.weeks.lowerBound)), Double(Self.weeks.upperBound))
        dragged = min(max(from + weeks, Double(Self.weeks.lowerBound)), Double(Self.weeks.upperBound))
    }

    /// Finger weg oder vom Rollen unterbrochen: Die Woche bleibt stehen.
    mutating func release() {
        guard dragged != nil else { return }
        let week: Int = shown
        dragged = nil
        pick(week)
    }

    mutating func pick(_ week: Int) {
        let target: Int = Self.clamped(week)
        picked = target == todayWeek ? nil : target
    }

    mutating func step(_ step: Int) { pick(shown + step) }

    func canStep(_ step: Int) -> Bool { Self.weeks.contains(shown + step) }

    mutating func backToToday() {
        picked = nil
        dragged = nil
    }

    /// Senkrecht heißt rollen, nicht ziehen.
    static func isSideways(_ way: CGSize) -> Bool { abs(way.width) > abs(way.height) }
}

/// Zeitfenster der Vorsorge als Farbbänder: höchstens zwei, die nächsten ab der gezeigten Woche. Was abgehakt ist, fehlt.
enum Zeitfenster {
    static func open(_ doneRaw: String) -> [CareStep] {
        let done: Set<String> = CareStep.done(doneRaw)
        return CareStep.all.filter { $0.isVisit && !done.contains($0.id) }
    }

    static func next(from week: Int, doneRaw: String) -> [CareStep] {
        Array(open(doneRaw).filter { $0.weeks.upperBound >= week }.prefix(2))
    }

    /// Anteil der Bauchlinie am Anfang und am Ende des Fensters („24+0 bis 27+6“ reicht bis zur Linie der Woche 28).
    static func girths(_ step: CareStep) -> (from: CGFloat, to: CGFloat) {
        (Growing.share(week: Double(step.weeks.lowerBound)), Growing.share(week: Double(step.weeks.upperBound + 1)))
    }
}

/// Maße von Texten, damit nichts an die Kurve stößt und kein Wort mitten im Wort umbricht.
enum TextMass {
    static func scaled(_ size: CGFloat, _ style: UIFont.TextStyle = .body) -> CGFloat {
        UIFontMetrics(forTextStyle: style).scaledValue(for: size)
    }

    static func width(_ text: String, _ size: CGFloat, _ weight: UIFont.Weight = .semibold) -> CGFloat {
        let font = UIFont.systemFont(ofSize: size, weight: weight)
        return ceil((text as NSString).size(withAttributes: [.font: font]).width)
    }

    static func height(_ text: String, _ size: CGFloat, _ weight: UIFont.Weight = .semibold, width: CGFloat) -> CGFloat {
        let font = UIFont.systemFont(ofSize: size, weight: weight)
        let room = CGSize(width: max(width, 1), height: .greatestFiniteMagnitude)
        let box: CGRect = (text as NSString).boundingRect(with: room, options: [.usesLineFragmentOrigin, .usesFontLeading], attributes: [.font: font], context: nil)
        return ceil(box.height)
    }

    /// Größte Schrift, in der jedes Wort in die Breite und der ganze Text in die Höhe passt; sonst die kleinste.
    static func fit(_ text: String, from largest: CGFloat, to smallest: CGFloat, weight: UIFont.Weight = .semibold, width: CGFloat, height: CGFloat) -> (size: CGFloat, fits: Bool) {
        let words: [String] = text.split(whereSeparator: { $0 == " " || $0 == "\n" }).map(String.init)
        var size: CGFloat = largest
        while size >= smallest {
            let longest: CGFloat = words.map { TextMass.width($0, size, weight) }.max() ?? 0
            if longest <= width, TextMass.height(text, size, weight, width: width) <= height { return (size, true) }
            size -= 0.5
        }
        return (smallest, false)
    }
}

/// Wo auf dem Bild was liegt. Alle Linien haben dieselbe Brust; die Anordnung hängt nicht von der gezogenen Woche ab, damit nichts springt.
struct BauchzeitPlan: Equatable {
    /// Halber Griff.
    static let grip: CGFloat = 22
    static let neck: CGFloat = 42
    private static let smallestUnit: CGFloat = 2.5
    private static let largestUnit: CGFloat = 4.9
    /// So hoch ist die Rundung, mit der die Fläche unten ausläuft.
    private static let ending: CGFloat = 40

    let width: CGFloat
    let height: CGFloat
    let unit: CGFloat
    let unitX: CGFloat
    /// Höhe der Stelle 0 der Figur.
    let base: CGFloat
    /// Erklärung der Farbbänder.
    let legend: CGRect
    /// „Woche 40“ an der äußersten Linie.
    let week40: CGRect

    /// - Parameters:
    ///   - columnX: linke Kante von Woche und Termin oben rechts, `dateBottom` deren untere.
    ///   - legend: Platz für die Farbbänder; `.zero`, wenn nichts mehr ansteht.
    init(width: CGFloat, height wanted: CGFloat, columnX: CGFloat, dateBottom: CGFloat, legend size: CGSize, week40 label: CGSize) {
        let across: CGFloat = 4.3 * width / 393
        func outer(_ q: Double) -> CGFloat { Self.neck + CGFloat(BellyLine.reach(q, girth: 1) - 13.3) * across }

        let highest: Double = stride(from: 62.0, through: 14.0, by: -0.5).first { outer($0) <= columnX - 8 } ?? 14
        let left: CGFloat = max(width - Pass.side - size.width, outer(112) + 20)
        let hasLegend: Bool = size.height > 0
        let found: Double? = stride(from: 66.0, through: 106.0, by: 0.5).first { outer($0) <= left - 12 }
        let lowest: Double = hasLegend ? (found ?? 106) : 108
        let span = CGFloat(lowest - highest)
        let top: CGFloat = dateBottom + 6
        let under: CGFloat = hasLegend ? 14 + size.height + 10 : 6 + Self.ending
        let missing: CGFloat = max(Self.smallestUnit * span - (wanted - under - top), 0)
        let tall: CGFloat = wanted + missing
        let room: CGFloat = tall - under - top
        let scale: CGFloat = min(room / span, Self.largestUnit)
        let start: CGFloat = top - CGFloat(highest) * scale + (room - span * scale) * 0.4
        let box = CGRect(x: left, y: tall - 14 - size.height, width: width - Pass.side - left, height: size.height)

        // Unter dem weitesten Punkt, wo die Linie dem Wort Platz macht; ist es dort eng, darüber.
        let labelX: CGFloat = width - 12 - label.width
        let below: Double = stride(from: 66.0, through: 106.0, by: 0.5).first { outer($0) <= labelX - 8 } ?? 106
        let above: Double = stride(from: 62.0, through: 14.0, by: -0.5).first { outer($0) <= labelX - 8 } ?? 14
        var place = CGRect(origin: CGPoint(x: labelX, y: start + CGFloat(below) * scale + 1), size: label)
        if hasLegend, place.maxY > box.minY - 6 { place.origin.y = start + CGFloat(above) * scale - label.height - 1 }

        self.width = width
        self.height = tall
        unit = scale
        unitX = across
        base = start
        legend = box
        week40 = place
    }

    func apexY(_ girth: CGFloat) -> CGFloat { base + (62 + 3 * girth) * unit }

    func line(_ girth: CGFloat, isFilled: Bool = true, contour: CGFloat? = nil) -> BellyLine {
        BellyLine(girth: girth, apexY: apexY(girth), unit: unit, unitX: unitX, neck: Self.neck, isFilled: isFilled, contour: contour)
    }

    func handle(_ girth: CGFloat) -> CGPoint { line(girth).apex }

    /// Punkte je Woche beim Ziehen.
    var perWeek: CGFloat { 44 / 36 * unitX }

    /// Ab hier läuft die Fläche unten rund aus.
    var endTop: CGFloat { height - 6 - Self.ending }
    var end: BauchEnde { BauchEnde(top: endTop, bottom: height - 6, reach: line(1).x(atY: endTop)) }

    /// Die Frucht links über dem Griff, ganz im Bauch.
    func fruit(_ girth: CGFloat) -> CGRect {
        let at: CGPoint = handle(girth)
        let size: CGFloat = min(Fruit.diameter(girth: girth, unit: unit), 32 * unit)
        let line: BellyLine = self.line(girth)
        let radius: CGFloat = size / 2
        let middle: CGFloat = at.y + 2 - radius
        var right: CGFloat = at.x - Self.grip - 6 - radius
        // Rundum mindestens 7 Punkt bis zur Linie.
        for degree in stride(from: -90.0, through: 90.0, by: 10) {
            let angle: Double = degree * Double.pi / 180
            let edge: CGFloat = line.x(atY: middle + radius * CGFloat(sin(angle)))
            right = min(right, edge - 7 - radius * CGFloat(cos(angle)))
        }
        return CGRect(x: right - radius, y: middle - radius, width: size, height: size)
    }

    /// Hier beginnt der Vergleich unter der Frucht.
    func textTop(_ girth: CGFloat) -> CGFloat { apexY(girth) + 10 }

    /// Freie Breite im Bauch ab dem linken Rand, neben dem Griff und bis zur Linie.
    func textWidth(_ girth: CGFloat, from top: CGFloat, height: CGFloat) -> CGFloat {
        let line: BellyLine = self.line(girth)
        let grip: CGPoint = line.apex
        var least: CGFloat = width
        for y in stride(from: top, through: top + height, by: 4) {
            least = min(least, line.x(atY: y) - 10)
            if abs(y - grip.y) < Self.grip + 4 { least = min(least, grip.x - Self.grip - 8) }
        }
        return min(least, line.x(atY: top + height) - 10) - Pass.side
    }

    /// Schmalste Stelle des Körpers: So breit darf der Satz zum Griff unten im Bauch sein.
    var hintWidth: CGFloat { Self.neck + 16.7 * unitX - Pass.side - 6 }

    enum Tap: Equatable { case step(Int), week(Int), belly, none }

    /// Tipp auf den Griff: eine Woche weiter oder zurück. Rechts davon: diese Woche. Im Bauch: die Seite der Woche.
    func tap(_ point: CGPoint, girth: CGFloat) -> Tap {
        let at: CGPoint = handle(girth)
        if hypot(point.x - at.x, point.y - at.y) <= Self.grip + 8 { return .step(point.x < at.x ? -1 : 1) }
        if point.x <= line(girth).x(atY: point.y) { return point.y <= height - 6 ? .belly : .none }
        for week in WochenWahl.weeks {
            let share: CGFloat = Growing.share(week: Double(week))
            guard share > girth else { continue }
            // Wo alle Linien zusammenlaufen, ist keine Woche zu treffen.
            let line: BellyLine = self.line(share)
            let edge: CGFloat = line.x(atY: point.y)
            if point.x <= edge + (week == WochenWahl.weeks.upperBound ? 10 : 0) {
                let widest: CGFloat = self.line(1).x(atY: point.y) - self.line(0).x(atY: point.y)
                return widest > 60 ? .week(week) : .none
            }
        }
        return .none
    }
}

/// Lässt die Fläche unten rund auslaufen, statt sie gerade abzuschneiden.
struct BauchEnde: Shape {
    let top: CGFloat
    let bottom: CGFloat
    /// Breite der Fläche an der Stelle `top`.
    let reach: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path(CGRect(x: rect.minX - 20, y: rect.minY, width: rect.width + 40, height: max(top - rect.minY, 0) + 0.5))
        path.move(to: CGPoint(x: rect.minX - 20, y: top))
        path.addLine(to: CGPoint(x: reach, y: top))
        let deep: CGFloat = bottom - top
        // Viertelbogen, oben senkrecht wie die Linie, unten waagerecht.
        path.addCurve(to: CGPoint(x: rect.minX, y: bottom),
                      control1: CGPoint(x: reach, y: top + deep * 0.62), control2: CGPoint(x: reach * 0.62, y: bottom))
        path.addLine(to: CGPoint(x: rect.minX - 20, y: bottom))
        path.closeSubpath()
        return path
    }
}

/// Fläche zwischen zwei Wochenlinien, nur wo sie auseinanderliegen.
struct BauchBand: Shape {
    let inner: BellyLine
    let outer: BellyLine

    func path(in rect: CGRect) -> Path {
        var right: [CGPoint] = []
        var left: [CGPoint] = []
        for y in stride(from: rect.minY, through: rect.maxY, by: 1) {
            let from: CGFloat = inner.x(atY: y)
            let to: CGFloat = outer.x(atY: y)
            guard to - from > 0.6 else { continue }
            left.append(CGPoint(x: from, y: y))
            right.append(CGPoint(x: to, y: y))
        }
        guard right.count > 2 else { return Path() }
        var path = Path()
        path.addLines(right + left.reversed())
        path.closeSubpath()
        return path
    }
}

/// Eine Wochenlinie nur dort, wo sie deutlich neben einer anderen liegt: ohne Haken an den Enden.
struct BauchBogen: Shape {
    let line: BellyLine
    let other: BellyLine
    let least: CGFloat

    func path(in rect: CGRect) -> Path {
        var points: [CGPoint] = []
        for y in stride(from: rect.minY, through: rect.maxY, by: 1) {
            let x: CGFloat = line.x(atY: y)
            if abs(x - other.x(atY: y)) > least { points.append(CGPoint(x: x, y: y)) }
        }
        guard points.count > 2 else { return Path() }
        var path = Path()
        path.addLines(points)
        return path
    }
}

/// Bauch bei frühen Wehen: ruhig, ohne Wochenlinien, darin die gemessenen Wehen. Unten schließt sich die Fläche als Bogen.
struct FruehPlan: Equatable {
    let height: CGFloat
    let line: BellyLine
    /// Hier beginnen die Zeilen im Bauch.
    let tableTop: CGFloat

    static func == (one: FruehPlan, two: FruehPlan) -> Bool {
        one.height == two.height && one.tableTop == two.tableTop && one.line.girth == two.line.girth && one.line.unit == two.line.unit
    }

    init(width: CGFloat, height wanted: CGFloat, girth own: CGFloat, columnX: CGFloat, titleBottom: CGFloat, table: CGSize) {
        // Hier trägt die Fläche die gemessenen Wehen, nicht die Woche: Auch vor Woche 34 ist sie breit genug dafür.
        let girth: CGFloat = max(own, 0.84)
        let across: CGFloat = 4.3 * width / 393
        func edge(_ q: Double) -> CGFloat { BauchzeitPlan.neck + CGFloat(BellyLine.reach(q, girth: Double(girth)) - 13.3) * across }
        let highest: Double = stride(from: 62.0, through: 14.0, by: -0.5).first { edge($0) <= columnX - 8 } ?? 14
        let top: CGFloat = titleBottom + 8
        var tall: CGFloat = max(wanted, top + 80)
        var made: BellyLine = Self.line(girth: girth, highest: highest, top: top, height: tall, across: across)
        var under: CGFloat = Self.margin(made, height: tall)
        // Wächst, bis Überschrift und letzte Zeile ganz in der Fläche liegen.
        for _ in 0..<16 {
            let first: CGFloat = tall - under - table.height
            let shape = BauchTropfen(line: made, bottom: tall)
            let least: CGFloat = min(shape.edge(atY: first), shape.edge(atY: tall - under))
            if first > top, least >= Pass.side + table.width + 8 { break }
            tall += 5
            made = Self.line(girth: girth, highest: highest, top: top, height: tall, across: across)
            under = Self.margin(made, height: tall)
        }
        height = tall
        line = made
        tableTop = tall - under - table.height
    }

    /// Je tiefer der Bogen, desto mehr Abstand: Nahe am unteren Ende ist er zu schmal für eine Zeile.
    private static func margin(_ line: BellyLine, height: CGFloat) -> CGFloat { max(14, (height - line.apexY) * 0.2) }

    private static func line(girth: CGFloat, highest: Double, top: CGFloat, height: CGFloat, across: CGFloat) -> BellyLine {
        let half: CGFloat = (height - top) * 0.5
        let span: CGFloat = 62 + 3 * girth - CGFloat(highest)
        return BellyLine(girth: girth, apexY: top + half, unit: half / max(span, 1), unitX: across, neck: BauchzeitPlan.neck)
    }
}

/// Oben die Bauchlinie bis zum weitesten Punkt, darunter ein geschlossener Bogen.
struct BauchTropfen: Shape {
    let line: BellyLine
    let bottom: CGFloat
    private static let roundness: Double = 4.6

    /// Rechter Rand der Fläche in dieser Höhe.
    func edge(atY y: CGFloat) -> CGFloat {
        guard y > line.apexY else { return line.x(atY: y) }
        let part = Double(min((y - line.apexY) / max(bottom - line.apexY, 1), 1))
        return line.apex.x * CGFloat(pow(1 - pow(part, Self.roundness), 1 / Self.roundness))
    }

    func path(in rect: CGRect) -> Path {
        var points: [CGPoint] = []
        for y in stride(from: rect.minY, to: line.apexY, by: 1) { points.append(CGPoint(x: line.x(atY: y), y: y)) }
        let wide: CGFloat = line.apex.x
        let deep: CGFloat = bottom - line.apexY
        for index in 0...90 {
            let angle: Double = Double(index) / 90 * Double.pi / 2
            let x: Double = pow(max(cos(angle), 0), 2 / Self.roundness)
            let y: Double = pow(max(sin(angle), 0), 2 / Self.roundness)
            points.append(CGPoint(x: wide * CGFloat(x), y: line.apexY + deep * CGFloat(y)))
        }
        points.append(CGPoint(x: rect.minX - 9, y: bottom))
        points.append(CGPoint(x: rect.minX - 9, y: rect.minY))
        var path = Path()
        path.addLines(points)
        path.closeSubpath()
        return path
    }
}

/// Der vorhandene Hinweis `ctr.early` in zwei Teilen: was zu tun ist (groß) und warum. Kein Wort kommt dazu oder fällt weg.
enum FruehHinweis {
    static func split(_ text: String) -> (reason: String, action: String) {
        guard let mark = text.range(of: ": ", options: .backwards) else { return ("", text) }
        let reason: String = text[..<mark.lowerBound].trimmingCharacters(in: .whitespaces)
        let action = String(text[mark.upperBound...])
        return (reason + ".", action.prefix(1).uppercased() + action.dropFirst())
    }

    /// Dieselbe Regel wie im Wehen-Timer.
    static func applies(_ all: [Contraction], week: Int?, now: Date) -> Bool {
        ContractionMath.advice(all, week: week, now: now) == .early
    }
}
