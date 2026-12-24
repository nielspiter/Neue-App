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
    /// Art der Arbeit: "closed" (Rechnen, Lücken, kurze Antworten), "open" (Aufsatz, freier Text), "mixed".
    var workType: String = "closed"
    /// Ob die erwachsene Person die geschätzten Punkte bestätigt hat (nur auf dem Gerät, nicht von der KI).
    var pointsConfirmed: Bool = false
    /// Sprach- und Textkorrektur: jeder Fehler mit Verbesserung und Regel (fehlt bei älteren Arbeiten).
    var textReview: TextReview?
    /// Antwort auf eine Rückfrage zum Ergebnis („Warum ist das falsch?“); leer ohne Rückfrage.
    var answer: String = ""

    enum CodingKeys: String, CodingKey {
        case isSchoolwork = "is_schoolwork", subject, topic, levelGuess = "level_guess", tasks
        case pointsPrinted = "points_printed", strengths, practiceFocus = "practice_focus", practice
        case summaryChild = "summary_child", summaryAdult = "summary_adult", legibility, note
        case workType = "work_type", pointsConfirmed = "points_confirmed", textReview = "text_review", answer
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        isSchoolwork = try c.decode(Bool.self, forKey: .isSchoolwork)
        subject = try c.decodeIfPresent(String.self, forKey: .subject) ?? "other"
        topic = try c.decodeIfPresent(String.self, forKey: .topic) ?? ""
        levelGuess = try c.decodeIfPresent(String.self, forKey: .levelGuess) ?? ""
        tasks = try c.decodeIfPresent([TaskResult].self, forKey: .tasks) ?? []
        pointsPrinted = try c.decodeIfPresent(Bool.self, forKey: .pointsPrinted) ?? false
        strengths = try c.decodeIfPresent([String].self, forKey: .strengths) ?? []
        practiceFocus = try c.decodeIfPresent([String].self, forKey: .practiceFocus) ?? []
        practice = try c.decodeIfPresent([PracticeItem].self, forKey: .practice) ?? []
        summaryChild = try c.decodeIfPresent(String.self, forKey: .summaryChild) ?? ""
        summaryAdult = try c.decodeIfPresent(String.self, forKey: .summaryAdult) ?? ""
        legibility = try c.decodeIfPresent(String.self, forKey: .legibility) ?? "good"
        note = try c.decodeIfPresent(String.self, forKey: .note) ?? ""
        workType = try c.decodeIfPresent(String.self, forKey: .workType) ?? "closed"
        pointsConfirmed = try c.decodeIfPresent(Bool.self, forKey: .pointsConfirmed) ?? false
        textReview = try? c.decodeIfPresent(TextReview.self, forKey: .textReview)
        answer = try c.decodeIfPresent(String.self, forKey: .answer) ?? ""
    }

    /// Text zum Anzeigen: nur, wenn die KI wirklich einen Text des Lernenden geprüft hat.
    var shownTextReview: TextReview? {
        guard let textReview, textReview.present, !textReview.originalText.isEmpty else { return nil }
        return textReview
    }

    /// Aufsatz oder freier Text: Rotstift gibt Hinweise, aber keine Note.
    var isOpenWork: Bool { workType == "open" }

    /// Aufgaben, bei denen die KI unsicher war und die noch niemand bestätigt hat.
    var tasksToCheck: [Int] { tasks.indices.filter { tasks[$0].needsCheck } }

    /// Ob ein Notenvorschlag gezeigt werden darf. Gründe dagegen siehe `GradeHold`.
    var gradeHold: GradeHold? {
        if isOpenWork { return .openWork }
        if !tasksToCheck.isEmpty { return .needsCheck(tasksToCheck.count) }
        // Alles aus der Wertung genommen: Eine Note aus null Punkten wäre immer die schlechteste.
        if pointsMax <= 0 { return .nothingGraded }
        if !pointsPrinted && !pointsConfirmed { return .estimatedPoints }
        return nil
    }

    var pointsAwarded: Double { tasks.filter { !$0.needsCheck && !$0.excluded }.reduce(0) { $0 + max(0, min($1.pointsAwarded, $1.pointsMax)) } }
    var pointsMax: Double { tasks.filter { !$0.excluded }.reduce(0) { $0 + max(0, $1.pointsMax) } }

    /// Anteil der erreichten Punkte in Prozent (0 bis 100).
    var percent: Double {
        guard pointsMax > 0 else { return 0 }
        return min(100, max(0, pointsAwarded / pointsMax * 100))
    }

    /// Nur entschiedene Aufgaben zählen; offene (unsicher gelesene) zählen weder als richtig noch als falsch.
    var correctCount: Int { tasks.filter { !$0.needsCheck && !$0.excluded && $0.verdict == .correct }.count }
    var mistakes: [TaskResult] { tasks.filter { !$0.needsCheck && !$0.excluded && $0.verdict != .correct } }
    /// Aus der Wertung genommene Aufgaben (unlesbar, „ohne diese Aufgabe werten“).
    var excludedCount: Int { tasks.filter(\.excluded).count }
    var openCount: Int { tasks.filter(\.needsCheck).count }
    /// Grundmenge für alle Zählungen „x von y“: alle Aufgaben außer den nicht gewerteten (Messlatte Nr. 37).
    var gradedCount: Int { tasks.count - excludedCount }

    /// Brauchbar heißt: Schularbeit erkannt und mindestens eine Aufgabe mit Punkten. Nicht gewertete Aufgaben zählen hier mit:
    /// Nimmt ein Erwachsener alles aus der Wertung, bleibt es trotzdem eine erkannte Schularbeit.
    var isUsable: Bool { isSchoolwork && tasks.contains { $0.pointsMax > 0 } }

    var subjectKind: Subject { Subject(rawValue: subject) ?? .other }

    /// Antwort auf eine Rückfrage übernehmen, ohne die Arbeitskopie zu ersetzen (Rotstift-P2): Entscheidungen über
    /// Lesungen, geänderte Punkte und bestätigte Höchstpunkte bleiben, neu ist nur die Antwort.
    func merging(reply: CorrectionAnalysis) -> CorrectionAnalysis {
        var merged = self
        merged.answer = reply.answer
        return merged
    }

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
    /// Denkfrage fürs Kind vor der Erklärung (Astra 2-b); leer bei älteren Ergebnissen.
    var thinkQuestion: String = ""
    /// Tipp nach der Denkfrage, vor der Lösung (Astra 2-b vollständig); leer bei älteren Ergebnissen.
    var hintChild: String = ""
    var noteAdult: String
    /// "sure" oder "check" (Handschrift unklar, Bewertung Ermessenssache).
    var certainty: String = "sure"
    /// Was schwer zu lesen war, wörtlich wie gelesen; leer, wenn alles lesbar war.
    var readingNote: String = ""
    /// Von der erwachsenen Person geprüft oder geändert (nur auf dem Gerät).
    var confirmed: Bool = false
    /// Von der erwachsenen Person als „unlesbar“ markiert: bleibt offen, die Note bleibt gesperrt.
    var unreadable: Bool = false
    /// „Ohne diese Aufgabe werten“: zählt weder für Punkte noch für die Note, wird überall als „nicht gewertet“ genannt.
    var excluded: Bool = false
    /// Wo die Antwort auf dem Blatt steht (für die Korrekturzeichen auf dem Foto); fehlt bei älteren Arbeiten → keine Marke.
    var mark: TaskMark?

    var id: String { number + question }

    /// „Aufgabe 3“; ohne lesbare Nummer nur „Aufgabe“.
    var label: String { T("task.number", number).trimmingCharacters(in: .whitespaces) }

    enum CodingKeys: String, CodingKey {
        case number, question, studentAnswer = "student_answer", correctAnswer = "correct_answer", verdictRaw = "verdict"
        case pointsAwarded = "points_awarded", pointsMax = "points_max", errorType = "error_type"
        case explanationChild = "explanation_child", thinkQuestion = "think_question_child", hintChild = "hint_child", noteAdult = "note_adult"
        case certainty, readingNote = "reading_note", confirmed, unreadable, excluded, mark
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        number = try c.decodeIfPresent(String.self, forKey: .number) ?? ""
        question = try c.decodeIfPresent(String.self, forKey: .question) ?? ""
        studentAnswer = try c.decodeIfPresent(String.self, forKey: .studentAnswer) ?? ""
        correctAnswer = try c.decodeIfPresent(String.self, forKey: .correctAnswer) ?? ""
        verdictRaw = try c.decodeIfPresent(String.self, forKey: .verdictRaw) ?? "wrong"
        pointsAwarded = try c.decodeIfPresent(Double.self, forKey: .pointsAwarded) ?? 0
        pointsMax = try c.decodeIfPresent(Double.self, forKey: .pointsMax) ?? 0
        errorType = try c.decodeIfPresent(String.self, forKey: .errorType) ?? "none"
        explanationChild = try c.decodeIfPresent(String.self, forKey: .explanationChild) ?? ""
        thinkQuestion = try c.decodeIfPresent(String.self, forKey: .thinkQuestion) ?? ""
        hintChild = try c.decodeIfPresent(String.self, forKey: .hintChild) ?? ""
        noteAdult = try c.decodeIfPresent(String.self, forKey: .noteAdult) ?? ""
        certainty = try c.decodeIfPresent(String.self, forKey: .certainty) ?? "sure"
        readingNote = try c.decodeIfPresent(String.self, forKey: .readingNote) ?? ""
        confirmed = try c.decodeIfPresent(Bool.self, forKey: .confirmed) ?? false
        unreadable = try c.decodeIfPresent(Bool.self, forKey: .unreadable) ?? false
        excluded = try c.decodeIfPresent(Bool.self, forKey: .excluded) ?? false
        // Ungültige oder fehlende Position (Seite 0, Werte außerhalb 0…1): keine Marke, nie ein Fehler beim Laden.
        mark = (try? c.decodeIfPresent(TaskMark.self, forKey: .mark))?.flatMap { $0.isValid ? $0 : nil }
    }

    /// Muss noch von einem Menschen geprüft werden. Solange das so ist, ist die Aufgabe „offen“:
    /// kein Haken, kein Kreuz, keine Punkte, keine Fehlerursache, nicht in Fehler-Sammlung oder Lernstand.
    var needsCheck: Bool { !excluded && (unreadable || (!confirmed && (certainty == "check" || !readingNote.isEmpty))) }

    /// Offene Aufgabe entscheiden: richtig (volle Punkte) oder falsch (0 Punkte).
    mutating func decide(correct: Bool) {
        unreadable = false
        excluded = false
        verdictRaw = correct ? Verdict.correct.rawValue : Verdict.wrong.rawValue
        pointsAwarded = correct ? pointsMax : 0
        if correct { errorType = ErrorType.none.rawValue }
        confirmed = true
    }

    /// Die Stelle ist auch für Menschen nicht lesbar: bleibt offen, die Note bleibt gesperrt.
    mutating func markUnreadable() {
        unreadable = true
        excluded = false
        confirmed = false
    }

    /// Unlesbare Stelle aus der Wertung nehmen: Note aus den übrigen Aufgaben, mit Vermerk.
    mutating func exclude() {
        excluded = true
        unreadable = false
        confirmed = true
    }

    /// Punkte ändern: bleiben zwischen 0 und Höchstpunkten; das Urteil folgt den Punkten.
    mutating func setPoints(_ value: Double) {
        pointsAwarded = min(max(value, 0), pointsMax)
        confirmed = true
        unreadable = false
        excluded = false
        if pointsMax > 0 {
            if pointsAwarded >= pointsMax { verdictRaw = Verdict.correct.rawValue }
            else if pointsAwarded > 0 { verdictRaw = Verdict.partly.rawValue }
            else if verdict != .unanswered { verdictRaw = Verdict.wrong.rawValue }
        }
    }

    var verdict: Verdict { Verdict(rawValue: verdictRaw) ?? .wrong }
    var errorKind: ErrorType { ErrorType(rawValue: errorType) ?? .none }
}

