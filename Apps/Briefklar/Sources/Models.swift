import Foundation
import SwiftData

/// Antwort der KI (Format im Proxy unter recipes/letter.ts).
struct LetterAnalysis: Codable, Equatable {
    var isLetter: Bool
    var sender: Sender
    var subject: String
    var letterDate: String
    var letterType: String
    var summary: String
    var keyPoints: [String]
    var deadline: Deadline
    var urgency: String
    var amounts: [Amount]
    var references: [Reference]
    var steps: [Step]
    var reply: Reply
    var terms: [Term]
    var help: HelpAdvice
    var note: String
    /// Warnzeichen für einen gefälschten Brief laut KI (fehlt bei älteren Briefen).
    var scamSignsRaw: [String]?
    /// Antwort auf eine Rückfrage zum Brief (fehlt ohne Rückfrage).
    var answerRaw: String?
    var answer: String { answerRaw?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "" }
    /// Das Wichtigste in einem Satz, und was passiert, wenn man nichts tut (fehlen bei älteren Briefen).
    var inOneSentenceRaw: String?
    var ifIgnoredRaw: String?
    /// Weitere Fristen im selben Brief (z. B. Einspruch neben der Zahlung), je mit eigener Stelle und Rechnung.
    var otherDeadlinesRaw: [Deadline]?
    var otherDeadlines: [Deadline] { (otherDeadlinesRaw ?? []).filter { $0.kind != "none" } }
    /// Alle Fristen, die wichtigste zuerst.
    var allDeadlines: [Deadline] { [deadline] + otherDeadlines }

    var inOneSentence: String { inOneSentenceRaw?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "" }
    var ifIgnored: String { ifIgnoredRaw?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "" }

    enum CodingKeys: String, CodingKey {
        case scamSignsRaw = "scam_signs", inOneSentenceRaw = "in_one_sentence", ifIgnoredRaw = "if_ignored", answerRaw = "answer"
        case otherDeadlinesRaw = "other_deadlines"
        case isLetter = "is_letter", sender, subject, letterDate = "letter_date", letterType = "letter_type"
        case summary, keyPoints = "key_points", deadline, urgency, amounts, references, steps, reply, terms, help, note
    }

    struct Sender: Codable, Equatable {
        var name: String
        var kind: String
    }

    struct Deadline: Codable, Equatable {
        var date: String
        var kind: String
        var description: String
        var isEstimated: Bool
        /// Wovon die Frist abhängt: "fixed_date", "after_receipt", "after_letter_date" oder "none".
        var basis: String = "fixed_date"
        /// Zeitraum, z. B. 1 Monat oder 14 Tage (0, wenn ein festes Datum genannt ist).
        var periodAmount: Double = 0
        /// "days", "weeks", "months" oder "none".
        var periodUnit: String = "none"
        /// Die Stelle im Brief, wörtlich.
        var quote: String = ""
        /// Was zu tun ist, in wenigen Wörtern („412 € zahlen“). Fehlt bei älteren Briefen.
        var action: String = ""

        enum CodingKeys: String, CodingKey {
            case date, kind, description, isEstimated = "is_estimated"
            case basis, periodAmount = "period_amount", periodUnit = "period_unit", quote, action
        }

        init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            date = try c.decodeIfPresent(String.self, forKey: .date) ?? ""
            kind = try c.decodeIfPresent(String.self, forKey: .kind) ?? "none"
            description = try c.decodeIfPresent(String.self, forKey: .description) ?? ""
            isEstimated = try c.decodeIfPresent(Bool.self, forKey: .isEstimated) ?? false
            basis = try c.decodeIfPresent(String.self, forKey: .basis) ?? (kind == "none" ? "none" : "fixed_date")
            periodAmount = try c.decodeIfPresent(Double.self, forKey: .periodAmount) ?? 0
            periodUnit = try c.decodeIfPresent(String.self, forKey: .periodUnit) ?? "none"
            quote = try c.decodeIfPresent(String.self, forKey: .quote) ?? ""
            action = try c.decodeIfPresent(String.self, forKey: .action) ?? ""
        }

        /// Der Zeitraum ist brauchbar, um auf dem Gerät zu rechnen.
        var hasPeriod: Bool { periodAmount >= 1 && periodAmount <= 1000 && ["days", "weeks", "months"].contains(periodUnit) }
        /// Uhrzeit eines Termins, wenn sie eindeutig im Satz steht.
        var time: ClockTime? { kind == "appear" && basis == "fixed_date" ? ClockTime.find(in: quote) : nil }
        /// Die Stelle im Brief fehlt: dann rechnet die App keine Zahl (Messlatte Nr. 38).
        var hasQuote: Bool { !quote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }

