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
    /// Zwischen diesen beiden Nummern fehlt eine, und dort liegt ein schwarzer Balken (von der App gefunden, nicht von der KI).
    var missed: [[String]] = []

    enum CodingKeys: String, CodingKey {
        case isSchoolwork = "is_schoolwork", subject, topic, levelGuess = "level_guess", tasks
        case pointsPrinted = "points_printed", strengths, practiceFocus = "practice_focus", practice
        case summaryChild = "summary_child", summaryAdult = "summary_adult", legibility, note
        case workType = "work_type", pointsConfirmed = "points_confirmed", textReview = "text_review", answer, missed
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
        missed = (try? c.decodeIfPresent([[String]].self, forKey: .missed)) ?? []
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

    /// Neues Ergebnis der KI: Aufgaben, deren Urteil nicht zur eigenen Prüfung passt, warten auf einen Menschen.
    /// Schon offene bleiben, wie sie sind.
    /// `bars`: schwarze Balken je Seite des gesendeten Fotos. Was darunter liegen kann, wartet immer auf einen Menschen.
    func rechecked(bars: [[CGRect]] = []) -> CorrectionAnalysis {
        var checked = self
        func isDecided(_ task: TaskResult) -> Bool { task.confirmed || task.excluded || task.unreadable }
        for index in tasks.indices where !isOpenWork && !tasks[index].needsCheck && !isDecided(tasks[index]) {
            checked.tasks[index].doubtRaw = AnswerCheck.doubt(about: tasks[index]).rawValue
        }
        let covered = Set(CoveredTasks.find(tasks, bars: bars) + tasks.indices.filter { tasks[$0].isCovered })
        for index in covered where !isDecided(tasks[index]) && checked.tasks[index].doubt == .none {
            checked.tasks[index].doubtRaw = TaskResult.Doubt.covered.rawValue
        }
        if !isOpenWork { checked.missed = CoveredTasks.missed(tasks, bars: bars) }
        return checked
    }

    /// Eine unsichere Stelle wurde entschieden (richtig, falsch oder ohne Wertung) und ist nicht mehr offen.
    var hasDecidedReading: Bool { tasks.contains { $0.confirmed && $0.wasUnsure && !$0.needsCheck } }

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
    /// Warum die App die Aufgabe selbst offen gestellt hat: Das Urteil der KI passt nicht zur eigenen Prüfung
    /// (nur auf dem Gerät, nicht von der KI; fehlt bei älteren Arbeiten).
    var doubtRaw: String = ""
    /// Gewählte Lesart, die sich nicht sicher einsetzen oder beurteilen ließ (nur auf dem Gerät; fehlt bei älteren Arbeiten).
    var chosenReading: String = ""
    /// Vermerk zur Entscheidung, siehe `Remark` (nur auf dem Gerät; fehlt bei älteren Arbeiten).
    private(set) var remarkRaw: String = ""
    /// Die KI sagt, dass ein schwarzer Balken einen Teil der Aufgabe verdeckt (fehlt bei älteren Arbeiten).
    var isCovered: Bool = false
    /// Gelesene Antwort zum Anzeigen; ohne Antwort „Verdeckt“ oder „Nicht bearbeitet“.
    var answerText: String {
        guard studentAnswer.isEmpty else { return studentAnswer }
        return isCovered || doubt == .covered ? T("task.covered") : T("task.noAnswer")
    }
    /// Wo die Antwort auf dem Blatt steht (für die Korrekturzeichen auf dem Foto); fehlt bei älteren Arbeiten → keine Marke.
    var mark: TaskMark?

    var id: String { number + question }

    enum Doubt: String {
        case none = ""
        /// Selbst nachgerechnet: Urteil oder Lösung der KI passen nicht zum eigenen Ergebnis.
        case computed
        /// Antwort und Lösung sind gleich, trotzdem nicht als richtig gewertet (nicht nachgerechnet).
        case same
        /// Gleicher Wert, nur anders geschrieben („6/8“ und „3/4“), trotzdem nicht als richtig gewertet.
        case sameValue
        /// Antwort und Lösung sind verschieden, trotzdem als richtig gewertet (nicht nachgerechnet).
        case differs
        /// Die Aufgabe lässt sich verschieden lesen, und die Antwort oder Lösung passt nicht zur üblichen Lesart („6 : 1/2 = 3“).
        case unclear
        /// Ein schwarzer Balken der Schwärzung liegt über der Stelle.
        case covered
    }

    var doubt: Doubt { Doubt(rawValue: doubtRaw) ?? .none }

    /// „Aufgabe 3“; ohne lesbare Nummer nur „Aufgabe“.
    var label: String { T("task.number", number).trimmingCharacters(in: .whitespaces) }

    enum CodingKeys: String, CodingKey {
        case number, question, studentAnswer = "student_answer", correctAnswer = "correct_answer", verdictRaw = "verdict"
        case pointsAwarded = "points_awarded", pointsMax = "points_max", errorType = "error_type"
        case explanationChild = "explanation_child", thinkQuestion = "think_question_child", hintChild = "hint_child", noteAdult = "note_adult"
        case certainty, readingNote = "reading_note", confirmed, unreadable, excluded, doubtRaw = "doubt", mark, isCovered = "covered"
        case chosenReading = "chosen_reading", remarkRaw = "remark"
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
        doubtRaw = (try? c.decodeIfPresent(String.self, forKey: .doubtRaw)) ?? ""
        chosenReading = (try? c.decodeIfPresent(String.self, forKey: .chosenReading)) ?? ""
        remarkRaw = (try? c.decodeIfPresent(String.self, forKey: .remarkRaw)) ?? ""
        isCovered = (try? c.decodeIfPresent(Bool.self, forKey: .isCovered)) ?? false
        // Ungültige oder fehlende Position (Seite 0, Werte außerhalb 0…1): keine Marke, nie ein Fehler beim Laden.
        mark = (try? c.decodeIfPresent(TaskMark.self, forKey: .mark))?.flatMap { $0.isValid ? $0 : nil }
    }

    /// Muss noch von einem Menschen geprüft werden. Solange das so ist, ist die Aufgabe „offen“:
    /// kein Haken, kein Kreuz, keine Punkte, keine Fehlerursache, nicht in Fehler-Sammlung oder Lernstand.
    var needsCheck: Bool { !excluded && (unreadable || (!confirmed && wasUnsure)) }

    /// Die KI war unsicher oder ihr Urteil passte nicht zur eigenen Prüfung (gilt auch noch nach der Entscheidung).
    var wasUnsure: Bool { certainty == "check" || !readingNote.isEmpty || doubt != .none }

    /// Offene Aufgabe entscheiden: richtig (volle Punkte) oder falsch (0 Punkte). Passt eine Lesart aus dem Hinweis zur
    /// Entscheidung, ist sie die Antwort; sonst bleibt die gelesene stehen, mit Vermerk.
    mutating func decide(correct: Bool) {
        settle(answer: ReadingChoice.answer(for: self, correct: correct), correct: correct)
    }

    /// „Was steht da?“ beantwortet: Die gewählte Lesart kommt in die Antwort, das Urteil folgt aus ihr. Lässt sie sich nicht
    /// sicher einsetzen oder beurteilen, bleibt die Aufgabe offen und zeigt die gewählte Lesart.
    mutating func decide(reading: String) {
        let answer = ReadingChoice.answer(with: reading, for: self)
        if let answer, let correct = AnswerCheck.judge(answer, for: self) {
            if answer == studentAnswer && isPartlyOpen && !correct { return decidePartly() }
            return settle(answer: answer, correct: correct)
        }
        // Genau so hat die KI gelesen und geurteilt, nichts spricht dagegen.
        if let answer, answer == studentAnswer, doubt == .none {
            if isPartlyOpen { return decidePartly() }
            return settle(answer: answer, correct: verdict == .correct)
        }
        if let answer { studentAnswer = answer }
        chosenReading = reading
        confirmed = false
        unreadable = false
        excluded = false
    }

    /// Die KI hat Teilpunkte vergeben, sie stehen als dritte Wahl neben „richtig“ und „falsch“.
    var isPartlyOpen: Bool { needsCheck && verdict == .partly && pointsAwarded > 0 && pointsAwarded < pointsMax }

    /// Teilpunkte der KI übernehmen.
    mutating func decidePartly() {
        guard verdict == .partly else { return }
        remarkRaw = ""
        confirmed = true
        unreadable = false
        excluded = false
    }

    /// Text, Zeichen und Punkte aus einer Angabe; Liste, Mappe und PDF lesen alle von hier. Die Lösung bleibt immer die gelesene.
    private mutating func settle(answer: String, correct: Bool) {
        let before = self
        studentAnswer = answer
        unreadable = false
        excluded = false
        verdictRaw = correct ? Verdict.correct.rawValue : Verdict.wrong.rawValue
        pointsAwarded = correct ? pointsMax : 0
        if correct { errorType = ErrorType.none.rawValue }
        confirmed = true
        let contradicts = AnswerCheck.contradictsSolution(self)
        if contradicts { doubtRaw = Doubt.computed.rawValue }
        // Erklärung, Tipp und Fehlerart der KI galten dem alten Urteil, der alten Lesart oder einer Lösung, die nicht stimmt.
        if (before.verdict == .correct) != correct || studentAnswer != before.studentAnswer || contradicts {
            explanationChild = ""
            thinkQuestion = ""
            hintChild = ""
            noteAdult = ""
            errorType = ErrorType.none.rawValue
        }
        let judged = AnswerCheck.judge(answer, for: self)
        if correct {
            remark = judged == false || (judged == nil && (before.verdict != .correct || !chosenReading.isEmpty)) ? .right : .none
        } else {
            remark = judged == true || (judged == nil && before.verdict == .correct) ? .wrong : .none
        }
    }

    /// Vermerk, wenn die Entscheidung nicht zum gelesenen Text passt.
    enum Remark: String {
        case none = ""
        /// Als richtig bestätigt, obwohl etwas anderes gelesen wurde.
        case right
        /// Von Hand als falsch gewertet, obwohl das Richtige gelesen wurde.
        case wrong
    }

    private(set) var remark: Remark {
        get { Remark(rawValue: remarkRaw) ?? .none }
        set { remarkRaw = newValue.rawValue }
    }

    /// Was zur gelesenen Antwort dazugehört, damit Text und Zeichen sich nie wortlos widersprechen (Ergebnis, Mappe, PDF, Kind).
    var remarks: [String] {
        guard !excluded else { return [] }
        var list = chosenReading.isEmpty ? [] : [T("reading.chosen", chosenReading)]
        // Nie zugleich „von Hand als falsch“: Der Wert stimmt ja, nur die verlangte Form fehlt.
        if !needsCheck, verdict != .correct, let form = RequiredForm.missing(in: self) { return list + [form.note] }
        if !needsCheck && remark != .none { list.append(T("remark.\(remark.rawValue)")) }
        return list
    }

    /// Die Lösung der KI widerspricht der eigenen Rechnung: Sie gilt nirgends als richtig.
    var isSolutionDoubtful: Bool { doubt == .computed && AnswerCheck.contradictsSolution(self) }

    /// „Richtig ist 56“ oder der Hinweis, dass die Lösung der KI nicht zur Rechnung passt.
    var solutionText: String { isSolutionDoubtful ? T("remark.solution", correctAnswer) : T("task.right.is", correctAnswer) }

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
            let judged = AnswerCheck.judge(studentAnswer, for: self)
            remark = verdict == .correct && judged == false ? .right : verdict == .wrong && judged == true ? .wrong : .none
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

    private static let lastKey = "rotstift.learner.last"

    /// Zuletzt beim Ergebnis gewähltes Lernprofil merken; `nil` vergisst es.
    static func remember(_ learner: Learner?, defaults: UserDefaults = .standard) {
        defaults.set(learner?.rawValue, forKey: lastKey)
    }

    /// Vorschlag für die nächste Arbeit: das zuletzt gewählte Profil, solange es noch benutzt wird, sonst das erste.
    static func suggested(active: [Learner] = Learner.active, defaults: UserDefaults = .standard) -> Learner {
        let last = defaults.string(forKey: lastKey).flatMap(Learner.init(rawValue:))
        if let last, active.contains(last) { return last }
        return active.first ?? .hare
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

    /// Eine gelöschte Arbeit zurückholen, mit derselben Kennung und demselben Datum.
    init(_ backup: WorkBackup) {
        id = backup.id
        createdAt = backup.createdAt
        subjectRaw = backup.subjectRaw
        topic = backup.topic
        learnerRaw = backup.learnerRaw
        analysisData = backup.analysisData
        photo = backup.photo
        pagesData = backup.pagesData
        asksUsed = backup.asksUsed
        lastQuestion = backup.lastQuestion
        pointsAwarded = backup.pointsAwarded
        pointsMax = backup.pointsMax
        openTasks = backup.openTasks
        excludedTasks = backup.excludedTasks
        practiceDoneRaw = backup.practiceDoneRaw
        discussedAt = backup.discussedAt
        understoodAt = backup.understoodAt
        repeatedAt = backup.repeatedAt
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

    /// Stelle eines Fehlers im Originaltext; `index` ist die Nummer in `corrections`.
    typealias Spot = (range: Range<String.Index>, correction: TextCorrection, index: Int)

    /// Bereiche im Originaltext, die als Fehler markiert werden (in Reihenfolge, ohne Überlappung), nur ganze Wörter.
    /// Kommt ein Wort mehrmals vor („das das“), gilt die Stelle, die zum berichtigten Text passt; sonst die nächste freie.
    func markedRanges() -> [Spot] {
        var result: [Spot] = []
        var searchStart = originalText.startIndex
        for (index, correction) in corrections.enumerated() where !correction.original.isEmpty {
            let free = TextReview.wholeWords(correction.original, in: originalText)
                .filter { range in !result.contains { $0.range.overlaps(range) } }
            let fits = free.map { contextFit($0, correction.corrected) }
            let best = free.indices.filter { fits[$0] == fits.max() }.map { free[$0] }
            guard let range = best.first(where: { $0.lowerBound >= searchStart }) ?? best.first else { continue }
            result.append((range: range, correction: correction, index: index))
            if range.lowerBound >= searchStart { searchStart = range.upperBound }
        }
        return result.sorted { $0.range.lowerBound < $1.range.lowerBound }
    }

    /// Wie gut die Verbesserung an dieser Stelle zum berichtigten Text passt: mit beiden Nachbarwörtern 2, mit einem 1, sonst 0.
    private func contextFit(_ range: Range<String.Index>, _ corrected: String) -> Int {
        guard !correctedText.isEmpty else { return 0 }
        let before = originalText[..<range.lowerBound]
        let after = originalText[range.upperBound...]
        let left = String(before.suffix(from: before.dropLast().lastIndex(where: \.isWhitespace) ?? before.startIndex)
            .drop(while: \.isWhitespace))
        let right = String(after.prefix(upTo: after.dropFirst().firstIndex(where: \.isWhitespace) ?? after.endIndex))
        func found(_ text: String) -> Bool { !TextReview.wholeWords(text, in: correctedText).isEmpty }
        if found(left + corrected + right) { return 2 }
        return found(left + corrected) || found(corrected + right) ? 1 : 0
    }

    /// Alle Fundstellen als ganzes Wort („go“ nicht in „good“). Beginnt oder endet die Stelle mit einem Satzzeichen, darf dort
    /// ein Buchstabe anschließen.
    static func wholeWords(_ needle: String, in text: String) -> [Range<String.Index>] {
        func isWord(_ character: Character?) -> Bool { character.map { $0.isLetter || $0.isNumber } ?? false }
        var result: [Range<String.Index>] = []
        var from = text.startIndex
        while !needle.isEmpty, from < text.endIndex, let range = text.range(of: needle, range: from..<text.endIndex) {
            let cutsLeft = isWord(needle.first) && isWord(text[..<range.lowerBound].last)
            let cutsRight = isWord(needle.last) && isWord(text[range.upperBound...].first)
            if !cutsLeft && !cutsRight { result.append(range) }
            from = text.index(after: range.lowerBound)
        }
        return result
    }

    /// Ein Satz des Textes mit allen gefundenen Fehlern darin.
    struct Sentence: Equatable {
        let original: String
        let fixed: String
        /// Nummern in `corrections`.
        let corrections: [Int]
    }

    private static func sentences(_ text: String) -> [Range<String.Index>] {
        var result: [Range<String.Index>] = []
        text.enumerateSubstrings(in: text.startIndex..., options: .bySentences) { _, range, _, _ in result.append(range) }
        return result
    }

    /// Alle Sätze mit Fehlern. Die Lösung ist der Satz aus dem berichtigten Text; passt der nicht sicher dazu, steht jede
    /// Verbesserung genau an ihrer Stelle.
    func fixedSentences() -> [Sentence] {
        let spots = markedRanges()
        let sentences = TextReview.sentences(originalText)
        let whole = TextReview.sentences(correctedText).map { correctedText[$0].trimmingCharacters(in: .whitespacesAndNewlines) }
        var result: [Sentence] = []
        for (number, range) in sentences.enumerated() {
            let inside = spots.filter { range.lowerBound <= $0.range.lowerBound && $0.range.upperBound <= range.upperBound }
            guard !inside.isEmpty else { continue }
            var fixed = ""
            var cursor = range.lowerBound
            for spot in inside {
                fixed += String(originalText[cursor..<spot.range.lowerBound])
                fixed += spot.correction.corrected
                cursor = spot.range.upperBound
            }
            fixed += String(originalText[cursor..<range.upperBound])
            // Fällt ein Wort ganz weg, bleibt keine doppelte Lücke stehen.
            fixed = fixed.replacingOccurrences(of: " {2,}", with: " ", options: .regularExpression)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            // Gleich viele Sätze und alle genannten Verbesserungen darin: Dann ist es derselbe Satz, auch mit Fehlern, die die KI
            // nur einmal genannt hat („ein guter hund“).
            if whole.count == sentences.count, inside.allSatisfy({ spot in
                let new = spot.correction.corrected.trimmingCharacters(in: .whitespaces)
                return new.isEmpty || !TextReview.wholeWords(new, in: whole[number]).isEmpty
            }) { fixed = whole[number] }
            result.append(Sentence(
                original: originalText[range].trimmingCharacters(in: .whitespacesAndNewlines),
                fixed: fixed,
                corrections: inside.map(\.index)))
        }
        return result
    }

    /// Texte, die ein Kind sehen darf, bevor es nach der Lösung fragt.
    func childSafe(_ texts: [String]) -> [String] { texts.filter { !$0.isEmpty && !revealsSolution($0) } }

    /// Verrät der Text eine Verbesserung? Gesucht werden nur die Wörter, die im Original des Fehlers nicht stehen.
    func revealsSolution(_ text: String) -> Bool {
        func words(_ text: String) -> [String] {
            text.lowercased().components(separatedBy: CharacterSet.alphanumerics.inverted).filter { !$0.isEmpty }
        }
        let shown = Set(words(text))
        return corrections.contains { item in
            let new = Set(words(item.corrected)).subtracting(words(item.original))
            if new.isEmpty { return !item.corrected.isEmpty && text.lowercased().contains(item.corrected.lowercased()) }
            return !new.isDisjoint(with: shown)
        }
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
