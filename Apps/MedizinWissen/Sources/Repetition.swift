import Foundation

/// Wiederholung im Abstand (Kästchen-System): Jede richtige Antwort schiebt die Karte ein Kästchen weiter,
/// ein Fehler zurück auf Kästchen 0. Vor dem Prüfungstag wird der Abstand so begrenzt, dass jede Karte
/// mindestens einmal vor der Prüfung wiederkommt. Rein auf dem Gerät, ohne KI.
enum Repetition {
    /// Abstand je Kästchen in Tagen (Kästchen 0 = heute nochmal).
    static let intervals = [0, 1, 3, 7, 14, 30, 60]
    static var lastBox: Int { intervals.count - 1 }

    enum Answer: String, CaseIterable {
        /// Nicht gewusst / falsch angekreuzt.
        case again
        /// Gewusst, aber unsicher: Kästchen bleibt.
        case unsure
        /// Sicher gewusst.
        case sure
    }

    /// Neues Kästchen nach einer Antwort.
    static func nextBox(from box: Int, answer: Answer) -> Int {
        switch answer {
        case .again: return 0
        case .unsure: return max(1, min(box, lastBox))
        case .sure: return min(box + 1, lastBox)
        }
    }

    /// Nächster Termin. `exam` begrenzt den Abstand auf die Hälfte der verbleibenden Tage (mind. 1 Tag),
    /// damit vor der Prüfung noch eine Wiederholung kommt.
    static func nextDue(box: Int, now: Date = .now, exam: Date? = nil, calendar: Calendar = .current) -> Date {
        var days = intervals[max(0, min(box, lastBox))]
        if days == 0 { return calendar.date(byAdding: .minute, value: 10, to: now) ?? now }
        if let exam, let left = daysLeft(until: exam, now: now, calendar: calendar), left > 0 {
            days = min(days, max(1, left / 2))
        }
        let start = calendar.startOfDay(for: now)
        return calendar.date(byAdding: .day, value: days, to: start) ?? now
    }

    /// Antwort auf eine Karte anwenden.
    static func apply(_ answer: Answer, to card: StudyCard, now: Date = .now, exam: Date? = nil, calendar: Calendar = .current) {
        card.box = nextBox(from: card.box, answer: answer)
        card.due = nextDue(box: card.box, now: now, exam: exam, calendar: calendar)
        card.lastSeen = now
        if answer == .again { card.timesWrong += 1 } else { card.timesRight += 1 }
        card.lastAnswer = answer == .again ? 0 : (answer == .unsure ? 1 : 2)
    }

    /// Fehlerspur (Astra-Runde 1): die letzten `count` Antworten eines Fachs, älteste zuerst (je Karte die letzte Antwort).
    static func errorTrail(_ cards: [StudyCard], subject: String, count: Int = 6) -> [Answer] {
        let seen = cards.filter { ($0.deck?.subject ?? "other") == subject && $0.lastAnswer >= 0 && $0.lastSeen != nil }
            .sorted { $0.lastSeen! > $1.lastSeen! }
            .prefix(count)
        return seen.reversed().map { $0.lastAnswer == 0 ? .again : ($0.lastAnswer == 1 ? .unsure : .sure) }
    }

    /// „Gezielt üben“: das Fach mit den meisten Karten, deren letzte Antwort falsch war (mind. 2), samt diesen Karten.
    static func focusSubject(_ cards: [StudyCard]) -> (subject: String, cards: [StudyCard])? {
        let weak = cards.filter { $0.lastAnswer == 0 }
        let groups = Dictionary(grouping: weak) { $0.deck?.subject ?? "other" }
        guard let best = groups.max(by: { $0.value.count < $1.value.count || ($0.value.count == $1.value.count && $0.key > $1.key) }),
              best.value.count >= 2 else { return nil }
        return (best.key, best.value.sorted { $0.timesWrong > $1.timesWrong })
    }

    /// Fallfrage mit zweiter Chance: gleich richtig = sicher, im zweiten Versuch richtig = unsicher, sonst nochmal.
    static func answer(first: Int, second: Int?, of card: StudyCard) -> Answer {
        if first == card.correctIndex { return .sure }
        return second == card.correctIndex ? .unsure : .again
    }

    /// Fallfrage: richtig angekreuzt = sicher, sonst nochmal.
    static func answer(forChoice choice: Int, of card: StudyCard) -> Answer {
        choice == card.correctIndex ? .sure : .again
    }

    /// Ganze Tage bis zum Datum (0 = heute, negativ = vorbei).
    static func daysLeft(until date: Date, now: Date = .now, calendar: Calendar = .current) -> Int? {
        calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: date)).day
    }

    /// Fällige Karten, die ältesten zuerst, höchstens `limit`.
    static func dueCards(_ cards: [StudyCard], now: Date = .now, limit: Int = .max) -> [StudyCard] {
        Array(cards.filter { $0.due <= now }.sorted { $0.due < $1.due }.prefix(limit))
    }

    /// Geschätzte Lernzeit in Minuten (Karte 20 s, Fallfrage 60 s), aufgerundet, mind. 1 wenn etwas fällig ist.
    static func minutes(for cards: [StudyCard]) -> Int {
        let seconds = cards.reduce(0) { $0 + ($1.isQuestion ? 60 : 20) }
        return seconds == 0 ? 0 : max(1, (seconds + 59) / 60)
    }

    /// Anteil „sicher gewusst“ (Kästchen ≥ 3) in Prozent.
    static func securePercent(_ cards: [StudyCard]) -> Int {
        guard !cards.isEmpty else { return 0 }
        return Int((Double(cards.filter { $0.box >= 3 }.count) / Double(cards.count) * 100).rounded())
    }
}
