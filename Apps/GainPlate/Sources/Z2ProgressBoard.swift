import Foundation

/// GP-0295 (Soll-Video 9.12.2026, Paket 5): „Fortschritt“ neu und anders gezeichnet. Vier Karten ohne Linien- und
/// Ringdiagramme, nur waagerechte Leisten und Skalen:
/// - Gewichtsweg: Start → jetzt → Ziel auf einer Strecke, mit Anteil des Wegs und Veränderung seit dem Start.
/// - BMI-Skala: durchgehende Skala von 15 bis 35 mit den üblichen Grenzen 18,5 / 25 / 30 und einer Markierung.
/// - Tageskalorien Soll gegen Ist: je Tag der Woche eine Leiste mit Soll-Strich (gleiche Lage-Regel wie „Heute“).
/// - Energiebilanz: Ø zugeführt der Woche gegen den geschätzten Verbrauch (`Expenditure`), Abstand je Tag.
/// Zahlen nur, wo „Fortschritt“ sie heute zeigt (Schutzfall und zahlenarm wie bisher ohne Zahlen).
enum Z2ProgressBoard {
    /// Neue Oberfläche mit Stufe 2 (nie den Schlüssel roh lesen, Test D237).
    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    // MARK: BMI-Skala

    static let bmiLow: Double = 15
    static let bmiHigh: Double = 35
    /// Grenzen wie `NewProgressSummary.bmiBand` (WHO): Untergewicht, Normal, Übergewicht, Adipositas.
    static let bmiLimits: [Double] = [18.5, 25, 30]

    /// Lage auf der Skala, 0…1.
    static func bmiPosition(_ bmi: Double) -> Double {
        min(max((bmi - bmiLow) / (bmiHigh - bmiLow), 0), 1)
    }

    // MARK: Gewichtsweg

    struct Journey: Equatable {
        var startKg: Double
        var currentKg: Double
        var goalKg: Double
        /// Anteil des Wegs 0…1 (am Trend gemessen, `NewProgressSummary.goalProgress`).
        var progress: Double

        var changeKg: Double { currentKg - startKg }
        var leftKg: Double { goalKg - currentKg }
    }

    /// Nur mit Start, aktuellem Gewicht, Ziel und Anteil; beim Halten (Start = Ziel) keine Strecke.
    static func journey(startKg: Double?, currentKg: Double?, goalKg: Double?, progress: Double?) -> Journey? {
        guard let start = startKg, let current = currentKg, let goal = goalKg, let progress,
              start > 0, current > 0, goal > 0, abs(goal - start) >= 0.5 else { return nil }
        return Journey(startKg: start, currentKg: current, goalKg: goal, progress: min(max(progress, 0), 1))
    }

    // MARK: Tageskalorien

    struct DayRow: Equatable {
        var date: Date
        var eaten: Double
        var target: Double
        var hasEntries: Bool
        var isToday: Bool
        var state: Z2Balance.State?
        /// Anteil für die Leiste, 0…1 (1 = 150 % des Solls).
        var share: Double
    }

    static func dayRows(_ week: [NewProgressSummary.DayBar], isBudget: Bool) -> [DayRow] {
        week.map { day in
            DayRow(date: day.date, eaten: day.eaten, target: day.target, hasEntries: day.hasEntries, isToday: day.isToday,
                   state: day.hasEntries ? Z2Balance.state(eaten: day.eaten, goal: day.target, isBudget: isBudget) : nil,
                   share: day.target > 0 ? min(max(day.eaten / day.target, 0), 1.5) / 1.5 : 0)
        }
    }

    /// Durchschnitt der Tage mit Einträgen; nil ohne solche Tage.
    static func averageEaten(_ week: [NewProgressSummary.DayBar]) -> Double? {
        let logged = week.filter(\.hasEntries)
        guard !logged.isEmpty else { return nil }
        return logged.reduce(0) { $0 + $1.eaten } / Double(logged.count)
    }

    static func daysInTarget(_ rows: [DayRow]) -> Int { rows.filter { $0.state == .inTarget }.count }

    // MARK: Energiebilanz

    struct Balance: Equatable {
        var intake: Double
        var expenditure: Double
        /// Zugeführt minus Verbrauch je Tag: positiv = Überschuss (Aufbau), negativ = Defizit.
        var delta: Double { intake - expenditure }
    }

