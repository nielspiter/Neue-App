import Foundation

/// Antwort auf eine Prüfungsfrage. Angekreuztes als Originalplatz in der Fragensammlung (unabhängig von Mischung und Sprache).
struct ExamAnswer: Codable, Equatable, Sendable {
    var picks: [Int] = []
    var number: Double?
    var isEmpty: Bool { picks.isEmpty && number == nil }
}

/// Laufende Übungsprüfung. Wird nach jeder Änderung gespeichert, damit ein Neustart der App keine Antworten kostet;
/// die Zeit läuft dabei weiter (gerechnet ab `start`).
struct ExamDraft: Codable, Equatable, Sendable {
    let kind: ExamKind
    let start: Date
    /// Fragen in Prüfungsreihenfolge und je Frage die Reihenfolge der Antworten.
    let questionIDs: [String]
    let order: [String: [Int]]
    var answers: [String: ExamAnswer] = [:]
    var marked: Set<String> = []
    var index = 0

    init(kind: ExamKind, questions: [Question], start: Date) {
        self.kind = kind
        self.start = start
        questionIDs = questions.map(\.id)
        order = Dictionary(questions.map { q in (q.id, q.answers.enumerated().map { $1.origin ?? $0 }) }, uniquingKeysWith: { a, _ in a })
    }

    var rules: ExamRules { ExamRules(kind) }
    var end: Date { start.addingTimeInterval(TimeInterval(rules.minutes * 60)) }
    func secondsLeft(now: Date) -> Int { max(0, Int(end.timeIntervalSince(now).rounded(.up))) }
    func isTimeUp(now: Date) -> Bool { secondsLeft(now: now) == 0 }

    func answer(_ id: String) -> ExamAnswer { answers[id] ?? ExamAnswer() }
    var answeredCount: Int { questionIDs.filter { !answer($0).isEmpty }.count }
    var openCount: Int { questionIDs.count - answeredCount }

    /// Antwort an- oder abwählen (Originalplatz).
    mutating func toggle(_ origin: Int, in id: String) {
        var a = answer(id)
        if let i = a.picks.firstIndex(of: origin) { a.picks.remove(at: i) } else { a.picks = (a.picks + [origin]).sorted() }
        answers[id] = a.isEmpty ? nil : a
    }

    mutating func setNumber(_ value: Double?, in id: String) {
        answers[id] = value == nil ? nil : ExamAnswer(picks: [], number: value)
    }

    mutating func toggleMark(_ id: String) {
        if marked.contains(id) { marked.remove(id) } else { marked.insert(id) }
    }

    mutating func go(to i: Int) { index = min(max(0, i), max(0, questionIDs.count - 1)) }

    /// Fragen dieser Prüfung aus der Sammlung, in gespeicherter Reihenfolge.
    func questions(from bank: [Question]) -> [Question] {
        let byID = Dictionary(bank.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        return questionIDs.compactMap { id in byID[id]?.ordered(by: order[id] ?? []) }
    }

    /// Falsche und offene Fragen, bewertet wie in der echten Prüfung (nur ganz richtig zählt).
    func wrong(in questions: [Question]) -> [Question] {
        questions.filter { !$0.isRight(answer($0.id)) }
    }
}

extension Question {
    /// Bewertung einer gespeicherten Antwort über die Originalplätze.
    func isRight(_ a: ExamAnswer) -> Bool {
        if isNumber { return isCorrect(number: a.number) }
        let right = answers.enumerated().filter { $1.correct }.map { $1.origin ?? $0 }.sorted()
        return !a.picks.isEmpty && a.picks.sorted() == right
    }
}
