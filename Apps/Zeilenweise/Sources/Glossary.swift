import Foundation

/// Wörterbuch alter Begriffe (Resources/glossary.json), offline. Bedeutungen auf Deutsch und Englisch;
/// die übrigen sechs Sprachen zeigen bis zur Übersetzung den englischen Text (APP.md, offene Punkte).
struct GlossaryEntry: Codable, Identifiable, Equatable {
    var term: String
    var also: String
    var latin: String
    var cat: String
    var meaning: [String: String]
    var today: [String: String]
    var id: String { term }

    func meaningText(_ lang: String = AppLang.effective) -> String { meaning[lang] ?? meaning["en"] ?? "" }
    func todayText(_ lang: String = AppLang.effective) -> String { today[lang] ?? today["en"] ?? "" }

    /// Anfangsbuchstabe für den Daumenindex (Ä → A).
    var letter: String {
        let first = term.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil).first.map(String.init) ?? "#"
        return first.uppercased()
    }

    /// Alle Schreibweisen, unter denen der Begriff gefunden wird.
    var spellings: [String] {
        ([term, latin] + also.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }).filter { !$0.isEmpty }
    }
}

enum Glossary {
    static let categories = ["job", "measure", "illness", "abbr"]

    static let all: [GlossaryEntry] = {
        guard let url = Bundle.main.url(forResource: "glossary", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let list = try? JSONDecoder().decode([GlossaryEntry].self, from: data) else { return [] }
        return list
    }()

    static func normalized(_ text: String) -> String {
        text.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil)
            .trimmingCharacters(in: .whitespacesAndNewlines.union(.punctuationCharacters))
    }

    /// Suche in Begriff, Schreibweisen, Latein und Bedeutung.
    static func search(_ query: String, in entries: [GlossaryEntry] = all, category: String? = nil) -> [GlossaryEntry] {
        let q = normalized(query)
        let pool = category.map { cat in entries.filter { $0.cat == cat } } ?? entries
        guard !q.isEmpty else { return pool.sorted { $0.term < $1.term } }
        let hits = pool.filter { entry in
            entry.spellings.contains { normalized($0).contains(q) } || normalized(entry.meaningText()).contains(q)
        }
        // Treffer im Begriff selbst zuerst.
        return hits.sorted { a, b in
            let aa = normalized(a.term).hasPrefix(q), bb = normalized(b.term).hasPrefix(q)
            return aa != bb ? aa : a.term < b.term
        }
    }

    /// Eintrag zu einem Wort aus einer Lesung (genaue Schreibweise, ohne Satzzeichen).
    static func entry(for word: String, in entries: [GlossaryEntry] = all) -> GlossaryEntry? {
        let w = normalized(word)
        guard !w.isEmpty else { return nil }
        return entries.first { entry in entry.spellings.contains { normalized($0) == w } }
    }

    /// Begriffe, die in den gespeicherten Seiten vorkommen („in Ihren Seiten“).
    static func used(in texts: [String], entries: [GlossaryEntry] = all) -> Set<String> {
        let words = Set(texts.flatMap { $0.split(whereSeparator: { !$0.isLetter && $0 != "." }) }.map { normalized(String($0)) })
        return Set(entries.filter { entry in entry.spellings.contains { words.contains(normalized($0)) } }.map(\.term))
    }
}
