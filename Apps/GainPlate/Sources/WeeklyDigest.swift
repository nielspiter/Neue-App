import Foundation
import SwiftUI
import SwiftData
import PhotoCore

// Paket P5, Nr. 30 (Vorbild MyFitnessPal, Yazio): Wochenbericht als Mitteilung. Einmal je Woche zur gewählten Zeit
// (ab Werk Montag 9 Uhr): Schnitt der eingetragenen Tage, Tage im Ziel und Trend der letzten Woche. Ab Werk aus,
// nur auf ausdrücklichen Wunsch. Nie zwischen 22 und 7 Uhr (Ruhezeit), nicht während einer Pause der Erinnerungen.
// Zahlenarm und im Schutzfall ein ruhiger Satz ohne Zahlen, ohne Serie, ohne Druck. Gerechnet und geplant nur auf dem
// iPhone (lokale Mitteilung); die Zahlen stehen so, wie sie beim letzten Öffnen der App eingetragen waren.

enum WeeklyDigest {
    static let enabledKey = "gain.p5.weeklyReport.on"
    static let weekdayKey = "gain.p5.weeklyReport.weekday"
    static let hourKey = "gain.p5.weeklyReport.hour"
    static let notificationID = "gain.p5.weeklyReport"
    static let allKeys: [String] = [enabledKey, weekdayKey, hourKey]

    /// Ab Werk aus (V4: Mitteilungen nur nach Wahl).
    static let enabledDefault = false
    /// Kalender-Wochentag, 1 = Sonntag, 2 = Montag.
    static let defaultWeekday = 2
    static let defaultHour = 9
    /// Erlaubte Stunden: 7:00 bis 21:59, nie in der Ruhezeit 22–7 Uhr.
    static let allowedHours: ClosedRange<Int> = 7...21

    static func clampedHour(_ hour: Int) -> Int { min(max(hour, allowedHours.lowerBound), allowedHours.upperBound) }

    static func isQuiet(hour: Int) -> Bool { !allowedHours.contains(hour) }

    static func weekday(_ defaults: UserDefaults = .standard) -> Int {
        guard defaults.object(forKey: weekdayKey) != nil else { return defaultWeekday }
        let day: Int = defaults.integer(forKey: weekdayKey)
        return (1...7).contains(day) ? day : defaultWeekday
    }

    static func hour(_ defaults: UserDefaults = .standard) -> Int {
        guard defaults.object(forKey: hourKey) != nil else { return defaultHour }
        return clampedHour(defaults.integer(forKey: hourKey))
    }

    /// Nächster Termin nach `now` am Wochentag zur Stunde (Ruhezeit ausgeschlossen), nicht vor dem Ende einer Pause.
    static func nextFire(now: Date, weekday: Int, hour: Int, pausedUntil: Date? = nil,
                         calendar: Calendar = .current) -> Date? {
        let parts = DateComponents(hour: clampedHour(hour), minute: 0, weekday: min(max(weekday, 1), 7))
        var search: Date = max(now, pausedUntil ?? now)
        // Höchstens ein paar Wochen weit suchen (eine Pause dauert höchstens eine Woche).
        for _ in 0..<8 {
            guard let next = calendar.nextDate(after: search, matching: parts, matchingPolicy: .nextTime) else { return nil }
            if next > now, next >= (pausedUntil ?? next) { return next }
            search = next
        }
        return nil
    }

    /// Die Woche, über die ein Bericht an `fire` spricht: die sieben Tage vor dem Tag des Termins.
    static func reportRange(fire: Date, calendar: Calendar = .current) -> (from: Date, to: Date) {
        let end: Date = calendar.startOfDay(for: fire)
        let start: Date = calendar.date(byAdding: .day, value: -7, to: end) ?? end
        return (from: start, to: end)
    }

