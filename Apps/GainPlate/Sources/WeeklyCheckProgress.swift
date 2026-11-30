import Foundation

/// Zähler bis zum ersten möglichen Wochen-Abgleich (Funktionsvergleich: BULKR „Wöchentliche Analyse“).
/// Folgt genau den Regeln von `WeeklyCheck.evaluate`: Wiegungen der letzten 4 Wochen, mindestens zwei,
/// die erste und die letzte mindestens 10 Tage auseinander. Gezählt wird ab dem Tag der ersten Wiegung im Fenster
/// (nicht ab dem Planstart), weil der Abgleich nur auf der Waage beruht.
/// Sagt nichts über ein neues Ziel: In Schutzfällen zeigt die App diesen Zähler gar nicht.
struct WeeklyCheckProgress: Equatable {
    /// Tag im Zähler: 1 = Tag der ersten Wiegung, höchstens `totalDays`. 0 ohne Wiegung.
    let day: Int
    /// Tag, ab dem ein Abgleich frühestens möglich ist (erste Wiegung plus 10 Tage = Tag 11).
    let totalDays: Int
    /// Tage bis dahin. 0: ab heute möglich, sobald eine neue Wiegung eingetragen ist.
    let daysLeft: Int
    /// Wiegungen im Fenster bisher.
    let weighIns: Int
    /// So viele Wiegungen braucht der Abgleich mindestens.
    let neededWeighIns: Int
    /// Tage mit mindestens einem Eintrag seit der ersten Wiegung (heißt nur „etwas erfasst“).
    let loggedDays: Int
    /// So viele Tage mit Einträgen braucht ein Vorschlag am frühesten Abgleich-Tag (oder heute, wenn das später ist).
    let neededLoggedDays: Int

    var hasWeighIn: Bool { weighIns > 0 }
    /// Anteil für den Balken (0…1).
    var fraction: Double { totalDays > 0 ? min(Double(day) / Double(totalDays), 1) : 0 }

    static let neededWeighInsCount = 2

    static func make(weights: [(date: Date, kg: Double)], mealDates: [Date], now: Date = .now,
                     calendar: Calendar = .current) -> WeeklyCheckProgress {
        let span = Int(WeeklyCheck.minSpanDays)
        let total = span + 1
        let start = calendar.date(byAdding: .day, value: -WeeklyCheck.window, to: now) ?? now
        let recent = weights.filter { $0.date >= start && $0.date <= now && $0.kg > 0 }.sorted { $0.date < $1.date }
        guard let first = recent.first else {
            return WeeklyCheckProgress(day: 0, totalDays: total, daysLeft: span, weighIns: 0,
                                       neededWeighIns: neededWeighInsCount, loggedDays: 0,
                                       neededLoggedDays: WeeklyCheck.neededLoggedDays(periodDays: total))
        }
        let firstDay = calendar.startOfDay(for: first.date)
        let elapsed = max(calendar.dateComponents([.day], from: firstDay, to: calendar.startOfDay(for: now)).day ?? 0, 0)
        let period = elapsed + 1
        return WeeklyCheckProgress(
            day: min(period, total),
            totalDays: total,
            daysLeft: max(span - elapsed, 0),
            weighIns: recent.count,
            neededWeighIns: neededWeighInsCount,
            loggedDays: WeeklyCheck.loggedDays(mealDates, from: firstDay, to: now, calendar: calendar),
            neededLoggedDays: WeeklyCheck.neededLoggedDays(periodDays: max(period, total))
        )
    }
}
