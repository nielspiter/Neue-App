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

        enum CodingKeys: String, CodingKey {
            case date, kind, description, isEstimated = "is_estimated"
            case basis, periodAmount = "period_amount", periodUnit = "period_unit", quote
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
        }

        /// Der Zeitraum ist brauchbar, um auf dem Gerät zu rechnen.
        var hasPeriod: Bool { periodAmount >= 1 && ["days", "weeks", "months"].contains(periodUnit) }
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

/// Ein gespeicherter Brief mit Frist und Fahrplan ("Vorgang"). Liegt nur auf dem iPhone.
@Model
final class LetterCase {
    var id: UUID = UUID()
    var createdAt: Date = Date()
    var sender: String = ""
    var senderKind: String = "other"
    var subject: String = ""
    var analysisData: Data?
    /// Fotos der Seiten (verkleinert), nur lokal.
    @Attribute(.externalStorage) var pagesData: Data?
    /// Frist; vom Nutzer änderbar.
    var deadline: Date?
    var deadlineConfirmed: Bool = false
    /// Tag, an dem der Brief angekommen ist (Beginn der Frist), vom Nutzer bestätigt.
    var receivedAt: Date?
    /// So viele Schritte des Fahrplans sind erledigt.
    var completedSteps: Int = 0
    var closedAt: Date?
    var remindersOn: Bool = true
    /// Eigene Notiz (z. B. "Am 3.12. angerufen, Frau Meier").
    var notes: String = ""

    init(analysis: LetterAnalysis, pages: [Data], receivedAt: Date? = nil) {
        self.sender = analysis.sender.name
        self.senderKind = analysis.sender.kind
        self.subject = analysis.subject
        self.analysisData = try? JSONEncoder().encode(analysis)
        self.pagesData = try? JSONEncoder().encode(pages)
        self.receivedAt = receivedAt
        let plan = DeadlineRules.plan(for: analysis, receivedAt: receivedAt)
        self.deadline = plan.date
        self.deadlineConfirmed = !plan.isEstimated
    }

    var analysis: LetterAnalysis? {
        analysisData.flatMap { try? JSONDecoder().decode(LetterAnalysis.self, from: $0) }
    }

    var pages: [Data] {
        pagesData.flatMap { try? JSONDecoder().decode([Data].self, from: $0) } ?? []
    }

    var steps: [LetterAnalysis.Step] { analysis?.steps ?? [] }

    var isClosed: Bool { closedAt != nil }

    /// Frist ist nur vorgeschlagen (Ankunftstag nicht bestätigt): überall „voraussichtlich“ und neutral zeigen.
    var deadlineIsOpen: Bool { deadline != nil && !deadlineConfirmed }

    var urgency: Urgency { analysis?.urgencyLevel ?? .medium }

    /// Titel für Listen, z. B. "Steuerbescheid 2025".
    var title: String { subject.isEmpty ? sender : subject }
}
