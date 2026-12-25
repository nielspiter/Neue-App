import Foundation

/// Wochenbudget (Abgleich MacroFactor Nr. 14, 129): Die Woche hat eine feste Summe; kcal lassen sich nach eigener Wahl
/// zwischen den Tagen verschieben (z. B. mehr am Wochenende), die Summe bleibt gleich. Training verteilt nie um
/// (Entscheidung des Inhabers 30.11.2026, Punkt 4): der Trainingstag-Zuschlag kommt getrennt oben drauf
/// (`TrainingBudget`), darum gibt es keine Vorlage „Trainingstage“.
/// Die Verschiebung liegt im Plan (`GainPlan.weekShift`, Index = Kalender-Wochentag − 1) und wirkt über
/// `GainPlan.targets(on:)` überall, wo ein Tagesziel steht. Reine Regeln ohne Ansicht.
enum WeekBudget {
    /// Höchstens so viel mehr oder weniger je Tag.
    static let maxShift = 600.0
    /// Schritt der Regler.
    static let step = 50.0
    /// Kein Tag unter dieser Zahl (gleiche Untergrenze wie im Programm).
    static let minDayKcal = ProgramRules.kcalRange.lowerBound

    /// Kalender-Wochentage (1 = Sonntag), Montag zuerst.
    static let order = [2, 3, 4, 5, 6, 7, 1]

    enum Preset: String, CaseIterable, Identifiable {
        case even, weekend
        var id: String { rawValue }
    }

    /// Vorlagen in der Ansicht (dieselben in jeder Phase).
    static let presets: [Preset] = [.weekend, .even]

    static func zero() -> [Double] { Array(repeating: 0, count: 7) }

    /// Grenzen je Tag: ± `maxShift`, und der Tag bleibt mit Grundziel `dayBase` über `minDayKcal`.
    static func limits(dayBase: [Double]) -> [ClosedRange<Double>] {
        (0..<7).map { i in
            let base = dayBase.indices.contains(i) ? dayBase[i] : minDayKcal
            let low = max(-maxShift, min(minDayKcal - base, 0))
            return low...maxShift
        }
    }

    /// Bringt die Summe auf 0: der Rest wird auf die übrigen Tage verteilt (nicht auf die Tage in `keep`), in den
    /// Grenzen, auf 10 kcal gerundet. Geht es so nicht ganz auf, werden auch die Tage in `keep` zurückgenommen.
    static func balanced(_ shifts: [Double], keep: Set<Int> = [], limits: [ClosedRange<Double>]) -> [Double] {
        guard shifts.count == 7, limits.count == 7 else { return zero() }
        var out = shifts.enumerated().map { clamp($0.element, limits[$0.offset]) }
        let others = (0..<7).filter { !keep.contains($0) }
        let kept = (0..<7).filter { keep.contains($0) }
        for group in [others, kept] {
            for _ in 0..<8 {
                let residual = out.reduce(0, +)
                if abs(residual) < 0.5 { break }
                let free = group.filter { i in
                    residual > 0 ? out[i] > limits[i].lowerBound : out[i] < limits[i].upperBound
                }
                guard !free.isEmpty else { break }
                let share = residual / Double(free.count)
                for i in free { out[i] = clamp(out[i] - share, limits[i]) }
            }
        }
        // Runden auf 10 kcal, Rundungsrest auf einen Tag mit Platz (zuerst die übrigen Tage).
        out = out.map { ($0 / 10).rounded() * 10 }
        var residual = out.reduce(0, +)
        for i in others + kept where residual != 0 {
            let new = clamp(out[i] - residual, limits[i])
            residual -= out[i] - new
            out[i] = new
        }
        return out
    }

    /// Einen Tag um `delta` ändern; die anderen Tage gleichen aus, die Summe bleibt.
    static func adjusting(_ shifts: [Double]?, weekday: Int, by delta: Double, limits: [ClosedRange<Double>]) -> [Double] {
        var out = (shifts?.count == 7 ? shifts : nil) ?? zero()
        let i = weekday - 1
        guard out.indices.contains(i) else { return out }
        out[i] = clamp(out[i] + delta, limits[i])
        return balanced(out, keep: [i], limits: limits)
    }

    /// Vorlagen: gleichmäßig oder mehr am Wochenende (Sa, So).
    static func preset(_ preset: Preset, amount: Double, limits: [ClosedRange<Double>]) -> [Double] {
        var out = zero()
        let plus: [Int]
        switch preset {
        case .even: return zero()
        case .weekend: plus = [7, 1]
        }
        guard !plus.isEmpty, plus.count < 7 else { return zero() }
        let minus = (1...7).filter { !plus.contains($0) }
        let take = amount * Double(plus.count) / Double(minus.count)
        for d in plus { out[d - 1] = amount }
        for d in minus { out[d - 1] = -take }
        return balanced(out, keep: Set(plus.map { $0 - 1 }), limits: limits)
    }

    /// Tagesziele einer Kalenderwoche (Montag bis Sonntag) mit Summe.
    static func week(of date: Date, plan: GainPlan, calendar: Calendar = .current) -> (days: [(date: Date, kcal: Double)], total: Double) {
        var cal = calendar
        cal.firstWeekday = 2
        let start = cal.dateInterval(of: .weekOfYear, for: date)?.start ?? cal.startOfDay(for: date)
        let days: [(date: Date, kcal: Double)] = (0..<7).compactMap { offset in
            guard let day = cal.date(byAdding: .day, value: offset, to: start),
                  let noon = cal.date(byAdding: .hour, value: 12, to: day) else { return nil }
            return (date: day, kcal: plan.kcalTarget(on: noon, calendar: calendar))
        }
        return (days, days.reduce(0) { $0 + $1.kcal })
    }

    /// Grundziel je Wochentag ohne Verschiebung (für Grenzen und Anzeige), Index = Kalender-Wochentag − 1.
    static func dayBase(plan: GainPlan, calendar: Calendar = .current, now: Date = .now) -> [Double] {
        var copy = plan
        copy.weekShift = nil
        return (1...7).map { weekday in
            copy.kcalTarget(on: nextDate(weekday: weekday, from: now, calendar: calendar), calendar: calendar)
        }
    }

    /// Nächster Tag (heute eingeschlossen) mit diesem Wochentag, mittags.
    static func nextDate(weekday: Int, from now: Date, calendar: Calendar = .current) -> Date {
        let today = calendar.startOfDay(for: now)
        for offset in 0..<7 {
            if let day = calendar.date(byAdding: .day, value: offset, to: today),
               calendar.component(.weekday, from: day) == weekday {
                return calendar.date(byAdding: .hour, value: 12, to: day) ?? day
            }
        }
        return today
    }

    private static func clamp(_ value: Double, _ range: ClosedRange<Double>) -> Double {
        min(max(value, range.lowerBound), range.upperBound)
    }
}