    struct Summary: Equatable {
        /// Tage mit Einträgen (von 7).
        var loggedDays: Int
        /// Schnitt der eingetragenen Tage in kcal (0 ohne Tage).
        var averageKcal: Double
        var hasEstimates: Bool
        /// Tage im Ziel (Aufbau: Ziel erreicht, auch mit dem unteren Ende der Spanne; Halten und Abnehmen: ±10 % ums Ziel).
        var daysInTarget: Int
        /// Tage mit Eintrag und Ziel (Nenner für „im Ziel“); 0 ohne Plan.
        var daysWithTarget: Int
        /// Halten, Definieren, Abnehmen: „nah am Ziel“ statt „erreicht“.
        var budget: Bool
        /// Veränderung des Gewichtstrends über die Woche (nil ohne genug Wiegungen).
        var trendChangeKg: Double?
        /// GP-0309: mit Sollbereich die Tage im Bereich (von `loggedDays`) statt „Ziel erreicht“; nil ohne Sollbereich.
        var daysInRange: Int? = nil
        /// GP-0349: gewertete Tage (Nenner) der neuen Zählung, wie `Z2ProgressBoard.ratedWeek`/`targetWeek`; nil = alte
        /// Zählung (Nenner `loggedDays` bzw. `daysWithTarget`).
        var daysRated: Int? = nil
        /// GP-0349: Sollbereich aus (neue Oberfläche, Stufe 2): Tage „im Tagesziel“ nach `Z2Balance.state`; nil = alte Regel.
        var daysInTargetZone: Int? = nil
    }

