import Foundation
import PhotoCore

/// Daten der schlanken „Fortschritt“-Seite der neuen Oberfläche (Paket P12). Ohne SwiftUI, damit ohne Bildschirm
/// testbar. Keine eigene Rechnung: Tagesziel aus `DayTargets` (Plan), Summe aus `[Meal].totals`, Serie aus
/// `Streaks.compute`, Vorschlag aus `WeeklyCheck.evaluate`, Schutz aus `ProtectionGate` und `Protection`.
struct NewProgressSummary: Equatable {
    /// Ein Punkt der Gewichtskurve.
    struct WeightPoint: Equatable, Identifiable {
        var date: Date
        var kg: Double
        var id: Date { date }
    }

    /// Ein Balken der Woche.
    /// VoiceOver-Zeile eines Wochentags (D18). Ohne Eintrag sagt sie das, statt „0 kcal“.
    /// GP-0215: `energy` (nur Stufe 2, `Z2Units.isOn()`) spricht Zahl und Einheit wie das Diagramm (z. B. kJ); nil = kcal.
    static func a11yDayLine(_ day: DayBar, weekday: String, energy: Units.Energy? = nil) -> String {
        // GP-0213: „heute“ nicht nur über die Deckkraft des Balkens, sondern auch gesprochen.
        let name: String = day.isToday ? T("gp213.week.today", weekday) : weekday
        guard day.hasEntries else { return T("ns.week.dayA11y.none", name) }
        if let energy, energy != .kcal {
            // GP-0348: Zahlen schon in `energy`, darum `Z2Units.sentence` statt `T()` (sonst bei kJ zweimal umgerechnet).
            return Z2Units.sentence("ns.week.dayA11y", arguments: [name, Z2Units.energyNumber(day.eaten, unit: energy),
                                                                   Z2Units.energyNumber(day.target, unit: energy)],
                                    unit: energy)
        }
        return T("ns.week.dayA11y", name,
                 Int(day.eaten.rounded()).formatted(), Int(day.target.rounded()).formatted())
    }

    /// D67: gesprochene Zeile je Gewichtsveränderung in Worten („7 Tage: 0,4 kg mehr“) statt Plus- oder Minuszeichen.
    static func a11yChangeLine(period: String, kg: Double, amount: (Double) -> String = { Units.massText($0) }) -> String {
        if abs(kg) < 0.05 { return T("ns.changes.a11y.same", period) }
        return T(kg > 0 ? "ns.changes.a11y.up" : "ns.changes.a11y.down", period, amount(abs(kg)))
    }

    struct DayBar: Equatable, Identifiable {
        var date: Date
        /// Gegessene Kalorien dieses Tages (0 ohne Eintrag).
        var eaten: Double
        /// Tagesziel aus dem Plan (ohne Plan der feste Ersatzwert aus `DayTargets`).
        var target: Double
        var hasEntries: Bool
        var isToday: Bool
        /// Gegessene Makros in Gramm (D28: Balken nach Eiweiß, Kohlenhydraten, Fett gestapelt).
        var protein: Double = 0
        var carbs: Double = 0
        var fat: Double = 0
        /// GP-0350: der Tag enthält Schätzungen (dann gilt die gerundete „ca.“-Zahl, `shownEaten`).
        var hasEstimates: Bool = false
        var id: Date { date }
        /// GP-0350: die Zahl, die Anzeige UND Zählung werten (`Z2OneCount.shownKcal`).
        var shownEaten: Double { Z2OneCount.shownKcal(eaten, hasEstimates: hasEstimates) }
    }

