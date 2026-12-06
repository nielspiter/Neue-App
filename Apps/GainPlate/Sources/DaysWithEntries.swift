import Foundation

/// Stufe 2 (D196, Nr. 17): „Tage mit Einträgen: 5 von 7“ statt Serie. Reine Zählung ohne Oberfläche.
/// Gezählt werden die letzten 7 Kalendertage einschließlich heute (gleiche sieben Tage wie die Wochenkarte auf
/// „Fortschritt“). Ein ausgelassener Tag setzt nichts auf null; mehrere Einträge am selben Tag zählen einmal;
/// Einträge in der Zukunft und älter als sieben Tage zählen nicht.
enum DaysWithEntries {
    /// Länge des Fensters in Tagen.
    static let windowDays = 7

    /// Anzahl der Tage (0 bis 7) im Fenster, an denen es mindestens einen Eintrag gibt.
    static func count(dates: [Date], now: Date = .now, calendar: Calendar = .current) -> Int {
        let today: Date = calendar.startOfDay(for: now)
        guard let first = calendar.date(byAdding: .day, value: -(windowDays - 1), to: today) else { return 0 }
        let days: Set<Date> = Set(dates.map { calendar.startOfDay(for: $0) })
        return days.filter { $0 >= first && $0 <= today }.count
    }

    /// Wie die Serie: nie im Schutzfall und nie in der Pause (`Protection.showsStreak`, Schutzprüfung `GateState`).
    /// `nil`, wenn die Zahl nicht gezeigt werden darf.
    static func shown(dates: [Date], plan: GainPlan?, gate: GateState,
                      now: Date = .now, calendar: Calendar = .current) -> Int? {
        guard Protection.showsStreak(plan: plan), !gate.protection, !gate.paused else { return nil }
        return count(dates: dates, now: now, calendar: calendar)
    }
}
