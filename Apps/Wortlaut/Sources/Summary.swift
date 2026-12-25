import Foundation
#if canImport(FoundationModels)
import FoundationModels
#endif

/// Eine Zeile der Zusammenfassung: Stichpunkt oder eigene Zeile (z. B. eine Aufgabe).
struct SummaryLine: Equatable {
    var text: String
    var isBullet: Bool

    static func parse(_ summary: String) -> [SummaryLine] {
        summary.split(whereSeparator: \.isNewline).compactMap { raw in
            let line = raw.trimmingCharacters(in: .whitespaces)
            for sign in ["• ", "- ", "* ", "– "] where line.hasPrefix(sign) {
                return SummaryLine(text: line.dropFirst(sign.count).trimmingCharacters(in: .whitespaces), isBullet: true)
            }
            return line.isEmpty ? nil : SummaryLine(text: line, isBullet: false)
        }
    }

    /// Beginn des Absatzes, in dem es darum ging: mindestens zwei gemeinsame Wörter ab 4 Buchstaben, und kein anderer Absatz
    /// passt ebenso gut. Sonst lieber keine Stelle als eine falsche.
    static func time(of line: String, in segments: [Segment]) -> Double? {
        let wanted = words(line)
        guard wanted.count >= 2 else { return nil }
        let scores = segments.map { (start: $0.start, count: wanted.intersection(words($0.text)).count) }
        guard let best = scores.map(\.count).max(), best >= 2 else { return nil }
        let matches = scores.filter { $0.count == best }
        return matches.count == 1 ? matches[0].start : nil
    }

    private static func words(_ text: String) -> Set<String> {
        Set(text.lowercased().split { !$0.isLetter }.map(String.init).filter { $0.count >= 4 })
    }
}

/// Zusammenfassung nur mit Apples Sprachmodell **auf diesem iPhone** (iOS 26 und Apple Intelligence).
/// Ohne dieses Modell gibt es keine Zusammenfassung; die App zeigt dann ehrlich die markierten Stellen.
///
/// Das Modell fasst nur kurze Texte. Lange Gespräche werden deshalb Abschnitt für Abschnitt gelesen und die
/// Stichpunkte am Ende zu einer Fassung vereint. So zählt auch, was in Minute 50 gesagt wurde.
enum OnDeviceSummary {
    enum Failure: Error, Equatable {
        case unavailable
        /// Das Modell spricht die Sprache des Gesprächs nicht.
        case language
        /// Der Abschnitt war zu lang für das Modell.
        case tooLong
        case failed
    }

    /// Fragt das Modell: Anweisung und Text hinein, Antwort heraus.
    typealias Ask = @Sendable (_ instructions: String, _ text: String) async throws -> String

