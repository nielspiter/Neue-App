import Foundation
import PhotoCore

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
    static func nextDue(box: Int, now: Date = .now, exam: Date? = nil, calendar: Calendar = TextLanguage.calendar) -> Date {
        var days = intervals[max(0, min(box, lastBox))]
        if days == 0 { return calendar.date(byAdding: .minute, value: 10, to: now) ?? now }
        let start = studyDay(now, calendar: calendar)
        if let exam, let left = daysLeft(until: exam, now: start, calendar: calendar), left > 0 {
            days = min(days, max(1, left / 2))
        }
        return calendar.date(byAdding: .day, value: days, to: start) ?? now
    }

    // MARK: Lerntag

    /// Der Lerntag wechselt um 4 Uhr: Wer um 23:59 oder um 1 Uhr nachts lernt, hat eine Karte nicht gleich wieder vor sich.
    static let dayStartHour = 4

    /// Mitternacht des Lerntags, zu dem dieser Zeitpunkt gehört.
    static func studyDay(_ now: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
        let midnight = calendar.startOfDay(for: now)
        guard calendar.component(.hour, from: now) < dayStartHour else { return midnight }
        return calendar.date(byAdding: .day, value: -1, to: midnight).map { calendar.startOfDay(for: $0) } ?? midnight
    }

    /// Beginn des Lerntags an diesem Kalendertag.
    static func opens(_ day: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
        calendar.date(bySettingHour: dayStartHour, minute: 0, second: 0, of: day) ?? day
    }

    /// Lerntage von `now` bis zu diesem Kalendertag.
    static func studyDays(until day: Date, now: Date, calendar: Calendar) -> Int {
        calendar.dateComponents([.day], from: studyDay(now, calendar: calendar), to: calendar.startOfDay(for: day)).day ?? 0
    }

    /// Antwort auf eine Karte anwenden. Wer eine Karte vor ihrem Termin übt und sie kann, ändert den Plan nicht:
    /// Dreimal am selben Abend gewusst heißt nicht, dass sie nach drei Wochen noch sitzt. Nicht gewusst zählt immer.
    static func apply(_ answer: Answer, to card: StudyCard, now: Date = .now, exam: Date? = nil, calendar: Calendar = TextLanguage.calendar) {
        let isEarly = card.box > 0 && !card.isDue(now, calendar: calendar)
        if !isEarly || answer == .again {
            card.box = nextBox(from: card.box, answer: answer)
            card.due = nextDue(box: card.box, now: now, exam: exam, calendar: calendar)
            card.dueZone = calendar.timeZone.identifier
            card.lastSeen = now
        }
        if answer == .again { card.timesWrong += 1 } else { card.timesRight += 1 }
        card.lastAnswer = answer.code
    }

    /// Termin, den die Karte nach dieser Antwort hätte (dieselbe Regel wie `apply`).
    static func dueAfter(_ answer: Answer, card: StudyCard, now: Date = .now, exam: Date? = nil, calendar: Calendar = TextLanguage.calendar) -> Date {
        if card.box > 0, !card.isDue(now, calendar: calendar), answer != .again { return card.due }
        return nextDue(box: nextBox(from: card.box, answer: answer), now: now, exam: exam, calendar: calendar)
    }

    /// Termine neu rechnen, wenn sich der Prüfungstag ändert. Gerechnet wird immer ab der letzten Wiederholung,
    /// deshalb ist es egal, wie oft das läuft.
    static func replan(_ cards: [StudyCard], exam: Date?, calendar: Calendar = TextLanguage.calendar) {
        for card in cards where card.box > 0 {
            guard let seen = card.lastSeen else { continue }
            // In der Zeitzone, in der gelernt wurde: Auf Reisen bleibt der Kalendertag derselbe.
            let due = nextDue(box: card.box, now: seen, exam: exam, calendar: card.dueCalendar(calendar))
            if card.due != due { card.due = due }
        }
    }

    /// Fehlerspur: die letzten `count` Antworten eines Fachs, älteste zuerst.
    static func errorTrail(_ reviews: [Review], subject: String, count: Int = 6) -> [Answer] {
        let latest = reviews.filter { $0.subject == subject }.sorted { $0.date > $1.date }.prefix(count)
        return latest.reversed().map { Answer(code: $0.answer) }
    }

    /// Antworten je Tag, ältester Tag zuerst, der letzte ist heute.
    static func answersPerDay(_ reviews: [Review], days: Int = 7, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [Int] {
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
    static func forecast(_ cards: [StudyCard], days: Int = 7, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [Int] {
        var counts = [Int](repeating: 0, count: days)
        for card in cards {
            let ahead = studyDays(until: card.dueDay(calendar), now: now, calendar: calendar)
            if ahead < days { counts[max(0, ahead)] += 1 }
        }
        return counts
    }

    /// Kalendertag zu Eintrag `index` von `forecast`. Zwischen 0 und 4 Uhr ist „heute“ noch der Lerntag von gestern.
    static func forecastDay(_ index: Int, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Date {
        let today = studyDay(now, calendar: calendar)
        return calendar.date(byAdding: .day, value: index, to: today) ?? today
    }

    /// Nächster Termin nach `now` (Kalendertag oder genaue Uhrzeit) und wie viele Karten an diesem Tag dran sind.
    static func nextUp(_ cards: [StudyCard], now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> (date: Date, count: Int)? {
        let later = cards.filter { !$0.isDue(now, calendar: calendar) }
        guard let first = later.min(by: { $0.dueStart(calendar) < $1.dueStart(calendar) }) else { return nil }
        let day = first.dueDay(calendar)
        return (first.isDayDue(calendar) ? day : first.due, later.filter { $0.dueDay(calendar) == day }.count)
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

    /// Runde, die mit genau dieser Frage beginnt; danach das übrige Fällige wie sonst.
    static func session(startingWith first: StudyCard, _ cards: [StudyCard], minutes: Int) -> [StudyCard] {
        session([first] + cards.filter { $0.id != first.id }, minutes: minutes)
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

    /// Je Fach: bei wie vielen Fragen die letzte Antwort „sicher“ war, von allen Fragen des Fachs. Das schwächste Fach zuerst.
    /// Fächer, aus denen noch nichts beantwortet wurde, fehlen.
    static func subjectStanding(_ cards: [StudyCard]) -> [(subject: String, sure: Int, total: Int)] {
        let groups = Dictionary(grouping: cards) { $0.deck?.subject ?? "other" }
        var rows: [(subject: String, sure: Int, total: Int)] = []
        for (subject, own) in groups where own.contains(where: { $0.lastAnswer >= 0 }) {
            let sure = own.filter { $0.lastAnswer == Answer.sure.code }.count
            rows.append((subject: subject, sure: sure, total: own.count))
        }
        // Anteile über Kreuz vergleichen, ohne Kommazahlen.
        return rows.sorted { a, b in
            let left = a.sure * b.total
            let right = b.sure * a.total
            return left == right ? a.subject < b.subject : left < right
        }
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
    static func daysLeft(until date: Date, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Int? {
        calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: date)).day
    }

    /// Fällige Karten, die ältesten zuerst, höchstens `limit`.
    static func dueCards(_ cards: [StudyCard], now: Date = .now, limit: Int = .max) -> [StudyCard] {
        Array(cards.filter { $0.isDue(now) }.sorted { $0.due < $1.due }.prefix(limit))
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

extension StudyCard {
    /// Kalender der Zeitzone, in der der Termin gesetzt wurde. Ältere Karten kennen sie nicht; dann gilt der übergebene.
    func dueCalendar(_ calendar: Calendar) -> Calendar {
        guard !dueZone.isEmpty, let zone = TimeZone(identifier: dueZone) else { return calendar }
        var own = calendar
        own.timeZone = zone
        return own
    }

    /// Der Termin ist ein ganzer Kalendertag (Mitternacht), nicht „in zehn Minuten“.
    func isDayDue(_ calendar: Calendar = TextLanguage.calendar) -> Bool {
        dueCalendar(calendar).startOfDay(for: due) == due
    }

    /// Kalendertag des Termins, in der Zeitzone von heute: Der 15. bleibt auch in New York der 15.
    func dueDay(_ calendar: Calendar = TextLanguage.calendar) -> Date {
        guard isDayDue(calendar) else { return Repetition.studyDay(due, calendar: calendar) }
        let parts = dueCalendar(calendar).dateComponents([.year, .month, .day], from: due)
        return calendar.date(from: parts).map { calendar.startOfDay(for: $0) } ?? due
    }

    /// Ab wann die Karte wieder verdeckt ist.
    func dueStart(_ calendar: Calendar = TextLanguage.calendar) -> Date {
        isDayDue(calendar) ? Repetition.opens(dueDay(calendar), calendar: calendar) : due
    }

    func isDue(_ now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Bool { dueStart(calendar) <= now }
}
