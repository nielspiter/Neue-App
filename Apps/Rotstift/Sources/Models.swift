import Foundation
import SwiftData
import PhotoCore

/// Antwort der KI (Format im Proxy unter recipes/correction.ts).
struct CorrectionAnalysis: Codable, Equatable {
    var isSchoolwork: Bool
    var subject: String
    var topic: String
    var levelGuess: String
    var tasks: [TaskResult]
    var pointsPrinted: Bool
    var strengths: [String]
    var practiceFocus: [String]
    var practice: [PracticeItem]
    var summaryChild: String
    var summaryAdult: String
    var legibility: String
    var note: String

    enum CodingKeys: String, CodingKey {
        case isSchoolwork = "is_schoolwork", subject, topic, levelGuess = "level_guess", tasks
        case pointsPrinted = "points_printed", strengths, practiceFocus = "practice_focus", practice
        case summaryChild = "summary_child", summaryAdult = "summary_adult", legibility, note
    }

    var pointsAwarded: Double { tasks.reduce(0) { $0 + max(0, min($1.pointsAwarded, $1.pointsMax)) } }
    var pointsMax: Double { tasks.reduce(0) { $0 + max(0, $1.pointsMax) } }

    /// Anteil der erreichten Punkte in Prozent (0 bis 100).
    var percent: Double {
        guard pointsMax > 0 else { return 0 }
        return min(100, max(0, pointsAwarded / pointsMax * 100))
    }

    var correctCount: Int { tasks.filter { $0.verdict == .correct }.count }
    var mistakes: [TaskResult] { tasks.filter { $0.verdict != .correct } }

    /// Brauchbar heißt: Schularbeit erkannt und mindestens eine Aufgabe mit Punkten.
    var isUsable: Bool { isSchoolwork && !tasks.isEmpty && pointsMax > 0 }

    var subjectKind: Subject { Subject(rawValue: subject) ?? .other }

    /// Häufigste Fehlerart dieser Arbeit (ohne "keine").
    var mainErrorType: ErrorType? {
        let counts = Dictionary(grouping: mistakes.map(\.errorKind).filter { $0 != .none }, by: { $0 }).mapValues(\.count)
        return counts.max { a, b in a.value == b.value ? a.key.rawValue > b.key.rawValue : a.value < b.value }?.key
    }
}

struct TaskResult: Codable, Equatable, Identifiable {
    var number: String
    var question: String
    var studentAnswer: String
    var correctAnswer: String
    var verdictRaw: String
    var pointsAwarded: Double
    var pointsMax: Double
    var errorType: String
    var explanationChild: String
    var noteAdult: String

    var id: String { number + question }

    enum CodingKeys: String, CodingKey {
        case number, question, studentAnswer = "student_answer", correctAnswer = "correct_answer", verdictRaw = "verdict"
        case pointsAwarded = "points_awarded", pointsMax = "points_max", errorType = "error_type"
        case explanationChild = "explanation_child", noteAdult = "note_adult"
    }

    var verdict: Verdict { Verdict(rawValue: verdictRaw) ?? .wrong }
    var errorKind: ErrorType { ErrorType(rawValue: errorType) ?? .none }
}

struct PracticeItem: Codable, Equatable {
    var question: String
    var hint: String
    var answer: String
}

enum Verdict: String {
    case correct, partly, wrong, unanswered
}

enum Subject: String, CaseIterable {
    case math, german, english, french, science, social, other

    var title: String { T("subject.\(rawValue)") }

    var symbol: String {
        switch self {
        case .math: return "function"
        case .german: return "textformat.abc"
        case .english: return "globe.europe.africa.fill"
        case .french: return "bubble.left.and.bubble.right.fill"
        case .science: return "leaf.fill"
        case .social: return "building.columns.fill"
        case .other: return "book.closed.fill"
        }
    }
}

enum ErrorType: String, CaseIterable {
    case none, careless, calculation, understanding, spelling, grammar, incomplete, method

    var title: String { T("error.\(rawValue)") }

    var symbol: String {
        switch self {
        case .none: return "checkmark"
        case .careless: return "eye.trianglebadge.exclamationmark"
        case .calculation: return "plus.forwardslash.minus"
        case .understanding: return "lightbulb"
        case .spelling: return "character.cursor.ibeam"
        case .grammar: return "text.word.spacing"
        case .incomplete: return "ellipsis.rectangle"
        case .method: return "arrow.triangle.branch"
        }
    }

    /// Kurzer Rat für Erwachsene, was bei dieser Fehlerart hilft.
    var advice: String { T("error.\(rawValue).advice") }
}

/// Lernprofil ohne Namen: ein Tier-Symbol pro Kind bzw. Klasse. So werden keine Namen von Kindern gespeichert.
enum Learner: String, CaseIterable, Identifiable {
    case hare, tortoise, bird, fish, cat, dog

    var id: String { rawValue }
    var title: String { T("learner.\(rawValue)") }
    var symbol: String { "\(rawValue).fill" }

    static let countKey = "rotstift.learners"

    /// Wie viele Lernprofile benutzt werden (1 bis 6, eingestellt im Profil).
    static var active: [Learner] {
        let count = UserDefaults.standard.integer(forKey: countKey)
        return Array(allCases.prefix(min(max(count, 1), allCases.count)))
    }
}

/// Schritte der Nachbereitung einer Arbeit.
enum FollowUpStep: Int, CaseIterable {
    case discuss = 0, understand, practice, repeatLater
}

/// Eine korrigierte Arbeit mit Nachbereitung. Liegt nur auf dem iPhone.
@Model
final class Correction {
    var id: UUID = UUID()
    var createdAt: Date = Date()
    var subjectRaw: String = "other"
    var topic: String = ""
    var learnerRaw: String = "hare"
    var analysisData: Data?
    @Attribute(.externalStorage) var photo: Data?
    var pointsAwarded: Double = 0
    var pointsMax: Double = 0
    /// Erledigte Übungsaufgaben als Komma-Liste der Nummern (0, 1, 2).
    var practiceDoneRaw: String = ""
    var discussedAt: Date?
    var understoodAt: Date?
    var repeatedAt: Date?

    init(analysis: CorrectionAnalysis, photo: Data?, learner: Learner) {
        self.subjectRaw = analysis.subject
        self.topic = analysis.topic
        self.learnerRaw = learner.rawValue
        self.analysisData = try? JSONEncoder().encode(analysis)
        self.photo = photo
        self.pointsAwarded = analysis.pointsAwarded
        self.pointsMax = analysis.pointsMax
    }

    var analysis: CorrectionAnalysis? {
        analysisData.flatMap { try? JSONDecoder().decode(CorrectionAnalysis.self, from: $0) }
    }

    var subject: Subject { Subject(rawValue: subjectRaw) ?? .other }
    var learner: Learner { Learner(rawValue: learnerRaw) ?? .hare }

    var percent: Double {
        guard pointsMax > 0 else { return 0 }
        return min(100, max(0, pointsAwarded / pointsMax * 100))
    }

    var practiceDone: Set<Int> {
        get { Set(practiceDoneRaw.split(separator: ",").compactMap { Int($0) }) }
        set { practiceDoneRaw = newValue.sorted().map(String.init).joined(separator: ",") }
    }

    var practiceCount: Int { analysis?.practice.count ?? 0 }
    var practiceOpen: Int { max(0, practiceCount - practiceDone.count) }
}