    /// Gewichtszahlen, Kurve und Zielmonat dürfen angezeigt werden (nicht im Schutzfall, nicht zahlenarm).
    var showsWeightNumbers: Bool
    /// Aktuelles Gewicht: letzte Wiegung. `nil` bei ausgeblendeten Zahlen oder ohne Wiegung.
    var currentKg: Double?
    /// Zielgewicht aus dem Plan. `nil` ohne Plan oder wenn Zahlen ausgeblendet sind.
    var goalKg: Double?
    /// Voraussichtlicher Zielmonat (Monatsanfang). `nil` ohne Ziel, im Schutzfall, zahlenarm oder beim Halten.
    var targetMonth: Date?
    /// Alle Wiegungen bis heute, älteste zuerst; die Kurve zeigt davon den gewählten Zeitraum (`WeightRange`).
    /// Leer, wenn Zahlen ausgeblendet sind.
    var weightPoints: [WeightPoint]
    /// Kalorien-Zahlen und Ziel-Linie der Woche dürfen angezeigt werden.
    var showsWeekNumbers: Bool
    /// Wochenkarte überhaupt zeigen. Im Schutzfall aus: Punkte je Tag mit Eintrag wären eine Serie in anderer Form
    /// (Prüfer 5.12.2026, Serien sind im Schutzfall aus).
    var showsWeekCard: Bool
    /// Sieben Tage, der letzte ist heute.
    var week: [DayBar]
    /// Serie (Tage in Folge). `nil`, wenn sie nicht gezeigt werden darf (Schutzfall, Pause).
    /// Serien sind seit Fassung 4.1 überall aus („Serien offen“, `ProtectionGate` .streaks). Die Zahl wird berechnet,
    /// aber erst gezeigt, wenn das entschieden ist.
    static let showsStreaks = false
    var streak: Int?
    /// Stufe 2 (D196): Tage mit Einträgen in den letzten 7 Tagen (0 bis 7). `nil` im Schutzfall und in der Pause,
    /// wie die Serie. Gezeigt wird die Zahl nur bei eingeschalteter Stufe 2.
    var recentEntryDays: Int? = nil
    /// Es gibt heute einen Vorschlag des lernenden Verbrauchs zum Übernehmen (Erhöhen oder Senken, fällig).
    var hasSuggestion: Bool
    /// Anteil des Wegs vom Start- zum Zielgewicht (0…1), am Trend gemessen (`InsightMath.goalProgress`). `nil` beim Halten,
    /// ohne Plan oder wenn Zahlen ausgeblendet sind.
    var goalProgress: Double? = nil
    /// BMI aus letzter Wiegung und Größe (D28, Leitbild), nur mit Gewichtszahlen (nie im Schutzfall, nie zahlenarm).
    var bmi: Double? = nil

    /// Zeitraum der Gewichtskurve (Branchenstandard: Monat, drei Monate, halbes Jahr, alles). Vorwahl drei Monate.
    enum WeightRange: String, CaseIterable, Identifiable {
        case month, quarter, half, all
        var id: String { rawValue }
        /// Tage zurück ab heute; `nil` = alle Wiegungen.
        var days: Int? {
            switch self {
            case .month: return 30
            case .quarter: return 90
            case .half: return 182
            case .all: return nil
            }
        }
        var titleKey: String { "ns.range.\(rawValue)" }
    }

    /// Punkte der Kurve im gewählten Zeitraum, älteste zuerst.
    func rangePoints(_ range: WeightRange, now: Date = .now, calendar: Calendar = .current) -> [WeightPoint] {
        guard let days = range.days,
              let since = calendar.date(byAdding: .day, value: -days, to: calendar.startOfDay(for: now)) else { return weightPoints }
        return weightPoints.filter { $0.date >= since }
    }

    /// Veränderung im Zeitraum als Trend (`WeightTrend`, ganze Vorgeschichte geglättet, dann der Zeitraum),
    /// nicht aus zwei einzelnen Wiegungen; auf 0,1 kg gerundet. `nil` mit weniger als zwei Wiegungen im Zeitraum.
    func rangeChange(_ range: WeightRange, now: Date = .now, calendar: Calendar = .current) -> Double? {
        change(days: range.days, now: now, calendar: calendar)
    }

    /// Dieselbe Rechnung für eine beliebige Zahl Tage (`nil` = gesamt).
    func change(days: Int?, now: Date = .now, calendar: Calendar = .current) -> Double? {
        let since: Date? = days.flatMap {
            calendar.date(byAdding: .day, value: -$0, to: calendar.startOfDay(for: now))
        }
        guard weightPoints.filter({ since == nil || $0.date >= since! }).count >= 2 else { return nil }
        let trend = WeightTrend.smooth(weightPoints.map { (date: $0.date, kg: $0.kg) })
        let inRange = trend.filter { since == nil || $0.date >= since! }
        guard let first = inRange.first, let last = inRange.last else { return nil }
        return ((last.kg - first.kg) * 10).rounded() / 10
    }

