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
    }
    let id: String
    let topic: Topic
    let basis: Basis
    /// Fehlerpunkte bei falscher Antwort (2–5).
    let points: Int
    let text: String
    /// Ankreuz-Antworten (leer bei Zahlenfrage).
    let answers: [Answer]
    /// Richtige Zahl bei Zahlenfragen (z. B. „Wie viele Meter …?“).
    let number: Double?
    let unit: String?
    let explanation: String
    /// Gezeichnetes Verkehrszeichen (Nummer nach StVO-Katalog, z. B. "205"), falls die Frage eines zeigt.
    let sign: String?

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

/// Fragensammlung je Sprache (Resources/Fragen/fragen-<sprache>.json; fehlt die Sprache, gilt Deutsch).
enum QuestionBank {
    static let languages = ["de", "en"]

    static func load(language: String, bundle: Bundle = .main) -> [Question] {
        let lang = languages.contains(language) ? language : "de"
        guard let url = bundle.url(forResource: "fragen-\(lang)", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let list = try? JSONDecoder().decode([Question].self, from: data) else { return [] }
        return list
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
