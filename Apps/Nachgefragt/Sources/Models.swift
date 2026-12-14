import Foundation

/// Art der Frage: normale Frage oder Betrugs-Check. Wert geht als `mode` an das Rezept `askhelper`.
enum AskMode: String, Codable, Sendable {
    case question
    case scam
}

/// Wann die KI auf Fachleute verweist (`careful_topic`).
enum CarefulTopic: String, Sendable {
    case none, health, money, law, emergency
}

/// Stempel des Betrugs-Checks (`scam.verdict`).
enum ScamVerdict: String, Sendable {
    case none, caution, unclear, likelyHarmless = "likely_harmless"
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
    var spoken: String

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
        case mode, title, steps, more, unsure, scam, spoken
        case shortAnswer = "short_answer"
        case carefulTopic = "careful_topic"
        case askWhom = "ask_whom"
    }

    init(
        mode: String = "question", title: String, shortAnswer: String, steps: [String] = [], more: String = "",
        carefulTopic: String = "none", askWhom: String = "", unsure: String = "", scam: ScamPart = ScamPart(), spoken: String = ""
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
        self.spoken = spoken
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
        spoken = try c.decodeIfPresent(String.self, forKey: .spoken) ?? ""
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

    /// Text zum Vorlesen: das Feld `spoken`, sonst Überschrift, Kurzantwort und Schritte.
    var readAloudText: String {
        let spokenText = spoken.trimmingCharacters(in: .whitespacesAndNewlines)
        if !spokenText.isEmpty { return spokenText }
        var parts = [title, shortAnswer]
        for (index, step) in cleanSteps.enumerated() { parts.append("\(index + 1). \(step)") }
        return parts.filter { !$0.isEmpty }.joined(separator: "\n")
    }

    /// Text zum Weiterschicken an die Vertrauensperson (ohne Fotos, ohne Server).
    func shareText(question: String, intro: String, footer: String) -> String {
        var lines: [String] = [intro]
        let asked = question.trimmingCharacters(in: .whitespacesAndNewlines)
        if !asked.isEmpty { lines.append("„\(asked)“") }
        lines.append("")
        lines.append(title)
        if !shortAnswer.isEmpty { lines.append(shortAnswer) }
        for (index, step) in cleanSteps.enumerated() { lines.append("\(index + 1). \(step)") }
        for reason in scam.reasons where !reason.isEmpty { lines.append("- \(reason)") }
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

    init(id: UUID = UUID(), date: Date = .now, mode: AskMode, question: String, photoCount: Int, note: HelperNote) {
        self.id = id
        self.date = date
        self.mode = mode
        self.question = question
        self.photoCount = photoCount
        self.note = note
    }
}

/// Zettel eines Tages (für „Meine Zettel“, nach Tagen gruppiert).
struct ZettelDay: Identifiable, Equatable {
    /// Beginn des Tages (Mitternacht im Kalender des iPhones).
    let day: Date
    var notes: [Zettel]
    var id: Date { day }
}

extension Array where Element == Zettel {
    /// Nach Tagen gruppiert, neuester Tag zuerst; innerhalb eines Tages neueste zuerst.
    func groupedByDay(calendar: Calendar = .current) -> [ZettelDay] {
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
