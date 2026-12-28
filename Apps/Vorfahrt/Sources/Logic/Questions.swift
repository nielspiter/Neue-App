import Foundation

/// Themenbereiche wie im Prüfungsstoff (Grundstoff und Zusatzstoff Klasse B nutzen dieselben acht Bereiche).
enum Topic: String, Codable, CaseIterable, Identifiable, Sendable {
    case danger, behaviour, priority, signs, environment, operation, technique, fitness
    var id: String { rawValue }
    /// Schlüssel für `T()`.
    var titleKey: String { "topic.\(rawValue)" }
}

/// Grundstoff (alle Klassen) oder Zusatzstoff (hier Klasse B).
enum Basis: String, Codable, Sendable { case basic = "G", classB = "B" }

/// Eine Übungsfrage. Eigene Fragen nach dem Prüfungsstoff (StVO, FeV), keine Abschrift des amtlichen Katalogs.
struct Question: Codable, Identifiable, Hashable, Sendable {
    struct Answer: Codable, Hashable, Sendable {
        let text: String
        let correct: Bool
        /// Platz in der Fragensammlung. Bleibt beim Mischen gleich, damit gespeicherte Prüfungen lesbar bleiben.
        var origin: Int?
        /// Ein Satz, warum diese Antwort stimmt oder nicht (tools/gruende.txt).
        var why: String?
    }
    let id: String
    let topic: Topic
    let basis: Basis
    /// Fehlerpunkte bei falscher Antwort (2–5).
    let points: Int
    let text: String
    /// Ankreuz-Antworten (leer bei Zahlenfrage).
    var answers: [Answer]
    /// Richtige Zahl bei Zahlenfragen (z. B. „Wie viele Meter …?“).
    let number: Double?
    let unit: String?
    let explanation: String
    /// Gezeichnetes Verkehrszeichen (Nummer nach StVO-Katalog, z. B. "205"), falls die Frage eines zeigt.
    let sign: String?
    /// Gezeichnete Kreuzung von oben, falls die Frage eine zeigt.
    var scene: JunctionScene?

    var isNumber: Bool { number != nil }

    /// Bewertung wie in der Prüfung: nur ganz richtig zählt (alle richtigen und keine falsche Antwort angekreuzt).
    func isCorrect(selected: Set<Int>) -> Bool {
        guard !answers.isEmpty else { return false }
        let right = Set(answers.indices.filter { answers[$0].correct })
        return selected == right
    }

    func isCorrect(number value: Double?) -> Bool {
        guard let n = number, let v = value else { return false }
        return abs(n - v) < 0.0001
    }
}

extension Question {
    /// Gleiche Frage, Antworten in neuer Reihenfolge (sonst stünde die richtige fast immer oben).
    func shuffled<R: RandomNumberGenerator>(using rng: inout R) -> Question {
        var q = self
        q.answers = answers.shuffled(using: &rng)
        return q
    }

    /// Feste Reihenfolge aus einer gespeicherten Prüfung.
    func ordered(by origins: [Int]) -> Question {
        let byOrigin = Dictionary(answers.enumerated().map { ($1.origin ?? $0, $1) }, uniquingKeysWith: { a, _ in a })
        let list = origins.compactMap { byOrigin[$0] }
        guard list.count == answers.count else { return self }
        var q = self
        q.answers = list
        return q
    }

    /// Originalplätze der angekreuzten Antworten.
    func origins(of selected: Set<Int>) -> [Int] {
        selected.sorted().filter { answers.indices.contains($0) }.map { answers[$0].origin ?? $0 }.sorted()
    }
}

/// Kreuzungen, die `JunctionView` zeichnet. Das gelbe Auto ist immer das eigene und kommt von unten.
enum JunctionScene: String, Codable, CaseIterable, Sendable {
    case right, left, oncomingLeft, tee, bothLeft, rightAndOncoming
}

/// Fragensammlung je Sprache (Resources/Fragen/fragen-<sprache>.json; fehlt die Sprache, gilt Deutsch).
enum QuestionBank {
    static let languages = ["de", "en"]