    static var isAvailable: Bool {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            if case .available = SystemLanguageModel.default.availability { return true }
        }
        #endif
        return false
    }

    /// Kann das Modell auf diesem iPhone Gespräche in dieser Sprache zusammenfassen?
    static func speaks(_ languageCode: String) -> Bool {
        guard isAvailable else { return false }
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            let wanted = Locale.Language(identifier: languageCode).languageCode
            return SystemLanguageModel.default.supportedLanguages.contains { $0.languageCode == wanted }
        }
        #endif
        return false
    }

    /// Was der Nutzer liest, wenn es nicht klappt.
    static func message(for error: Error) -> String {
        switch error as? Failure {
        case .language: return T("summary.error.language")
        case .unavailable: return T("summary.error.unavailable")
        default: return T("summary.error.failed")
        }
    }

    /// Zeichen je Abschnitt; mit Anweisung und Antwort passt das sicher in das kleine Modell.
    static let sectionLength = 5_000

    static func summarize(_ paragraphs: [String], languageCode: String, ask: Ask = OnDeviceSummary.askModel,
                          progress: @MainActor @Sendable (Int, Int) -> Void = { _, _ in }) async throws -> String {
        let sections = split(paragraphs, limit: sectionLength)
        guard !sections.isEmpty else { throw Failure.failed }
        let language = languageName(languageCode)
        let steps = sections.count + (sections.count > 1 ? 1 : 0)
        if sections.count == 1 {
            await progress(1, 1)
            return try cleaned(await askSplitting(finalInstructions(language), sections[0], ask: ask))
        }
        var notes: [String] = []
        for (index, section) in sections.enumerated() {
            try Task.checkCancellation()
            await progress(index + 1, steps)
            notes.append(try cleaned(await askSplitting(sectionInstructions(language), section, ask: ask)))
        }
        await progress(steps, steps)
        // Sehr lange Gespräche: Die Stichpunkte selbst noch einmal verdichten, bis sie in einen Abschnitt passen.
        var rounds = 0
        while notes.joined(separator: "\n").count > sectionLength, rounds < 4 {
            var shorter: [String] = []
            for part in split(notes, limit: sectionLength) {
                try Task.checkCancellation()
                shorter.append(try cleaned(await askSplitting(sectionInstructions(language), part, ask: ask)))
            }
            notes = shorter
            rounds += 1
        }
        return try cleaned(await askSplitting(finalInstructions(language), notes.joined(separator: "\n"), ask: ask))
    }

    /// Teilt an Absatzgrenzen; ein einzelner zu langer Absatz wird an Wortgrenzen geteilt.
    static func split(_ paragraphs: [String], limit: Int) -> [String] {
        var sections: [String] = []
        var current = ""
        func add(_ piece: String) {
            if !current.isEmpty, current.count + piece.count + 1 > limit { sections.append(current); current = "" }
            current += current.isEmpty ? piece : "\n" + piece
        }
        for paragraph in paragraphs where !paragraph.isEmpty {
            if paragraph.count <= limit { add(paragraph); continue }
            var line = ""
            for word in paragraph.split(separator: " ") {
                if line.count + word.count + 1 > limit { add(line); line = "" }
                line += line.isEmpty ? String(word) : " " + word
            }
            if !line.isEmpty { add(line) }
        }
        if !current.isEmpty { sections.append(current) }
        return sections
    }

    /// Passt ein Abschnitt doch nicht, wird er halbiert.
    private static func askSplitting(_ instructions: String, _ text: String, ask: Ask, depth: Int = 0) async throws -> String {
        do {
            return try await ask(instructions, text)
        } catch Failure.tooLong where depth < 3 {
            var answers: [String] = []
            for half in split([text], limit: max(200, text.count / 2 + 1)) {
                answers.append(try await askSplitting(instructions, half, ask: ask, depth: depth + 1))
            }
            return answers.joined(separator: "\n")
        }
    }

    private static func cleaned(_ answer: String) throws -> String {
        let text = answer.replacingOccurrences(of: "**", with: "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { throw Failure.failed }
        return text
    }

    static func languageName(_ code: String) -> String {
        Locale(identifier: "en").localizedString(forLanguageCode: String(code.prefix(2))) ?? "the language of the text"
    }

    private static func sectionInstructions(_ language: String) -> String {
        "You read one part of a longer conversation transcript. Write the key facts, decisions, dates and agreed tasks as at most 5 short bullet points starting with \"• \". Use only facts from the text. Answer in \(language)."
    }

    private static func finalInstructions(_ language: String) -> String {
        "Summarize the conversation in 3 to 8 short bullet points starting with \"• \". After that, list agreed tasks, one per line, if there are any. Use only facts from the text, no introduction. Answer in \(language)."
    }

    static let askModel: Ask = { instructions, text in
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            guard isAvailable else { throw Failure.unavailable }
            do {
                let session = LanguageModelSession(instructions: instructions)
                return try await session.respond(to: text).content
            } catch let error as LanguageModelSession.GenerationError {
                switch error {
                case .exceededContextWindowSize: throw Failure.tooLong
                case .unsupportedLanguageOrLocale: throw Failure.language
                case .assetsUnavailable: throw Failure.unavailable
                default: throw Failure.failed
                }
            }
        }
        #endif
        throw Failure.unavailable
    }
}