/// Position der Schülerantwort auf dem Blatt: Seite ab 1, Mitte der Antwort als Anteil von Breite und Höhe (0 bis 1),
/// dazu der rechte Rand der Antwort `xEnd` (Rotstift-D7: Zeichen-Spalte rechts neben allen Antworten). `xEnd` wird
/// tolerant gelesen: fehlt (ältere Arbeiten), ist ungültig, außerhalb 0…1 oder links von `x` → gleich `x`.
struct TaskMark: Codable, Equatable {
    var page: Int
    var x: Double
    var y: Double
    var xEnd: Double

    init(page: Int, x: Double, y: Double, xEnd: Double? = nil) {
        self.page = page
        self.x = x
        self.y = y
        self.xEnd = TaskMark.cleanEnd(xEnd, x: x)
    }

    enum CodingKeys: String, CodingKey {
        case page, x, y, xEnd = "x_end"
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let page = try c.decode(Int.self, forKey: .page)
        let x = try c.decode(Double.self, forKey: .x)
        let y = try c.decode(Double.self, forKey: .y)
        // Ein kaputter rechter Rand macht die Marke nie ungültig: dann gilt er wie x.
        let end: Double? = try? c.decodeIfPresent(Double.self, forKey: .xEnd)
        self.init(page: page, x: x, y: y, xEnd: end)
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(page, forKey: .page)
        try c.encode(x, forKey: .x)
        try c.encode(y, forKey: .y)
        try c.encode(xEnd, forKey: .xEnd)
    }

