import Foundation
import PhotoCore

/// Art der Frage: normale Frage oder Betrugs-Check. Wert geht als `mode` an das Rezept `askhelper`.
enum AskMode: String, Codable, Sendable {
    case question
    case scam
}

/// Woher eine geprüfte Nachricht kam. Fehlt bei älteren Antworten.
enum MessageSource: String, Codable, Sendable {
    case text, photo, call
}

/// Wann die KI auf Fachleute verweist (`careful_topic`).
enum CarefulTopic: String, Sendable {
    case none, health, money, law, emergency, crisis, current
}

/// Urteil des Betrugs-Checks (`scam.verdict`).
enum ScamVerdict: String, Sendable {
    case none, caution, unclear, likelyHarmless = "likely_harmless"

    /// Wie streng das Urteil ist. Ohne Urteil zählt „Unklar“ (lieber vorsichtig als harmlos).
    var strictness: Int {
        switch self {
        case .caution: return 2
        case .unclear, .none: return 1
        case .likelyHarmless: return 0
        }
    }
}

/// Worte zur geprüften Nachricht und zum Urteil: „Vorsicht“ und der Satz darunter.
enum ScamWords {
    /// „Nachricht“ oder „Anruf“.
    static func kind(_ source: MessageSource?) -> String {
        source == .call ? T("source.call") : T("source.message")
    }

    /// Zeile auf der Karte mit der geprüften Nachricht. „… hat einen Haken“ nur bei „Vorsicht“.
    static func caption(_ verdict: ScamVerdict, source: MessageSource?) -> String {
        guard verdict == .caution else { return kind(source) }
        return source == .call ? T("hook.call") : T("hook.message")
    }

    static func title(_ verdict: ScamVerdict) -> String {
        switch verdict {
        case .caution: return T("stamp.caution")
        case .likelyHarmless: return T("stamp.harmless")
        case .unclear, .none: return T("stamp.unclear")
        }
    }

    /// Der feste Rat der neuen Gestaltung (`LookVariant.bold`), je Urteil in eigener Reihenfolge. Jeder nennt dieselben drei Dinge: nichts zahlen
    /// und antippen, keine Daten, Codes und Karten, selbst unter bekannter Nummer nachfragen. Ohne Betrugs-Zeichen steht das Nachfragen
    /// zuerst; auch „Kein klares Zeichen“ ist keine Entwarnung.
    static func advice(_ verdict: ScamVerdict) -> String {
        switch verdict {
        case .caution: return T("scam.fixed")
        case .likelyHarmless: return T("scam.steps.harmless")
        case .unclear, .none: return T("scam.steps.unclear")
        }
    }

    static func subtitle(_ verdict: ScamVerdict) -> String {
        switch verdict {
        case .caution: return T("stamp.caution.sub")
        case .likelyHarmless: return T("stamp.harmless.sub")
        case .unclear, .none: return T("stamp.unclear.sub")
        }
    }
}

/// Ein Stück Text, das vorgelesen und dabei auf dem Zettel markiert wird.
struct SpokenPart: Equatable, Identifiable, Sendable {
    let id: String
    let text: String
}

/// Antwort-Zettel der KI. Passt genau zum Schema `helper_note` in `proxy/src/recipes/askhelper.ts`.
/// Fehlende Felder (ältere gespeicherte Zettel) werden mit leeren Werten gefüllt.
struct HelperNote: Codable, Equatable, Sendable {
    var mode: String
    var title: String
    var shortAnswer: String
    var steps: [String]
    var more: String
    var carefulTopic: String
    var askWhom: String
    var unsure: String
    var scam: ScamPart
    /// Nur auf dem iPhone geprüft, ohne KI. Fehlt bei Antworten der KI und bei älteren.
    var isLocal: Bool? = nil

    struct ScamPart: Codable, Equatable, Sendable {
        var verdict: String
        var reasons: [String]
        var whatToDo: [String]

        enum CodingKeys: String, CodingKey {
            case verdict, reasons
            case whatToDo = "what_to_do"
        }

        init(verdict: String = "none", reasons: [String] = [], whatToDo: [String] = []) {
            self.verdict = verdict
            self.reasons = reasons
            self.whatToDo = whatToDo
        }

