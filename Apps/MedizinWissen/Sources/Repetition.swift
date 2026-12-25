import Foundation

/// Wiederholung im Abstand (Kästchen-System): Jede richtige Antwort schiebt die Karte ein Kästchen weiter,
/// ein Fehler zurück auf Kästchen 0. Steht eine Prüfung an, kommt die Karte spätestens nach der Hälfte der Zeit
/// bis dahin wieder. Rein auf dem Gerät, ohne KI.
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

        /// Zahl im Protokoll und an der Karte.
        var code: Int { self == .again ? 0 : (self == .unsure ? 1 : 2) }

        init(code: Int) { self = code <= 0 ? .again : (code == 1 ? .unsure : .sure) }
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

    /// Antwort auf eine Karte anwenden. Wer eine Karte vor ihrem Termin übt und sie kann, ändert den Plan nicht:
    /// Dreimal am selben Abend gewusst heißt nicht, dass sie nach drei Wochen noch sitzt. Nicht gewusst zählt immer.
    static func apply(_ answer: Answer, to card: StudyCard, now: Date = .now, exam: Date? = nil, calendar: Calendar = .current) {
        let isEarly = card.box > 0 && card.due > now
        if !isEarly || answer == .again {
            card.box = nextBox(from: card.box, answer: answer)
            card.due = nextDue(box: card.box, now: now, exam: exam, calendar: calendar)
            card.lastSeen = now
        }
        if answer == .again { card.timesWrong += 1 } else { card.timesRight += 1 }
        card.lastAnswer = answer.code
    }

    /// Termin, den die Karte nach dieser Antwort hätte (dieselbe Regel wie `apply`).
    static func dueAfter(_ answer: Answer, card: StudyCard, now: Date = .now, exam: Date? = nil, calendar: Calendar = .current) -> Date {
        if card.box > 0, card.due > now, answer != .again { return card.due }
        return nextDue(box: nextBox(from: card.box, answer: answer), now: now, exam: exam, calendar: calendar)
    }

    /// Termine neu rechnen, wenn sich der Prüfungstag ändert. Gerechnet wird immer ab der letzten Wiederholung,
    /// deshalb ist es egal, wie oft das läuft.
    static func replan(_ cards: [StudyCard], exam: Date?, calendar: Calendar = .current) {
        for card in cards where card.box > 0 {
            guard let seen = card.lastSeen else { continue }
            let due = nextDue(box: card.box, now: seen, exam: exam, calendar: calendar)
            if card.due != due { card.due = due }
        }
    }

    /// Fehlerspur: die letzten `count` Antworten eines Fachs, älteste zuerst.
    static func errorTrail(_ reviews: [Review], subject: String, count: Int = 6) -> [Answer] {
        let latest = reviews.filter { $0.subject == subject }.sorted { $0.date > $1.date }.prefix(count)
        return latest.reversed().map { Answer(code: $0.answer) }
    }

    /// Antworten je Tag, ältester Tag zuerst, der letzte ist heute.
    static func answersPerDay(_ reviews: [Review], days: Int = 7, now: Date = .now, calendar: Calendar = .current) -> [Int] {
        let today = calendar.startOfDay(for: now)
        var counts = [Int](repeating: 0, count: days)
        for review in reviews {
            guard let back = calendar.dateComponents([.day], from: calendar.startOfDay(for: review.date), to: today).day,
                  back >= 0, back < days else { continue }
            counts[days - 1 - back] += 1
        }
        return counts
    }

    /// Wie viele Karten an den nächsten Tagen dran sind (erster Eintrag: heute samt allem Überfälligen).
    static func forecast(_ cards: [StudyCard], days: Int = 7, now: Date = .now, calendar: Calendar = .current) -> [Int] {
        let today = calendar.startOfDay(for: now)
        var counts = [Int](repeating: 0, count: days)
        for card in cards {
            let ahead = calendar.dateComponents([.day], from: today, to: calendar.startOfDay(for: card.due)).day ?? 0
            if ahead < days { counts[max(0, ahead)] += 1 }
        }
        return counts
    }

    /// Nächster Termin nach `now` und wie viele Karten an diesem Tag dran sind.
    static func nextUp(_ cards: [StudyCard], now: Date = .now, calendar: Calendar = .current) -> (date: Date, count: Int)? {
        let later = cards.map(\.due).filter { $0 > now }
        guard let first = later.min() else { return nil }
        return (first, later.filter { calendar.isDate($0, inSameDayAs: first) }.count)
    }

    /// So viele Karten, wie in das Tagesziel passen (mindestens eine).
    static func session(_ cards: [StudyCard], minutes: Int) -> [StudyCard] {
        var picked: [StudyCard] = []
        var seconds = 0
        for card in cards {
            let cost = self.seconds(for: card)
            if !picked.isEmpty, seconds + cost > minutes * 60 { break }
            picked.append(card)
            seconds += cost
        }
        return picked
    }

    /// Geschätzte Zeit je Karte: Karteikarte 20 s, Fallfrage 60 s.
    static func seconds(for card: StudyCard) -> Int { card.isQuestion ? 60 : 20 }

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
        let seconds = cards.reduce(0) { $0 + self.seconds(for: $1) }
        return seconds == 0 ? 0 : max(1, (seconds + 59) / 60)
    }

    /// Anteil „sicher gewusst“ (Kästchen ≥ 3) in Prozent.
    static func securePercent(_ cards: [StudyCard]) -> Int {
        guard !cards.isEmpty else { return 0 }
        return Int((Double(cards.filter { $0.box >= 3 }.count) / Double(cards.count) * 100).rounded())
    }
}