    /// Zusammenfassung der Woche `from` ..< `to`. Tage ohne Eintrag zählen nicht (nie 0 kcal).
    /// Paket P9 (G-A11): als „nicht alles eingetragen“ markierte Tage (`incompleteDays`) zählen ebenfalls nicht.
    /// GP-0349: `range` (Sollbereich an) zählt über `Z2ProgressBoard.ratedWeek`, `zone` (Sollbereich aus, neue Oberfläche
    /// mit Stufe 2) über `Z2ProgressBoard.targetWeek`; beides dieselbe Zählung wie Fortschritt. Ohne beides die alte Regel.
    /// GP-0350: `dayTargets` (neue Zählung) = Tagesziel je Tag, wie es an dem Tag galt (`Z2DayTargets`); nil = Plan.
    /// GP-0350c (R3): `shownRounding` (Stufe 2: Wochenbericht der neuen Zählung, Wochenrückblick) = der Schnitt rechnet
    /// mit der gezeigten Zahl je Tag (`Z2OneCount.shownKcal`, wie `Z2ProgressBoard.shownByDay`/`averageEaten` auf
    /// „Fortschritt“); dieselben Tage geben an beiden Stellen dieselbe Zahl. false = bisher (alte Oberfläche, Stufe 1).
    static func summary(meals: [Meal], weights: [(date: Date, kg: Double)], plan: GainPlan?, from: Date, to: Date,
                        incompleteDays: Set<String> = [], range: Z2TargetRange.Range? = nil,
                        history: [Z2RangeHistory.Entry] = [], zone: Bool = false,
                        dayTargets: Z2DayTargets.Book? = nil, rangeOn: Bool = Z2TargetRange.isOn(),
                        shownRounding: Bool = false, calendar: Calendar = .current) -> Summary {
        let inWeek: [Meal] = meals.filter { $0.date >= from && $0.date < to }
        let grouped: [Date: [Meal]] = Dictionary(grouping: inWeek) { calendar.startOfDay(for: $0.date) }
        let byDay: [Date: [Meal]] = grouped.filter { !incompleteDays.contains(DayCompleteness.dayKey($0.key, calendar: calendar)) }
        let budget: Bool = (plan?.currentPhase ?? .gain) != .gain
        var kcal: Double = 0
        var inTarget: Int = 0
        var withTarget: Int = 0
        var estimates: Bool = false
        var bars: [NewProgressSummary.DayBar] = []
        for (day, list) in byDay {
            let total: Double = list.totals.kcal
            kcal += shownRounding ? Z2OneCount.shownKcal(total, hasEstimates: list.hasEstimates) : total
            let dayTarget: Double? = plan.map { (plan: GainPlan) -> Double in
                guard let dayTargets else { return plan.kcalTarget(on: day, calendar: calendar) }
                return Z2DayTargets.target(on: day, plan: plan, book: dayTargets, rangeOn: rangeOn, today: to,
                                           calendar: calendar)
            }
            bars.append(NewProgressSummary.DayBar(date: day, eaten: total, target: dayTarget ?? 0,
                                                  hasEntries: true, isToday: false, hasEstimates: list.hasEstimates))
            estimates = estimates || list.hasEstimates
            guard let plan else { continue }
            let target: Double = plan.kcalTarget(on: day, calendar: calendar)
            guard target > 0 else { continue }
            withTarget += 1
            let reached: Bool = budget ? abs(total - target) <= target * PeriodSummary.budgetBand
                                       : list.kcalSpan.low >= target
            if reached { inTarget += 1 }
        }
        bars.sort { $0.date < $1.date }
        // GP-0343 (H5) / GP-0349: dieselbe Zählung wie Fortschritt (Tage vor einer Neu-Berechnung mit dem damaligen
        // Bereich, Tagesziel über dem Bereich neutral). Die Woche liegt ganz vor `to`, es gibt keinen laufenden Tag.
        var inRange: Int? = nil
        var inZone: Int? = nil
        var rated: Int? = nil
        // GP-0352 (Bündel 11, Punkt 2): in der neuen Zählung zählen Schnitt und Tage dieselben Tage wie „Fortschritt“
        // (`Z2OneCount.counted`); Tage, die nicht gezählt werden, fließen auch nicht in den Schnitt.
        let countMode: Z2OneCount.Mode? = range != nil ? .range : (zone ? .target : nil)
        var countedAverage: Double? = nil
        if let countMode, let counted = Z2OneCount.counted(bars, mode: countMode, range: range, history: history,
                                                           isBudget: Z2OneCount.isBudget(plan), neutralToday: false,
                                                           today: to, calendar: calendar) {
            if countMode == .range { inRange = counted.inside } else { inZone = counted.inside }
            rated = counted.rated
            countedAverage = counted.average
            // GP-0353 (Bündel 12): „≈“ nur, wenn ein GEZÄHLTER Tag Schätzungen enthält (wie der Schnitt).
            estimates = counted.hasEstimates
        }
        let logged: Int = byDay.count
        let average: Double = countMode != nil ? (countedAverage ?? 0) : (logged > 0 ? kcal / Double(logged) : 0)
        let trend = WeightTrend.smooth(weights.filter { $0.date < to })
        var change: Double?
        if let last = trend.last, last.date >= from,
           let before = trend.last(where: { $0.date < from }) {
            change = ((last.kg - before.kg) * 10).rounded() / 10
        }
        return Summary(loggedDays: logged, averageKcal: average, hasEstimates: estimates,
                       daysInTarget: inTarget, daysWithTarget: withTarget, budget: budget, trendChangeKg: change,
                       daysInRange: inRange, daysRated: rated, daysInTargetZone: inZone)
    }

