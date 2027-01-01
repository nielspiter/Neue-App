import Foundation
#if canImport(FoundationModels)
import FoundationModels
#endif

/// Eine Zeile der Zusammenfassung: Stichpunkt oder Aufgabe.
///
/// Eine Aufgabe entsteht nur aus dem Kennzeichen `TODO: `, das die Anweisung vom Modell verlangt, nie aus der Form einer Zeile: Ein Satz
/// ohne Punkt davor, eine Überschrift oder eine Nummer ist keine Aufgabe. Fehlt das Kennzeichen, steht die Aufgabe als Stichpunkt da.
struct SummaryLine: Equatable {
    var text: String
    var isTask: Bool

    /// In allen Sprachen gleich und nur in Großbuchstaben: „Todo:“ heißt auf Spanisch und Portugiesisch „alles“.
    static let taskSign = "TODO:"

    static func parse(_ summary: String) -> [SummaryLine] {
        let lines = summary.split(whereSeparator: \.isNewline).map { $0.trimmingCharacters(in: .whitespaces) }
        var number = 0
        return lines.enumerated().compactMap { index, raw in
            var line = raw
            let isHeading = line.hasPrefix("#")
            if isHeading { line = line.drop { $0 == "#" }.trimmingCharacters(in: .whitespaces) }
            line = withoutBullet(line)
            // Vor dem Kennzeichen ist jede Nummer eine Aufzählung, sonst nur eine fortlaufende; „3. Mai“ behält seine Zahl.
            if let rest = withoutNumber(line), let task = task(in: withoutBullet(rest.text)) {
                number = rest.number
                return isNothing(task) ? nil : SummaryLine(text: task, isTask: true)
            }
            if let task = task(in: line) { return isNothing(task) ? nil : SummaryLine(text: task, isTask: true) }
            if let rest = withoutNumber(raw), rest.number == number + 1,
               number > 0 || lines.dropFirst(index + 1).contains(where: { withoutNumber($0)?.number == 2 }) {
                number += 1
                line = withoutBullet(rest.text)
            }
            return line.isEmpty || isHeading || line.hasSuffix(":") ? nil : SummaryLine(text: line, isTask: false)
        }
    }

    /// Weder Punkt noch Nummer noch Kennzeichen am Anfang.
    static func isPlain(_ line: String) -> Bool {
        withoutBullet(line) == line && withoutNumber(line) == nil && !line.replacingOccurrences(of: "*", with: "").hasPrefix("TODO")
    }

    /// Der Text hinter dem Kennzeichen; kleine Abweichungen des Modells („TODO :“, „TODO 1:“) zählen mit.
    private static func task(in line: String) -> String? {
        guard line.hasPrefix("TODO") else { return nil }
        let rest = line.dropFirst(4).drop { $0.isWhitespace || $0.isNumber }
        guard rest.first == ":" else { return nil }
        return rest.dropFirst().trimmingCharacters(in: .whitespaces)
    }

    /// Auch das Kästchen einer Liste („- [ ] “) fällt weg.
    private static func withoutBullet(_ line: String) -> String {
        guard let first = line.first else { return line }
        let rest = line.dropFirst()
        // „-5 Grad“ bleibt stehen: Strich und Stern zählen nur mit Abstand.
        guard "•·●▪◦‣".contains(first) || ("-–—*".contains(first) && rest.first?.isWhitespace == true) else { return line }
        let text = rest.trimmingCharacters(in: .whitespaces)
        for box in ["[ ]", "[]", "[x]", "[X]"] where text.hasPrefix(box) { return text.dropFirst(box.count).trimmingCharacters(in: .whitespaces) }
        return text
    }

    private static func withoutNumber(_ line: String) -> (number: Int, text: String)? {
        let digits = line.prefix { $0.isASCII && $0.isNumber }
        let rest = line.dropFirst(digits.count)
        guard let number = Int(digits), rest.hasPrefix(". ") || rest.hasPrefix(") ") else { return nil }
        return (number, rest.dropFirst(2).trimmingCharacters(in: .whitespaces))
    }

    /// „TODO: keine“, „TODO: Es wurden keine Aufgaben vereinbart“: Das Modell meldet, dass nichts vereinbart wurde. Verglichen wird ohne
    /// die Füllwörter; bleibt ein anderes Wort übrig, ist es eine Aufgabe.
    private static func isNothing(_ task: String) -> Bool {
        let words = task.lowercased().split { !$0.isLetter && !$0.isNumber }.map(String.init).filter { !fillers.contains($0) }
        return words.isEmpty || nothing.contains(words.joined(separator: " "))
    }

    private static let fillers: Set<String> = [
        "there", "were", "was", "are", "agreed", "n", "a", "es", "wurden", "wurde", "gab", "gibt", "vereinbart", "vereinbarten", "besprochen",
        "il", "y", "été", "ont", "convenue", "convenues", "se", "acordó", "acordaron", "acordada", "acordadas", "hay", "hubo",
        "è", "sono", "stata", "state", "ci", "concordata", "concordate", "concordato", "concordati", "foi", "foram", "há", "houve", "combinada", "combinadas",
        "er", "zijn", "werden", "afgesproken", "ustalono", "ustalonych"
    ]