    /// GP-0372: Veränderung seit dem Start des Plans: aktuelles Gewicht minus Startgewicht; ohne Plan der Verlauf wie bisher.
    func changeSinceStart(startKg: Double?) -> Double? {
        guard let startKg, startKg > 0 else { return change(days: nil) }
        guard let currentKg else { return nil }
        return ((currentKg - startKg) * 10).rounded() / 10
    }

    /// D68: „+120 kcal“ oder „−80 kcal“ (echtes Minuszeichen), 0 ohne Vorzeichen.
    static func energyText(_ kcal: Double) -> String {
        let whole = Int(kcal.rounded())
        let sign = whole > 0 ? "+" : (whole < 0 ? "\u{2212}" : "")
        return T("ns.energy.value", sign + abs(whole).formatted())
    }

    /// D68: gesprochene Zeile in Worten („7 Tage: 120 kcal mehr Verbrauch“).
    static func energyA11yLine(period: String, kcal: Double) -> String {
        let whole = Int(kcal.rounded())
        if whole == 0 { return T("ns.energy.a11y.same", period) }
        return T(whole > 0 ? "ns.energy.a11y.up" : "ns.energy.a11y.down", period, abs(whole).formatted())
    }

    /// D101 (Leitbild Nr. 75): „Dein Ziel: 75 kg · noch 7,5 kg“; ohne heutigen Wert oder am Ziel nur das Ziel.
    static func goalLine(goal: Double, current: Double?, amount: (Double) -> String = { Units.massText($0) }) -> String {
        let base: String = T("np12.weight.goal", amount(goal))
        guard let current, abs(goal - current) >= 0.1 else { return base }
        return base + " · " + T("ns.goal.remaining", amount(abs(goal - current)))
    }

    /// D68 (Leitbild Nr. 82): Zeiträume der Liste „Änderungen im Energieverbrauch“.
    static let energyChangeDays: [Int] = [3, 7, 14, 30, 90]

    /// D68: Veränderung der Mitte des gerechneten Verbrauchs (Waage und Tagebuch) gegenüber vor `days` Tagen, auf 10 kcal
    /// gerundet. `mid` liefert die Mitte zum Stand eines Zeitpunkts oder `nil`, wenn die Rechnung dort nicht möglich war.
    /// Nur Zeiträume, für die beide Stände gerechnet werden konnten; leer ohne heutigen Stand.
    static func energyChanges(now: Date = .now, calendar: Calendar = .current,
                              mid: (Date) -> Double?) -> [(days: Int, kcal: Double)] {
        guard let current = mid(now) else { return [] }
        return energyChangeDays.compactMap { days in
            guard let then = calendar.date(byAdding: .day, value: -days, to: now), let before = mid(then) else { return nil }
            return (days: days, kcal: ((current - before) / 10).rounded() * 10)
        }
    }

    /// D72: nur Bildschirmfotos (`-shotEnergy YES`), damit die Energie-Karte (D68) im Fotolauf zu sehen ist.
    static var showsEnergySample: Bool { UserDefaults.standard.bool(forKey: "shotEnergy") }

