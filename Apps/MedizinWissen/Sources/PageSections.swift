import CoreGraphics
import Foundation

/// Ein Abschnitt der Skriptseite von seiner Überschrift bis zu seiner letzten Zeile, in Anteilen des Fotos.
struct PageSection: Equatable, Sendable {
    var top: CGFloat
    var bottom: CGFloat
    /// Linke Kante der ersten Zeile: Unter ihr darf eine Aufzählung eingerückt sein.
    var left: CGFloat

    func contains(_ line: CGRect) -> Bool { line.midY >= top && line.midY <= bottom }
}

extension SourceFinder {
    /// Abschnitte einer Seite. Ein neuer beginnt, wo der Abstand zur vorigen Zeile deutlich größer ist als sonst auf dieser Seite. Steht eine
    /// Zeile allein über einem Abschnitt, ist sie seine Überschrift. Ohne erkennbare Lücken bleibt die Seite ein einziger Abschnitt.
    static func sections(_ lines: [Line]) -> [PageSection] {
        let rows = self.rows(lines)
        guard rows.count >= 3 else { return [] }
        let steps: [CGFloat] = zip(rows, rows.dropFirst()).map { $1.midY - $0.midY }
        let usual = steps.sorted()[steps.count / 2]
        guard usual > 0 else { return [] }
        var groups: [[CGRect]] = [[rows[0]]]
        for (index, step) in steps.enumerated() {
            let row = rows[index + 1]
            if step > usual * 1.5 { groups.append([row]) } else { groups[groups.count - 1].append(row) }
        }
        var sections: [PageSection] = []
        for (index, group) in groups.enumerated() {
            guard let first = group.first, let last = group.last else { continue }
            var head = first
            if index > 0, groups[index - 1].count == 1, let above = groups[index - 1].first, first.midY - above.midY <= usual * 3 { head = above }
            sections.append(PageSection(top: head.minY, bottom: last.maxY, left: min(head.minX, first.minX)))
        }
        return sections
    }

    /// Zeilen von oben nach unten. Was nebeneinander steht (Randnotiz, zweite Hälfte), zählt als eine Zeile, die breiteste gibt ihre Lage.
    static func rows(_ lines: [Line]) -> [CGRect] {
        var rows: [CGRect] = []
        for box in lines.map(\.box).filter({ $0.height > 0 }).sorted(by: { $0.midY < $1.midY }) {
            guard let last = rows.last else { rows.append(box); continue }
            let shared = min(last.maxY, box.maxY) - max(last.minY, box.minY)
            if shared > min(last.height, box.height) * 0.5 {
                if box.width > last.width { rows[rows.count - 1] = box }
            } else {
                rows.append(box)
            }
        }
        return rows
    }
}

/// Erkannte Zeilen einer gespeicherten Seite, je Start der App höchstens einmal gelesen. Läuft nur auf dem iPhone.
enum PageLines {
    private final class Box {
        let lines: [SourceFinder.Line]
        init(_ lines: [SourceFinder.Line]) { self.lines = lines }
    }

    private static let cache: NSCache<NSString, Box> = {
        let cache = NSCache<NSString, Box>()
        cache.countLimit = 8
        return cache
    }()

    /// Auf dem Hauptstrang, weil das Foto aus der Datenbank kommt; gelesen wird im Hintergrund. Die Beispielseiten kennen ihre Zeilen.
    @MainActor
    static func of(_ page: PageRef) async -> [SourceFinder.Line] {
        if let box = cache.object(forKey: page.key as NSString) { return box.lines }
        guard let data = page.load() else { return [] }
        let lines = await Task.detached(priority: .userInitiated) { () -> [SourceFinder.Line] in
            SampleDeck.lines(of: data) ?? SourceFinder.lines(in: data)
        }.value
        if !lines.isEmpty { cache.setObject(Box(lines), forKey: page.key as NSString) }
        return lines
    }
}

/// Wo die Abschnitte einer Seite beginnen und enden: nur Zahlen, auf dem iPhone gemerkt, damit die Startseite sofort richtig steht.
enum PageSections {
    static let savedKey = "page.sections"
    /// Mehr Seiten merkt sich die App nicht, dann beginnt sie von vorn.
    static let most = 60

    static func saved(_ key: String, defaults: UserDefaults = .standard) -> [PageSection]? {
        guard let all = defaults.dictionary(forKey: savedKey), let numbers = all[key] as? [Double], numbers.count % 3 == 0 else { return nil }
        return stride(from: 0, to: numbers.count, by: 3).map { i in
            PageSection(top: CGFloat(numbers[i]), bottom: CGFloat(numbers[i + 1]), left: CGFloat(numbers[i + 2]))
        }
    }

    static func save(_ sections: [PageSection], for key: String, defaults: UserDefaults = .standard) {
        var all = defaults.dictionary(forKey: savedKey) ?? [:]
        if all.count >= most, all[key] == nil { all = [:] }
        all[key] = sections.flatMap { [Double($0.top), Double($0.bottom), Double($0.left)] }
        defaults.set(all, forKey: savedKey)
    }

