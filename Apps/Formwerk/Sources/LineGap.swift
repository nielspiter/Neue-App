import CoreGraphics
import Foundation
import PhotoCore

/// Der Spalt: die Fläche zwischen der ersten und der neuesten Körperlinie. Breiter ist blau, schmaler schraffiert. Gerechnet wird nur dort, wo gemessen
/// wurde: außen an der Schulter und an der Seite des Rumpfs. Anders gehaltene Unterarme oder Hände zählen nie als Veränderung.
/// Alle Punkte in Körper-Maßen (`BodyOutline.inBody`): 0 = Körpermitte bzw. Scheitel, 1 = Fußsohle.
enum LineGap {
    enum Direction: Int { case narrower = -1, same = 0, wider = 1 }

    /// Welche Stelle sich messbar verändert hat und in welche Richtung.
    struct Sides: Equatable {
        var shoulders = Direction.same
        var waist = Direction.same

        init(shoulders: Direction = .same, waist: Direction = .same) {
            self.shoulders = shoulders
            self.waist = waist
        }

        /// Unter der Schwelle, ohne Bestätigung oder bei ungleichen Aufnahmen bleibt alles `.same`, also ohne Blau.
        init(_ comparison: OutlineComparison) {
            func direction(_ change: OutlineComparison.Change?) -> Direction {
                guard let change, !change.isSame else { return .same }
                return change.percent > 0 ? .wider : .narrower
            }
            shoulders = direction(comparison.shoulders)
            waist = direction(comparison.waist)
        }

        var isEmpty: Bool { shoulders == .same && waist == .same }

        /// Nur die Stellen, die sich in diese Richtung verändert haben. Breiter und schmaler haben je ein eigenes Zeichen.
        func only(_ direction: Direction) -> Sides {
            Sides(shoulders: shoulders == direction ? direction : .same, waist: waist == direction ? direction : .same)
        }
    }

    enum Part {
        case shoulders, waist

        /// Höhe am Körper, in der die Kante verfolgt wird.
        var rows: ClosedRange<Double> { self == .shoulders ? 0.16...0.34 : 0.26...0.52 }
    }

    /// Abstand zweier Zeilen in Körperhöhen.
    static let step = 0.005
    /// So weit liegen zwei Aufnahmen desselben Körpers nie auseinander: Dann wurde der Arm statt des Rumpfs getroffen.
    private static let implausible: CGFloat = 0.03

    /// Kante an einer Körperseite von oben nach unten: außen an der Schulter, innen am Rumpf.
    static func edge(_ points: [CGPoint], part: Part, right: Bool, rows: ClosedRange<Double>? = nil) -> [CGPoint?] {
        let range = rows ?? part.rows
        let count = Int(((range.upperBound - range.lowerBound) / step).rounded()) + 1
        return crossings(points, from: range.lowerBound, count: count).enumerated().map { index, found in
            let side = found.filter { right ? $0 > 0 : $0 < 0 }.map(abs)
            guard let distance = part == .shoulders ? side.max() : side.min() else { return nil }
            return CGPoint(x: right ? distance : -distance, y: CGFloat(range.lowerBound + Double(index) * step))
        }
    }

    /// Kante auf einer einzelnen Höhe.
    static func edge(_ points: [CGPoint], part: Part, right: Bool, at height: Double) -> CGPoint? {
        edge(points, part: part, right: right, rows: height...height).first ?? nil
    }

    /// Alle Schnittpunkte der geschlossenen Linie mit `count` waagerechten Zeilen, je Zeile ungeordnet.
    static func crossings(_ points: [CGPoint], from first: Double, count: Int) -> [[CGFloat]] {
        var result = [[CGFloat]](repeating: [], count: max(count, 0))
        guard points.count > 2 else { return result }
        for index in points.indices {
            let a = points[index], b = points[(index + 1) % points.count]
            guard a.y != b.y else { continue }
            let low = min(a.y, b.y), high = max(a.y, b.y)
            var row = max(0, Int(((Double(low) - first) / step).rounded(.down)))
            while row < count {
                let y = CGFloat(first + Double(row) * step)
                if y >= high { break }
                if y >= low { result[row].append(a.x + (b.x - a.x) * (y - a.y) / (b.y - a.y)) }
                row += 1
            }
        }
        return result
    }

    /// Flächen zwischen alter und neuer Kante. Zeilen, die gegen die gemessene Richtung laufen, bleiben leer.
    static func pieces(from old: [CGPoint], to new: [CGPoint], sides: Sides) -> [[CGPoint]] {
        guard old.count > 2, new.count > 2 else { return [] }
        var result: [[CGPoint]] = []
        for (part, direction) in [(Part.shoulders, sides.shoulders), (Part.waist, sides.waist)] where direction != .same {
            for right in [false, true] {
                let before = edge(old, part: part, right: right), after = edge(new, part: part, right: right)
                // Der Rumpf beginnt unter der Achsel. Bei weiten Ärmeln liegt sie tiefer, darüber träfe man den Arm.
                let first = part == .waist ? max(trunkStart(before), trunkStart(after)) : 0
                let piece = between(Array(before.dropFirst(first)), Array(after.dropFirst(first)), direction: direction)
                if piece.count > 5 { result.append(piece) }
            }
        }
        return result
    }