    /// Text der Mitteilung. Zahlenarm und Schutzfall: ein ruhiger Satz ohne Zahl, ohne Gewicht, ohne „im Ziel“.
    static func body(_ s: Summary, state: GateState) -> String {
        if state.numberFree || state.protection { return T("p5.report.neutral") }
        guard s.loggedDays > 0 else { return T("p5.report.empty") }
        let avg: Double = s.averageKcal.insightStep(50)
        let avgText: String = s.hasEstimates ? "≈ " + Units.energyText(avg) : Units.energyText(avg)
        var parts: [String] = []
        if let counted = s.daysRated {
            // GP-0352: neue Zählung: Schnitt der gezählten Tage, wie „Fortschritt“; ohne gezählten Tag kein Schnitt.
            if counted > 0 {
                let shown: String = (s.hasEstimates ? "≈ " : "") + Z2Balance.energy(avg)
                parts.append(Z2Units.sentence("gp352.report.average", shown, counted))
            }
        } else {
            parts.append(T("p5.report.average", avgText, s.loggedDays))
        }
        if let inRange = s.daysInRange {
            // GP-0349: Nenner = gewertete Tage (wie „Fortschritt“), sonst wie bisher die Tage mit Einträgen.
            let rated: Int = s.daysRated ?? s.loggedDays
            if rated > 0 { parts.append(T("gp309.report.inRange", inRange, rated)) }
        } else if let inZone = s.daysInTargetZone {
            // GP-0349: Sollbereich aus (neue Oberfläche, Stufe 2): ein Satz „im Tagesziel“ statt „erreicht“/„nah am Ziel“.
            if let rated = s.daysRated, rated > 0 { parts.append(T("gp349.report.inTarget", inZone, rated)) }
        } else if s.daysWithTarget > 0 {
            parts.append(s.budget ? T("p5.report.near", s.daysInTarget, s.daysWithTarget)
                                  : T("p5.report.reached", s.daysInTarget, s.daysWithTarget))
        }
        if let change = s.trendChangeKg {
            parts.append(T("p5.report.trend", Units.massText(change, signed: true)))
        }
        if parts.isEmpty { return T("gp352.report.noneCounted") }
        return parts.joined(separator: " ")
    }

    // MARK: Planen

    /// Plant den nächsten Bericht neu (beim Verlassen der App und nach jeder Änderung der Wahl). Rechnet sofort auf dem
    /// Haupt-Thread aus den Einträgen und plant dann ohne neue Frage nach Erlaubnis.
    static func refresh(meals: [Meal], weights: [(date: Date, kg: Double)], plan: GainPlan?,
                        defaults: UserDefaults = .standard, now: Date = .now) {
        Reminders.cancel([notificationID])
        guard ProtectionDefaults.bool(enabledKey, default: enabledDefault, defaults: defaults) else { return }
        guard let fire = nextFire(now: now, weekday: weekday(defaults), hour: hour(defaults),
                                  pausedUntil: ReminderTimes.pausedUntil(defaults)) else { return }
        let range = reportRange(fire: fire)
        let incomplete: Set<String> = DayCompleteness.incompleteDays(DayCompleteness.load(defaults: defaults))
        let state: GateState = GateState.current(plan: plan, defaults: defaults, now: now)
        // GP-0349: eine Zählung je Schalterstellung (neue Oberfläche, Stufe 2); Stufe 1 wie bisher.
        let mode: Z2OneCount.Mode? = Z2OneCount.mode(defaults: defaults)
        Z2OneCount.noteProtectionDay(protection: state.protection, now: now, defaults: defaults)
        // GP-0309: mit Sollbereich zählt der Bericht Tage im Bereich (dieselbe Quelle wie „Heute“).
        // GP-0343 (H2): das neuere von letzter Wiegung und Rechen-Gewicht.
        let latest: (kg: Double, date: Date)? = weights.max(by: { $0.date < $1.date }).map { (kg: $0.kg, date: $0.date) }
        let target: Z2TargetRange.Range? = mode == .range
            ? Z2TargetRange.current(plan: plan, latest: latest, protection: state.protection, defaults: defaults) : nil
        // GP-0349: in der neuen Zählung zählen Schutztage nie (wie unvollständige Tage).
        let excluded: Set<String> = mode == nil ? incomplete : incomplete.union(Z2OneCount.protectionDays(defaults: defaults))
        let s: Summary = summary(meals: meals, weights: weights, plan: plan, from: range.from, to: range.to,
                                 incompleteDays: excluded, range: target,
                                 history: Z2RangeHistory.load(defaults: defaults), zone: mode == .target,
                                 dayTargets: mode == nil ? nil : Z2DayTargets.load(defaults: defaults),
                                 rangeOn: Z2TargetRange.isOn(defaults: defaults), shownRounding: mode != nil)
        let text: String = body(s, state: state)
        let title: String = T("p5.report.title")
        Task {
            guard await Reminders.isAuthorized() else { return }
            await Reminders.scheduleOnce(id: notificationID, at: fire, title: title, body: text)
        }
    }
}