    struct Amount: Codable, Equatable, Hashable {
        var label: String
        var value: Double
        var currency: String
        /// Unsicher gelesen: erst am Brief prüfen (fehlt bei älteren Briefen).
        var uncertain: Bool? = nil
        var isUncertain: Bool { uncertain == true }
    }

    struct Reference: Codable, Equatable, Hashable {
        var label: String
        var value: String
        /// Unsicher gelesen: nicht zum Kopieren anbieten, bis am Brief bestätigt.
        var uncertain: Bool? = nil
        var isUncertain: Bool { uncertain == true }
    }

    struct Step: Codable, Equatable, Hashable {
        var title: String
        var detail: String
    }

    struct Reply: Codable, Equatable {
        var needed: Bool
        var subject: String
        var body: String

        /// Betreff und Text zusammen, zum Kopieren.
        var fullText: String {
            [subject.isEmpty ? "" : "Betreff: \(subject)", body].filter { !$0.isEmpty }.joined(separator: "\n\n")
        }
    }

    struct Term: Codable, Equatable, Hashable {
        var term: String
        var meaning: String
    }

    struct HelpAdvice: Codable, Equatable {
        var level: String
        var topic: String
        var reason: String
    }

    /// Brauchbar heißt: Ein Brief wurde erkannt und erklärt.
    var isUsable: Bool { isLetter && !summary.isEmpty }

    /// Ordnet die Fristen: zuerst die nächste kommende, dann vergangene, dann unklare. So geht keine frühere Frist unter,
    /// und eine genannte, aber unklare Frist wird nicht als „keine Frist“ gezeigt.
    func earliestDeadlineFirst(receivedAt: Date?, country: String, now: Date = .now) -> LetterAnalysis {
        guard !otherDeadlines.isEmpty else { return self }
        func rank(_ deadline: Deadline) -> (Int, Date) {
            let plan = DeadlineRules.plan(for: deadline, letterDate: dateOfLetter, senderKind: sender.kind,
                                          receivedAt: receivedAt, country: country, now: now)
            if let date = plan.date { return (Letters.daysLeft(until: date, now: now) >= 0 ? 0 : 1, date) }
            return (plan.missingQuote || plan.noPeriod ? 2 : 3, .distantFuture)
        }
        let ranked = allDeadlines.enumerated().map { (index: $0.offset, deadline: $0.element, rank: rank($0.element)) }
        let sorted = ranked.sorted { a, b in
            if a.rank.0 != b.rank.0 { return a.rank.0 < b.rank.0 }
            if a.rank.1 != b.rank.1 { return a.rank.1 < b.rank.1 }
            return a.index < b.index
        }.map { $0.deadline }
        var result = self
        result.deadline = sorted[0]
        result.otherDeadlinesRaw = Array(sorted.dropFirst()).filter { $0.kind != "none" }
        return result
    }

    var urgencyLevel: Urgency { Urgency(rawValue: urgency) ?? .medium }
    /// Frist laut KI (nur Rückfall, wenn auf dem Gerät nicht gerechnet werden kann).
    var deadlineDate: Date? { Letters.parseDay(deadline.date) }
    var dateOfLetter: Date? { Letters.parseDay(letterDate) }
}

enum Urgency: String, CaseIterable, Comparable {
    case low, medium, high

    private var order: Int {
        switch self {
        case .low: return 0
        case .medium: return 1
        case .high: return 2
        }
    }

    static func < (lhs: Urgency, rhs: Urgency) -> Bool { lhs.order < rhs.order }
}

/// Eine Rückfrage mit Antwort, zum Brief gespeichert.
struct AskedQuestion: Codable, Equatable, Hashable {
    var question: String
    var answer: String
}

/// Angefangener Antwortbrief. Bleibt beim Brief gespeichert, bis der Nutzer eine andere Vorlage wählt.
struct ReplyDraft: Codable, Equatable {
    var kind: String
    var recipient: String
    var subject: String
    var body: String
}

/// Eine Frist mit festem Tag, wie sie Start, Liste und Erinnerungen brauchen.
struct DueDate: Equatable {
    var kind: String
    var date: Date
    /// Ankunftstag oder Datum noch nicht bestätigt.
    var isOpen: Bool
    /// Uhrzeit, nur bei Terminen.
    var time: ClockTime?
    /// Der Satz im Brief dazu.
    var quote: String = ""

    var isAppointment: Bool { kind == "appear" }
}

