import Foundation

/// Tageswerte für die schlanke „Heute“-Seite der neuen Oberfläche (Paket P3). Ohne SwiftUI, damit ohne Bildschirm
/// testbar. Keine eigene Rechnung: Ziele aus `DayTargets` (Plan), Summe aus `[Meal].totals`, Rest aus `RemainingValue`
/// (nie eine Minuszahl), Rundung der Schätzungen wie auf der alten Tageskarte.
struct NewTodaySummary: Equatable {
    var eaten: Nutrients
    var targets: DayTargets
    /// Rest an Kalorien; über dem Ziel steht „erreicht“, nie eine Minuszahl.
    var left: RemainingValue
    var hasEstimates: Bool
    var mealCount: Int
    /// Halten, Körperumbau, Definieren, Abnehmen: das Ziel ist ein Budget, kein Soll zum Auffüllen („übrig“).
    var isBudget: Bool
    /// K12: fehlende Nährwerte in den Einträgen des Tages („Eiweiß: 1 Eintrag ohne Angabe“), sonst nil.
    var missingNote: String? = nil

    /// `extraKcal`: GP-0116, verbrannte Kalorien aus Apple Health zum Kalorienziel (schon begrenzt, `Z2Activity.goalBonus`).
    /// `kcalTarget`: GP-0350, Tagesziel eines vergangenen Tages, wie es an dem Tag galt (`Z2DayTargets`); nil = Plan.
    /// `dayMacros`: GP-0350c (R4), Nährwert-Ziele eines vergangenen Tages, wie sie an dem Tag galten
    /// (`Z2DayTargets.macros`); nil = Plan. Nur mit Plan (ohne Plan gibt es keine Ziele für Kohlenhydrate und Fett).
    /// `countsMissing`: K12, Einträge ohne Angabe zählen; die Wochenleiste zeigt sie nicht und spart sich das Lesen.
    static func make(plan: GainPlan?, meals: [Meal], day: Date, calendar: Calendar = .current, countsMissing: Bool = true,
                     extraKcal: Double = 0, kcalTarget: Double? = nil,
                     dayMacros: Z2DayTargets.Macros? = nil) -> NewTodaySummary {
        let dayMeals: [Meal] = meals.on(day, calendar: calendar)
        let totals: Nutrients = dayMeals.totals
        var targets: DayTargets = DayTargets.make(plan: plan, on: day, calendar: calendar)
        if let kcalTarget, kcalTarget > 0, kcalTarget.isFinite { targets.kcal = kcalTarget }
        if plan != nil, let dayMacros, [dayMacros.protein, dayMacros.carbs, dayMacros.fat].allSatisfy(\.isFinite) {
            targets.protein = max(dayMacros.protein, 0)
            targets.carbs = max(dayMacros.carbs, 0)
            targets.fat = max(dayMacros.fat, 0)
        }
        if extraKcal > 0, extraKcal.isFinite { targets.kcal += extraKcal }
        let estimates: Bool = dayMeals.hasEstimates
        let span = dayMeals.kcalSpan
        // Rest aus der angezeigten Gegessen-Zahl (Prüfer 5.12.2026): Ziel minus „ca. gegessen“ ergibt genau den Rest,
        // die Rechnung geht im Kopf auf. Gegessen ist bei Schätzungen gerundet wie überall (`ApproxDisplay`).
        // GP-0350: dieselbe Rundung wie die Zählung (`Z2OneCount.shownKcal`).
        let shownEaten: Double = Z2OneCount.shownKcal(totals.kcal, hasEstimates: estimates)
        let left: RemainingValue = RemainingValue.make(value: shownEaten, target: targets.kcal, low: span.low,
                                                       high: span.high, step: 1)
        let budget: Bool = (plan?.currentPhase ?? .gain) != .gain || RecompGoal.isActive(plan)
        return NewTodaySummary(eaten: totals, targets: targets, left: left, hasEstimates: estimates,
                               mealCount: dayMeals.count, isBudget: budget, missingNote: countsMissing ? dayMeals.missingNote : nil)
    }

    /// Gegessen eines Nährwerts (Eiweiß, Kohlenhydrate, Fett).
    func eatenAmount(_ macro: SurfaceMacro) -> Double {
        switch macro {
        case .protein: return eaten.protein
        case .carbs: return eaten.carbs
        case .fat: return eaten.fat
        }
    }

    /// Ziel eines Nährwerts; `nil` ohne Plan (dann nur „gegessen“).
    func targetAmount(_ macro: SurfaceMacro) -> Double? {
        switch macro {
        case .protein: return targets.protein
        case .carbs: return targets.carbs
        case .fat: return targets.fat
        }
    }

    /// Anteil für den Ring, 0…1.
    var kcalProgress: Double { min(max(eaten.kcal / max(targets.kcal, 1), 0), 1) }
}

/// Wochenleiste der neuen „Heute“-Seite (Paket P4): die sieben Tage der Woche, in der ein Tag liegt, beginnend mit dem
/// ersten Wochentag der Region (Montag in Deutschland, Sonntag in den USA). Ohne SwiftUI, damit ohne Bildschirm testbar.
enum NewTodayWeek {
    /// Sieben Tage (Tagesbeginn), erster Tag = erster Wochentag des Kalenders.
    static func days(containing date: Date, calendar: Calendar = .current) -> [Date] {
        let day: Date = calendar.startOfDay(for: date)
        let weekday: Int = calendar.component(.weekday, from: day)
        let back: Int = (weekday - calendar.firstWeekday + 7) % 7
        let start: Date = calendar.date(byAdding: .day, value: -back, to: day) ?? day
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    }

