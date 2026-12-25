import Foundation

/// GP-0182 (GainPlate · Masterplan Nr. 1, E14, erster Teil): Fortschritt mit Soll- und Ist-Kurve. Soll ist der Weg des
/// Plans vom Start (`GainPlan.startDate`, `startWeight`) mit dem geplanten Tempo (`weeklyGainKg`) bis zum Ziel
/// (`targetWeight`, `goalDate`), danach gleichbleibend. Ist ist der geglättete Trend der Wiegungen (`WeightTrend.smooth`,
/// eine Wahrheit). Der Abstand zwischen beiden wird schraffiert, der Weg nach heute bis zum Ziel bleibt sichtbar.
/// GP-0210 (E14, Phasen): Beim Halten (auch Körperumbau) bleibt der Soll-Weg ab dem Phasenbeginn flach, beim Definieren
/// folgt er dem kleinen Minus des Wochen-Abgleichs (`checkedPacePerWeek`) bis `defineUntil`. Körperfett folgt eigenem Paket.
///
/// Schutz: nur mit Gewichtszahlen und erlaubter Prognose (`ProtectionGate` .forecast); im Schutzfall und zahlenarm gibt
/// es keine Karte. Keine Wertung: der Satz nennt nur „über/unter dem Plan“ in kg, ohne Farbe für gut oder schlecht.
enum Z2PlanCourse {
    struct Point: Equatable {
        let date: Date
        let kg: Double
    }

    struct Gap: Equatable {
        let date: Date
        let soll: Double
        let ist: Double
    }

    struct Model: Equatable {
        /// Soll-Weg, wöchentlich, vom Start bis zum Zieltag (mindestens bis heute).
        let soll: [Point]
        /// Ist-Trend seit dem Start.
        let ist: [Point]
        /// Abstand je Ist-Punkt (für die Schraffur).
        let gaps: [Gap]
        /// Ab hier liegt der Soll-Weg in der Zukunft (gestrichelt).
        let today: Date
        let goalKg: Double
        let goalDate: Date
        /// Abstand heute (Ist − Soll) in kg, auf 0,1 gerundet; nil ohne Ist-Wert.
        let gapToday: Double?
        /// Soll-Gewicht heute (Übergang von durchgezogen zu gestrichelt).
        let sollToday: Double
        /// GP-0210: Beginn der laufenden Phase (Halten, Definieren), für einen dünnen Strich ohne Wertung; sonst nil.
        var phaseStart: Date? = nil

        /// Soll bis heute (durchgezogen) und ab heute (gestrichelt); der Punkt „heute“ steht in beiden.
        var sollPast: [Point] { soll.filter { $0.date < today } + [Point(date: today, kg: sollToday)] }
        var sollFuture: [Point] { [Point(date: today, kg: sollToday)] + soll.filter { $0.date > today } }
    }

    /// Unter diesem Abstand (kg) gilt „im Plan“.
    static let onPlanKg: Double = 0.2
    /// Höchstens so viele Wochen Soll-Weg (Schutz vor sehr langen Plänen).
    static let maxWeeks: Int = 104

    /// Nur neue Oberfläche und Stufe 2; Stufe 2 nur über `SurfaceStyle.isStage2(defaults:)`, nie den Schlüssel roh.
    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Soll-Gewicht an einem Tag. Aufbau (und Abnehmen): Start plus geplantes Tempo, nie über das Ziel hinaus; vor dem
    /// Start der Startwert. GP-0210: Halten und Definieren knicken ab `phaseSince` mit dem Tempo, gegen das auch der
    /// Wochen-Abgleich misst (`checkedPacePerWeek`), damit Karte und Abgleich dasselbe sagen.
    static func sollKg(plan: GainPlan, at date: Date, calendar: Calendar = .current) -> Double {
        guard plan.isMaintaining || plan.isDefining, let since = plan.phaseSince else {
            return planPathKg(plan: plan, at: date, calendar: calendar)
        }
        let phaseStart: Date = calendar.startOfDay(for: since)
        let day: Date = calendar.startOfDay(for: date)
        guard day > phaseStart else { return planPathKg(plan: plan, at: date, calendar: calendar) }
        var phaseEnd: Date = day
        if plan.isDefining, let until = plan.defineUntil { phaseEnd = min(day, calendar.startOfDay(for: until)) }
        let days: Double = Double(max(calendar.dateComponents([.day], from: phaseStart, to: phaseEnd).day ?? 0, 0))
        return planPathKg(plan: plan, at: phaseStart, calendar: calendar) + plan.checkedPacePerWeek * days / 7
    }

    /// Der Weg des Plans ohne Phasen (bisherige Rechnung aus GP-0182).
    static func planPathKg(plan: GainPlan, at date: Date, calendar: Calendar = .current) -> Double {
        let from: Date = calendar.startOfDay(for: plan.startDate)
        let to: Date = calendar.startOfDay(for: date)
        guard to > from, plan.weeklyGainKg > 0, plan.totalGain > 0 else { return plan.startWeight }
        let days: Double = Double(calendar.dateComponents([.day], from: from, to: to).day ?? 0)
        let change: Double = min(plan.weeklyGainKg * days / 7, plan.totalGain)
        return plan.isLosing ? plan.startWeight - change : plan.startWeight + change
    }