    static func load(language: String, bundle: Bundle = .main) -> [Question] {
        let lang = languages.contains(language) ? language : "de"
        guard let url = bundle.url(forResource: "fragen-\(lang)", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let list = try? JSONDecoder().decode([Question].self, from: data) else { return [] }
        return list.map { q in
            var q = q
            for i in q.answers.indices { q.answers[i].origin = i }
            return q
        }
    }

    /// Prüft eine Sammlung auf Fehler (für Tests und Freigabe): Kennung doppelt, Punkte außerhalb 2–5,
    /// keine richtige Antwort, leere Erklärung.
    static func problems(_ list: [Question]) -> [String] {
        var out: [String] = []
        var seen = Set<String>()
        for q in list {
            if !seen.insert(q.id).inserted { out.append("\(q.id): doppelt") }
            if !(2...5).contains(q.points) { out.append("\(q.id): Punkte \(q.points)") }
            if q.isNumber {
                if !q.answers.isEmpty { out.append("\(q.id): Zahl und Antworten") }
            } else {
                if q.answers.count < 2 || q.answers.count > 3 { out.append("\(q.id): \(q.answers.count) Antworten") }
                if !q.answers.contains(where: \.correct) { out.append("\(q.id): keine richtige Antwort") }
            }
            if q.explanation.trimmingCharacters(in: .whitespaces).isEmpty { out.append("\(q.id): ohne Erklärung") }
            if q.text.trimmingCharacters(in: .whitespaces).isEmpty { out.append("\(q.id): ohne Text") }
        }
        return out
    }
}

/// Freitextsuche über alle Fragen (SOLL 9c): Frage, Antworten und Erklärung; ohne Groß-/Kleinschreibung und Akzente,
/// alle Suchwörter müssen vorkommen.
enum QuestionSearch {
    static func find(_ query: String, in bank: [Question]) -> [Question] {
        let words = fold(query).split(separator: " ").map(String.init).filter { !$0.isEmpty }
        guard !words.isEmpty else { return [] }
        return bank.filter { q in
            let hay = fold(([q.text, q.explanation] + q.answers.map(\.text)).joined(separator: " "))
            return words.allSatisfy { hay.contains($0) }
        }
    }

    static func fold(_ s: String) -> String {
        s.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "de"))
    }
}

/// Kurze Seite zum Nachlesen, eine je Thema (Resources/Fragen/themen-<sprache>.json, Quelle tools/themen.py).
struct TopicPage: Codable, Identifiable, Hashable, Sendable {
    struct Point: Codable, Hashable, Sendable {
        let title: String
        let text: String
        /// Fundstelle, z. B. „StVO § 9 Abs. 3“.
        let source: String
    }
    let topic: Topic
    let points: [Point]
    var id: Topic { topic }
}

enum TopicPages {
    /// Gleiche Sprachen wie die Fragen: Deutsch und Englisch, sonst Deutsch.
    static func load(language: String, bundle: Bundle = .main) -> [TopicPage] {
        let lang = QuestionBank.languages.contains(language) ? language : "de"
        guard let url = bundle.url(forResource: "themen-\(lang)", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let list = try? JSONDecoder().decode([TopicPage].self, from: data) else { return [] }
        return list
    }
}

/// Übersicht der wichtigsten Verkehrszeichen (Resources/Fragen/schilder-<sprache>.json, Quelle tools/schilder.py).
struct SignInfo: Codable, Identifiable, Hashable, Sendable {
    enum Group: String, Codable, CaseIterable, Sendable { case danger, priority, regulatory, guide }
    let number: String
    let group: Group
    let name: String
    let meaning: String
    var id: String { number }
}

enum SignCatalog {
    static func load(language: String, bundle: Bundle = .main) -> [SignInfo] {
        let lang = QuestionBank.languages.contains(language) ? language : "de"
        guard let url = bundle.url(forResource: "schilder-\(lang)", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let list = try? JSONDecoder().decode([SignInfo].self, from: data) else { return [] }
        return list
    }

    /// Schild des Tages: wandert mit dem Kalender durch die ganze Übersicht.
    static func ofTheDay(language: String, now: Date = .now, bundle: Bundle = .main) -> SignInfo? {
        let list = load(language: language, bundle: bundle)
        guard !list.isEmpty else { return nil }
        // Schrittweite 13 ist teilerfremd zu 58: Es kommen alle Zeichen dran, aber nicht der Reihe nach.
        let day = Calendar.current.ordinality(of: .day, in: .era, for: now) ?? 0
        return list[(day * 13) % list.count]
    }

    /// Trennstellen für lange deutsche Schildnamen (weiches Trennzeichen), sonst bricht iOS sie an beliebiger Stelle um.
    static func hyphenated(_ name: String) -> String {
        syllables.reduce(name) { $0.replacingOccurrences(of: $1.replacingOccurrences(of: "|", with: ""), with: $1.replacingOccurrences(of: "|", with: "\u{00AD}")) }
    }

    private static let syllables = [
        "Andreas|kreuz", "Bahn|übergang", "Bus|sonder|fahr|streifen", "Einbahn|straße", "Einge|schränktes", "Fahrrad|straße",
        "Fahrt|richtung", "Fußgänger|zone", "Fußgänger|überweg", "Gefahr|stelle", "Gegen|verkehr", "Gemein|samer", "Halte|stelle",
        "Höchst|geschwin|dig|keit", "Kraft|fahr|straße", "Kraft|fahr|zeuge", "Kreis|verkehr", "Rutsch|gefahr", "Strecken|verbote",
        "Tat|sächliche", "Vorfahrt|straße", "Vorge|schriebene", "verkehrs|beruhigten", "Überhol|verbot"
    ]

    /// Nummer ohne Wert-Zusatz, z. B. "274" für "274-30".
    static func base(_ number: String) -> String {
        number.split(separator: "-").first.map(String.init) ?? number
    }
}