/// Ein gespeicherter Brief mit Fristen und Schritten. Liegt nur auf dem iPhone.
@Model
final class LetterCase {
    var id: UUID = UUID()
    var createdAt: Date = Date()
    var sender: String = ""
    var senderKind: String = "other"
    var subject: String = ""
    var analysisData: Data?
    /// Fotos der Seiten (geschwärzt und verkleinert), nur lokal.
    @Attribute(.externalStorage) var pagesData: Data?
    /// Wichtigste Frist; vom Nutzer änderbar.
    var deadline: Date?
    var deadlineConfirmed: Bool = false
    /// Der Nutzer hat das Datum selbst gesetzt: nicht mehr neu rechnen.
    var deadlineManual: Bool = false
    /// Tag, an dem der Brief angekommen ist (Beginn der Frist), vom Nutzer bestätigt.
    var receivedAt: Date?
    /// Land, dessen Regeln beim Speichern galten (leer bei älteren Briefen).
    var country: String = ""
    /// So viele Schritte sind erledigt.
    var completedSteps: Int = 0
    var closedAt: Date?
    /// Der Nutzer möchte erinnert werden. Ob wirklich etwas geplant ist, sagt `ReminderState`.
    var remindersOn: Bool = true
    /// Eigene Notiz (z. B. "Am 3.12. angerufen, Frau Meier").
    var notes: String = ""
    /// Fundstellen der Fristsätze auf den Fotos ([QuoteSpot?], Reihenfolge wie `allDeadlines`).
    var spotsData: Data?
    var questionsData: Data?
    var draftData: Data?
    /// Unsicher gelesene Werte, die der Nutzer am Brief bestätigt hat.
    var checkedData: Data?

    init(analysis: LetterAnalysis, pages: [Data], receivedAt: Date? = nil, country: String = Letters.country) {
        let now = Date()
        self.createdAt = now
        self.sender = analysis.sender.name
        self.senderKind = analysis.sender.kind
        self.subject = analysis.subject
        // Die nächste Frist mit festem Tag steht vorn, damit Ergebnis, Liste und Erinnerung dieselbe zeigen.
        let ordered = analysis.earliestDeadlineFirst(receivedAt: receivedAt, country: country, now: now)
        self.analysisData = try? JSONEncoder().encode(ordered)
        self.pagesData = try? JSONEncoder().encode(pages)
        self.receivedAt = receivedAt
        self.country = country
        let plan = DeadlineRules.plan(for: ordered, receivedAt: receivedAt, country: country, now: now)
        self.deadline = plan.date
        self.deadlineConfirmed = !plan.isEstimated
    }

    private func decoded<Value: Decodable>(_ type: Value.Type, _ data: Data?) -> Value? {
        data.flatMap { try? JSONDecoder().decode(type, from: $0) }
    }

    var analysis: LetterAnalysis? { decoded(LetterAnalysis.self, analysisData) }
    var pages: [Data] { decoded([Data].self, pagesData) ?? [] }

    var spots: [QuoteSpot?]? {
        get { decoded([QuoteSpot?].self, spotsData) }
        set { spotsData = newValue.flatMap { try? JSONEncoder().encode($0) } }
    }
    var questions: [AskedQuestion] {
        get { decoded([AskedQuestion].self, questionsData) ?? [] }
        set { questionsData = try? JSONEncoder().encode(newValue) }
    }
    var draft: ReplyDraft? {
        get { decoded(ReplyDraft.self, draftData) }
        set { draftData = newValue.flatMap { try? JSONEncoder().encode($0) } }
    }
    var checkedValues: Set<String> {
        get { decoded(Set<String>.self, checkedData) ?? [] }
        set { checkedData = try? JSONEncoder().encode(newValue) }
    }

    var steps: [LetterAnalysis.Step] { analysis?.steps ?? [] }

    var isClosed: Bool { closedAt != nil }

    /// Land für Regeln: das beim Speichern gültige.
    var rulesCountry: String { country.isEmpty ? Letters.country : country }

    /// Rechnung zu einer Frist dieses Briefs. Als „heute“ gilt der Tag des Speicherns: Sonst wanderte die geschätzte
    /// Frist mit jedem Tag weiter und passte nicht mehr zur gespeicherten.
    func rule(for deadline: LetterAnalysis.Deadline, in analysis: LetterAnalysis) -> DeadlineRules.Plan {
        DeadlineRules.plan(for: deadline, letterDate: analysis.dateOfLetter, senderKind: analysis.sender.kind,
                           receivedAt: receivedAt, country: rulesCountry, now: createdAt)
    }

    /// Die Frist, die am Ankunftstag hängt (die wichtigste zuerst). `nil`, wenn keine davon abhängt oder der Nutzer den Tag selbst gesetzt hat.
    func receiptDeadline(in analysis: LetterAnalysis) -> LetterAnalysis.Deadline? {
        guard !isClosed, !deadlineManual else { return nil }
        return analysis.allDeadlines.first { rule(for: $0, in: analysis).asksForReceipt }
    }