    /// Gemerkte Abschnitte, sonst neu gelesen. Eine Seite ohne erkannte Zeilen wird beim nächsten Start noch einmal versucht.
    @MainActor
    static func find(_ page: PageRef) async -> [PageSection] {
        if let known = saved(page.key) { return known }
        let lines = await PageLines.of(page)
        guard !lines.isEmpty else { return [] }
        let sections = SourceFinder.sections(lines)
        save(sections, for: page.key)
        return sections
    }
}

/// Alle Zeilen einer Seite von oben nach unten und welche davon Überschriften sind. Damit zeigt der große Ausschnitt genau einen
/// Abschnitt und endet immer zwischen zwei Zeilen. Nur Zahlen, auf dem iPhone gemerkt.
struct PageRows: Equatable, Sendable {
    var boxes: [CGRect]
    /// Plätze der Überschriften in `boxes`.
    var heads: [Int]

    init(boxes: [CGRect], heads: [Int]) {
        self.boxes = boxes
        self.heads = heads
    }

    /// `nil` bei zu wenigen Zeilen: Dann gilt der kleine Ausschnitt.
    init?(_ lines: [SourceFinder.Line]) {
        let boxes = SourceFinder.rows(lines)
        guard boxes.count >= 3 else { return nil }
        let tops = SourceFinder.sections(lines).map(\.top)
        // Randnotizen neben einer Zeile zählen zu ihrer Breite, sonst schnitte ein vergrößerter Abschnitt sie ab.
        let wide: [CGRect] = boxes.map { row in
            let beside = lines.map(\.box).filter { box in
                let shared: CGFloat = min(row.maxY, box.maxY) - max(row.minY, box.minY)
                return shared > min(row.height, box.height) * 0.5
            }
            let left: CGFloat = beside.map(\.minX).min() ?? row.minX
            let right: CGFloat = beside.map(\.maxX).max() ?? row.maxX
            return CGRect(x: left, y: row.minY, width: right - left, height: row.height)
        }
        self.init(boxes: wide, heads: boxes.indices.filter { i in tops.contains { abs($0 - boxes[i].minY) < 0.0005 } })
    }

    /// Zeilen des Abschnitts, in dem `line` steht, von der Überschrift bis zur letzten Zeile. Ein Abschnitt aus ein oder zwei Zeilen
    /// bekommt Nachbarzeilen dazu, damit man sieht, wo auf der Seite man ist.
    func block(around line: CGRect) -> ClosedRange<Int> {
        guard boxes.count > 1 else { return 0...0 }
        let asked = span(line)
        var first = heads.last { $0 <= asked.lowerBound } ?? 0
        var last = (heads.first { $0 > asked.upperBound } ?? boxes.count) - 1
        if last - first < 2 { first = max(0, last - 2) }
        if last - first < 2 {
            last = min(boxes.count - 1, first + 2)
            if last > asked.upperBound, heads.contains(last) { last -= 1 }
        }
        return first...last
    }

    /// Ober- und Unterkante des Ausschnitts um `line`, höchstens `limit` hoch (alles in Anteilen des Fotos): nur der eigene Abschnitt, keine
    /// Zeile aus dem nächsten. Ist er zu lang, beginnt der Ausschnitt mit der Überschrift, solange die Zeile dann noch hineinpasst.
    /// `isWhole`: Der Abschnitt ist ganz zu sehen.
    func edges(around line: CGRect, limit: CGFloat) -> (top: CGFloat, bottom: CGFloat, isWhole: Bool) {
        guard !boxes.isEmpty else { return (line.minY, line.maxY, false) }
        func height(_ a: Int, _ b: Int) -> CGFloat { bottomEdge(b) - topEdge(a) }

        let block = self.block(around: line)
        let asked = span(line)
        var start = block.lowerBound
        var end = block.upperBound
        let isWhole = height(start, end) <= limit
        if !isWhole {
            end = asked.upperBound
            if height(start, end) > limit {
                start = asked.lowerBound
                while start > block.lowerBound, height(start - 1, end) <= limit * 0.6 { start -= 1 }
            }
            while end < block.upperBound, height(start, end + 1) <= limit { end += 1 }
            while start > block.lowerBound, height(start - 1, end) <= limit { start -= 1 }
            if end > asked.upperBound, heads.contains(end) { end -= 1 }
        }
        return (min(topEdge(start), line.minY), max(bottomEdge(end), line.maxY), isWhole)
    }

    /// Plätze der Zeilen, über die `line` reicht.
    private func span(_ line: CGRect) -> ClosedRange<Int> {
        let inside = boxes.indices.filter { boxes[$0].midY >= line.minY && boxes[$0].midY <= line.maxY }
        if let first = inside.first, let last = inside.last { return first...last }
        let nearest = boxes.indices.min { abs(boxes[$0].midY - line.midY) < abs(boxes[$1].midY - line.midY) } ?? 0
        return nearest...nearest
    }

