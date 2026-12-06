import Foundation

/// „Einblicke“ auf Fortschritt (Vorbild MacroFactor „Einblicke und Analysen“): reine Rechnungen ohne Ansicht.
/// Grundregel wie überall in GainPlate: Nur Tage mit Einträgen zählen, ein Tag ohne Eintrag ist unbekannt (nie 0 kcal),
/// und heute zählt in Durchschnitten erst ab morgen (der Tag läuft noch).

/// Ein Tag im Tagebuch, zusammengefasst. Es gibt ihn nur, wenn an dem Tag mindestens ein Eintrag steht.
struct IntakeDay: Equatable {
    /// Tagesbeginn.
    let day: Date
    let kcal: Double
    /// Summe der Spannen (bei festen Zahlen gleich `kcal`).
    let kcalLow: Double
    let kcalHigh: Double
    let protein: Double
    let carbs: Double
    let fat: Double
    /// Mindestens eine unbestätigte Schätzung (Foto, Text) dabei.
    let hasEstimates: Bool
    /// Vom Nutzer als „nicht alles eingetragen“ markiert (G-A3): zählt nicht für Verbrauch und Energiebilanz.
    var markedIncomplete: Bool = false

    static func make(meals: [Meal], incompleteDays: Set<String> = [], calendar: Calendar = .current) -> [IntakeDay] {
        let groups = Dictionary(grouping: meals) { calendar.startOfDay(for: $0.date) }
        return groups.map { day, list -> IntakeDay in
            let totals = list.totals
            let span = list.kcalSpan
            return IntakeDay(day: day, kcal: totals.kcal, kcalLow: span.low, kcalHigh: span.high,
                             protein: totals.protein, carbs: totals.carbs, fat: totals.fat,
                             hasEstimates: list.hasEstimates,
                             markedIncomplete: incompleteDays.contains(DayCompleteness.dayKey(day, calendar: calendar)))
        }
        .sorted { $0.day < $1.day }
    }
}

/// Zeitraum-Leiste der Detailseiten: 1W / 1M / 3M / 6M / 1J / Alle.
enum InsightRange: String, CaseIterable, Identifiable {
    case week, month, quarter, half, year, all

    var id: String { rawValue }

    /// Tage im Zeitraum, heute eingeschlossen; `nil` bei „Alle“.
    var days: Int? {
        switch self {
        case .week: return 7
        case .month: return 30
        case .quarter: return 91
        case .half: return 182
        case .year: return 365
        case .all: return nil
        }
    }

    var label: String { T("insight.range.\(rawValue)") }

    /// Bis drei Monate ein Balken je Tag, darüber je Woche (sonst werden die Balken zu dünn).
    var bucketDays: Int {
        guard let days else { return 7 }
        return days <= 91 ? 1 : 7
    }

    /// Erster Tag des Zeitraums. Bei „Alle“ der früheste Tag mit Daten (oder heute).
    func start(now: Date, earliest: Date?, calendar: Calendar = .current) -> Date {
        let today = calendar.startOfDay(for: now)
        if let days { return calendar.date(byAdding: .day, value: -(days - 1), to: today) ?? today }
        return min(earliest.map { calendar.startOfDay(for: $0) } ?? today, today)
    }
}

/// Die vier Nährwerte mit eigener Kachel.
enum InsightNutrient: String, CaseIterable {
    case kcal, protein, carbs, fat

    func value(_ day: IntakeDay) -> Double {
        switch self {
        case .kcal: return day.kcal
        case .protein: return day.protein
        case .carbs: return day.carbs
        case .fat: return day.fat
        }
    }

    /// Gezeigte Rundung: kcal auf 50, Gramm auf 5 (ein Schnitt aus Schätzungen ist nie genauer).
    var step: Double { self == .kcal ? 50 : 5 }
    var unit: String { self == .kcal ? "kcal" : "g" }

