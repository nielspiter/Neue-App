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
    private static func rows(_ lines: [Line]) -> [CGRect] {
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