    /// Rechter Rand nur, wenn er eine endliche Zahl in 0…1 ist und nicht links von `x` liegt; sonst `x`.
    static func cleanEnd(_ end: Double?, x: Double) -> Double {
        guard let end, end.isFinite, (0...1).contains(end), end >= x else { return x }
        return end
    }

    var isValid: Bool { page >= 1 && (0...1).contains(x) && (0...1).contains(y) }
    /// Index der Seite in der Liste der Fotos (0 = erste Seite).
    var pageIndex: Int { page - 1 }
}

struct PracticeItem: Codable, Equatable {
    var question: String
    var hint: String
    var answer: String
}

/// Warum (noch) keine Note gezeigt wird.
enum GradeHold: Equatable {
    /// Aufsatz oder freier Text: nur Hinweise, keine Note.
    case openWork
    /// Einige Aufgaben muss ein Mensch erst prüfen.
    case needsCheck(Int)
    /// Höchstpunkte standen nicht auf dem Blatt und sind nur geschätzt.
    case estimatedPoints
    /// Alle Aufgaben sind aus der Wertung genommen.
    case nothingGraded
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

    /// Gewählter Filter, solange es die Auswahl noch gibt: Bei nur einem Lernprofil (oder einem weggefallenen Profil)
    /// ist das Filter-Menü weg, dann darf auch kein alter Filter mehr Arbeiten verstecken.
    static func effectiveFilter(_ filter: Learner?, count: Int) -> Learner? {
        guard let filter, count > 1, allCases.prefix(count).contains(filter) else { return nil }
        return filter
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
    /// Alle geschwärzten Seiten so, wie sie zur Auswertung gingen (JPEG, Reihenfolge des Blatts), als Liste gespeichert.
    /// Nur auf dem iPhone; damit lassen sich Lesungen später in der Mappe am Blatt prüfen (Rotstift-P4).
    @Attribute(.externalStorage) var pagesData: Data?
    /// Schon gestellte Rückfragen zu dieser Arbeit (im Ergebnis und in der Mappe zusammen).
    var asksUsed: Int = 0
    /// Letzte Rückfrage; die Antwort steht in `analysis.answer`.
    var lastQuestion: String = ""
    var pointsAwarded: Double = 0
    var pointsMax: Double = 0
    /// Noch offene (unsicher gelesene) Aufgaben. Solange es welche gibt, zählt die Arbeit nicht im Lernstand.
    var openTasks: Int = 0
    /// Nicht gewertete Aufgaben (Vermerk in Mappe, Lernstand, PDF).
    var excludedTasks: Int = 0
    /// Erledigte Übungsaufgaben als Komma-Liste der Nummern (0, 1, 2).
    var practiceDoneRaw: String = ""
    var discussedAt: Date?
    var understoodAt: Date?
    var repeatedAt: Date?

    init(analysis: CorrectionAnalysis, photo: Data?, learner: Learner, pages: [Data] = []) {
        self.subjectRaw = analysis.subject
        self.topic = analysis.topic
        self.learnerRaw = learner.rawValue
        self.analysisData = try? JSONEncoder().encode(analysis)
        self.photo = photo
        self.pagesData = Correction.encodePages(pages)
        self.pointsAwarded = analysis.pointsAwarded
        self.pointsMax = analysis.pointsMax
        self.openTasks = analysis.openCount
        self.excludedTasks = analysis.excludedCount
    }

    var analysis: CorrectionAnalysis? {
        analysisData.flatMap { try? JSONDecoder().decode(CorrectionAnalysis.self, from: $0) }
    }

    /// Gespeicherte Seiten (leer bei älteren Arbeiten, die nur die Vorschau haben).
    var pages: [Data] {
        get { pagesData.flatMap { try? PropertyListDecoder().decode([Data].self, from: $0) } ?? [] }
        set { pagesData = Correction.encodePages(newValue) }
    }

    /// Ob die gesendeten Seiten gespeichert sind (ältere Arbeiten haben nur die kleine Vorschau von Seite 1).
    var hasStoredPages: Bool { pagesData != nil && !pages.isEmpty }

    /// Was „Blatt ansehen“ zeigt: alle Seiten, bei älteren Arbeiten wenigstens die Vorschau.
    var sheetPages: [Data] {
        let stored = pages
        if !stored.isEmpty { return stored }
        return photo.map { [$0] } ?? []
    }

    /// Rückfragen, die zu dieser Arbeit noch möglich sind (gleiche Zahl wie im Ergebnis).
    var asksLeft: Int { max(0, FolderAsk.perWork - asksUsed) }

    static func encodePages(_ pages: [Data]) -> Data? {
        guard !pages.isEmpty else { return nil }
        let encoder = PropertyListEncoder()
        encoder.outputFormat = .binary
        return try? encoder.encode(pages)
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

    /// Neue Fassung nach dem Ändern von Punkten speichern.
    func update(_ analysis: CorrectionAnalysis) {
        analysisData = try? JSONEncoder().encode(analysis)
        pointsAwarded = analysis.pointsAwarded
        pointsMax = analysis.pointsMax
        openTasks = analysis.openCount
        excludedTasks = analysis.excludedCount
    }

    /// Ergebnis steht fest (keine offene Aufgabe): nur dann zählt die Arbeit in Lernstand und Durchschnitt.
    var isSettled: Bool { openTasks == 0 }

    /// Zählt in Schnitt, Verlauf und Vergleich: Ergebnis steht fest, es gibt gewertete Punkte und es ist kein Aufsatz oder
    /// freier Text (dafür gibt Margino Hinweise, keine Note).
    var countsForProgress: Bool {
        guard isSettled, pointsMax > 0 else { return false }
        return !(analysis?.isOpenWork ?? false)
    }

    /// „12. Dez. · 14 von 20 Punkten“; ohne feste Punkte steht statt der Zahlen, woran es liegt.
    var metaLine: String {
        let day = createdAt.shortDay
        if !isSettled { return day + " · " + T("state.open.read") }
        if !countsForProgress { return day + " · " + T("row.hints") }
        return T("detail.meta", day, pointsAwarded.points, pointsMax.points)
    }

    /// Notenvorschlag, wenn einer gezeigt werden darf.
    var grade: Grade? {
        guard analysis?.gradeHold == nil else { return nil }
        return GradingScale.current.grade(percent: percent, passMark: GradingScale.currentPassMark)
    }

    var practiceCount: Int { analysis?.practice.count ?? 0 }
    var practiceOpen: Int { max(0, practiceCount - practiceDone.count) }
}

/// Sprach- und Textkorrektur wie von einer guten Lehrkraft: Original, Fehler, Verbesserung, bessere Fassung.
struct TextReview: Codable, Equatable {
    var present: Bool
    var language: String
    var originalText: String
    var correctedText: String
    var improvedText: String
    var corrections: [TextCorrection]
    var levelFeedback: String

    enum CodingKeys: String, CodingKey {
        case present, language, originalText = "original_text", correctedText = "corrected_text"
        case improvedText = "improved_text", corrections, levelFeedback = "level_feedback"
    }

    init(present: Bool, language: String, originalText: String, correctedText: String, improvedText: String,
         corrections: [TextCorrection], levelFeedback: String) {
        self.present = present
        self.language = language
        self.originalText = originalText
        self.correctedText = correctedText
        self.improvedText = improvedText
        self.corrections = corrections
        self.levelFeedback = levelFeedback
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        present = try c.decodeIfPresent(Bool.self, forKey: .present) ?? false
        language = try c.decodeIfPresent(String.self, forKey: .language) ?? ""
        originalText = try c.decodeIfPresent(String.self, forKey: .originalText) ?? ""
        correctedText = try c.decodeIfPresent(String.self, forKey: .correctedText) ?? ""
        improvedText = try c.decodeIfPresent(String.self, forKey: .improvedText) ?? ""
        corrections = try c.decodeIfPresent([TextCorrection].self, forKey: .corrections) ?? []
        levelFeedback = try c.decodeIfPresent(String.self, forKey: .levelFeedback) ?? ""
    }

    /// Fehler nach Art gezählt, häufigste zuerst (für "Das übst du als Nächstes").
    var kindCounts: [(TextCorrection.Kind, Int)] {
        let counts = Dictionary(grouping: corrections.map(\.errorKind), by: { $0 }).mapValues(\.count)
        let sorted = counts.sorted { a, b in a.value == b.value ? a.key.rawValue < b.key.rawValue : a.value > b.value }
        return sorted.map { ($0.key, $0.value) }
    }

    /// Bereiche im Originaltext, die als Fehler markiert werden (in Reihenfolge, ohne Überlappung).
    func markedRanges() -> [(range: Range<String.Index>, correction: TextCorrection)] {
        var result: [(range: Range<String.Index>, correction: TextCorrection)] = []
        var searchStart = originalText.startIndex
        for correction in corrections where !correction.original.isEmpty {
            let found = wordRange(of: correction.original, from: searchStart) ?? wordRange(of: correction.original, from: originalText.startIndex)
            guard let range = found, !result.contains(where: { $0.range.overlaps(range) }) else { continue }
            result.append((range: range, correction: correction))
            if range.lowerBound >= searchStart { searchStart = range.upperBound }
        }
        return result.sorted { $0.range.lowerBound < $1.range.lowerBound }
    }

    /// Fundstelle als ganzes Wort ("go" nicht in "good"); sonst die erste Fundstelle überhaupt.
    private func wordRange(of needle: String, from start: String.Index) -> Range<String.Index>? {
        var lower = start
        var fallback: Range<String.Index>?
        while lower < originalText.endIndex,
              let range = originalText.range(of: needle, range: lower..<originalText.endIndex) {
            if fallback == nil { fallback = range }
            let before = range.lowerBound > originalText.startIndex ? originalText[originalText.index(before: range.lowerBound)] : " "
            let after = range.upperBound < originalText.endIndex ? originalText[range.upperBound] : " "
            if !before.isLetter && !after.isLetter { return range }
            lower = originalText.index(after: range.lowerBound)
        }
        return fallback
    }
}

struct TextCorrection: Codable, Equatable, Hashable {
    var original: String
    var corrected: String
    var kind: String
    var explanation: String
    var rule: String

    enum Kind: String, CaseIterable {
        case spelling, grammar, wordChoice = "word_choice", wordOrder = "word_order", punctuation, capitalization, tense, style

        var title: String { T("text.kind.\(rawValue)") }
    }

    var errorKind: Kind { Kind(rawValue: kind) ?? .grammar }
}