    private static let nothing: Set<String> = [
        "none", "nothing", "no tasks", "no task", "keine", "nichts", "keine aufgaben", "keine aufgabe",
        "aucune", "aucun", "rien", "aucune tâche", "pas de tâche", "pas de tâches", "ninguna", "ninguno", "nada", "ninguna tarea", "no tareas",
        "nessuna", "nessuno", "niente", "nessuna attività", "nessun compito", "nenhuma", "nenhum", "nenhuma tarefa", "não tarefas",
        "geen", "niets", "geen taken", "brak", "nic", "brak zadań", "nie ma zadań", "nie zadań", "żadnych zadań", "nie żadnych zadań"
    ]

    /// Beginn des Absatzes, in dem es darum ging: mindestens zwei gemeinsame Wörter ab 4 Buchstaben, und kein anderer Absatz
    /// passt ebenso gut. Sonst lieber keine Stelle als eine falsche.
    static func time(of line: String, in segments: [Segment]) -> Double? { source(of: line, in: segments)?.start }

    /// Dieser Absatz selbst.
    static func source(of line: String, in segments: [Segment]) -> Segment? {
        let wanted = words(line)
        guard wanted.count >= 2 else { return nil }
        let scores = segments.map { (segment: $0, count: wanted.intersection(words($0.text)).count) }
        guard let best = scores.map(\.count).max(), best >= 2 else { return nil }
        let matches = scores.filter { $0.count == best }
        return matches.count == 1 ? matches[0].segment : nil
    }

    static func words(_ text: String) -> Set<String> {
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
        /// Das Modell will sich zu diesem Inhalt nicht äußern. Noch einmal versuchen hilft nicht.
        case declined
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
        case .declined: return T("summary.error.declined")
        default: return T("summary.error.failed")
        }
    }

    /// Zeichen je Abschnitt; mit Anweisung und Antwort passt das sicher in das kleine Modell.
    static let sectionLength = 5_000

    static func summarize(_ paragraphs: [String], languageCode: String, hasGaps: Bool = false, ask: Ask = OnDeviceSummary.askModel,
                          progress: @MainActor @Sendable (Int, Int) -> Void = { _, _ in }) async throws -> String {
        let sections = split(paragraphs, limit: sectionLength)
        guard !sections.isEmpty else { throw Failure.failed }
        let language = languageName(languageCode)
        let steps = sections.count + (sections.count > 1 ? 1 : 0)
        if sections.count == 1 {
            await progress(1, 1)
            return try cleaned(await askSplitting(finalInstructions(language, hasGaps: hasGaps), sections[0], ask: ask))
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
        return try cleaned(await askSplitting(finalInstructions(language, hasGaps: hasGaps), notes.joined(separator: "\n"), ask: ask))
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
            let answer = try await ask(instructions, text)
            // Kam die Antwort erst nach dem Abbruch, wird sie nicht mehr gebraucht.
            try Task.checkCancellation()
            return answer
        } catch Failure.tooLong where depth < 3 {
            var answers: [String] = []
            for half in split([text], limit: max(200, text.count / 2 + 1)) {
                answers.append(try await askSplitting(instructions, half, ask: ask, depth: depth + 1))
            }
            return answers.joined(separator: "\n")
        }
    }

    private static func cleaned(_ answer: String) throws -> String {
        let lines = answer.split(whereSeparator: \.isNewline).map { $0.trimmingCharacters(in: .whitespaces) }
        // Eine fette kurze Zeile ist nur dann eine Überschrift, wenn darunter Punkte folgen; sonst ginge ein Satz verloren.
        let kept = lines.enumerated().filter { index, line in
            guard isBoldHeading(line), index + 1 < lines.count else { return true }
            return SummaryLine.isPlain(lines[index + 1])
        }
        let text = kept.map(\.element).joined(separator: "\n").replacingOccurrences(of: "**", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { throw Failure.failed }
        return text
    }

    /// „**Aufgaben**“ allein in einer Zeile ist eine Zwischenüberschrift.
    private static func isBoldHeading(_ line: String) -> Bool {
        line.count > 4 && line.hasPrefix("**") && line.hasSuffix("**") && !line.contains("TODO")
            && line.split(separator: " ").count <= 3
    }

    static func languageName(_ code: String) -> String {
        Locale(identifier: "en").localizedString(forLanguageCode: String(code.prefix(2))) ?? "the language of the text"
    }

    private static func sectionInstructions(_ language: String) -> String {
        "You read one part of a longer conversation transcript. Write the key facts, decisions and dates as at most 5 short bullet points starting with \"• \", fewer if little was said. \(taskRule) Use only facts from the text. Answer in \(language)."
    }

    private static func finalInstructions(_ language: String, hasGaps: Bool) -> String {
        "Summarize the conversation in short bullet points starting with \"• \": at most 8, fewer if little was said. \(taskRule) Use only facts from the text, no introduction, no headings, no numbering. "
            + (hasGaps ? "Parts of the conversation are missing from the text; do not guess what was said there. " : "") + "Answer in \(language)."
    }

    /// Nur dieses Kennzeichen macht eine Zeile zur Aufgabe (`SummaryLine`).
    private static let taskRule = "After that, write each task somebody agreed to do on its own line starting with exactly \"TODO: \"; keep the word TODO in every language. If nobody agreed to do anything, write no TODO line."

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
                case .guardrailViolation, .refusal: throw Failure.declined
                default: throw Failure.failed
                }
            }
        }
        #endif
        throw Failure.unavailable
    }
}