        init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            verdict = try c.decodeIfPresent(String.self, forKey: .verdict) ?? "none"
            reasons = try c.decodeIfPresent([String].self, forKey: .reasons) ?? []
            whatToDo = try c.decodeIfPresent([String].self, forKey: .whatToDo) ?? []
        }
    }

    enum CodingKeys: String, CodingKey {
        case mode, title, steps, more, unsure, scam, isLocal
        case shortAnswer = "short_answer"
        case carefulTopic = "careful_topic"
        case askWhom = "ask_whom"
    }

    init(
        mode: String = "question", title: String, shortAnswer: String, steps: [String] = [], more: String = "",
        carefulTopic: String = "none", askWhom: String = "", unsure: String = "", scam: ScamPart = ScamPart()
    ) {
        self.mode = mode
        self.title = title
        self.shortAnswer = shortAnswer
        self.steps = steps
        self.more = more
        self.carefulTopic = carefulTopic
        self.askWhom = askWhom
        self.unsure = unsure
        self.scam = scam
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        mode = try c.decodeIfPresent(String.self, forKey: .mode) ?? "question"
        title = try c.decodeIfPresent(String.self, forKey: .title) ?? ""
        shortAnswer = try c.decodeIfPresent(String.self, forKey: .shortAnswer) ?? ""
        steps = try c.decodeIfPresent([String].self, forKey: .steps) ?? []
        more = try c.decodeIfPresent(String.self, forKey: .more) ?? ""
        carefulTopic = try c.decodeIfPresent(String.self, forKey: .carefulTopic) ?? "none"
        askWhom = try c.decodeIfPresent(String.self, forKey: .askWhom) ?? ""
        unsure = try c.decodeIfPresent(String.self, forKey: .unsure) ?? ""
        scam = try c.decodeIfPresent(ScamPart.self, forKey: .scam) ?? ScamPart()
        isLocal = try c.decodeIfPresent(Bool.self, forKey: .isLocal)
    }

    // MARK: Lesehilfen

    var askMode: AskMode { AskMode(rawValue: mode) ?? .question }
    var topic: CarefulTopic { CarefulTopic(rawValue: carefulTopic) ?? .none }
    var verdict: ScamVerdict { ScamVerdict(rawValue: scam.verdict) ?? .unclear }
    var isEmergency: Bool { topic == .emergency }

    /// Schritte ohne leere Einträge (höchstens fünf, wie im Rezept verlangt).
    var cleanSteps: [String] {
        Array(steps.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }.prefix(5))
    }

    /// Ein brauchbarer Zettel hat mindestens eine Überschrift oder eine Kurzantwort.
    var isUsable: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty || !shortAnswer.trimmingCharacters(in: .whitespaces).isEmpty
    }

    /// Kurzantwort in Sätzen, damit der vorgelesene Satz markiert werden kann.
    var answerSentences: [String] {
        var sentences: [String] = []
        shortAnswer.enumerateSubstrings(in: shortAnswer.startIndex..., options: .bySentences) { part, _, _, _ in
            let clean = part?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            if !clean.isEmpty { sentences.append(clean) }
        }
        return sentences.isEmpty && !shortAnswer.isEmpty ? [shortAnswer] : sentences
    }

    /// Was vorgelesen wird: genau das, was auf der Seite steht, in derselben Reihenfolge.
    /// Beim Betrugs-Check zuerst das Urteil (ohne Fund ohne zweite Überschrift, sie sagte nur dasselbe), „Nichts zahlen und nichts antippen …“ und der wichtigste Rat, dann die Gründe, am Ende die weiteren Ratschläge.
    /// `advice`: der feste Rat, wie er auf der Seite steht (neue Gestaltung: je Urteil, `ScamWords.advice`).
    func spokenParts(mode: AskMode, advice: String = T("scam.fixed")) -> [SpokenPart] {
        var parts: [SpokenPart] = []
        if mode == .scam {
            parts.append(SpokenPart(id: "verdict", text: ScamWords.title(verdict) + ". " + ScamWords.subtitle(verdict)))
        }
        if isEmergency { parts.append(SpokenPart(id: "emergency", text: T("emergency.title"))) }
        if topic == .crisis { parts.append(SpokenPart(id: "crisis", text: T("crisis.title"))) }
        if mode != .scam || verdict != .likelyHarmless { parts.append(SpokenPart(id: "title", text: title)) }
        if mode == .scam { parts.append(SpokenPart(id: "fixed", text: advice)) }
        if mode == .scam, let first = shownToDo.first { parts.append(SpokenPart(id: "todo.0", text: first)) }
        for (index, sentence) in answerSentences.enumerated() { parts.append(SpokenPart(id: "answer.\(index)", text: sentence)) }
        if mode == .question { parts.append(SpokenPart(id: "careful", text: shownAskWhom)) }
        for (index, step) in cleanSteps.enumerated() { parts.append(SpokenPart(id: "step.\(index)", text: "\(index + 1). \(step)")) }
        if mode == .scam {
            for (index, reason) in shownReasons.enumerated() { parts.append(SpokenPart(id: "reason.\(index)", text: reason)) }
            for (index, item) in shownToDo.enumerated().dropFirst() { parts.append(SpokenPart(id: "todo.\(index)", text: "\(index + 1). \(item)")) }
        }
        if mode == .scam { parts.append(SpokenPart(id: "careful", text: shownAskWhom)) }
        parts.append(SpokenPart(id: "unsure", text: unsure))
        return parts.filter { !$0.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }

    /// Rat zum Nachfragen bei Gesundheit, Geld, Recht und Aktuellem, wie er auf der Seite steht.
    var shownAskWhom: String {
        guard [.health, .money, .law, .current].contains(topic) else { return "" }
        let title = T("careful.\(topic.rawValue)")
        return askWhom.isEmpty ? title : title + " " + T("careful.askWhom", askWhom)
    }

    /// Höchstens drei Gründe, ohne leere.
    var shownReasons: [String] { Array(scam.reasons.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }.prefix(3)) }
    /// Längster Satz, der bei „Unklar“ neben der Nachricht steht.
    static let longestShownReason = 120

    /// Der eine Satz zum Urteil neben der Nachricht (neue Gestaltung): der wichtigste Grund; bei „Unklar“ ohne Gründe der erste Satz der
    /// Antwort. Ohne Fund spricht nur die App, mit dem Satz, dass sie neue Maschen nicht immer erkennt.
    var verdictReason: String? {
        switch verdict {
        case .caution: return shownReasons.first
        case .likelyHarmless: return T("net.answer.harmless")
        case .unclear, .none:
            if let first = shownReasons.first { return first }
            guard let sentence = answerSentences.first, sentence.count <= Self.longestShownReason else { return nil }
            return sentence
        }
    }

    /// Wird dieser Satz gerade vorgelesen? `part` ist die Kennung aus `spokenParts`.
    func isVerdictReason(_ part: String?) -> Bool {
        guard let part else { return false }
        if verdict == .likelyHarmless { return part.hasPrefix("answer.") }
        return part == (shownReasons.isEmpty ? "answer.0" : "reason.0")
    }

    /// Höchstens vier Ratschläge, ohne leere.
    var shownToDo: [String] { Array(scam.whatToDo.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }.prefix(4)) }

    /// Neue Fassung eines Betrugs-Checks („Nochmal einfacher“): Das Urteil darf dadurch nie milder werden,
    /// denn das Foto der Nachricht liegt der KI dann oft nicht mehr vor.
    func keepingStricterVerdict(than old: HelperNote) -> HelperNote {
        guard verdict.strictness < old.verdict.strictness else { return self }
        var copy = self
        copy.title = old.title
        copy.shortAnswer = old.shortAnswer
        copy.scam = old.scam
        return copy
    }

    /// Kurze Zusammenfassung für die KI, wenn das Foto nicht mehr da ist (höchstens 1.900 Zeichen).
    func summary(mode: AskMode) -> String {
        var lines = [title, shortAnswer] + cleanSteps
        if mode == .scam { lines += ["Verdict: \(scam.verdict)"] + shownReasons + shownToDo }
        if !more.isEmpty { lines.append(more) }
        return String(lines.filter { !$0.isEmpty }.joined(separator: " | ").prefix(1900))
    }

    /// Text zum Weiterschicken an die Vertrauensperson (ohne Fotos, ohne Server). Beim Betrugs-Check mit Urteil und
    /// Ratschlägen, aber ohne die Internet-Adressen aus der verdächtigen Nachricht.
    func shareText(question: String, mode: AskMode = .question, intro: String, footer: String, advice: String = T("scam.fixed")) -> String {
        var lines: [String] = [intro]
        var asked = question.trimmingCharacters(in: .whitespacesAndNewlines)
        if mode == .scam { asked = LinkCleaner.removingLinks(from: asked, replacement: T("share.linkRemoved")) }
        asked = SecretFilter.redacted(asked)
        if !asked.isEmpty { lines.append("„\(asked)“") }
        lines.append("")
        if mode == .scam { lines += [ScamWords.title(verdict) + ": " + ScamWords.subtitle(verdict), advice] }
        lines.append(title)
        if !shortAnswer.isEmpty { lines.append(shortAnswer) }
        for (index, step) in cleanSteps.enumerated() { lines.append("\(index + 1). \(step)") }
        if mode == .scam {
            for reason in shownReasons { lines.append("- \(reason)") }
            if !shownToDo.isEmpty { lines.append(T("scam.todo") + ":") }
            for (index, item) in shownToDo.enumerated() { lines.append("\(index + 1). \(item)") }
        }
        if !shownAskWhom.isEmpty { lines.append(shownAskWhom) }
        if !unsure.isEmpty { lines.append(unsure) }
        lines.append("")
        lines.append(footer)
        return lines.joined(separator: "\n")
    }
}