// MARK: - Ansicht

/// Plant den Wochenbericht neu, wenn die App in den Hintergrund geht (dort, wo die Einträge schon geladen sind).
struct WeeklyDigestRefresher: ViewModifier {
    let meals: [Meal]
    let weights: [WeightEntry]
    let plan: GainPlan?
    @Environment(\.scenePhase) private var scenePhase

    func body(content: Content) -> some View {
        content.onChange(of: scenePhase) { _, phase in
            guard phase == .background else { return }
            WeeklyDigest.refresh(meals: meals, weights: weights.map { (date: $0.date, kg: $0.kg) }, plan: plan)
        }
    }
}

extension View {
    func weeklyDigestRefresh(meals: [Meal], weights: [WeightEntry], plan: GainPlan?) -> some View {
        modifier(WeeklyDigestRefresher(meals: meals, weights: weights, plan: plan))
    }
}

/// Schalter unter App und Daten › Erinnerungen: Wochenbericht an/aus, Tag und Uhrzeit (nur 7–21 Uhr).
struct WeeklyDigestSection: View {
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \Meal.date) private var meals: [Meal]
    @Query(sort: \WeightEntry.date) private var weights: [WeightEntry]
    @AppStorage(WeeklyDigest.enabledKey) private var enabled = WeeklyDigest.enabledDefault
    @AppStorage(WeeklyDigest.weekdayKey) private var weekday = WeeklyDigest.defaultWeekday
    @AppStorage(WeeklyDigest.hourKey) private var hour = WeeklyDigest.defaultHour
    @State private var denied = false

    var body: some View {
        Section {
            Toggle(T("p5.report.toggle"), isOn: $enabled)
                .onChange(of: enabled) { _, on in
                    guard on else {
                        Reminders.cancel([WeeklyDigest.notificationID])
                        return
                    }
                    Task { @MainActor in
                        let allowed: Bool = await Reminders.requestPermission()
                        denied = !allowed
                        if allowed { reschedule() } else { enabled = false }
                    }
                }
            if enabled {
                Picker(T("p5.report.day"), selection: $weekday) {
                    ForEach([2, 3, 4, 5, 6, 7, 1], id: \.self) { day in
                        Text(Calendar.current.weekdaySymbols[day - 1]).tag(day)
                    }
                }
                Picker(T("p5.report.hour"), selection: $hour) {
                    ForEach(Array(WeeklyDigest.allowedHours), id: \.self) { h in
                        Text(ReminderTimes.date(fromMinutes: h * 60).formatted(date: .omitted, time: .shortened)).tag(h)
                    }
                }
            }
            if denied {
                Text(T("p5.report.denied"))
                    .font(.footnote)
                    .foregroundStyle(Color.surfaceSecondary)
            }
        } header: {
            Text(T("p5.report.header"))
        } footer: {
            Text(footer)
        }
        .onChange(of: weekday) { _, _ in reschedule() }
        .onChange(of: hour) { _, _ in reschedule() }
    }

    private var footer: String {
        let state: GateState = GateState.current(plan: planStore.plan)
        return T("p5.report.footer") + (state.numberFree ? " " + T("p5.report.footer.calm") : "")
    }

    private func reschedule() {
        WeeklyDigest.refresh(meals: meals, weights: weights.map { (date: $0.date, kg: $0.kg) }, plan: planStore.plan)
    }
}
