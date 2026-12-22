import Foundation
import PhotoCore

/// Schon gelesene Zeilen neu übersetzen (andere Zielsprache oder geänderter Wortlaut). Dabei geht gelesener Text zusätzlich an den
/// KI-Dienst, kein Foto. Das braucht das Ja des Inhabers und ist bis dahin ABGESCHALTET (`isSwitchedOn`). Zustimmung und
/// Vermittlungs-Dienst sind dieselben wie beim Lesen. Kostet keine Seite.
enum LineTranslator {
    /// Der eine Schalter. Vor dem Einschalten: Ja des Inhabers, Rezept `zeilenweise_uebersetzen` veröffentlichen, Zustimmungsseite,
    /// Datenschutzseite, „Ich“, STORE.md und PrivacyInfo ergänzen (Liste in UEBERGABE.md).
    static let isSwitchedOn = false

    static let recipeID = "zeilenweise_uebersetzen"
    /// So viele Zeilen gehen in einer Anfrage hinaus.
    static let batch = 60

    struct Line: Equatable {
        let id: String
        let text: String
    }

    /// Sprachen, die eine Seite zur Auswahl anbietet: alle außer der des Briefs, abgeschaltet nur die schon vorhandenen.
    static func languages(for page: PageText, isSwitchedOn: Bool = LineTranslator.isSwitchedOn) -> [String] {
        let source = String(page.reading.sourceLanguage.prefix(2)).lowercased()
        return (isSwitchedOn ? AppLang.codes : page.translatedLanguages).filter { $0 != source }
    }

    enum Problem: LocalizedError, Equatable {
        /// Der Schalter ist aus: Es wird nichts verschickt.
        case switchedOff
        /// Beispielseite: Es gibt nur die mitgelieferten Übersetzungen.
        case sampleOnly
        var errorDescription: String? { self == .switchedOff ? AnalysisError.paused.errorDescription : T("translation.sampleOnly") }
    }

    private struct Answer: Decodable {
        struct Item: Decodable {
            let key: String
            let translation: String
        }
        let lines: [Item]
    }

    /// Längere Zeilen gehen in Stücken hinaus: Der Vermittlungs-Dienst nimmt je Wert höchstens 300 Zeichen an.
    static let maxLength = 280

    /// Teilt an Wortgrenzen; ein einzelnes überlanges Wort wird hart geteilt.
    static func pieces(_ text: String) -> [String] {
        var out: [String] = []
        for word in text.split(separator: " ", omittingEmptySubsequences: true) {
            var word = Substring(word)
            while word.count > maxLength { out.append(String(word.prefix(maxLength))); word = word.dropFirst(maxLength) }
            if let last = out.last, last.count + word.count + 1 <= maxLength { out[out.count - 1] = last + " " + word } else if !word.isEmpty { out.append(String(word)) }
        }
        return out
    }

    /// Übersetzt die Zeilen. Fehlt in der Antwort eine Zeile oder ein Stück davon, fehlt sie auch hier; die Ansicht bietet sie dann
    /// erneut an.
    static func translate(_ lines: [Line], from source: String, to target: String, client: AnalysisClient, isSample: Bool,
                          isSwitchedOn: Bool = LineTranslator.isSwitchedOn) async throws -> [String: LineTranslation] {
        guard isSwitchedOn else { throw Problem.switchedOff }
        if isSample || client.isDemo { return try sample(lines, target: target) }
        let parts = lines.flatMap { line in pieces(line.text).map { Line(id: line.id, text: $0) } }
        var found = [String?](repeating: nil, count: parts.count)
        for start in stride(from: 0, to: parts.count, by: batch) {
            try Task.checkCancellation()
            let part = Array(parts[start..<min(parts.count, start + batch)])
            let answer = try await client.analyze(Answer.self, text: "lines", context: context(part, from: source, to: target), recipeID: recipeID)
            for item in answer.lines {
                guard let place = index(of: item.key), part.indices.contains(place), !item.translation.isEmpty else { continue }
                found[start + place] = item.translation
            }
        }
        var out: [String: LineTranslation] = [:]
        for line in lines {
            let own = parts.indices.filter { parts[$0].id == line.id }
            let texts = own.compactMap { found[$0] }
            if !own.isEmpty, texts.count == own.count { out[line.id] = LineTranslation(text: texts.joined(separator: " "), source: line.text) }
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

    /// Beispielseite mit der mitgelieferten Übersetzung in der gewünschten Sprache; sonst (Sprache des Briefs, unbekannt) Englisch.
    /// Es wird nichts verschickt.
    @MainActor
    static func sampleReading(_ reading: HandwritingReading, in target: String) -> (reading: HandwritingReading, language: String) {
        let fallback = (reading: reading, language: ScreenshotSupport.demoLanguage)
        guard target != String(reading.sourceLanguage.prefix(2)).lowercased(), target != fallback.language, let known = samples[target] else { return fallback }
        var out = reading
        for index in out.lines.indices {
            guard let text = known[out.lines[index].modern] else { return fallback }
            out.lines[index].translation = text
        }
        return (out, target)
    }

    private static func sample(_ lines: [Line], target: String) throws -> [String: LineTranslation] {
        let known = samples[target] ?? [:]
        var out: [String: LineTranslation] = [:]
        for line in lines { if let text = known[line.text] { out[line.id] = LineTranslation(text: text, source: line.text) } }
        guard !out.isEmpty else { throw Problem.sampleOnly }
        return out
    }
}