    /// Ändert sich dieser Text, müssen die Mitteilungen neu geplant werden.
    var reminderKey: String { dueDates.map { "\(Letters.dayString($0.date))\($0.isOpen)" }.joined() + (isClosed ? "x" : "") }

    /// Uhrzeit des Haupttermins. Hat der Nutzer den Tag selbst gesetzt, gilt die Uhrzeit aus dem Brief nicht mehr sicher.
    var mainTime: ClockTime? { deadlineManual ? nil : analysis?.deadline.time }

    /// Alle Fristen mit Tag: die wichtigste (vom Nutzer änderbar) und die weiteren aus dem Brief.
    var dueDates: [DueDate] {
        guard let analysis else { return deadline.map { [DueDate(kind: "other", date: $0, isOpen: !deadlineConfirmed)] } ?? [] }
        var result: [DueDate] = []
        if let deadline {
            result.append(DueDate(kind: analysis.deadline.kind, date: deadline, isOpen: !deadlineConfirmed,
                                  time: deadlineManual ? nil : analysis.deadline.time, quote: analysis.deadline.quote))
        }
        for other in analysis.otherDeadlines {
            let plan = rule(for: other, in: analysis)
            if let date = plan.date { result.append(DueDate(kind: other.kind, date: date, isOpen: plan.isEstimated, time: other.time, quote: other.quote)) }
        }
        return result
    }

    /// Die nächste Frist, die noch nicht vorbei ist; sind alle vorbei, die letzte.
    func nextDue(now: Date = .now) -> DueDate? {
        let sorted = dueDates.sorted { $0.date < $1.date }
        return sorted.first { Letters.daysLeft(until: $0.date, now: now) >= 0 } ?? sorted.last
    }

    func add(question: String, answer: String) {
        let asked = AskedQuestion(question: question, answer: answer)
        if !questions.contains(asked) { questions.append(asked) }
    }

    /// Schritt abhaken; mit dem letzten ist der Brief erledigt.
    func completeStep() {
        completedSteps = min(completedSteps + 1, steps.count)
        if completedSteps >= steps.count { close() }
    }

    func undoStep() { completedSteps = max(0, completedSteps - 1) }

    func close() { closedAt = .now }

    func reopen() {
        closedAt = nil
        completedSteps = min(completedSteps, max(0, steps.count - 1))
    }

    /// Frist von Hand setzen. Bleibt der Tag gleich, ist er damit bestätigt; nur ein offener Ankunftstag bleibt offen.
    func setDeadline(_ date: Date?) {
        guard let date else {
            deadline = nil
            deadlineConfirmed = true
            deadlineManual = true
            return
        }
        if let old = deadline, Calendar.current.isDate(old, inSameDayAs: date), !deadlineManual {
            let waitsForReceipt = analysis.map { rule(for: $0.deadline, in: $0).asksForReceipt && receivedAt == nil } ?? false
            if !waitsForReceipt { deadlineConfirmed = true }
            return
        }
        deadline = date
        deadlineConfirmed = true
        deadlineManual = true
    }

    /// Ankunftstag bestätigen: rechnet die Frist neu, außer der Nutzer hat sie selbst gesetzt.
    func confirmReceipt(_ day: Date) {
        receivedAt = day
        guard !deadlineManual, let analysis else { return }
        let plan = rule(for: analysis.deadline, in: analysis)
        guard let date = plan.date else { return }
        deadline = date
        deadlineConfirmed = !plan.isEstimated
    }

    /// Was oben auf der Seite steht: ein Tag, „unklar“ (Brief nennt eine Frist, die App kann sie nicht rechnen) oder keine Frist.
    enum MainDeadline: Equatable {
        case dated(Date)
        case missingQuote
        case noPeriod
        case none
    }

    var mainDeadline: MainDeadline {
        if let deadline { return .dated(deadline) }
        guard !deadlineManual, let analysis else { return .none }
        let plan = rule(for: analysis.deadline, in: analysis)
        if plan.missingQuote { return .missingQuote }
        return plan.noPeriod ? .noPeriod : .none
    }

    /// Der Brief nennt wohl eine Frist, die App kann sie aber nicht rechnen.
    var isUnclear: Bool { mainDeadline == .missingQuote || mainDeadline == .noPeriod }

    /// Frist ist nur vorgeschlagen (Ankunftstag nicht bestätigt): überall „geschätzt“ und neutral zeigen.
    var deadlineIsOpen: Bool { deadline != nil && !deadlineConfirmed }

    var urgency: Urgency { analysis?.urgencyLevel ?? .medium }

    /// Titel für Listen, z. B. "Steuerbescheid 2025".
    var title: String { subject.isEmpty ? sender : subject }
}
