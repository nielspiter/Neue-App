import Foundation

/// Geschätzter Energieverbrauch („Dein Bedarf“, Vorbild MacroFactor): aus dem Gewichtstrend und dem, was im Tagebuch steht.
/// Klassische Rechnung: Verbrauch ≈ Schnitt der eingetragenen kcal − (Trend-Veränderung in kg × 7.700 / Tage).
/// Gerechnet wird nur auf dem iPhone und nur über Tage mit Einträgen; Tage ohne Eintrag sind unbekannt, nie 0 kcal (G-A3).
/// Ergebnis ist immer eine Spanne, nie eine genaue Zahl (Messlatte Nr. 38). Mit zu wenig Daten: Schätzung aus den
/// Angaben im Fragebogen (Grundumsatz × Aktivität), deutlich so beschriftet und mit breiterer Spanne.
struct ExpenditureEstimate: Equatable {
    /// `data`: aus Waage und Tagebuch gerechnet. `formula`: aus deinen Angaben (Formel), weil noch Daten fehlen.
    /// `ownStart`: eigene Start-Schätzung des Nutzers (statt Formel), bis Waage und Tagebuch reichen.
    /// `fixed`: vom Nutzer fest eingestellt, folgt nicht mehr den Daten (`ExpenditureSettings`).
    enum Source: Equatable { case data, formula, ownStart, fixed }
    /// Was für die Rechnung aus Waage und Tagebuch noch fehlt (`nothing`, wenn sie möglich war).
    enum Missing: Equatable { case nothing, weighIns, span, loggedDays, implausible }

    let source: Source
    /// Untere und obere Grenze in kcal pro Tag, auf 50 gerundet.
    let low: Double
    let high: Double
    let missing: Missing
    /// Tage zwischen der ersten und der letzten Wiegung im Fenster.
    let spanDays: Int
    /// Wiegungen im Fenster.
    let weighIns: Int
    /// Brauchbare Tage mit Einträgen im Zeitraum (nicht als „nicht alles eingetragen“ markiert).
    let loggedDays: Int
    /// So viele brauchbare Tage braucht die Rechnung aus Waage und Tagebuch.
    let neededLoggedDays: Int
    /// Formel-Schätzung mit der Aktivität aus den Schritten (121, Schalter „Schritte berücksichtigen“).
    var usedSteps: Bool = false

    var mid: Double { (low + high) / 2 }
}

enum Expenditure {
    /// Fenster wie im Wochen-Abgleich: die letzten vier Wochen.
    static let window = WeeklyCheck.window
    /// Unter zwei Wochen zwischen erster und letzter Wiegung ist Wasser lauter als jede Veränderung.
    static let minSpanDays = 14
    /// Ergebnisse außerhalb dieser Grenzen passen nicht zusammen (Tippfehler, fast leere Tage): dann keine Rechnung.
    static let plausible: ClosedRange<Double> = 1200...6000
    /// Breite der Formel-Schätzung: ± 15 % (Formeln liegen bei Einzelnen oft so weit daneben).
    static let formulaShare = 0.15
    /// Schwankung der Waage, die auch der Trend nicht ganz glättet (kg).
    static let trendNoiseKg = 0.3

    /// Schätzung oder `nil`, wenn weder Rechnung noch Plan (für die Formel) möglich sind.
    /// `intake`: Tage mit Einträgen (`IntakeDay.make`), `weights`: alle Wiegungen. Heute zählt nicht (Tag läuft noch).
    static func estimate(intake: [IntakeDay], weights: [(date: Date, kg: Double)], plan: GainPlan?,
                         settings: ExpenditureSettings = ExpenditureSettings(),
                         averageSteps: Double? = StepsActivity.stored(),
                         now: Date = .now, calendar: Calendar = .current) -> ExpenditureEstimate? {
        let input = settings.filter(intake: intake, weights: weights, calendar: calendar)
        let result = fromData(intake: input.intake, weights: input.weights, now: now, calendar: calendar)
        if let fixed = settings.fixedKcal, fixed > 0 {
            let value = fixed.insightStep(50)
            return ExpenditureEstimate(source: .fixed, low: value, high: value, missing: result.missing,
                                       spanDays: result.spanDays, weighIns: result.weighIns,
                                       loggedDays: result.loggedDays, neededLoggedDays: result.needed)
        }
        if result.estimate != nil { return result.estimate }
        if let own = settings.startKcal, own > 0 {
            return ExpenditureEstimate(source: .ownStart,
                                       low: (own * (1 - ExpenditureSettings.ownStartShare)).insightStep(50),
                                       high: (own * (1 + ExpenditureSettings.ownStartShare)).insightStep(50),
                                       missing: result.missing, spanDays: result.spanDays, weighIns: result.weighIns,
                                       loggedDays: result.loggedDays, neededLoggedDays: result.needed)
        }
        guard let plan else { return nil }
        let kg = weights.filter { $0.date <= now && $0.kg > 0 }.max { $0.date < $1.date }?.kg ?? plan.startWeight
        // Schritte (121): nur die Aktivität der Formel, nie eine Gutschrift je Tag; im Schutzfall nie.
        let stepFactor: Double? = StepsActivity.factor(settings: settings, plan: plan, averageSteps: averageSteps)
        let factor: Double = stepFactor ?? plan.activityFactor
        let maintenance = GainPlan.bmr(sex: plan.sex, weight: kg, heightCm: plan.heightCm, age: plan.age) * factor
        return ExpenditureEstimate(source: .formula,
                                   low: (maintenance * (1 - formulaShare)).insightStep(50),
                                   high: (maintenance * (1 + formulaShare)).insightStep(50),
                                   missing: result.missing, spanDays: result.spanDays, weighIns: result.weighIns,
                                   loggedDays: result.loggedDays, neededLoggedDays: result.needed,
                                   usedSteps: stepFactor != nil)
    }