    /// Wo die neueste Linie an den Schultern merklich weiter außen liegt, als Stücke genau auf ihr (höchstens eins je Seite). Eine kräftige Linie dort
    /// zeigt auch einen Zuwachs, dessen Fläche schmaler ist als der Umriss, und macht ihn nicht größer.
    static func widerEdges(from old: [CGPoint], to new: [CGPoint]) -> [[CGPoint]] {
        guard old.count > 2, new.count > 2 else { return [] }
        var result: [[CGPoint]] = []
        for right in [false, true] {
            let before = edge(old, part: .shoulders, right: right), after = edge(new, part: .shoulders, right: right)
            let gaps: [CGFloat] = zip(before, after).map { a, b in
                guard let a, let b else { return 0 }
                let gap: CGFloat = abs(b.x) - abs(a.x)
                return gap > 0 && gap < implausible ? gap : 0
            }
            let least: CGFloat = 0.3 * (gaps.max() ?? 0)
            guard least > 0 else { continue }
            var run: [CGPoint] = [], longest: [CGPoint] = []
            for (gap, point) in zip(gaps, after) {
                if gap > least, let point { run.append(point) } else { run = [] }
                if run.count > longest.count { longest = run }
            }
            if longest.count > 5 { result.append(longest) }
        }
        return result
    }

    /// Erste Zeile, ab der die Kante ohne Sprung nach unten läuft. Der Sprung ist die Achsel: Darüber liegt nur noch die Außenseite des Arms.
    private static func trunkStart(_ edge: [CGPoint?]) -> Int {
        for index in edge.indices.reversed() where index > 0 {
            guard let here = edge[index], let above = edge[index - 1] else { return index }
            if abs(here.x - above.x) > 0.02 { return index }
        }
        return 0
    }

    private static func between(_ old: [CGPoint?], _ new: [CGPoint?], direction: Direction) -> [CGPoint] {
        var before: [CGPoint] = [], after: [CGPoint] = []
        let last = min(old.count, new.count) - 1
        for index in 0..<max(last + 1, 0) {
            guard let a = old[index], let b = new[index] else { continue }
            let change = abs(b.x) - abs(a.x)
            let fits = change * CGFloat(direction.rawValue) > 0 && abs(change) < implausible
            // An beiden Enden läuft die Fläche aus, statt quer abgeschnitten zu sein.
            let ease = min(1, CGFloat(min(index, last - index)) / 6)
            before.append(a)
            after.append(CGPoint(x: fits ? a.x + (b.x - a.x) * ease : a.x, y: a.y))
        }
        return before + after.reversed()
    }
}

extension OutlineComparison.Change {
    /// „breiter“ oder „schmaler“; leer bei „gleich“. Je Stelle ein eigener Text, weil sich viele Sprachen nach dem Wort richten.
    func word(_ part: LineGap.Part) -> String {
        guard !isSame else { return "" }
        switch part {
        case .shoulders: return percent > 0 ? T("change.shoulders.wider") : T("change.shoulders.narrower")
        case .waist: return percent > 0 ? T("change.waist.wider") : T("change.waist.narrower")
        }
    }
}

extension OutlineComparison.Change {
    /// „3 % schmaler“ oder „gleich“.
    func phrase(_ part: LineGap.Part) -> String { isSame ? amount : amount + " " + word(part) }
}

extension OutlineComparison.Change {
    /// „Die Schultern sind breiter.“ für Beispiele: ohne „deine“, denn gemessen wurde nicht der Nutzer. `numbered` nennt die Zahl im Satz.
    func exampleSentence(numbered: Bool = false) -> String {
        if !isSame, percent > 0 { return numbered ? T("example.shoulders.wider.by", percent) : T("example.shoulders.wider") }
        let state: String = isSame ? T("measure.same") : word(.shoulders)
        return T("measure.shoulders") + " " + state + "."
    }
}

/// Eine Körperlinie und der Abstand zu ihrem Startbild. Überall in der App dieselbe Rechnung.
struct LineStory {
    let newest: [CGPoint]
    /// Leer, wenn es nur ein Foto gibt oder die Aufnahmen nicht zusammenpassen.
    let first: [CGPoint]
    let since: Date?
    /// `nil`, solange es nichts zu vergleichen gibt.
    let comparison: OutlineComparison?
    let sides: LineGap.Sides