    /// Tagesziel aus dem Programm für diesen Tag (je Wochentag, mit Trainingstag-Zuschlag).
    func target(plan: GainPlan, on day: Date, calendar: Calendar = .current) -> Double {
        switch self {
        case .kcal: return plan.kcalTarget(on: day, calendar: calendar)
        case .protein: return plan.proteinTarget(on: day, calendar: calendar)
        case .carbs: return plan.carbsTarget(on: day, calendar: calendar)
        case .fat: return plan.fatTarget(on: day, calendar: calendar)
        }
    }

    /// Schattierter Zielbereich um das Ziel (nur kcal und Eiweiß; bei Fett und Kohlenhydraten nur die Linie).
    func band(target: Double) -> (low: Double, high: Double)? {
        switch self {
        case .kcal: return (target * 0.95, target * 1.1)
        case .protein: return (target, target * 1.3)
        case .carbs, .fat: return nil
        }
    }
}

/// Kacheln der Einblicke.
enum InsightMetric: String, CaseIterable, Identifiable, Hashable {
    case expenditure, weightTrend, energyBalance, goalProgress, kcal, protein, carbs, fat

    var id: String { rawValue }

    var nutrient: InsightNutrient? {
        switch self {
        case .kcal: return .kcal
        case .protein: return .protein
        case .carbs: return .carbs
        case .fat: return .fat
        default: return nil
        }
    }

    var title: String { T("insight.\(rawValue)") }
    var aboutTitle: String { T("insight.about.\(rawValue).title") }
    var aboutText: String { T("insight.about.\(rawValue)") }
    var systemImage: String {
        switch self {
        case .expenditure: return "flame"
        case .weightTrend: return "chart.line.uptrend.xyaxis"
        case .energyBalance: return "plusminus"
        case .goalProgress: return "flag.checkered"
        case .kcal: return "bolt"
        case .protein: return "fish"
        case .carbs: return "leaf"
        case .fat: return "drop"
        }
    }
}

/// Durchschnitt über einen Zeitraum: nur aus Tagen mit Einträgen; `loggedDays` sagt, aus wie vielen.
struct InsightAverage: Equatable {
    let value: Double
    let loggedDays: Int
    let hasEstimates: Bool
}

/// Ein Punkt im Diagramm: Tag (oder Wochenbeginn) und Schnitt der eingetragenen Tage darin.
struct InsightPoint: Equatable {
    let date: Date
    let value: Double
    /// Aus so vielen Tagen mit Einträgen.
    let days: Int
}

/// Energiebilanz für einen Zeitraum (3, 7, 14, 30, 90 Tage): eingetragene kcal gegen Verbrauch oder Ziel.
struct BalanceRow: Equatable {
    enum Verdict: Equatable {
        /// Keine brauchbaren Tage im Zeitraum.
        case noData
        /// Die Spanne schließt „ausgeglichen“ (± 100 kcal) ein.
        case balanced
        /// Etwa so viel mehr (kcal pro Tag, auf 50 gerundet).
        case surplus(Double)
        /// Etwa so viel weniger (kcal pro Tag, auf 50 gerundet, ohne Vorzeichen).
        case deficit(Double)
    }

    let days: Int
    let loggedDays: Int
    let verdict: Verdict
}

enum InsightMath {
    static let balancePeriods = [3, 7, 14, 30, 90]
    /// So nah an null gilt ein Tagesschnitt als ausgeglichen („Gleichgewicht“ bzw. „am Ziel“).
    static let balanceTolerance = 100.0

    /// Schnitt eines Nährwerts vom Starttag bis gestern, nur über Tage mit Einträgen.
    /// Paket P9 (G-A11): Tage, die als „nicht alles eingetragen“ markiert sind, zählen nicht (nie als „wenig gegessen“).
    static func average(_ intake: [IntakeDay], nutrient: InsightNutrient, from start: Date, now: Date = .now,
                        calendar: Calendar = .current) -> InsightAverage {
        let today = calendar.startOfDay(for: now)
        let first = calendar.startOfDay(for: start)
        let days = intake.filter { !$0.markedIncomplete && $0.day >= first && $0.day < today }
        guard !days.isEmpty else { return InsightAverage(value: 0, loggedDays: 0, hasEstimates: false) }
        let sum = days.reduce(0) { $0 + nutrient.value($1) }
        return InsightAverage(value: sum / Double(days.count), loggedDays: days.count,
                              hasEstimates: days.contains { $0.hasEstimates })
    }