    /// Rechnung nur aus Waage und Tagebuch; mit Grund, falls sie nicht möglich ist.
    struct DataResult: Equatable {
        var estimate: ExpenditureEstimate?
        var missing: ExpenditureEstimate.Missing
        var spanDays: Int
        var weighIns: Int
        var loggedDays: Int
        var needed: Int
    }

    static func fromData(intake: [IntakeDay], weights: [(date: Date, kg: Double)], now: Date = .now,
                         calendar: Calendar = .current) -> DataResult {
        let today = calendar.startOfDay(for: now)
        let windowStart = calendar.date(byAdding: .day, value: -window, to: today) ?? today
        let valid = weights.filter { $0.date <= now && $0.kg > 0 }
        let weighIns = valid.filter { $0.date >= windowStart }.count
        // Trend aus allen Wiegungen (auch vor dem Fenster), damit der Anfang des Fensters schon ruhig ist.
        let trend = WeightTrend.smooth(valid).filter { $0.date >= windowStart }
        guard let first = trend.first, let last = trend.last, trend.count >= 2 else {
            return DataResult(estimate: nil, missing: .weighIns, spanDays: 0, weighIns: weighIns, loggedDays: 0,
                              needed: WeeklyCheck.neededLoggedDays(periodDays: minSpanDays))
        }
        let firstDay = calendar.startOfDay(for: first.date)
        let lastDay = calendar.startOfDay(for: last.date)
        let span = calendar.dateComponents([.day], from: firstDay, to: lastDay).day ?? 0
        // Essen zwischen den beiden Wiegungen: erster Wiegetag bis Tag vor der letzten Wiegung, heute nie.
        let end = min(lastDay, today)
        let usable = intake.filter { !$0.markedIncomplete && $0.day >= firstDay && $0.day < end }
        let needed = WeeklyCheck.neededLoggedDays(periodDays: max(span, minSpanDays))
        guard span >= minSpanDays else {
            return DataResult(estimate: nil, missing: .span, spanDays: span, weighIns: weighIns, loggedDays: usable.count, needed: needed)
        }
        guard usable.count >= needed else {
            return DataResult(estimate: nil, missing: .loggedDays, spanDays: span, weighIns: weighIns, loggedDays: usable.count, needed: needed)
        }

        let n = Double(usable.count)
        let avgIntake = usable.reduce(0) { $0 + $1.kcal } / n
        // Halbe Breite der Foto-Spannen im Schnitt: Schätzungen machen auch den Verbrauch unsicherer.
        let intakeHalf = usable.reduce(0) { $0 + max($1.kcalHigh - $1.kcalLow, 0) / 2 } / n
        let days = Double(span)
        let tdee = avgIntake - (last.kg - first.kg) * WeeklyCheck.kcalPerKg / days
        guard plausible.contains(tdee) else {
            return DataResult(estimate: nil, missing: .implausible, spanDays: span, weighIns: weighIns, loggedDays: usable.count, needed: needed)
        }
        let coverage = min(n / days, 1)
        let half = min(100 + trendNoiseKg * WeeklyCheck.kcalPerKg / days + intakeHalf + (1 - coverage) * 300, 700)
        let estimate = ExpenditureEstimate(source: .data, low: (tdee - half).insightStep(50), high: (tdee + half).insightStep(50),
                                           missing: .nothing, spanDays: span, weighIns: weighIns, loggedDays: usable.count,
                                           neededLoggedDays: needed)
        return DataResult(estimate: estimate, missing: .nothing, spanDays: span, weighIns: weighIns, loggedDays: usable.count, needed: needed)
    }

