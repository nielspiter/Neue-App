import Foundation
import PhotoCore

/// Auswahl für eine eigene Lernrunde (Reiter „Üben“, ohne Uhr).
struct PracticeFilter: Equatable {
    enum State: String, CaseIterable, Identifiable {
        case all, due, fresh, wrong, check
        var id: String { rawValue }
    }

    enum Kind: String, CaseIterable, Identifiable {
        case all, cards, questions
        var id: String { rawValue }
    }

    /// Leer = alle Fächer.
    var subject = ""
    var deckID: UUID?
    var state = State.all
    var kind = Kind.all

    func pick(from cards: [StudyCard], now: Date = .now) -> [StudyCard] {
        cards.filter { card in
            if let deckID {
                guard card.deck?.id == deckID else { return false }
            } else if !subject.isEmpty {
                guard (card.deck?.subject ?? "other") == subject else { return false }
            }
            switch kind {
            case .all: break
            case .cards: guard !card.isQuestion else { return false }
            case .questions: guard card.isQuestion else { return false }
            }
            switch state {
            case .all: return true
            case .due: return card.due <= now
            case .fresh: return card.lastAnswer < 0
            case .wrong: return card.lastAnswer == 0
            case .check: return card.needsCheck
            }
        }
    }
}

/// Prüfung auf Zeit: nur Fallfragen, keine Lösung zwischendurch, Auswertung am Ende.
enum ExamMode {
    static let secondsPerQuestion = 90
    static let minimumQuestions = 5
    static let sizes = [5, 10, 20, 40]
    /// Die erste Prüfung ist gratis; danach gehört sie zu Premium.
    static let freeUsedKey = "exam.freeUsed"

    static func questions(_ cards: [StudyCard], subject: String) -> [StudyCard] {
        cards.filter { $0.isQuestion && (subject.isEmpty || ($0.deck?.subject ?? "other") == subject) }
    }

    /// Größen, für die genug Fragen da sind.
    static func availableSizes(_ count: Int) -> [Int] { sizes.filter { $0 <= count } }

    static func seconds(for count: Int) -> Int { count * secondsPerQuestion }

    static func correct(_ cards: [StudyCard], answers: [Int: Int]) -> Int {
        cards.indices.filter { answers[$0] == cards[$0].correctIndex }.count
    }

    /// Je Fach: richtig und gestellt.
    static func bySubject(_ cards: [StudyCard], answers: [Int: Int]) -> [(subject: String, correct: Int, total: Int)] {
        let groups = Dictionary(grouping: cards.indices) { cards[$0].deck?.subject ?? "other" }
        var rows: [(subject: String, correct: Int, total: Int)] = []
        for subject in groups.keys.sorted() {
            let indices = groups[subject] ?? []
            let right = indices.filter { answers[$0] == cards[$0].correctIndex }.count
            rows.append((subject: subject, correct: right, total: indices.count))
        }
        return rows
    }

    static func clock(_ seconds: Int) -> String {
        let s = max(0, seconds)
        return String(format: "%d:%02d", s / 60, s % 60)
    }
}

/// Karte als bearbeitbarer Text (neue Karte, gespeicherte Karte oder Vorschlag vor dem Speichern).
struct CardFields: Equatable {
    var front = ""
    var back = ""
    var vignette = ""
    /// Leer = Karteikarte, sonst fünf Antworten.
    var options: [String] = []
    var correct = 0

    var isQuestion: Bool { options.count == 5 }