    /// Kalender mit Montag als erstem Wochentag (Stufe 2, D195), unabhängig von der Geräte-Einstellung.
    static func mondayFirst(_ calendar: Calendar) -> Calendar {
        var c = calendar
        c.firstWeekday = 2
        c.minimumDaysInFirstWeek = 4
        return c
    }

    /// Sieben Tage der Wochenleiste: bei Stufe 2 immer Montag zuerst, sonst wie `days(containing:calendar:)`.
    static func stripDays(containing date: Date, stage2: Bool, calendar: Calendar = .current) -> [Date] {
        days(containing: date, calendar: stage2 ? mondayFirst(calendar) : calendar)
    }

    /// Kurzes Wochentagskürzel ohne Punkt, nach Sprache des Kalenders: „Mo Di Mi Do Fr Sa So“, englisch „Mon … Sun“.
    static func weekdayLabel(_ day: Date, calendar: Calendar = .current) -> String {
        let index: Int = calendar.component(.weekday, from: day) - 1
        let symbols: [String] = calendar.shortWeekdaySymbols
        guard symbols.indices.contains(index) else { return "" }
        return symbols[index].trimmingCharacters(in: CharacterSet(charactersIn: ". "))
    }

    /// Punkt je Tag: `true`, wenn der Tag mindestens einen Eintrag hat (gleiche Reihenfolge wie `days`).
    static func entryDots(for days: [Date], meals: [Meal], calendar: Calendar = .current) -> [Bool] {
        days.map { hasEntries($0, meals: meals, calendar: calendar) }
    }

    /// Hat dieser Tag mindestens einen Eintrag?
    static func hasEntries(_ day: Date, meals: [Meal], calendar: Calendar = .current) -> Bool {
        guard let range = dayRange(day, calendar: calendar) else {
            return meals.contains { calendar.isDate($0.date, inSameDayAs: day) }
        }
        return meals.contains { $0.date >= range.start && $0.date < range.end }
    }

    /// Einträge eines Tages über die Tagesgrenzen statt `isDate` je Eintrag (D241: mit 5400 Einträgen deutlich
    /// schneller, gleiches Ergebnis).
    private static func dayRange(_ day: Date, calendar: Calendar) -> (start: Date, end: Date)? {
        guard let interval = calendar.dateInterval(of: .day, for: day) else { return nil }
        return (interval.start, interval.end)
    }

    private static func mealsOn(_ day: Date, meals: [Meal], calendar: Calendar) -> [Meal] {
        guard let range = dayRange(day, calendar: calendar) else { return meals.on(day, calendar: calendar) }
        return meals.filter { $0.date >= range.start && $0.date < range.end }
    }

    /// Anteil des Tagesziels an Kalorien (0…1) für den Ring um den Tag in der Wochenleiste (Branchenstandard
    /// „Tagesringe“). Ohne Eintrag oder ohne Ziel 0. Rechnet mit `NewTodaySummary`, also wie die große Karte.
    static func progress(_ day: Date, plan: GainPlan?, meals: [Meal], calendar: Calendar = .current) -> Double {
        let dayMeals: [Meal] = mealsOn(day, meals: meals, calendar: calendar)
        guard !dayMeals.isEmpty else { return 0 }
        return NewTodaySummary.make(plan: plan, meals: dayMeals, day: day, calendar: calendar).kcalProgress
    }

    /// Punkt und Ring für alle Tage der Wochenleiste in einem Durchgang über die Einträge (D241): gleiche Werte wie
    /// `hasEntries` und `progress` je Tag, aber die Eintragsliste wird nur einmal gelesen statt je Tag mehrfach.
    static func stripInfo(for days: [Date], plan: GainPlan?, meals: [Meal],
                          calendar: Calendar = .current) -> [(has: Bool, progress: Double)] {
        let starts: [Date] = days.map { calendar.startOfDay(for: $0) }
        guard let lower = starts.min(), let last = starts.max(),
              let upper = calendar.dateInterval(of: .day, for: last)?.end else {
            return days.map { (has: hasEntries($0, meals: meals, calendar: calendar),
                               progress: progress($0, plan: plan, meals: meals, calendar: calendar)) }
        }
        var byDay: [Date: [Meal]] = [:]
        for meal in meals {
            let date: Date = meal.date
            guard date >= lower && date < upper else { continue }
            byDay[calendar.startOfDay(for: date), default: []].append(meal)
        }
        return zip(days, starts).map { day, start in
            let dayMeals: [Meal] = byDay[start] ?? []
            guard !dayMeals.isEmpty else { return (has: false, progress: 0) }
            return (has: true, progress: NewTodaySummary.make(plan: plan, meals: dayMeals, day: day, calendar: calendar,
                                                               countsMissing: false).kcalProgress)
        }
    }

    /// Gewählter Tag oder, ohne Wahl, heute (immer als Tagesbeginn).
    static func chosenDay(_ selected: Date?, today: Date = .now, calendar: Calendar = .current) -> Date {
        calendar.startOfDay(for: selected ?? today)
    }
}