    /// Verlauf der Rechnung aus Waage und Tagebuch (je `step` Tage ein Punkt), nur Tage, an denen sie möglich war.
    static func history(intake: [IntakeDay], weights: [(date: Date, kg: Double)], from start: Date, now: Date = .now,
                        step: Int = 1, calendar: Calendar = .current) -> [(date: Date, low: Double, high: Double)] {
        var out: [(date: Date, low: Double, high: Double)] = []
        let today = calendar.startOfDay(for: now)
        var day = calendar.startOfDay(for: start)
        while day <= today {
            // Stand am Ende dieses Tages (heute: jetzt).
            let at = day == today ? now : (calendar.date(byAdding: .second, value: 86_399, to: day) ?? day)
            if let e = fromData(intake: intake, weights: weights, now: at, calendar: calendar).estimate {
                out.append((date: day, low: e.low, high: e.high))
            }
            guard let next = calendar.date(byAdding: .day, value: max(step, 1), to: day) else { break }
            day = next
        }
        return out
    }
}

/// Wahlmöglichkeiten zum Verbrauch (Abgleich MacroFactor Nr. 119, 123, 124), nur auf dem iPhone (`UserDefaults`):
/// - `dataSince`: neue Basis. Wiegungen und Tage davor zählen für Trend und Verbrauch nicht mehr (z. B. nach Krankheit,
///   Urlaub, neuer Waage). Die Punkte im Diagramm bleiben sichtbar.
/// - `startKcal`: eigene Start-Schätzung statt der Formel, bis Waage und Tagebuch genug Daten haben.
/// - `fixedKcal`: fester Verbrauch statt mitlaufender Rechnung.
struct ExpenditureSettings: Codable, Equatable {
    var dataSince: Date?
    var startKcal: Double?
    var fixedKcal: Double?
    /// „Schritte berücksichtigen“ (121): ab Werk aus. An: die Formel-Schätzung nimmt die Aktivität aus dem Schnitt der
    /// Schritte (Apple Health) statt aus dem Fragebogen. Nie eine Gutschrift je Tag, im Schutzfall nie wirksam.
    var usesSteps: Bool?
    /// „Ziel vorausdenken“ (122): ab Werk aus. An: ein Vorschlag zum Erhöhen im Wochen-Abgleich plant den Anstieg des
    /// Verbrauchs durch das geplante Zunehmen schon mit ein (`GoalAnticipation`).
    var anticipates: Bool?

    init(dataSince: Date? = nil, startKcal: Double? = nil, fixedKcal: Double? = nil,
         usesSteps: Bool? = nil, anticipates: Bool? = nil) {
        self.dataSince = dataSince
        self.startKcal = startKcal
        self.fixedKcal = fixedKcal
        self.usesSteps = usesSteps
        self.anticipates = anticipates
    }

    var countsSteps: Bool { usesSteps ?? false }
    var anticipatesGoal: Bool { anticipates ?? false }

    static let storageKey = "gain.expenditure.settings"
    /// Breite der eigenen Start-Schätzung: ± 10 %.
    static let ownStartShare = 0.10
    /// Regler für eigene Werte (kcal am Tag).
    static let kcalRange: ClosedRange<Double> = 1200...6000

    var isDefault: Bool { self == ExpenditureSettings() }

    static func decode(_ data: Data) -> ExpenditureSettings {
        (try? JSONDecoder().decode(ExpenditureSettings.self, from: data)) ?? ExpenditureSettings()
    }

    var encoded: Data { (try? JSONEncoder().encode(self)) ?? Data() }

    static func load(defaults: UserDefaults = .standard) -> ExpenditureSettings {
        decode(defaults.data(forKey: storageKey) ?? Data())
    }

    /// Wiegungen ab der neuen Basis (alle, wenn keine gesetzt).
    func weights(_ list: [(date: Date, kg: Double)], calendar: Calendar = .current) -> [(date: Date, kg: Double)] {
        guard let since = dataSince else { return list }
        let start = calendar.startOfDay(for: since)
        return list.filter { $0.date >= start }
    }

    func filter(intake: [IntakeDay], weights list: [(date: Date, kg: Double)], calendar: Calendar = .current)
        -> (intake: [IntakeDay], weights: [(date: Date, kg: Double)]) {
        guard let since = dataSince else { return (intake, list) }
        let start = calendar.startOfDay(for: since)
        return (intake.filter { $0.day >= start }, weights(list, calendar: calendar))
    }
}

extension Double {
    /// Auf `step` gerundet (z. B. 50 kcal). Eigener Name, damit er nicht mit anderen Rundungen kollidiert.
    func insightStep(_ step: Double) -> Double { step > 0 ? (self / step).rounded() * step : self }
}