    /// - Parameter comparison: Ergebnis aus `PhotoSeries`; ein einzelnes Paar belegt noch keine Veränderung.
    init(newest: BodyOutline, first: (date: Date, outline: BodyOutline?)? = nil, comparison: OutlineComparison? = nil) {
        self.newest = newest.points.map(newest.inBody)
        since = first?.date
        self.comparison = comparison
        sides = comparison.map(LineGap.Sides.init) ?? LineGap.Sides()
        if let old = first?.outline, comparison?.isComparable == true {
            self.first = old.points.map(old.inBody)
        } else {
            self.first = []
        }
    }

    /// Linie eines Fotos gegen sein Startbild. Passt keines, steht der Grund im Vergleich. `nil` ohne brauchbare Linie.
    init?(_ series: PhotoSeries, at index: Int) {
        guard series.photos.indices.contains(index), let outline = series.photos[index].outline else { return nil }
        // Ohne passendes Startbild gegen das letzte brauchbare: So nennt die App einen Grund, an dem man etwas ändern kann.
        let start = series.reference(for: index) ?? series.photos[..<index].lastIndex { $0.isUsable }
        guard let start else {
            self.init(newest: outline)
            return
        }
        self.init(newest: outline, first: (date: series.photos[start].date, outline: series.photos[start].outline),
                  comparison: series.comparison(from: start, to: index))
    }

    /// Die neueste brauchbare Linie.
    init?(_ series: PhotoSeries) {
        guard let last = series.photos.lastIndex(where: { !$0.isCutOff }) else { return nil }
        self.init(series, at: last)
    }

    private init(newest: [CGPoint]) {
        self.newest = newest
        first = []
        since = nil
        comparison = nil
        sides = LineGap.Sides()
    }

    /// Nur die Linie, ohne Vergleich: wenn Formwerk zum Schutz nichts bewertet (`Care`).
    var lineOnly: LineStory { LineStory(newest: newest) }

    var showsGap: Bool { !sides.isEmpty }
}

/// Zeitachse im Verlauf: Jedes Foto steht maßstäblich auf seinem Datum, dazu ausgelassene Termine und der nächste geplante.
struct HistoryAxis {
    enum Kind: Equatable {
        /// Nummer des Eintrags in der übergebenen Liste.
        case entry(Int)
        case missed, planned
    }

    struct Stop: Identifiable {
        let date: Date
        let kind: Kind
        var x: CGFloat = 0
        /// Bei dichten Terminen steht nur an einem Teil ein Datum; die Punkte bleiben alle.
        var isLabelled = false
        var id: String { "\(kind)\(date.timeIntervalSince1970)" }
    }

    static let perDay: CGFloat = 4.86
    static let lead: CGFloat = 74
    static let trail: CGFloat = 47
    static let labelGap: CGFloat = 67

    let stops: [Stop]
    let width: CGFloat

    /// - Parameters:
    ///   - entries: Daten der Einträge, ältester zuerst.
    ///   - checkIns: Daten aller Fotos (für ausgelassene Termine). Leer = nur die Einträge zeigen.
    init(entries: [Date], checkIns: [Date] = [], plan: BodyPlan? = nil, now: Date = .now, calendar: Calendar = TextLanguage.calendar) {
        var all = entries.enumerated().map { Stop(date: $1, kind: .entry($0)) }
        if let plan, let last = checkIns.max(), let first = checkIns.min() {
            for (date, done) in zip(plan.checkInDates, plan.doneDates(checkIns: checkIns, calendar: calendar)) where !done && date > first && date < last {
                all.append(Stop(date: date, kind: .missed))
            }
            let next = plan.nextCheckIn(after: last)
            if next > now { all.append(Stop(date: next, kind: .planned)) }
        }
        all.sort { $0.date < $1.date }
        guard let start = all.first?.date, let end = all.last?.date else {
            stops = []
            width = 0
            return
        }
        func days(_ date: Date) -> CGFloat {
            CGFloat(calendar.dateComponents([.day], from: calendar.startOfDay(for: start), to: calendar.startOfDay(for: date)).day ?? 0)
        }
        // Eingelesene Fotos können Jahre zurückliegen: Dann wird der Maßstab kleiner, statt endlos zu rollen.
        let scale = min(Self.perDay, 3000 / max(days(end), 1))
        for index in all.indices { all[index].x = Self.lead + days(all[index].date) * scale }
        // Beschriftet wird vom neuesten Foto rückwärts, danach die Termine ohne Foto, wo noch Platz ist.
        var taken: [CGFloat] = []
        func label(_ index: Int) {
            guard taken.allSatisfy({ abs($0 - all[index].x) >= Self.labelGap }) else { return }
            all[index].isLabelled = true
            taken.append(all[index].x)
        }
        for index in all.indices.reversed() where all[index].kind != .missed && all[index].kind != .planned { label(index) }
        for index in all.indices where all[index].kind == .planned { label(index) }
        for index in all.indices where all[index].kind == .missed { label(index) }
        stops = all
        width = (all.last?.x ?? 0) + Self.trail
    }
}