    static func balance(averageIntake: Double?, expenditure: Double?) -> Balance? {
        guard let intake = averageIntake, let spent = expenditure, intake > 0, spent > 0,
              intake.isFinite, spent.isFinite else { return nil }
        return Balance(intake: intake, expenditure: spent)
    }

    /// Satz zur Bilanz, mit Vorzeichen-Wort statt nur Farbe.
    static func balanceText(_ balance: Balance) -> String {
        let amount: String = Z2Balance.energy(abs(balance.delta))
        let text: String = balance.delta >= 0 ? T("gp295.balance.surplus", amount) : T("gp295.balance.deficit", amount)
        return Z2Units.relabel(text)
    }
}

// MARK: GP-0300 (Rückmeldung Niels 9.12., Teile 3 und 4): Fortschritt mit Sollbereich

extension Z2ProgressBoard {
    /// Ein Tag im Monatsfeld: gegessen (nil ohne Einträge) und Stufe zum Sollbereich.
    struct MonthDay: Equatable {
        var date: Date
        var eaten: Double?
        var level: Z2TargetRange.Level?
        var position: Z2TargetRange.Position?
    }

    /// Tage eines Monats bis heute; Stufe nur an Tagen mit Einträgen. `eatenByDay`: Tagesbeginn → kcal.
    /// `neutralToday`: den laufenden Tag nicht werten (GP-0301), er zeigt nur seine Zahl.
    static func monthDays(month: Date, eatenByDay: [Date: Double], range: Z2TargetRange.Range, today: Date,
                          neutralToday: Bool = false, history: [Z2RangeHistory.Entry] = [],
                          calendar: Calendar = .current) -> [MonthDay] {
        guard let interval = calendar.dateInterval(of: .month, for: month) else { return [] }
        var out: [MonthDay] = []
        var day: Date = interval.start
        let end: Date = min(interval.end, calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: today)) ?? interval.end)
        while day < end {
            let eaten: Double? = eatenByDay[calendar.startOfDay(for: day)].flatMap { $0 > 0 ? $0 : nil }
            let rated: Bool = !(neutralToday && calendar.isDate(day, inSameDayAs: today))
            // GP-0302: Tage vor einer Neu-Berechnung mit dem Bereich, der damals galt.
            let dayRange: Z2TargetRange.Range = Z2RangeHistory.pastRange(on: day, in: history, calendar: calendar) ?? range
            out.append(MonthDay(date: day, eaten: eaten,
                                level: rated ? eaten.map { Z2TargetRange.level(eaten: $0, in: dayRange) } : nil,
                                position: rated ? eaten.map { Z2TargetRange.position(eaten: $0, in: dayRange) } : nil))
            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = next
        }
        return out
    }

    /// GP-0316: Gesamtansage des Monats: Tage im Bereich von den gewerteten Tagen (mit Eintrag, ohne den neutralen Tag).
    static func monthSummary(_ days: [MonthDay]) -> (inside: Int, rated: Int) {
        let rated: [MonthDay] = days.filter { $0.position != nil }
        return (rated.filter { $0.position == .inside }.count, rated.count)
    }

    /// Summe je Tag (Tagesbeginn) aus Einträgen.
    static func eatenByDay(_ entries: [(date: Date, kcal: Double)], calendar: Calendar = .current) -> [Date: Double] {
        var out: [Date: Double] = [:]
        for entry in entries { out[calendar.startOfDay(for: entry.date), default: 0] += entry.kcal }
        return out
    }

    /// Tage der Woche mit Einträgen im Sollbereich.
    static func daysInRange(_ week: [NewProgressSummary.DayBar], range: Z2TargetRange.Range) -> Int {
        week.filter { $0.hasEntries && Z2TargetRange.position(eaten: $0.eaten, in: range) == .inside }.count
    }

    /// Annäherung: liegt der Wochenschnitt näher am Bereich als der Schnitt der Woche davor? nil ohne Vergleich.
    static func approaching(thisWeek: Double?, lastWeek: Double?, range: Z2TargetRange.Range) -> Bool? {
        guard let now = thisWeek, let before = lastWeek else { return nil }
        func distance(_ v: Double) -> Double { v < range.low ? range.low - v : (v > range.high ? v - range.high : 0) }
        return distance(now) < distance(before)
    }
}
