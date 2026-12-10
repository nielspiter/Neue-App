import Foundation

/// GP-0355 Stufe 3 (Video des Inhabers 10.12.2026, Punkte H25–H30): „Fortschritt“ ab Werk der Testversion in der
/// Reihenfolge Ziel → Verlauf Gewicht → Verlauf Kalorien. Reine Rechnung ohne SwiftUI, damit ohne Bildschirm prüfbar.
///
/// - Nur neue Oberfläche und Stufe 2 (`SurfaceStyle.isStage2`); App-Store-Fassung und Stufe 1 bleiben unverändert.
/// - Die bisherige Seite mit allen Karten kommt über das Archiv zurück (`Z2Archive.Item.progressPage`).
/// - Keine erfundenen Zahlen: Gewicht aus den Wiegungen, Plan-Weg aus `Z2PlanCourse.sollKg` (derselbe Weg wie der
///   Wochen-Abgleich), Kalorien aus den Einträgen, Startwert aus dem gespeicherten Zielverlauf (`GoalHistory`).
/// - Schutz: Gewichts- und Kalorienzahlen nur, wo `NewProgressSummary` sie erlaubt; der Plan-Weg nur mit
///   Prognose-Erlaubnis (`ProtectionGate` .forecast). Im Schutzfall bleibt die ruhige Karte ohne Zahl.
enum Z2ProgressTen {
    /// Ab Werk der Testversion an; mit dem Archiv-Schalter „Bisherige Fortschritt-Seite“ die alte Seite.
    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
            && !Z2Archive.isOn(.progressPage, defaults: defaults)
    }

    /// H25: Reihenfolge der Blöcke.
    enum Block: String, CaseIterable { case goal, weight, calories }
    static let order: [Block] = [.goal, .weight, .calories]

    // MARK: Zeiträume (H26)

    /// Woche, Monat, Jahr, Gesamt (statt „Alles“).
    enum Range: String, CaseIterable, Identifiable, Equatable {
        case week, month, year, total
        var id: String { rawValue }
        /// Tage zurück ab heute; `nil` = gesamt.
        var days: Int? {
            switch self {
            case .week: return 7
            case .month: return 30
            case .year: return 365
            case .total: return nil
            }
        }
        var titleKey: String { "gp355c.range.\(rawValue)" }
    }

    /// Derselbe Zeitraum der Chips im Gewichtsverlauf (`Z2WeightHistory`, bisherige Seite der Stufe 2).
    static func range(_ history: Z2WeightHistory.Range) -> Range {
        switch history {
        case .week: return .week
        case .month: return .month
        case .year: return .year
        case .all: return .total
        }
    }

    /// Fehler „Jahr tat nichts“ (H26), Ursache: Die Kurve hatte keine feste Zeitachse. Swift Charts legt die Achse dann
    /// genau um die vorhandenen Wiegungen. Liegen alle Wiegungen im letzten Monat (Testgerät seit wenigen Wochen), zeigen
    /// Monat, Jahr und Alles dieselben Punkte auf derselben Achse: Der Tipp auf „Jahr“ änderte sichtbar nichts.
    /// Behoben: Die Achse reicht immer über den ganzen Zeitraum (heute minus 7, 30, 365 Tage bis heute; Gesamt ab dem
    /// frühesten Tag von erster Wiegung und Planstart).
    static func xDomain(_ range: Range, firstDate: Date?, now: Date = .now,
                        calendar: Calendar = .current) -> ClosedRange<Date> {
        let today: Date = calendar.startOfDay(for: now)
        let end: Date = calendar.date(byAdding: .day, value: 1, to: today) ?? now
        if let days = range.days {
            let start: Date = calendar.date(byAdding: .day, value: -days, to: today) ?? today
            return start...end
        }
        let fallback: Date = calendar.date(byAdding: .day, value: -7, to: today) ?? today
        let first: Date = calendar.startOfDay(for: firstDate ?? fallback)
        // Gesamt: mindestens eine Woche breit, damit eine einzelne Wiegung nicht am Rand klebt.
        return min(first, fallback)...end
    }

    /// Frühester Tag für „Gesamt“: erste Wiegung oder Planstart, was früher war.
    static func firstDate(weights: [Date], planStart: Date?) -> Date? {
        ([weights.min()] + [planStart]).compactMap { $0 }.min()
    }

    // MARK: Gewicht (H26)

    struct Point: Equatable, Identifiable {
        var date: Date
        var kg: Double
        var id: Date { date }
    }

    /// Geplanter Weg im gezeigten Zeitraum (H26: „eine Sollkurve einzeichnen, ohne es Sollkurve zu nennen“): ab dem
    /// Planstart wöchentlich `Z2PlanCourse.sollKg` (derselbe Weg wie Karte und Wochen-Abgleich), dazu Anfang und Ende des
    /// Zeitraums. Leer ohne Plan, ohne Erlaubnis für Prognose-Zahlen oder ohne echtes Ziel.
    static func planLine(plan: GainPlan?, domain: ClosedRange<Date>, showsForecast: Bool,
                         calendar: Calendar = .current) -> [Point] {
        guard showsForecast, let plan, plan.startWeight > 0, plan.targetWeight > 0 else { return [] }
        let planStart: Date = calendar.startOfDay(for: plan.startDate)
        let from: Date = max(domain.lowerBound, planStart)
        guard from < domain.upperBound else { return [] }
        var dates: [Date] = [from]
        var week = 1
        while week < 600, let next = calendar.date(byAdding: .day, value: 7 * week, to: planStart), next < domain.upperBound {
            if next > from { dates.append(next) }
            week += 1
        }
        dates.append(domain.upperBound)
        return dates.map { Point(date: $0, kg: Z2PlanCourse.sollKg(plan: plan, at: $0, calendar: calendar)) }
    }

    /// Wertebereich der Gewichtsachse in der Anzeige-Einheit: Wiegungen, Trend, Plan-Weg und Ziel, mit etwas Luft.
    static func yDomain(_ series: [[Point]], goalKg: Double?, unit: Units.Mass = Units.mass) -> ClosedRange<Double>? {
        var values: [Double] = series.flatMap { $0 }.map { Units.displayMass($0.kg, unit) }
        if let goalKg { values.append(Units.displayMass(goalKg, unit)) }
        guard let low = values.min(), let high = values.max() else { return nil }
        let pad: Double = max((high - low) * 0.1, 0.5)
        return (low - pad)...(high + pad)
    }

    // MARK: Weg zum Ziel (H25, H27)

    /// Ziel-Karte: wie weit noch. Der Rest zum Ziel ist die große Zahl, das aktuelle Gewicht steht klein am Weg.
    struct Goal: Equatable {
        var startKg: Double
        var currentKg: Double
        var goalKg: Double
        /// Anteil 0…1 (am Trend gemessen, `NewProgressSummary.goalProgress`).
        var progress: Double
        /// Noch zu gehen in kg, nie negativ, auf 0,1 gerundet. In Zielrichtung gemessen: über das Ziel hinaus = 0
        /// (erreicht); ohne Richtung (Start = Ziel) der Abstand.
        var leftKg: Double {
            let remaining: Double = goalKg == startKg ? abs(goalKg - currentKg)
                : (goalKg - currentKg) * (goalKg > startKg ? 1 : -1)
            return (max(remaining, 0) * 10).rounded() / 10
        }
        /// Ziel erreicht (weniger als 0,1 kg entfernt).
        var reached: Bool { leftKg < 0.1 }
        /// Seit dem Start bewegt, mit Vorzeichen.
        var changeKg: Double { ((currentKg - startKg) * 10).rounded() / 10 }
    }

    static func goal(from journey: Z2ProgressBoard.Journey?) -> Goal? {
        guard let journey else { return nil }
        return Goal(startKg: journey.startKg, currentKg: journey.currentKg, goalKg: journey.goalKg,
                    progress: min(max(journey.progress, 0), 1))
    }

    // MARK: Wiegen mit Rädchen (H29)

    /// Ganze Zahl und Zehntel in der angezeigten Einheit, aus dem gespeicherten kg-Wert (in den erlaubten Bereich).
    static func wheelParts(kg: Double, _ unit: Units.Mass = Units.mass) -> (whole: Int, tenth: Int) {
        let shown: Double = Z2WeightEntry.clampedDisplay(Units.displayMass(kg, unit), unit)
        let tenths: Int = Int((shown * 10).rounded())
        return (whole: tenths / 10, tenth: tenths % 10)
    }

    /// kg aus den beiden Rädchen (angezeigte Einheit), in den erlaubten Bereich.
    static func kg(whole: Int, tenth: Int, _ unit: Units.Mass = Units.mass) -> Double {
        let value: Double = Double(whole) + Double(min(max(tenth, 0), 9)) / 10
        return Units.kg(fromDisplay: Z2WeightEntry.clampedDisplay(value, unit), unit)
    }

    /// Ganze Zahlen des großen Rädchens in der angezeigten Einheit.
    static func wholeRange(_ unit: Units.Mass = Units.mass) -> ClosedRange<Int> {
        let range: ClosedRange<Double> = Z2WeightEntry.displayRange(unit)
        return Int(range.lowerBound.rounded(.up))...Int(range.upperBound.rounded(.down))
    }

    // MARK: Kalorien (H28, H29)

    struct CalorieDay: Equatable, Identifiable {
        var date: Date
        var kcal: Double
        var id: Date { date }
    }

    /// Tage mit Einträgen im Zeitraum (älteste zuerst), ohne unvollständige Tage und Schutztage (`Z2OneCount.excludedDays`).
    static func calorieDays(byDay: [Date: Double], excluded: Set<String>, range: Range, firstDate: Date?,
                            now: Date = .now, calendar: Calendar = .current) -> [CalorieDay] {
        let domain: ClosedRange<Date> = xDomain(range, firstDate: firstDate, now: now, calendar: calendar)
        return byDay
            .filter { $0.value > 0 && domain.contains($0.key)
                && !excluded.contains(DayCompleteness.dayKey($0.key, calendar: calendar)) }
            .map { CalorieDay(date: calendar.startOfDay(for: $0.key), kcal: $0.value) }
            .sorted { $0.date < $1.date }
    }

    /// Durchschnittliche Tageskalorien (H29) der abgeschlossenen Tage im Zeitraum; heute zählt nicht mit (der Tag läuft
    /// noch). `nil` ohne einen solchen Tag.
    static func averageKcal(_ days: [CalorieDay], now: Date = .now, calendar: Calendar = .current) -> Double? {
        let today: Date = calendar.startOfDay(for: now)
        let done: [Double] = days.filter { $0.date < today }.map(\.kcal)
        guard !done.isEmpty else { return nil }
        return done.reduce(0, +) / Double(done.count)
    }

    /// Wie der Vergleichswert zustande kam (ehrlich beschriftet, keine geschätzte Zahl).
    enum BaselineSource: String, Equatable {
        /// Tagesziel beim Start des laufenden Plans (Zielverlauf: „Neuer Plan“ oder „Neu gestartet“).
        case planStart
        /// Startwert nicht gespeichert: frühester bekannter Wert aus dem Zielverlauf.
        case earliestKnown
        /// Kein Zielverlauf gespeichert: das heutige Tagesziel des Plans.
        case currentOnly

        var labelKey: String { "gp355c.baseline.\(rawValue)" }
    }

    struct Baseline: Equatable {
        var kcal: Double
        var source: BaselineSource
        var date: Date?
    }

    /// H28: die am Anfang ermittelten Kalorien. Aus dem gespeicherten Zielverlauf: der letzte Eintrag „Neuer Plan“ oder
    /// „Neu gestartet“ (Start des laufenden Plans). Fehlt er, der früheste bekannte Wert (bei einer Änderung der Wert
    /// davor) mit eigener Beschriftung; ohne Verlauf das heutige Tagesziel, ebenfalls so beschriftet.
    static func baseline(records: [GoalRecord], plan: GainPlan?) -> Baseline? {
        let sorted: [GoalRecord] = records.filter { $0.kcalTarget > 0 }.sorted { $0.date < $1.date }
        if let start = sorted.last(where: { $0.kind == .newPlan || $0.kind == .restart }) {
            return Baseline(kcal: start.kcalTarget, source: .planStart, date: start.date)
        }
        if let first = sorted.first {
            let before: Double? = first.fromKcalTarget.flatMap { $0 > 0 ? $0 : nil }
            return Baseline(kcal: before ?? first.kcalTarget, source: .earliestKnown, date: first.date)
        }
        guard let plan, plan.kcalTarget > 0 else { return nil }
        return Baseline(kcal: plan.kcalTarget, source: .currentOnly, date: nil)
    }

    // MARK: Energiebilanz je Woche und Verbrauch (H29: ein Überblick)

    struct WeekBalance: Equatable, Identifiable {
        /// 0 = die letzten sieben abgeschlossenen Tage, 1 = die Woche davor …
        var weeksBack: Int
        var intake: Double
        var spent: Double
        var id: Int { weeksBack }
        /// Zugeführt minus Verbrauch je Tag: positiv = Überschuss.
        var delta: Double { intake - spent }
        var titleKey: String { "gp355c.balance.week\(weeksBack)" }
    }

    static let balanceWeeks: Int = 4

    /// Je Woche: Schnitt der Tage mit Einträgen (ohne heute, ohne unvollständige und Schutztage) gegen den gerechneten
    /// Verbrauch am Ende dieser Woche (`mid`, aus Waage und Tagebuch). Nur Wochen, in denen beides da ist.
    static func weekBalances(byDay: [Date: Double], excluded: Set<String>, mid: (Date) -> Double?,
                             now: Date = .now, calendar: Calendar = .current) -> [WeekBalance] {
        let today: Date = calendar.startOfDay(for: now)
        return (0..<balanceWeeks).compactMap { (week: Int) -> WeekBalance? in
            let values: [Double] = (1...7).compactMap { (offset: Int) -> Double? in
                guard let day = calendar.date(byAdding: .day, value: -(week * 7 + offset), to: today),
                      !excluded.contains(DayCompleteness.dayKey(day, calendar: calendar)) else { return nil }
                return byDay[day]
            }.filter { $0 > 0 }
            guard !values.isEmpty, let end = calendar.date(byAdding: .day, value: -(week * 7), to: today),
                  let spent = mid(end), spent > 0, spent.isFinite else { return nil }
            return WeekBalance(weeksBack: week, intake: values.reduce(0, +) / Double(values.count), spent: spent)
        }
    }

    /// „+250 kcal“ / „−120 kcal“ in der gewählten Energie-Einheit (Zahl über `Z2Units.energyNumber`).
    static func signedEnergy(_ kcal: Double, unit: Units.Energy = Units.energy) -> String {
        let shown: Double = Units.displayEnergy(kcal, unit)
        let sign: String = shown.rounded() > 0 ? "+" : (shown.rounded() < 0 ? "\u{2212}" : "")
        return Z2Units.sentence("gp355c.energy.signed", arguments: [sign, Z2Units.energyNumber(abs(kcal), unit: unit)],
                                unit: unit)
    }

    static let keys: [String] = [
        "gp355c.goal.title", "gp355c.goal.left", "gp355c.goal.reached", "gp355c.goal.start", "gp355c.goal.now",
        "gp355c.goal.target", "gp355c.goal.change", "gp355c.goal.month", "gp355c.goal.a11y",
        "gp355c.weight.title", "gp355c.weight.legend", "gp355c.weight.legend.plan", "gp355c.weight.empty",
        "gp355c.kcal.title", "gp355c.kcal.sub", "gp355c.kcal.average", "gp355c.kcal.empty", "gp355c.kcal.a11y",
        "gp355c.energy.title", "gp355c.energy.sub", "gp355c.energy.changes", "gp355c.energy.note",
        "gp355c.energy.signed", "gp355c.energy.empty", "gp355c.balance.row",
        "gp355c.entry.unit", "gp355c.entry.wheel.whole", "gp355c.entry.wheel.tenth", "gp355c.entry.photo",
        "gp355c.entry.photo.change", "gp355c.entry.photo.remove", "gp355c.entry.photo.note", "gp355c.entry.photo.failed",
    ] + Range.allCases.map(\.titleKey)
        + [BaselineSource.planStart, .earliestKnown, .currentOnly].map(\.labelKey)
        + (0..<balanceWeeks).map { "gp355c.balance.week\($0)" }
}
