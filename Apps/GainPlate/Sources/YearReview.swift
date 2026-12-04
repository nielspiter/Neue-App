import Foundation

/// Rückblick (Abgleich MacroFactor Nr. 146, 150, 151): ein Zeitraum im Ganzen, gruppiert nach Monat oder Woche.
/// Gerechnet nur auf dem iPhone aus Tagebuch und Waage. Ehrlich: Tage ohne Eintrag sind unbekannt (nie 0 kcal),
/// Durchschnitte nur aus Tagen mit Einträgen und als Spanne mit „≈“, heute zählt erst ab morgen.
enum ReviewSpan: String, CaseIterable, Identifiable {
    case thisYear, last12, lastYear, last3

    var id: String { rawValue }

    /// Zeitraum (Beginn bis Ende, Ende exklusiv). „Dieses Jahr“ und „Letzte 12 Monate“ enden heute.
    func interval(now: Date = .now, calendar: Calendar = .current) -> DateInterval {
        let today = calendar.startOfDay(for: now)
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: today) ?? now
        switch self {
        case .thisYear:
            let start = calendar.dateInterval(of: .year, for: now)?.start ?? today
            return DateInterval(start: start, end: tomorrow)
        case .last12:
            let start = calendar.date(byAdding: .month, value: -12, to: tomorrow) ?? today
            return DateInterval(start: calendar.startOfDay(for: start), end: tomorrow)
        case .lastYear:
            let thisYear = calendar.dateInterval(of: .year, for: now)?.start ?? today
            let start = calendar.date(byAdding: .year, value: -1, to: thisYear) ?? thisYear
            return DateInterval(start: start, end: thisYear)
        case .last3:
            let start = calendar.date(byAdding: .month, value: -3, to: tomorrow) ?? today
            return DateInterval(start: calendar.startOfDay(for: start), end: tomorrow)
        }
    }

    /// Kurze Zeiträume je Woche, lange je Monat.
    var grouping: Calendar.Component { self == .last3 ? .weekOfYear : .month }
}

/// Eine Gruppe (Monat oder Woche) im Rückblick.
struct ReviewGroup: Equatable, Identifiable {
    let start: Date
    /// Kalendertage der Gruppe im Zeitraum, höchstens bis gestern bzw. heute.
    let days: Int
    let loggedDays: Int
    /// Schnitt der eingetragenen Tage (Mitte, untere und obere Grenze der Spannen), 0 ohne Tage.
    let avgKcal: Double
    let avgKcalLow: Double
    let avgKcalHigh: Double
    let avgProtein: Double
    /// Trend am Ende der Gruppe (letzter Trendwert darin), nil ohne Wiegung.
    let trendKg: Double?
    let weighIns: Int

    var id: Date { start }
}

/// Ergebnis des Rückblicks.
struct PeriodReview: Equatable {
    let interval: DateInterval
    /// Tage im Zeitraum bis gestern (heute läuft noch).
    let elapsedDays: Int
    let loggedDays: Int
    let weighIns: Int
    let avgKcal: Double
    let avgKcalLow: Double
    let avgKcalHigh: Double
    let avgProtein: Double
    let hasEstimates: Bool
    /// Trend am Anfang und Ende des Zeitraums (nil ohne zwei Wiegungen).
    let trendStartKg: Double?
    let trendEndKg: Double?
    /// Längste Folge von Tagen mit Einträgen.
    let longestRun: Int
    /// Wochentag (1 = Sonntag) mit den meisten Einträgen.
    let topWeekday: Int?
    /// Am häufigsten eingetragene Gerichte (Name, Anzahl), höchstens drei.
    let topMeals: [ReviewMealCount]
    let groups: [ReviewGroup]

    /// Veränderung laut Trend mit ehrlicher Unschärfe (± Schwankung, die auch der Trend nicht ganz glättet).
    var changeKg: (mid: Double, low: Double, high: Double)? {
        guard let a = trendStartKg, let b = trendEndKg else { return nil }
        let mid = b - a
        return (mid: mid, low: mid - Expenditure.trendNoiseKg, high: mid + Expenditure.trendNoiseKg)
    }

