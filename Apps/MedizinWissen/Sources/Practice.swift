import Foundation
import PhotoCore
import SwiftData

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
            case .due: return card.isDue(now)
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

    static func endsAt(_ startedAt: Date, count: Int) -> Date { startedAt.addingTimeInterval(TimeInterval(seconds(for: count))) }

    /// Abgeben: Ergebnis merken und beantwortete Fragen in die Wiederholung übernehmen. Offene Fragen zählen als nicht richtig, ändern
    /// aber den Lernstand nicht. Erst jetzt ist die Gratis-Prüfung verbraucht. Gibt die gebrauchten Sekunden zurück, höchstens die erlaubten.
    /// `nil`: Das Ergebnis ließ sich nicht sichern, alles ist wie vor dem Abgeben.
    @MainActor
    static func submit(_ cards: [StudyCard], answers: [Int: Int], subject: String, startedAt: Date, now: Date = .now,
                       in context: ModelContext, defaults: UserDefaults = .standard,
                       saving: (ModelContext) throws -> Void = { try $0.save() }) -> Int? {
        let used = usedSeconds(startedAt, now: now, count: cards.count)
        for (i, choice) in answers where cards.indices.contains(i) {
            StudyStore.record(Repetition.answer(forChoice: choice, of: cards[i]), for: cards[i], in: context, now: now)
        }
        context.insert(ExamRecord(date: now, subject: subject, correct: correct(cards, answers: answers), total: cards.count, seconds: used))
        guard StudyStore.keepOrUndo(context, saving: saving) else { return nil }
        defaults.set(true, forKey: freeUsedKey)
        return used
    }

    static func usedSeconds(_ startedAt: Date, now: Date, count: Int) -> Int {
        min(seconds(for: count), max(0, Int(now.timeIntervalSince(startedAt))))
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
        // Eine Fallfrage darf ohne Begründung bleiben, zum Beispiel wenn jetzt eine andere Antwort richtig ist.
        guard filled(front), isQuestion || filled(back) else { return false }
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

    /// Eine andere Antwort ist richtig: Die Begründung der alten gilt nicht mehr. Zurück zur alten holt auch sie zurück.
    mutating func choose(_ index: Int, original: CardFields) {
        if index != original.correct, back == original.back { back = "" }
        if index == original.correct, back.isEmpty { back = original.back }
        correct = index
    }

    /// Fragt die Karte jetzt etwas anderes ab? Dann muss ihre Stelle neu gesucht werden. Eine geänderte Fallbeschreibung ändert die Stelle nicht.
    private func asksAnew(_ old: CardFields) -> Bool {
        if front != old.front || back != old.back || correct != old.correct { return true }
        return isQuestion && options[correct] != old.options[correct]
    }

    /// Texte, wie sie gespeichert werden: Bei einer neuen richtigen Antwort fallen ihre alte Begründung und die zu den beiden Antworten weg.
    private func settled(_ old: CardFields, _ texts: [String]) -> (back: String, wrong: [String]) {
        var wrong = Self.explanations(texts, old: old.options, new: options)
        guard correct != old.correct else { return (back, wrong) }
        for i in [correct, old.correct] where wrong.indices.contains(i) { wrong[i] = "" }
        return (back == old.back ? "" : back, wrong)
    }

    func write(to card: StudyCard) {
        let old = CardFields(card)
        let isNew = asksAnew(old)
        if isQuestion {
            let texts = settled(old, card.wrongExplanations)
            card.wrongExplanations = texts.wrong
            card.vignette = vignette
            card.options = options
            card.correctIndex = correct
            card.back = texts.back
        } else {
            card.back = back
        }
        card.front = front
        // Bis `PlaceSearch` die neue Stelle hat, gibt es keine: Der alte Streifen läge über den falschen Wörtern.
        if isNew, card.fromMaterial, !card.isOwn {
            card.placeNumbers = []
            card.placeSearched = false
            card.evidenceChecked = false
        }
    }

    /// `pages` = erkannte Zeilen je Foto; die Stelle wird gleich neu gesucht.
    func write(to draft: inout StudyAnalysis.CardDraft, pages: [[SourceFinder.Line]]) {
        let isNew = asksAnew(CardFields(draft))
        draft.front = front
        draft.back = back
        if isNew { draft.locate(in: pages) }
    }

    func write(to draft: inout StudyAnalysis.QuestionDraft, pages: [[SourceFinder.Line]]) {
        let old = CardFields(draft)
        let isNew = asksAnew(old)
        let texts = settled(old, draft.wrongExplanations)
        draft.wrongExplanations = texts.wrong
        draft.question = front
        draft.explanation = texts.back
        draft.vignette = vignette
        draft.options = options
        draft.correctIndex = correct
        if isNew { draft.locate(in: pages) }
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

    static func plan(_ dues: [Date], minute: Int, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [Slot] {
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
    /// `start` = Beginn des Plans: Die Grenzen hängen an ihm und wandern nicht mit; vergangene Abschnitte fallen weg.
    static func phases(until exam: Date, start: Date? = nil, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [PlanPhase] {
        guard let left = Repetition.daysLeft(until: exam, now: now, calendar: calendar), left > 0 else { return [] }
        let today = calendar.startOfDay(for: now)
        let first = min(today, calendar.startOfDay(for: start ?? now))
        let total = Repetition.daysLeft(until: exam, now: first, calendar: calendar) ?? left
        func day(_ offset: Int) -> Date { calendar.date(byAdding: .day, value: offset, to: first) ?? first }
        let finalStart = total - 7
        var all: [PlanPhase]
        if total <= 7 {
            all = [PlanPhase(kind: .final, start: first, end: day(total))]
        } else if total < 14 {
            all = [PlanPhase(kind: .repeating, start: first, end: day(finalStart)),
                   PlanPhase(kind: .final, start: day(finalStart), end: day(total))]
        } else {
            let collect = max(1, finalStart * 2 / 3)
            all = [PlanPhase(kind: .collect, start: first, end: day(collect)),
                   PlanPhase(kind: .repeating, start: day(collect), end: day(finalStart)),
                   PlanPhase(kind: .final, start: day(finalStart), end: day(total))]
        }
        all.removeAll { $0.end <= today }
        if let now = all.first { all[0] = PlanPhase(kind: now.kind, start: today, end: now.end) }
        return all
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
