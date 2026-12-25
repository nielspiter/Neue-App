import Foundation

// Paket P5, Nr. 27 (Vorbild MacroFactor 135): Zielfortschritt als Wochen-Diagramm. Je Kalenderwoche ein Balken: wie
// weit der Gewichtstrend am Ende der Woche (letzte Wiegung der Woche) auf dem Weg vom Start zum Ziel ist. Wochen ohne
// Wiegung bekommen keinen Balken (nie 0 %). Gilt für Aufbau und Abnehmen gleich; beim Halten gibt es keinen Weg und
// darum kein Diagramm. Erscheint nur, wo die Zielfortschritts-Seite erlaubt ist (nie im Schutzfall).

struct GoalWeekPoint: Equatable {
    /// Wochenbeginn (nach dem Kalender).
    let weekStart: Date
    /// Anteil des Weges, 0…1.
    let progress: Double
    /// Trendwert am Ende der Woche (kg).
    let kg: Double
    /// Veränderung des Anteils gegenüber der Woche mit dem vorigen Balken (nil beim ersten).
    let change: Double?
}

enum GoalWeekly {
    static func points(plan: GainPlan, trend: [(date: Date, kg: Double)], from start: Date, now: Date = .now,
                       calendar: Calendar = .current) -> [GoalWeekPoint] {
        guard plan.totalGain > 0 else { return [] }
        let first: Date = max(calendar.startOfDay(for: start), calendar.startOfDay(for: plan.startDate))
        guard let firstWeek = calendar.dateInterval(of: .weekOfYear, for: first)?.start else { return [] }
        let usable = trend.filter { $0.date <= now && $0.kg > 0 }.sorted { $0.date < $1.date }
        var out: [GoalWeekPoint] = []
        var week: Date = firstWeek
        var previous: Double?
        while week <= now {
            guard let next = calendar.date(byAdding: .weekOfYear, value: 1, to: week) else { break }
            if let last = usable.last(where: { $0.date >= week && $0.date < next }),
               let progress = InsightMath.goalProgress(plan: plan, trendKg: last.kg) {
                out.append(GoalWeekPoint(weekStart: week, progress: progress, kg: last.kg,
                                         change: previous.map { progress - $0 }))
                previous = progress
            }
            week = next
        }
        return out
    }
}