/// Ein gespeicherter Zettel: Frage und Antwort. Fotos werden nie gespeichert, nur ihre Anzahl.
struct Zettel: Codable, Identifiable, Equatable, Sendable {
    var id: UUID
    var date: Date
    var mode: AskMode
    var question: String
    var photoCount: Int
    var note: HelperNote
    /// Woher die geprüfte Nachricht kam (nur Betrugs-Check).
    var source: MessageSource?
    /// Fassung vor „Nochmal einfacher“ oder „Ausführlicher“, damit nichts verloren geht. Fehlt bei älteren Zetteln.
    var previous: HelperNote?

    init(id: UUID = UUID(), date: Date = .now, mode: AskMode, question: String, photoCount: Int, note: HelperNote, source: MessageSource? = nil) {
        self.id = id
        self.date = date
        self.mode = mode
        self.question = question
        self.photoCount = photoCount
        self.note = note
        self.source = source
        self.previous = nil
    }
}

/// Zettel eines Tages (für „Antworten“, nach Tagen gruppiert).
struct ZettelDay: Identifiable, Equatable {
    /// Beginn des Tages (Mitternacht im Kalender des iPhones).
    let day: Date
    var notes: [Zettel]
    var id: Date { day }
}

extension Array where Element == Zettel {
    /// Nach Tagen gruppiert, neuester Tag zuerst; innerhalb eines Tages neueste zuerst.
    func groupedByDay(calendar: Calendar = TextLanguage.calendar) -> [ZettelDay] {
        var days: [ZettelDay] = []
        for zettel in sorted(by: { $0.date > $1.date }) {
            let day = calendar.startOfDay(for: zettel.date)
            if let last = days.indices.last, days[last].day == day {
                days[last].notes.append(zettel)
            } else {
                days.append(ZettelDay(day: day, notes: [zettel]))
            }
        }
        return days
    }

    /// Suche in Überschrift, Frage und Kurzantwort (ohne Groß-/Kleinschreibung und Akzente);
    /// `onlyChecks` zeigt nur Betrugs-Checks.
    func matching(_ search: String, onlyChecks: Bool) -> [Zettel] {
        let words = search.split(whereSeparator: \.isWhitespace).map(String.init)
        return filter { zettel in
            if onlyChecks && zettel.mode != .scam { return false }
            guard !words.isEmpty else { return true }
            let haystack = [zettel.note.title, zettel.question, zettel.note.shortAnswer].joined(separator: " ")
            return words.allSatisfy { haystack.range(of: $0, options: [.caseInsensitive, .diacriticInsensitive]) != nil }
        }
    }
}