    var isComplete: Bool {
        func filled(_ s: String) -> Bool { !s.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        guard filled(front), filled(back) else { return false }
        return !isQuestion || (options.allSatisfy(filled) && options.indices.contains(correct))
    }

    init() {}

    /// Neue Karte aus einer Zeile des Skripts: Die Zeile ist die Antwort, die Frage fehlt noch.
    init(answer: String) { back = answer }

    init(_ card: StudyCard) {
        front = card.front
        back = card.back
        vignette = card.vignette
        options = card.isQuestion ? card.options : []
        correct = card.correctIndex
    }

    init(_ draft: StudyAnalysis.CardDraft) {
        front = draft.front
        back = draft.back
    }

    init(_ draft: StudyAnalysis.QuestionDraft) {
        front = draft.question
        back = draft.explanation
        vignette = draft.vignette
        options = draft.options
        correct = draft.correctIndex
    }

    func write(to card: StudyCard) {
        if isQuestion {
            card.wrongExplanations = Self.explanations(card.wrongExplanations, old: card.options, new: options)
            card.vignette = vignette
            card.options = options
            card.correctIndex = correct
        }
        card.front = front
        card.back = back
    }

    func write(to draft: inout StudyAnalysis.CardDraft) {
        draft.front = front
        draft.back = back
    }

    func write(to draft: inout StudyAnalysis.QuestionDraft) {
        draft.wrongExplanations = Self.explanations(draft.wrongExplanations, old: draft.options, new: options)
        draft.question = front
        draft.explanation = back
        draft.vignette = vignette
        draft.options = options
        draft.correctIndex = correct
    }

    /// Wer eine Antwort umschreibt, verliert ihre alte Begründung: Sie passt nicht mehr zum neuen Text.
    private static func explanations(_ texts: [String], old: [String], new: [String]) -> [String] {
        texts.indices.map { i in
            i < old.count && i < new.count && old[i] == new[i] ? texts[i] : ""
        }
    }
}

/// Lern-Erinnerung: nur an Tagen, an denen wirklich etwas dran ist. Wird bei jedem Verlassen der App neu geplant.
enum LearnReminder {
    static let onKey = "reminder.on"
    /// Uhrzeit in Minuten seit Mitternacht.
    static let minuteKey = "reminder.minute"
    static let defaultMinute = 18 * 60
    static let days = 14
    static var ids: [String] { (0..<days).map { "learn.\($0)" } }

    struct Slot: Equatable {
        let date: Date
        let count: Int
    }

    static func plan(_ dues: [Date], minute: Int, now: Date = .now, calendar: Calendar = .current) -> [Slot] {
        (0..<days).compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: offset, to: now),
                  let fire = calendar.date(bySettingHour: minute / 60, minute: minute % 60, second: 0, of: day),
                  fire > now else { return nil }
            let count = dues.filter { $0 <= fire }.count
            return count > 0 ? Slot(date: fire, count: count) : nil
        }
    }
}

/// Abschnitte bis zur Prüfung.
struct PlanPhase: Equatable, Identifiable {
    enum Kind: String { case collect, repeating, final }
    let kind: Kind
    let start: Date
    let end: Date
    var id: String { kind.rawValue }

    /// Angefangene Wochen zählen mit.
    var weeks: Int {
        let days = Calendar.current.dateComponents([.day], from: start, to: end).day ?? 0
        return max(1, (days + 6) / 7)
    }

    /// Ab zwei Wochen drei Abschnitte, darunter nur noch wiederholen und die letzte Woche. Nach der Prüfung keine.
    static func phases(until exam: Date, now: Date = .now, calendar: Calendar = .current) -> [PlanPhase] {
        guard let left = Repetition.daysLeft(until: exam, now: now, calendar: calendar), left > 0 else { return [] }
        let today = calendar.startOfDay(for: now)
        func day(_ offset: Int) -> Date { calendar.date(byAdding: .day, value: offset, to: today) ?? today }
        if left <= 7 { return [PlanPhase(kind: .final, start: today, end: day(left))] }
        let finalStart = left - 7
        if left < 14 {
            return [PlanPhase(kind: .repeating, start: today, end: day(finalStart)),
                    PlanPhase(kind: .final, start: day(finalStart), end: day(left))]
        }
        let collect = max(1, finalStart * 2 / 3)
        return [PlanPhase(kind: .collect, start: today, end: day(collect)),
                PlanPhase(kind: .repeating, start: day(collect), end: day(finalStart)),
                PlanPhase(kind: .final, start: day(finalStart), end: day(left))]
    }
}

extension LearnReminder {
    /// Alte Erinnerungen weg, neue für die nächsten zwei Wochen. Ohne eingeschaltete Erinnerung wird nur aufgeräumt.
    static func sync(_ dues: [Date], defaults: UserDefaults = .standard) async {
        Reminders.cancel(ids)
        guard defaults.bool(forKey: onKey) else { return }
        let minute = defaults.object(forKey: minuteKey) as? Int ?? defaultMinute
        for (i, slot) in plan(dues, minute: minute).enumerated() {
            await Reminders.scheduleOnce(id: "learn.\(i)", at: slot.date, title: T("reminder.push"), body: TN("reminder.body", slot.count))
        }
    }
}