    /// Vor einer Überschrift ist Platz: Dort bleibt eine Zeile Papier frei, in der die Kante auslaufen kann.
    private func topEdge(_ i: Int) -> CGFloat {
        let box = boxes[i]
        let isHead = heads.contains(i)
        guard i > 0 else { return max(0, box.minY - box.height * (isHead ? 0.7 : 0.35)) }
        let middle = (boxes[i - 1].maxY + box.minY) / 2
        guard isHead else { return max(box.minY - box.height * 0.35, middle) }
        return max(box.minY - box.height, min(middle, boxes[i - 1].maxY + box.height * 0.4))
    }

    private func bottomEdge(_ i: Int) -> CGFloat {
        let box = boxes[i]
        guard i + 1 < boxes.count else { return min(1, box.maxY + box.height * 0.7) }
        let middle = (box.maxY + boxes[i + 1].minY) / 2
        guard heads.contains(i + 1) else { return min(box.maxY + box.height * 0.35, middle) }
        return min(box.maxY + box.height, max(middle, boxes[i + 1].minY - box.height * 0.4))
    }
}

extension PageRows {
    static let savedKey = "page.rows"
    static let most = 60

    /// Anzahl der Überschriften, ihre Plätze, dann vier Zahlen je Zeile.
    var numbers: [Double] {
        [Double(heads.count)] + heads.map(Double.init) + boxes.flatMap { [Double($0.minX), Double($0.minY), Double($0.width), Double($0.height)] }
    }

    init?(numbers: [Double]) {
        guard let first = numbers.first, first >= 0, first < Double(numbers.count) else { return nil }
        let count = Int(first)
        let rest = Array(numbers.dropFirst(1 + count))
        guard rest.count >= 12, rest.count % 4 == 0 else { return nil }
        let boxes = stride(from: 0, to: rest.count, by: 4).map { CGRect(x: rest[$0], y: rest[$0 + 1], width: rest[$0 + 2], height: rest[$0 + 3]) }
        self.init(boxes: boxes, heads: numbers[1..<(1 + count)].map { Int($0) })
    }

    static func saved(_ key: String, defaults: UserDefaults = .standard) -> PageRows? {
        (defaults.dictionary(forKey: savedKey)?[key] as? [Double]).flatMap { PageRows(numbers: $0) }
    }

    static func save(_ rows: PageRows, for key: String, defaults: UserDefaults = .standard) {
        var all = defaults.dictionary(forKey: savedKey) ?? [:]
        if all.count >= most, all[key] == nil { all = [:] }
        all[key] = rows.numbers
        defaults.set(all, forKey: savedKey)
    }

    /// Schon gelesene Seiten dieses Starts: Beim Abziehen eines Streifens wird sehr oft gefragt.
    @MainActor private static var memory: [String: PageRows] = [:]

    @MainActor
    static func known(_ key: String) -> PageRows? {
        if let rows = memory[key] { return rows }
        guard let rows = saved(key) else { return nil }
        memory[key] = rows
        return rows
    }

    @MainActor
    static func find(_ page: PageRef) async -> PageRows? {
        if let rows = known(page.key) { return rows }
        let lines = await PageLines.of(page)
        guard let rows = PageRows(lines) else { return nil }
        memory[page.key] = rows
        save(rows, for: page.key)
        return rows
    }
}

/// Skriptstelle nach einer falschen Antwort: was außer der Stelle selbst die richtige Antwort verriete, und der Abschnitt, in dem sie steht.
struct ScriptHint: Equatable {
    let cardID: UUID
    let traces: [CGRect]
    let section: PageSection?

    init(cardID: UUID, traces: [CGRect], section: PageSection?) {
        self.cardID = cardID
        self.traces = traces
        self.section = section
    }

    /// `nil` ohne Stelle auf dem Foto oder ohne erkannte Zeilen: Dann ließe sich nicht sagen, ob der Ausschnitt die Antwort verrät.
    init?(_ card: StudyCard, lines: [SourceFinder.Line]) {
        guard card.isQuestion, card.options.indices.contains(card.correctIndex), let place = card.place, !lines.isEmpty else { return nil }
        let wrong = card.options.indices.filter { $0 != card.correctIndex }.map { card.options[$0] }
        let known = ([card.vignette, card.front] + wrong).joined(separator: " ")
        self.init(cardID: card.id,
                  traces: SourceFinder.traces(of: card.options[card.correctIndex], known: known, in: lines, besides: place.answer),
                  section: SourceFinder.sections(lines).first { $0.contains(place.line) })
    }

    /// Graue Streifen, ohne die Teile, die `strips` schon verdecken.
    func marks(besides strips: [CGRect]) -> [PageMark] {
        let parts = traces.flatMap { Place.outside($0, of: strips) }
        return parts.enumerated().map { PageMark(id: "trace-\($0.offset)", rects: [$0.element], look: .resting) }
    }
}