    /// Balken für das Diagramm (heute eingeschlossen): je Tag oder (bei `bucketDays` 7) je Kalenderwoche der Schnitt der
    /// eingetragenen Tage.
    /// Zeiträume ohne Eintrag bekommen keinen Balken (nicht 0).
    static func series(_ intake: [IntakeDay], nutrient: InsightNutrient, from start: Date, now: Date = .now,
                       bucketDays: Int = 1, calendar: Calendar = .current) -> [InsightPoint] {
        let size = max(bucketDays, 1)
        // Wochen-Balken beginnen am Wochenanfang des Kalenders, damit sie genau auf eine Kalenderwoche fallen.
        let rangeStart = calendar.startOfDay(for: start)
        var first = rangeStart
        if size == 7, let week = calendar.dateInterval(of: .weekOfYear, for: first) { first = week.start }
        let today = calendar.startOfDay(for: now)
        var buckets: [Int: (sum: Double, count: Int)] = [:]
        // Paket P9 (G-A11): als unvollständig markierte Tage bekommen keinen niedrigen Balken.
        for day in intake where !day.markedIncomplete && day.day >= rangeStart && day.day <= today {
            let offset = calendar.dateComponents([.day], from: first, to: day.day).day ?? 0
            let key = offset / size
            let old = buckets[key] ?? (sum: 0, count: 0)
            buckets[key] = (sum: old.sum + nutrient.value(day), count: old.count + 1)
        }
        return buckets.keys.sorted().compactMap { key in
            guard let bucket = buckets[key],
                  let date = calendar.date(byAdding: .day, value: key * size, to: first) else { return nil }
            return InsightPoint(date: date, value: bucket.sum / Double(bucket.count), days: bucket.count)
        }
    }

    /// Bilanz-Tabelle: je Zeitraum die letzten `n` Tage bis gestern, nur brauchbare Tage (Eintrag, nicht als
    /// unvollständig markiert). `reference` gibt je Tag die Vergleichsspanne (Verbrauch) oder das Ziel (beide Enden gleich).
    static func balanceRows(_ intake: [IntakeDay], periods: [Int] = balancePeriods, now: Date = .now,
                            calendar: Calendar = .current,
                            reference: (Date) -> (low: Double, high: Double)?) -> [BalanceRow] {
        let today = calendar.startOfDay(for: now)
        return periods.map { n in
            let start = calendar.date(byAdding: .day, value: -n, to: today) ?? today
            var low = 0.0, high = 0.0, count = 0
            for day in intake where !day.markedIncomplete && day.day >= start && day.day < today {
                guard let ref = reference(day.day) else { continue }
                low += day.kcal - ref.high
                high += day.kcal - ref.low
                count += 1
            }
            guard count > 0 else { return BalanceRow(days: n, loggedDays: 0, verdict: .noData) }
            let lowAvg = low / Double(count), highAvg = high / Double(count)
            let mid = (lowAvg + highAvg) / 2
            let verdict: BalanceRow.Verdict
            if lowAvg <= balanceTolerance && highAvg >= -balanceTolerance {
                verdict = .balanced
            } else if mid > 0 {
                verdict = .surplus(mid.insightStep(50))
            } else {
                verdict = .deficit(abs(mid).insightStep(50))
            }
            return BalanceRow(days: n, loggedDays: count, verdict: verdict)
        }
    }

    /// Anteil des Wegs vom Startgewicht zum Zielgewicht (0…1), gemessen am Trend; `nil` ohne Ziel über dem Start.
    static func goalProgress(plan: GainPlan, trendKg: Double?) -> Double? {
        guard plan.totalGain > 0 else { return nil }
        let current = trendKg ?? plan.startWeight
        let moved: Double = plan.isLosing ? plan.startWeight - current : current - plan.startWeight
        return min(max(moved / plan.totalGain, 0), 1)
    }
}