    /// D72: ergänzt Tage 6 bis 40 vor heute, an denen nichts eingetragen ist, um feste Beispiel-Tagessummen.
    /// Nur im Speicher für die Rechnung, nie gespeichert; eingetragene Tage bleiben unverändert.
    static func energySampleIntake(_ intake: [IntakeDay], now: Date = .now, calendar: Calendar = .current) -> [IntakeDay] {
        let filled: Set<Date> = Set(intake.map { calendar.startOfDay(for: $0.day) })
        let extra: [IntakeDay] = (6...40).compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: -offset, to: now) else { return nil }
            let day: Date = calendar.startOfDay(for: date)
            guard !filled.contains(day) else { return nil }
            let kcal: Double = offset % 3 == 0 ? 2700 : 2550
            return IntakeDay(day: day, kcal: kcal, kcalLow: kcal, kcalHigh: kcal,
                             protein: 130, carbs: 330, fat: 80, hasEstimates: false)
        }
        return (intake + extra).sorted { $0.day < $1.day }
    }

    /// D50 (Leitbild Nr. 77): Zeiträume der Liste „Gewichtsveränderungen“, `nil` = gesamt.
    static let changeDays: [Int?] = [3, 7, 14, 30, 90, nil]

    /// Nur Zeiträume mit mindestens zwei Wiegungen; leer, wenn Gewichtszahlen nicht gezeigt werden.
    func changes(now: Date = .now, calendar: Calendar = .current) -> [(days: Int?, kg: Double)] {
        guard showsWeightNumbers else { return [] }
        return Self.changeDays.compactMap { d in change(days: d, now: now, calendar: calendar).map { (days: d, kg: $0) } }
    }

    /// `gate`: Zustand der Schutzprüfung. `weeklyHandled`: Zeitpunkt des zuletzt bearbeiteten Abgleichs
    /// (`WeeklyCheck.storageKey`).
    static func make(plan: GainPlan?, weights: [WeightEntry], meals: [Meal], gate: GateState,
                     checkSettings: WeeklyCheckSettings = WeeklyCheckSettings(),
                     expenditure: ExpenditureSettings = ExpenditureSettings(),
                     weeklyHandled: Double = 0, incompleteDays: Set<String> = [],
                     weeksBack: Int = 0, dayTargets: Z2DayTargets.Book? = nil,
                     healthFlag: Bool = LoseHealthCheck.flagged(),
                     now: Date = .now, calendar: Calendar = .current) -> NewProgressSummary {
        let weightNumbers: Bool = ProtectionGate.showsNumbers(.progressTrend, gate)
        let sorted: [WeightEntry] = weights.filter { $0.kg > 0 }.sorted { $0.date < $1.date }

        // Gewicht
        let points: [WeightPoint] = weightNumbers
            ? sorted.filter { $0.date <= now }.map { WeightPoint(date: $0.date, kg: $0.kg) }
            : []
        let forecast: Bool = ProtectionGate.showsNumbers(.forecast, gate)
        var month: Date?
        if let plan, forecast, plan.currentPhase == .gain || plan.isLosing, plan.weeksToGoal > 0 {
            month = calendar.date(from: calendar.dateComponents([.year, .month], from: plan.goalDate))
        }

        // Woche: sieben Tage bis heute
        // D63 (Leitbild Nr. 80): `weeksBack` 0 bis 3 zeigt diese, letzte, vor 2, vor 3 Wochen.
        let shift: Int = min(max(weeksBack, 0), 3) * 7
        let today: Date = calendar.startOfDay(for: now)
        let end: Date = calendar.date(byAdding: .day, value: -shift, to: today) ?? today
        let bars: [DayBar] = (0..<7).reversed().compactMap { back -> DayBar? in
            guard let day = calendar.date(byAdding: .day, value: -back, to: end) else { return nil }
            let dayMeals: [Meal] = meals.on(day, calendar: calendar)
            var targets: DayTargets = DayTargets.make(plan: plan, on: day, calendar: calendar)
            // GP-0350: mit Verlauf (neue Zählung) gilt für vergangene Tage ihr damaliges Tagesziel.
            if let dayTargets, let plan {
                targets.kcal = Z2DayTargets.target(on: day, plan: plan, book: dayTargets, rangeOn: Z2TargetRange.isOn(),
                                                   today: now, calendar: calendar)
            }
            let totals: Nutrients = dayMeals.totals
            return DayBar(date: day, eaten: totals.kcal, target: targets.kcal,
                          hasEntries: !dayMeals.isEmpty, isToday: back == 0 && shift == 0,
                          protein: totals.protein, carbs: totals.carbs, fat: totals.fat,
                          hasEstimates: dayMeals.hasEstimates)
        }

        // Serie: nie im Schutzfall und nie in der Pause (wie auf der alten Seite).
        var streak: Int?
        if Protection.showsStreak(plan: plan) && !gate.protection && !gate.paused {
            streak = Streaks.compute(dates: meals.map(\.date), now: now, calendar: calendar).current
        }

        // Stufe 2: Tage mit Einträgen der letzten 7 Tage, mit denselben Schutzregeln wie die Serie.
        let entryDays: Int? = DaysWithEntries.shown(dates: meals.map(\.date), plan: plan, gate: gate,
                                                    now: now, calendar: calendar)

        // Vorschlag: nur ohne zahlenarme Ansicht und ohne Schutzfall, nur wenn fällig und wirklich einer da ist.
        var suggestion = false
        if let plan, !gate.numberFree {
            let all: [(date: Date, kg: Double)] = sorted.map { (date: $0.date, kg: $0.kg) }
            let list: [(date: Date, kg: Double)] = expenditure.weights(all)
            let check: WeeklyCheck? = WeeklyCheck.evaluate(plan: plan, weights: list, mealDates: meals.map(\.date),
                                                           incompleteDays: incompleteDays, settings: checkSettings,
                                                           healthFlag: healthFlag,
                                                           protectionKg: TargetPriority.weightKg(plan: plan, weights: all),
                                                           now: now, calendar: calendar)
            let due: Bool = checkSettings.isDue(lastHandled: weeklyHandled, now: now, calendar: calendar)
            suggestion = (check?.suggestsChange ?? false) && due
        }

        // Weg zum Ziel (Branchenstandard „Zielfortschritt“), nur mit Gewichtszahlen und echtem Ziel.
        var progress: Double?
        if weightNumbers, let plan, !sorted.isEmpty {
            let trend = WeightTrend.smooth(sorted.map { (date: $0.date, kg: $0.kg) })
            progress = InsightMath.goalProgress(plan: plan, trendKg: trend.last?.kg)
        }

        return NewProgressSummary(
            showsWeightNumbers: weightNumbers,
            currentKg: weightNumbers ? sorted.last?.kg : nil,
            goalKg: weightNumbers ? plan?.targetWeight : nil,
            targetMonth: weightNumbers ? month : nil,
            weightPoints: points,
            showsWeekNumbers: ProtectionGate.showsNumbers(.foodHistory, gate),
            showsWeekCard: !gate.protection,
            week: bars,
            streak: streak,
            recentEntryDays: entryDays,
            hasSuggestion: suggestion,
            goalProgress: progress,
            bmi: weightNumbers ? NewProgressSummary.bmi(kg: sorted.last?.kg, heightCm: plan?.heightCm) : nil)
    }

    /// Auf eine Nachkommastelle; ohne Gewicht oder Größe nil.
    static func bmi(kg: Double?, heightCm: Double?) -> Double? {
        guard let kg, let heightCm, kg > 0, heightCm > 0 else { return nil }
        return (GainPlan.bmi(weight: kg, heightCm: heightCm) * 10).rounded() / 10
    }

    /// Bereich nach WHO für die Anzeige: 0 unter 18,5, 1 bis 24,9, 2 bis 29,9, 3 ab 30.
    static func bmiBand(_ bmi: Double) -> Int {
        switch bmi {
        case ..<18.5: return 0
        case ..<25: return 1
        case ..<30: return 2
        default: return 3
        }
    }

    /// Durchschnitt der Tage mit Einträgen (D28); nil ohne Eintrag. Leere Tage ziehen den Schnitt nicht herunter.
    var weekAverage: Double? {
        let days: [DayBar] = week.filter(\.hasEntries)
        guard !days.isEmpty else { return nil }
        return days.map(\.eaten).reduce(0, +) / Double(days.count)
    }

    /// Tage der Woche mit mindestens einem Eintrag.
    var daysWithEntries: Int { week.filter(\.hasEntries).count }
    /// Obergrenze für die Balkenachse: höchster Wert aus gegessen und Ziel.
    var weekMax: Double {
        max(week.map { max($0.eaten, $0.target, $0.protein * 4 + $0.carbs * 4 + $0.fat * 9) }.max() ?? 0, 1)
    }
}