    var hasData: Bool { loggedDays > 0 || weighIns > 0 }
}

struct ReviewMealCount: Equatable {
    let name: String
    let count: Int
}

enum PeriodReviewMath {
    static func make(span: ReviewSpan, intake: [IntakeDay], weights: [(date: Date, kg: Double)],
                     mealNames: [(date: Date, name: String)], now: Date = .now,
                     calendar: Calendar = .current) -> PeriodReview {
        make(interval: span.interval(now: now, calendar: calendar), grouping: span.grouping, intake: intake,
             weights: weights, mealNames: mealNames, now: now, calendar: calendar)
    }

    static func make(interval: DateInterval, grouping: Calendar.Component, intake: [IntakeDay],
                     weights: [(date: Date, kg: Double)], mealNames: [(date: Date, name: String)],
                     now: Date = .now, calendar: Calendar = .current) -> PeriodReview {
        let today = calendar.startOfDay(for: now)
        // Heute zählt nicht (der Tag läuft noch); Ende ist der frühere Wert aus Zeitraum-Ende und heute.
        let end = min(interval.end, today)
        // Paket P9 (G-A11): als „nicht alles eingetragen“ markierte Tage zählen im Rückblick nicht (Schnitt und Basis).
        let days = intake.filter { !$0.markedIncomplete && $0.day >= interval.start && $0.day < end }
        let valid = weights.filter { $0.kg > 0 && $0.date <= now }
        let inPeriod = valid.filter { $0.date >= interval.start && $0.date < interval.end }
        // Trend aus allen Wiegungen bis zum Ende, damit der Anfang des Zeitraums schon ruhig ist.
        let trend = WeightTrend.smooth(valid.filter { $0.date < interval.end })
        let trendIn = trend.filter { $0.date >= interval.start }
        let elapsedRaw: Int = calendar.dateComponents([.day], from: interval.start, to: end).day ?? 0
        let elapsed: Int = max(elapsedRaw, 0)

        let avg = averages(days)
        let names = mealNames.filter { $0.date >= interval.start && $0.date < interval.end }
        var nameCounts: [String: Int] = [:]
        for entry in names {
            let trimmed: String = entry.name.trimmingCharacters(in: .whitespaces)
            if !trimmed.isEmpty { nameCounts[trimmed, default: 0] += 1 }
        }
        var counts: [ReviewMealCount] = nameCounts.map { ReviewMealCount(name: $0.key, count: $0.value) }
        counts.sort(by: Self.mealOrder)
        var weekdayCounts: [Int: Int] = [:]
        for day in days {
            let weekday: Int = calendar.component(.weekday, from: day.day)
            weekdayCounts[weekday, default: 0] += 1
        }
        var topWeekday: Int?
        var topCount: Int = 0
        for weekday in weekdayCounts.keys.sorted() {
            let count: Int = weekdayCounts[weekday] ?? 0
            if count > topCount { topCount = count; topWeekday = weekday }
        }

        let hasTrend: Bool = trendIn.count >= 2
        let trendStart: Double? = hasTrend ? trendIn.first?.kg : nil
        let trendEnd: Double? = hasTrend ? trendIn.last?.kg : nil
        let hasEstimates: Bool = days.contains { $0.hasEstimates }
        let run: Int = longestRun(days.map { $0.day }, calendar: calendar)
        let topMeals: [ReviewMealCount] = Array(counts.prefix(3))
        let reviewGroups: [ReviewGroup] = groups(interval: interval, end: end, grouping: grouping, days: days,
                                                 trend: trendIn, weights: inPeriod, calendar: calendar)
        return PeriodReview(
            interval: interval, elapsedDays: elapsed, loggedDays: days.count, weighIns: inPeriod.count,
            avgKcal: avg.kcal, avgKcalLow: avg.low, avgKcalHigh: avg.high, avgProtein: avg.protein,
            hasEstimates: hasEstimates, trendStartKg: trendStart, trendEndKg: trendEnd,
            longestRun: run, topWeekday: days.isEmpty ? nil : topWeekday,
            topMeals: topMeals, groups: reviewGroups)
    }

