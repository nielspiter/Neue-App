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

    /// GP-0350: Zahl und Lage aus der gerundeten Zahl (`DayBar.shownEaten`), wie die Zählung.
    static func dayRows(_ week: [NewProgressSummary.DayBar], isBudget: Bool) -> [DayRow] {
        week.map { (day: NewProgressSummary.DayBar) -> DayRow in
            let eaten: Double = day.shownEaten
            return DayRow(date: day.date, eaten: eaten, target: day.target, hasEntries: day.hasEntries, isToday: day.isToday,
                          state: day.hasEntries ? Z2Balance.state(eaten: eaten, goal: day.target, isBudget: isBudget) : nil,
                          share: day.target > 0 ? min(max(eaten / day.target, 0), 1.5) / 1.5 : 0)
        }
    }

    /// Durchschnitt der Tage mit Einträgen; nil ohne solche Tage.
    static func averageEaten(_ week: [NewProgressSummary.DayBar]) -> Double? {
        let logged = week.filter(\.hasEntries)
        guard !logged.isEmpty else { return nil }
        return logged.reduce(0) { $0 + $1.shownEaten } / Double(logged.count)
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
        // GP-0348: `amount` ist schon in der gewählten Einheit, darum `Z2Units.sentence` statt `T()`.
        return balance.delta >= 0 ? Z2Units.sentence("gp295.balance.surplus", amount)
                                  : Z2Units.sentence("gp295.balance.deficit", amount)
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
    /// GP-0349: `targetOn` = Tagesziel des Plans je Tag (Tag mit Ziel über dem Bereich neutral wie auf der Karte),
    /// `protectionDays` = Schutztage (nie gewertet, `Z2OneCount.protectionDays`).
    static func monthDays(month: Date, eatenByDay: [Date: Double], range: Z2TargetRange.Range, today: Date,
                          neutralToday: Bool = false, history: [Z2RangeHistory.Entry] = [],
                          targetOn: ((Date) -> Double)? = nil, protectionDays: Set<String> = [],
                          incomplete: Set<String> = [],
                          calendar: Calendar = .current) -> [MonthDay] {
        guard let interval = calendar.dateInterval(of: .month, for: month) else { return [] }
        return days(in: interval, eatenByDay: eatenByDay, range: range, today: today, neutralToday: neutralToday, history: history,
                    targetOn: targetOn, protectionDays: protectionDays, incomplete: incomplete, calendar: calendar)
    }

    /// GP-0375: dieselbe Wertung für jeden Zeitraum (Monat, Kalenderwochen im Fortschritt), Tage bis heute.
    static func days(in interval: DateInterval, eatenByDay: [Date: Double], range: Z2TargetRange.Range, today: Date,
                     neutralToday: Bool = false, history: [Z2RangeHistory.Entry] = [],
                     targetOn: ((Date) -> Double)? = nil, protectionDays: Set<String> = [],
                     incomplete: Set<String> = [], calendar: Calendar = .current) -> [MonthDay] {
        var out: [MonthDay] = []
        var day: Date = interval.start
        let end: Date = min(interval.end, calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: today)) ?? interval.end)
        while day < end {
            let eaten: Double? = eatenByDay[calendar.startOfDay(for: day)].flatMap { $0 > 0 ? $0 : nil }
            // GP-0343 (H5): dieselbe Regel wie `ratedWeek` (laufender Tag neutral, unvollständige Tage nicht gewertet).
            // GP-0302: Tage vor einer Neu-Berechnung mit dem Bereich, der damals galt.
            let rangeThen: Z2TargetRange.Range = Self.dayRange(day, current: range, history: history, calendar: calendar)
            // GP-0349: Schutztage nie; Tagesziel über dem Bereich und Tag darin: neutral wie die Karte (wie `ratedWeek`).
            let rated: Bool = isRated(day, today: today, neutralToday: neutralToday,
                                      incomplete: incomplete.union(protectionDays), calendar: calendar)
                && !(eaten.map { Z2TargetRange.targetAbove(eaten: $0, target: targetOn?(day), in: rangeThen) } ?? false)
            out.append(MonthDay(date: day, eaten: eaten,
                                level: rated ? eaten.map { Z2TargetRange.level(eaten: $0, in: rangeThen) } : nil,
                                position: rated ? eaten.map { Z2TargetRange.position(eaten: $0, in: rangeThen) } : nil))
            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = next
        }
        return out
    }

    /// Anfang der Kalenderwoche, `weeksAgo` Wochen vor der laufenden, bis zu ihrem Ende.
    static func calendarWeek(weeksAgo: Int, today: Date, calendar: Calendar) -> DateInterval? {
        guard let day = calendar.date(byAdding: .day, value: -7 * weeksAgo, to: today) else { return nil }
        return calendar.dateInterval(of: .weekOfYear, for: day)
    }

    /// GP-0316: Gesamtansage des Monats: Tage im Bereich von den gewerteten Tagen (mit Eintrag, ohne den neutralen Tag).
    static func monthSummary(_ days: [MonthDay]) -> (inside: Int, rated: Int) {
        let rated: [MonthDay] = days.filter { $0.position != nil }
        return (rated.filter { $0.position == .inside }.count, rated.count)
    }

    /// GP-0350: Summe je Tag (Tagesbeginn) wie angezeigt und gezählt: mit Schätzungen am Tag die gerundete „ca.“-Zahl
    /// (`Z2OneCount.shownKcal`, dieselbe Rundung wie Karte und Woche).
    static func shownByDay(_ meals: [Meal], calendar: Calendar = .current) -> [Date: Double] {
        var sums: [Date: (kcal: Double, estimates: Bool)] = [:]
        for meal in meals {
            let day: Date = calendar.startOfDay(for: meal.date)
            let before: (kcal: Double, estimates: Bool) = sums[day] ?? (kcal: 0, estimates: false)
            sums[day] = (kcal: before.kcal + meal.kcal, estimates: before.estimates || meal.isEstimate)
        }
        return sums.mapValues { (sum: (kcal: Double, estimates: Bool)) -> Double in
            Z2OneCount.shownKcal(sum.kcal, hasEstimates: sum.estimates)
        }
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

    // MARK: GP-0343 (Ablauf-Runde H5): bewertete Woche als einzige Quelle

    /// Bereich, der an `day` galt (vor einer Neu-Berechnung der damalige, `Z2RangeHistory`), sonst der heutige.
    static func dayRange(_ day: Date, current range: Z2TargetRange.Range, history: [Z2RangeHistory.Entry],
                         calendar: Calendar = .current) -> Z2TargetRange.Range {
        Z2RangeHistory.pastRange(on: day, in: history, calendar: calendar) ?? range
    }

    /// Wird der Tag gewertet? Nicht der laufende Tag, solange er neutral bleibt (`Z2TargetRange.neutralToday`), und nicht
    /// ein Tag, der als „nicht alles eingetragen“ markiert ist (`DayCompleteness.incompleteDays`).
    static func isRated(_ day: Date, today: Date, neutralToday: Bool, incomplete: Set<String>,
                        calendar: Calendar = .current) -> Bool {
        if neutralToday && calendar.isDate(day, inSameDayAs: today) { return false }
        return !incomplete.contains(DayCompleteness.dayKey(day, calendar: calendar))
    }

    /// Ein Tag der Woche mit Wertung: `position` nil = nicht gewertet (ohne Eintrag, laufender Tag, unvollständig).
    struct RatedDay: Equatable {
        var date: Date
        var eaten: Double
        var hasEntries: Bool
        var range: Z2TargetRange.Range
        var position: Z2TargetRange.Position?
    }

    /// Die Woche, wie Fortschritt sie zählt: Tage im Bereich, gewertete Tage und Schnitt (nur gewertete Tage).
    struct RatedWeek: Equatable {
        var days: [RatedDay]

        var ratedDays: [RatedDay] { days.filter { $0.position != nil } }
        var inside: Int { ratedDays.filter { $0.position == .inside }.count }
        var ratedCount: Int { ratedDays.count }
        /// Schnitt der gewerteten Tage; nil ohne solche Tage (dann auch keine Bilanz).
        var average: Double? {
            let rated: [RatedDay] = ratedDays
            guard !rated.isEmpty else { return nil }
            return rated.reduce(0) { $0 + $1.eaten } / Double(rated.count)
        }
    }

    /// EINZIGE Quelle für Zähler „x von y Tagen“, Wochenschnitt, Bilanz, Leisten und Tabelle auf „Fortschritt“; dieselbe
    /// Regel wie der Monats-Kalender (`monthDays`) und der Wochenbericht (`WeeklyDigest.summary`).
    static func ratedWeek(_ week: [NewProgressSummary.DayBar], range: Z2TargetRange.Range,
                          history: [Z2RangeHistory.Entry] = [], incomplete: Set<String> = [],
                          neutralToday: Bool, today: Date = .now, calendar: Calendar = .current) -> RatedWeek {
        RatedWeek(days: week.map { (day: NewProgressSummary.DayBar) -> RatedDay in
            let rangeThen: Z2TargetRange.Range = Self.dayRange(day.date, current: range, history: history, calendar: calendar)
            // GP-0350: dieselbe gerundete Zahl wie die Anzeige (`Z2OneCount.shownKcal`).
            let eaten: Double = day.shownEaten
            let rated: Bool = day.hasEntries && eaten > 0
                && isRated(day.date, today: today, neutralToday: neutralToday, incomplete: incomplete, calendar: calendar)
                // GP-0349: Tagesziel über dem Bereich (Schutz-Bremse oder anderer Grund) und Tag darin: neutral wie die
                // Karte auf „Heute“, nicht „über“. Schutztage kommen über `incomplete` (`Z2OneCount.excludedDays`).
                && !Z2TargetRange.targetAbove(eaten: eaten, target: day.target, in: rangeThen)
            return RatedDay(date: day.date, eaten: eaten, hasEntries: day.hasEntries, range: rangeThen,
                            position: rated ? Z2TargetRange.position(eaten: eaten, in: rangeThen) : nil)
        })
    }

    /// GP-0352 (Bündel 11, Punkt 4): Schnitt der Woche VOR der gewählten Woche. `weeksBack` wie
    /// `NewProgressSummary.make` (0 = diese Woche bis heute, 1 = letzte, höchstens 3): die gewählte Woche endet
    /// `weeksBack * 7` Tage vor heute, die Woche davor sind die sieben Tage davor. Tage mit 0 kcal, unvollständige Tage
    /// und Schutztage (`excluded`) zählen nicht. `byDay`: Tagesbeginn → gezeigte Zahl (`shownByDay`).
    static func weekBeforeAverage(byDay: [Date: Double], excluded: Set<String>, weeksBack: Int, today: Date = .now,
                                  calendar: Calendar = .current) -> Double? {
        let shift: Int = min(max(weeksBack, 0), 3) * 7
        let start: Date = calendar.startOfDay(for: today)
        let values: [Double] = ((7 + shift)..<(14 + shift)).compactMap { (offset: Int) -> Double? in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: start),
                  !excluded.contains(DayCompleteness.dayKey(day, calendar: calendar)) else { return nil }
            return byDay[day]
        }.filter { $0 > 0 }
        guard !values.isEmpty else { return nil }
        return values.reduce(0, +) / Double(values.count)
    }

    /// Annäherung: liegt der Wochenschnitt näher am Bereich als der Schnitt der Woche davor? nil ohne Vergleich.
    static func approaching(thisWeek: Double?, lastWeek: Double?, range: Z2TargetRange.Range) -> Bool? {
        guard let now = thisWeek, let before = lastWeek else { return nil }
        func distance(_ v: Double) -> Double { v < range.low ? range.low - v : (v > range.high ? v - range.high : 0) }
        return distance(now) < distance(before)
    }
}
