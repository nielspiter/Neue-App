import Foundation

/// Suche in der Mappe: Abschrift, heutige Schreibweise und Übersetzungen, jeweils mit den Änderungen des Nutzers, dazu Titel, Jahr, Namen und
/// Orte. Alles auf dem iPhone.
enum FolderSearch {
    /// Seiten, in denen jedes Wort der Suche vorkommt (auch als Teil eines Worts). Leere Suche: alle.
    static func matches(_ query: String, in sources: [PageSource]) -> [PageSource] {
        let words = plain(query).split(whereSeparator: \.isWhitespace)
        guard !words.isEmpty else { return sources }
        return sources.filter { source in
            let text = plain(self.text(of: source))
            return words.allSatisfy { text.contains($0) }
        }
    }

    /// Alles Durchsuchbare einer Seite.
    static func text(of source: PageSource) -> String {
        let page = source.page, reading = page.reading
        var parts = [source.title, reading.title, source.year, source.saved?.person ?? ""]
        for line in reading.lines {
            parts += [page.original(line), page.modern(line)]
            parts += page.translatedLanguages.map { page.line(line, language: $0).translation }
        }
        parts += reading.people.map(\.name)
        parts += reading.events.flatMap { [$0.person, $0.place, $0.date] }
        return parts.filter { !$0.isEmpty }.joined(separator: "\n")
    }

    /// Ohne Groß- und Kleinschreibung, Akzente und langes s: „Muhle“ findet „Mühle“, „haus“ findet „Hauſ“.
    static func plain(_ text: String) -> String {
        text.replacingOccurrences(of: "ſ", with: "s")
            .folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: nil)
            .replacingOccurrences(of: "ß", with: "ss")
    }
}