    private static func mealOrder(_ a: ReviewMealCount, _ b: ReviewMealCount) -> Bool {
        if a.count != b.count { return a.count > b.count }
        return a.name < b.name
    }

    /// Paket P9 (G-A11): Tage, die als „nicht alles eingetragen“ markiert sind, zählen im Schnitt nicht.
    static func averages(_ all: [IntakeDay]) -> (kcal: Double, low: Double, high: Double, protein: Double) {
        let days: [IntakeDay] = all.filter { !$0.markedIncomplete }
        guard !days.isEmpty else { return (0, 0, 0, 0) }
        let n = Double(days.count)
        var kcalSum: Double = 0
        var lowSum: Double = 0
        var highSum: Double = 0
        var proteinSum: Double = 0
        for day in days {
            let mid: Double = day.kcal
            kcalSum += mid
            // Tage mit festen Zahlen haben keine Spanne: dann zählt die Zahl selbst als untere und obere Grenze.
            let lowValue: Double = day.kcalLow > 0 ? min(day.kcalLow, mid) : mid
            let highValue: Double = day.kcalHigh > 0 ? max(day.kcalHigh, mid) : mid
            lowSum += lowValue
            highSum += highValue
            proteinSum += day.protein
        }
        return (kcalSum / n, lowSum / n, highSum / n, proteinSum / n)
    }

    static func longestRun(_ days: [Date], calendar: Calendar = .current) -> Int {
        let sorted = Set(days.map { calendar.startOfDay(for: $0) }).sorted()
        var best = 0, run = 0
        var previous: Date?
        for day in sorted {
            if let p = previous, let next = calendar.date(byAdding: .day, value: 1, to: p),
               calendar.isDate(next, inSameDayAs: day) {
                run += 1
            } else {
                run = 1
            }
            best = max(best, run)
            previous = day
        }
        return best
    }

    private static func groups(interval: DateInterval, end: Date, grouping: Calendar.Component, days: [IntakeDay],
                               trend: [(date: Date, kg: Double)], weights: [(date: Date, kg: Double)],
                               calendar: Calendar) -> [ReviewGroup] {
        var out: [ReviewGroup] = []
        var cursor = calendar.dateInterval(of: grouping, for: interval.start)?.start ?? interval.start
        var guardCount = 0
        while cursor < interval.end, guardCount < 120 {
            guardCount += 1
            guard let next = calendar.dateInterval(of: grouping, for: cursor)?.end, next > cursor else { break }
            let from = max(cursor, interval.start)
            let to = min(next, interval.end)
            let laterEnd: Date = max(end, from)
            let countedEnd: Date = min(to, laterEnd)
            let spanRaw: Int = calendar.dateComponents([.day], from: from, to: countedEnd).day ?? 0
            let span: Int = max(spanRaw, 0)
            let inGroup = days.filter { $0.day >= from && $0.day < to }
            let avg = averages(inGroup)
            let trendKg = trend.last(where: { $0.date >= from && $0.date < to })?.kg
            let weighIns = weights.filter { $0.date >= from && $0.date < to }.count
            if from < interval.end && (span > 0 || !inGroup.isEmpty || weighIns > 0) {
                out.append(ReviewGroup(start: from, days: span, loggedDays: inGroup.count, avgKcal: avg.kcal,
                                       avgKcalLow: avg.low, avgKcalHigh: avg.high, avgProtein: avg.protein,
                                       trendKg: trendKg, weighIns: weighIns))
            }
            cursor = next
        }
        return out
    }
}
