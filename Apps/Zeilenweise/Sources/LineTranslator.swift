import Foundation
import PhotoCore

/// Schon gelesene Zeilen neu übersetzen (andere Zielsprache oder geänderter Wortlaut). Es geht nur der gelesene Text hinaus,
/// kein Foto; Zustimmung und Vermittlungs-Dienst sind dieselben wie beim Lesen. Kostet keine Seite.
enum LineTranslator {
    static let recipeID = "zeilenweise_uebersetzen"
    /// So viele Zeilen gehen in einer Anfrage hinaus.
    static let batch = 60

    struct Line: Equatable {
        let id: String
        let text: String
    }

    enum Problem: LocalizedError {
        /// Beispielseite: Es gibt nur die mitgelieferten Übersetzungen.
        case sampleOnly
        var errorDescription: String? { T("translation.sampleOnly") }
    }

    private struct Answer: Decodable {
        struct Item: Decodable {
            let key: String
            let translation: String
        }
        let lines: [Item]
    }

    /// Übersetzt die Zeilen. Fehlt in der Antwort eine Zeile, fehlt sie auch hier; die Ansicht bietet sie dann erneut an.
    static func translate(_ lines: [Line], from source: String, to target: String, client: AnalysisClient, isSample: Bool) async throws -> [String: LineTranslation] {
        if isSample || client.isDemo { return try sample(lines, target: target) }
        var out: [String: LineTranslation] = [:]
        for start in stride(from: 0, to: lines.count, by: batch) {
            let part = Array(lines[start..<min(lines.count, start + batch)])
            let answer = try await client.analyze(Answer.self, text: "lines", context: context(part, from: source, to: target), recipeID: recipeID)
            for item in answer.lines {
                guard let place = index(of: item.key), part.indices.contains(place) else { continue }
                out[part[place].id] = LineTranslation(text: item.translation, source: part[place].text)
            }
        }
        return out
    }

    static func context(_ lines: [Line], from source: String, to target: String) -> [String: String] {
        var out = ["target_language": target, "source_language": String(source.prefix(2)).lowercased()]
        for (index, line) in lines.enumerated() { out["line_\(key(index))"] = line.text }
        return out
    }

    private static let letters = Array("abcdefghijklmnopqrstuvwxyz")

    /// 0 → „aa“, 1 → „ab“, 26 → „ba“.
    static func key(_ index: Int) -> String { String([letters[(index / 26) % 26], letters[index % 26]]) }

    static func index(of key: String) -> Int? {
        let parts = key.compactMap { letters.firstIndex(of: $0) }
        return parts.count == 2 && key.count == 2 ? parts[0] * 26 + parts[1] : nil
    }

    /// Mitgelieferte Übersetzungen der Beispielseite: Sprache → heutige Zeile → Übersetzung.
    static let samples: [String: [String: String]] = {
        guard let url = Bundle.main.url(forResource: "DemoTranslations", withExtension: "json"), let data = try? Data(contentsOf: url) else { return [:] }
        return (try? JSONDecoder().decode([String: [String: String]].self, from: data)) ?? [:]
    }()

    private static func sample(_ lines: [Line], target: String) throws -> [String: LineTranslation] {
        let known = samples[target] ?? [:]
        var out: [String: LineTranslation] = [:]
        for line in lines { if let text = known[line.text] { out[line.id] = LineTranslation(text: text, source: line.text) } }
        guard !out.isEmpty else { throw Problem.sampleOnly }
        return out
    }
}