    /// Das Modell der Karte; nil ohne Plan, ohne Zahlen-Erlaubnis oder ohne mindestens zwei Ist-Werte seit dem Start.
    static func model(plan: GainPlan?, weights: [(date: Date, kg: Double)], showsNumbers: Bool, now: Date,
                      calendar: Calendar = .current) -> Model? {
        guard showsNumbers, let plan, plan.startWeight > 0, plan.targetWeight > 0 else { return nil }
        let start: Date = calendar.startOfDay(for: plan.startDate)
        let trend = WeightTrend.smooth(weights).filter { calendar.startOfDay(for: $0.date) >= start }
        guard trend.count >= 2 else { return nil }
        let goalDate: Date = plan.goalDate
        let end: Date = max(goalDate, calendar.startOfDay(for: now))
        var soll: [Point] = []
        var day: Date = start
        var week = 0
        while day < end && week < maxWeeks {
            soll.append(Point(date: day, kg: sollKg(plan: plan, at: day, calendar: calendar)))
            week += 1
            day = calendar.date(byAdding: .day, value: 7 * week, to: start) ?? end
        }
        soll.append(Point(date: end, kg: sollKg(plan: plan, at: end, calendar: calendar)))
        // GP-0210: Knickpunkte der Phase (Beginn, beim Definieren das Ende) exakt auf die Linie legen.
        let phaseStart: Date? = phaseStartDay(plan: plan, from: start, to: end, calendar: calendar)
        var kinks: [Date] = phaseStart.map { [$0] } ?? []
        if phaseStart != nil, plan.isDefining, let until = plan.defineUntil {
            let u: Date = calendar.startOfDay(for: until)
            if u > start && u < end { kinks.append(u) }
        }
        for k in kinks where !soll.contains(where: { $0.date == k }) {
            soll.append(Point(date: k, kg: sollKg(plan: plan, at: k, calendar: calendar)))
        }
        soll.sort { $0.date < $1.date }
        let ist: [Point] = trend.map { Point(date: $0.date, kg: $0.kg) }
        let gaps: [Gap] = ist.map { Gap(date: $0.date, soll: sollKg(plan: plan, at: $0.date, calendar: calendar), ist: $0.kg) }
        let gapToday: Double? = ist.last.map { (($0.kg - sollKg(plan: plan, at: $0.date, calendar: calendar)) * 10).rounded() / 10 }
        return Model(soll: soll, ist: ist, gaps: gaps, today: calendar.startOfDay(for: now), goalKg: plan.targetWeight,
                     goalDate: goalDate, gapToday: gapToday,
                     sollToday: sollKg(plan: plan, at: calendar.startOfDay(for: now), calendar: calendar),
                     phaseStart: phaseStart)
    }

    /// Beginn der laufenden Phase, wenn es Halten oder Definieren ist und er im gezeigten Zeitraum liegt.
    static func phaseStartDay(plan: GainPlan, from start: Date, to end: Date, calendar: Calendar = .current) -> Date? {
        guard plan.isMaintaining || plan.isDefining, let since = plan.phaseSince else { return nil }
        let day: Date = calendar.startOfDay(for: since)
        return day > start && day < end ? day : nil
    }

    /// Satz unter der Kurve, ohne Wertung.
    static func gapLine(_ gap: Double?) -> String? {
        guard let gap else { return nil }
        if abs(gap) < onPlanKg { return T("gp182.gap.on") }
        return gap > 0 ? T("gp182.gap.above", Units.massText(gap)) : T("gp182.gap.below", Units.massText(-gap))
    }

    /// GP-0216: gesprochene Zusammenfassung der Karte für VoiceOver, ohne Hinweise auf Linien, die man nicht sieht:
    /// Abstand heute, Ziel mit Monat, und seit wann die laufende Phase (Halten, Definieren) gilt.
    static func spokenSummary(_ model: Model, monthYear: (Date) -> String = { $0.formatted(.dateTime.month(.wide).year()) },
                              day: (Date) -> String = { $0.formatted(.dateTime.day().month(.wide)) }) -> String {
        var parts: [String] = []
        if let gap = gapLine(model.gapToday) { parts.append(gap) }
        parts.append(T("gp216.goal.spoken", Units.massText(model.goalKg), monthYear(model.goalDate)))
        if let phaseStart = model.phaseStart { parts.append(T("gp216.phase.spoken", day(phaseStart))) }
        return parts.joined(separator: " ")
    }

    static let spokenKeys: [String] = ["gp182.a11y", "gp216.goal.spoken", "gp216.phase.spoken"]

    static let keys: [String] = ["gp182.title", "gp182.legend.soll", "gp182.legend.ist", "gp182.gap.on", "gp182.gap.above",
                                 "gp182.gap.below", "gp182.goal", "gp182.a11y"]
}
