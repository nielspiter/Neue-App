import Foundation

/// GP-0349 (Papier teil4/tagesziel-sollbereich, Entscheidung Koordinator 10.12.2026): ein Begriff und EINE Zählung je
/// Schalterstellung, nur in der neuen Oberfläche mit Stufe 2 (`Z2Balance.isOn`). Stufe 1 und die alte Oberfläche rechnen
/// unverändert (dort gilt `mode` = nil).
/// - Sollbereich an (`Z2TargetRange.isOn`): nur „Sollbereich“, gezählt über `Z2ProgressBoard.ratedWeek` (Karte „Heute“,
///   Ringe der Wochenleiste, Wochenkarte, Monat, Wochenbericht, Abzeichen).
/// - Sollbereich aus: nur „im Tagesziel“, gezählt über `Z2Balance.state` (ab 95 % bis 115 % bzw. 105 % des Tagesziels),
///   über `Z2ProgressBoard.targetWeek` (dieselben Stellen, dazu das Tagesblatt).
/// Für beide Zählungen gilt: der laufende Tag zählt erst, wenn er vorbei ist (`Z2TargetRange.neutralToday`, nur die
/// Tagesanzeige selbst zeigt seinen Stand); unvollständige Tage und Schutztage zählen nie. Ein Tag, an dem das Tagesziel
/// über dem Sollbereich liegt (Schutz-Bremse oder anderer Grund) und der Tag darin bleibt, zählt wie die Karte ihn zeigt:
/// neutral, nicht „über“.
enum Z2OneCount {
    enum Mode: Equatable {
        /// Schalter an: „Sollbereich“.
        case range
        /// Schalter aus: „im Tagesziel“.
        case target
    }

    /// Welche Zählung gilt; `nil` = alte Oberfläche oder Stufe 1 (alte Regeln unverändert).
    static func mode(defaults: UserDefaults = .standard) -> Mode? {
        guard Z2Balance.isOn(defaults: defaults) else { return nil }
        return Z2TargetRange.isOn(defaults: defaults) ? .range : .target
    }

    /// GP-0350 (Bündel 9, Punkt 2): EINE Rundung für Anzeige und Zählung. Mit Schätzungen am Tag gilt die gezeigte
    /// „ca.“-Zahl (`ApproxDisplay.kcal`: ab 300 kcal auf 50, darunter auf 25), sonst die eingetragene Zahl. Karte „Heute“
    /// (`Z2Balance.values`, `NewTodaySummary`), Tagesblatt, Ringe, Wochenkarten, Monat, Wochenbericht und Abzeichen
    /// werten genau diese Zahl; ein Tag an einer Grenze steht darum überall auf derselben Seite.
    static func shownKcal(_ kcal: Double, hasEstimates: Bool) -> Double {
        hasEstimates ? ApproxDisplay.kcal(kcal) : kcal
    }

    /// Budget-Ziel (Halten, Körperumbau, Definieren, Abnehmen): Obergrenze 105 % statt 115 % (wie `NewTodaySummary`).
    static func isBudget(_ plan: GainPlan?) -> Bool {
        (plan?.currentPhase ?? .gain) != .gain || RecompGoal.isActive(plan)
    }

    // MARK: Schutztage

    /// Tage (Schlüssel wie `DayCompleteness.dayKey`), an denen der Schutzfall galt. Sie zählen nie, auch nicht, nachdem der
    /// Schutzfall vorbei ist (sonst stünde rückwirkend „unter dem Sollbereich“ für einen Schutztag).
    /// GP-0350 (Bündel 9, Punkt 5): empfindlich, darum so wenig wie nötig: nur Tage, nur auf diesem iPhone, NICHT in der
    /// Sicherung (Schlüssel außerhalb von „gain.“, `BackupSettings.includes` ist false). „Alle Daten löschen“ entfernt ihn
    /// (`AppDataWipe.namedKeys` und Präfix „gp.“).
    /// Folge: Nach dem Einlesen einer Sicherung auf einem anderen iPhone (oder nach „Alle Daten löschen“) fehlen die
    /// gemerkten Schutztage; frühere Schutztage zählen dort wieder wie andere Tage mit Einträgen.
    static let protectionDaysKey = "gp.z2.protectionDays"
    /// Schlüssel bis GP-0349 (unter „gain.“, kam so in die Sicherung): wird einmal übernommen und gelöscht
    /// (`migrateProtectionDays`) und nie gesichert oder eingelesen (`BackupSettings.excludedKeys`).
    static let legacyProtectionDaysKey = "gain.z2.protectionDays"
    /// So viele Tage bleiben gemerkt (gut ein Jahr, mehr zeigt keine Zählung).
    static let protectionDaysKept = 400

    static func protectionDays(defaults: UserDefaults = .standard) -> Set<String> {
        migrateProtectionDays(defaults: defaults)
        return Set((defaults.array(forKey: protectionDaysKey) as? [String]) ?? [])
    }

    /// GP-0350: alten Schlüssel einmal übernehmen (mit schon neu gemerkten Tagen vereint) und löschen.
    static func migrateProtectionDays(defaults: UserDefaults = .standard) {
        guard defaults.object(forKey: legacyProtectionDaysKey) != nil else { return }
        let old: [String] = (defaults.array(forKey: legacyProtectionDaysKey) as? [String]) ?? []
        let current: [String] = (defaults.array(forKey: protectionDaysKey) as? [String]) ?? []
        let merged: Set<String> = Set(old).union(current)
        if !merged.isEmpty {
            defaults.set(Array(merged.sorted().suffix(protectionDaysKept)), forKey: protectionDaysKey)
        }
        defaults.removeObject(forKey: legacyProtectionDaysKey)
    }

    /// Merkt den Tag als Schutztag, wenn gerade der Schutzfall gilt. Nur in der neuen Oberfläche mit Stufe 2 (nur dort
    /// wird gezählt); sonst schreibt die App nichts Neues.
    static func noteProtectionDay(protection: Bool, now: Date = .now, defaults: UserDefaults = .standard,
                                  calendar: Calendar = .current) {
        guard protection, Z2Balance.isOn(defaults: defaults) else { return }
        var days: Set<String> = protectionDays(defaults: defaults)
        let key: String = DayCompleteness.dayKey(now, calendar: calendar)
        guard !days.contains(key) else { return }
        days.insert(key)
        defaults.set(Array(days.sorted().suffix(protectionDaysKept)), forKey: protectionDaysKey)
    }

    /// Nicht gezählte Tage: als unvollständig markierte Tage und Schutztage.
    static func excludedDays(defaults: UserDefaults = .standard) -> Set<String> {
        DayCompleteness.incompleteDays(DayCompleteness.load(defaults: defaults)).union(protectionDays(defaults: defaults))
    }

    // MARK: Tage der Woche

    /// Tageswerte für `ratedWeek`/`targetWeek` aus Einträgen: je Tag gegessen, Tagesziel des Plans (0 ohne Plan),
    /// Einträge ja/nein, heute ja/nein. Ein Durchgang über die Einträge.
    /// GP-0350: `dayTargets` = Tagesziel je Tag (`Z2DayTargets`); vergangene Tage zählen gegen IHR Ziel.
    static func bars(for days: [Date], meals: [Meal], plan: GainPlan?, dayTargets: Z2DayTargets.Book = .empty,
                     rangeOn: Bool = Z2TargetRange.isOn(), today: Date = .now,
                     calendar: Calendar = .current) -> [NewProgressSummary.DayBar] {
        let starts: [Date] = days.map { calendar.startOfDay(for: $0) }
        var byDay: [Date: [Meal]] = [:]
        if let lower = starts.min(), let last = starts.max(),
           let upper = calendar.dateInterval(of: .day, for: last)?.end {
            for meal in meals where meal.date >= lower && meal.date < upper {
                byDay[calendar.startOfDay(for: meal.date), default: []].append(meal)
            }
        }
        return starts.map { (start: Date) -> NewProgressSummary.DayBar in
            let dayMeals: [Meal] = byDay[start] ?? []
            return NewProgressSummary.DayBar(date: start, eaten: dayMeals.totals.kcal,
                                             target: plan.map {
                                                 Z2DayTargets.target(on: start, plan: $0, book: dayTargets, rangeOn: rangeOn,
                                                                     today: today, calendar: calendar)
                                             } ?? 0,
                                             hasEntries: !dayMeals.isEmpty,
                                             isToday: calendar.isDate(start, inSameDayAs: today),
                                             hasEstimates: dayMeals.hasEstimates)
        }
    }

    /// Die sieben Tage bis einschließlich `today`.
    static func lastSevenDays(today: Date = .now, calendar: Calendar = .current) -> [Date] {
        let end: Date = calendar.startOfDay(for: today)
        return (0..<7).reversed().compactMap { calendar.date(byAdding: .day, value: -$0, to: end) }
    }

    /// Zähler „x von y Tagen“ nach der gültigen Regel: `inside` = im Sollbereich bzw. im Tagesziel, `rated` = gewertete
    /// Tage. `nil` mit Sollbereich, aber ohne Bereich (kein Plan).
    static func count(_ week: [NewProgressSummary.DayBar], mode: Mode, range: Z2TargetRange.Range?,
                      history: [Z2RangeHistory.Entry] = [], excluded: Set<String> = [], isBudget: Bool,
                      neutralToday: Bool, today: Date = .now, calendar: Calendar = .current) -> (inside: Int, rated: Int)? {
        counted(week, mode: mode, range: range, history: history, excluded: excluded, isBudget: isBudget,
                neutralToday: neutralToday, today: today, calendar: calendar)
            .map { (inside: $0.inside, rated: $0.rated) }
    }

    /// GP-0352 (Bündel 11, Punkt 2): gezählte Tage einer Woche mit Zähler UND Schnitt aus denselben Tagen.
    struct Counted: Equatable {
        /// Im Sollbereich bzw. im Tagesziel.
        var inside: Int
        /// Gezählte (gewertete) Tage.
        var rated: Int
        /// Schnitt der gezeigten Zahl je gezähltem Tag; nil ohne gezählten Tag.
        var average: Double?
        /// GP-0353 (Bündel 12): mindestens ein GEZÄHLTER Tag enthält Schätzungen („≈“ im Wochenbericht und -rückblick);
        /// Tage, die nicht gezählt werden (Schutztag, ohne Tagesziel, laufender Tag), setzen das Zeichen nicht.
        var hasEstimates: Bool = false
    }

    /// GP-0352: EINE Regel, welche Tage zählen, für Wochenbericht, Wochenrückblick und „Fortschritt“ (neue Zählung).
    /// Gezählt wird ein Tag mit Einträgen und mehr als 0 kcal, nicht der laufende Tag (solange er neutral ist), kein
    /// unvollständiger Tag und kein Schutztag (`excluded`); ohne Sollbereich nur mit Tagesziel, mit Sollbereich nicht, wenn
    /// das Tagesziel über dem Bereich liegt und der Tag darin bleibt (Schutz-Bremse oder anderer Grund, neutral wie die
    /// Karte). Der Schnitt rechnet nur mit diesen Tagen. `nil` mit Sollbereich, aber ohne Bereich.
    static func counted(_ week: [NewProgressSummary.DayBar], mode: Mode, range: Z2TargetRange.Range?,
                        history: [Z2RangeHistory.Entry] = [], excluded: Set<String> = [], isBudget: Bool,
                        neutralToday: Bool, today: Date = .now, calendar: Calendar = .current) -> Counted? {
        switch mode {
        case .range:
            guard let range else { return nil }
            let rated: Z2ProgressBoard.RatedWeek = Z2ProgressBoard.ratedWeek(
                week, range: range, history: history, incomplete: excluded, neutralToday: neutralToday, today: today,
                calendar: calendar)
            let estimates: Bool = zip(week, rated.days).contains { $0.0.hasEstimates && $0.1.position != nil }
            return Counted(inside: rated.inside, rated: rated.ratedCount, average: rated.average, hasEstimates: estimates)
        case .target:
            let counted: Z2ProgressBoard.TargetWeek = Z2ProgressBoard.targetWeek(
                week, isBudget: isBudget, incomplete: excluded, neutralToday: neutralToday, today: today, calendar: calendar)
            let estimates: Bool = zip(week, counted.days).contains { $0.0.hasEstimates && $0.1.state != nil }
            return Counted(inside: counted.inTarget, rated: counted.ratedCount, average: counted.average,
                           hasEstimates: estimates)
        }
    }

    // MARK: Ringe der Wochenleiste

    /// Ring je Tag: `progress` 0…1; `countedIn` = der Tag zählt („im Sollbereich“ bzw. „im Tagesziel“), nur dann ist der
    /// Ring in der Akzentfarbe voll; `neutral` = über der Grenze, Tagesziel über dem Bereich oder nicht gewertet: grau,
    /// nie Warnfarbe.
    struct RingMark: Equatable {
        var has: Bool
        var progress: Double
        var neutral: Bool
        var countedIn: Bool
        /// GP-0374: Lage zum Zielbereich (bzw. zum Tagesziel) für Rand und Farbe; `nil` = nicht gewertet oder ohne Einträge.
        var level: Z2PlateDay.Level? = nil
    }

    /// Ringe nach derselben Zählung wie Fortschritt und Wochenbericht. Der Ring ist Teil der Tagesanzeige: der laufende Tag
    /// zeigt seinen Stand wie die Karte auf „Heute“ (gewertet wie dort), gezählt wird er erst, wenn er vorbei ist.
    static func ringMarks(_ week: [NewProgressSummary.DayBar], mode: Mode, range: Z2TargetRange.Range?,
                          history: [Z2RangeHistory.Entry] = [], excluded: Set<String> = [], isBudget: Bool,
                          today: Date = .now, calendar: Calendar = .current) -> [RingMark] {
        func plain(_ day: NewProgressSummary.DayBar) -> Double {
            day.target > 0 ? min(max(day.shownEaten / day.target, 0), 1) : 0
        }
        func share(_ eaten: Double, of limit: Double) -> Double {
            limit > 0 ? min(max(eaten / limit, 0), 1) : 0
        }
        switch mode {
        case .range:
            guard let range else {
                return week.map { (bar: NewProgressSummary.DayBar) -> RingMark in
                    RingMark(has: bar.hasEntries, progress: bar.hasEntries ? plain(bar) : 0, neutral: true, countedIn: false)
                }
            }
            let rated: Z2ProgressBoard.RatedWeek = Z2ProgressBoard.ratedWeek(
                week, range: range, history: history, incomplete: excluded, neutralToday: false, today: today,
                calendar: calendar)
            return week.indices.map { (index: Int) -> RingMark in
                let bar: NewProgressSummary.DayBar = week[index]
                let day: Z2ProgressBoard.RatedDay = rated.days[index]
                guard bar.hasEntries else { return RingMark(has: false, progress: 0, neutral: false, countedIn: false) }
                switch day.position {
                case .inside: return RingMark(has: true, progress: 1, neutral: false, countedIn: true, level: .inside)
                case .below: return RingMark(has: true, progress: share(bar.shownEaten, of: day.range.low), neutral: false,
                                             countedIn: false, level: .below)
                case .above: return RingMark(has: true, progress: 1, neutral: true, countedIn: false, level: .over)
                case .none: return RingMark(has: true, progress: plain(bar), neutral: true, countedIn: false)
                }
            }
        case .target:
            let counted: Z2ProgressBoard.TargetWeek = Z2ProgressBoard.targetWeek(
                week, isBudget: isBudget, incomplete: excluded, neutralToday: false, today: today, calendar: calendar)
            return week.indices.map { (index: Int) -> RingMark in
                let bar: NewProgressSummary.DayBar = week[index]
                let day: Z2ProgressBoard.TargetDay = counted.days[index]
                guard bar.hasEntries else { return RingMark(has: false, progress: 0, neutral: false, countedIn: false) }
                switch day.state {
                case .inTarget: return RingMark(has: true, progress: 1, neutral: false, countedIn: true, level: .inside)
                case .under: return RingMark(has: true, progress: share(bar.shownEaten, of: bar.target * NewDayStatus.reachedShare),
                                             neutral: false, countedIn: false, level: .below)
                case .over: return RingMark(has: true, progress: 1, neutral: true, countedIn: false, level: .over)
                case .none: return RingMark(has: true, progress: plain(bar), neutral: true, countedIn: false)
                }
            }
        }
    }

    // MARK: Tagesblatt

    /// Lage des Tages im Tagesblatt mit Sollbereich, genau wie die Karte auf „Heute“ (`Z2RangeCard`).
    enum RangeVerdict: Equatable {
        case onTheWay, raisedForSafety, targetAbove, below, inside, above
    }

    static func rangeVerdict(eaten: Double, range: Z2TargetRange.Range, target: Double?, braked: Bool,
                             isRunningDay: Bool) -> RangeVerdict {
        let position: Z2TargetRange.Position = Z2TargetRange.position(eaten: eaten, in: range)
        if isRunningDay && position == .below { return .onTheWay }
        if Z2TargetRange.raisedForSafety(eaten: eaten, target: target, in: range, braked: braked) { return .raisedForSafety }
        if Z2TargetRange.targetAbove(eaten: eaten, target: target, in: range) { return .targetAbove }
        switch position {
        case .below: return .below
        case .inside: return .inside
        case .above: return .above
        }
    }
}

// MARK: GP-0349: Zählung „im Tagesziel“ (Schalter aus)

extension Z2ProgressBoard {
    /// Ein Tag der Woche mit Lage zum Tagesziel; `state` nil = nicht gewertet (ohne Eintrag, ohne Ziel, laufender Tag,
    /// unvollständig, Schutztag).
    struct TargetDay: Equatable {
        var date: Date
        var eaten: Double
        var target: Double
        var hasEntries: Bool
        var state: Z2Balance.State?
    }

    /// Die Woche, wie die neue Oberfläche „im Tagesziel“ zählt (Gegenstück zu `RatedWeek`).
    struct TargetWeek: Equatable {
        var days: [TargetDay]

        var ratedDays: [TargetDay] { days.filter { $0.state != nil } }
        var inTarget: Int { ratedDays.filter { $0.state == .inTarget }.count }
        var ratedCount: Int { ratedDays.count }
        /// Schnitt der gewerteten Tage; nil ohne solche Tage.
        var average: Double? {
            let rated: [TargetDay] = ratedDays
            guard !rated.isEmpty else { return nil }
            return rated.reduce(0) { $0 + $1.eaten } / Double(rated.count)
        }
        /// GP-0352 (Bündel 11, Punkt 5): Schnitt der Tagesziele derselben gewerteten Tage (jeder Tag mit SEINEM Ziel);
        /// daran wird der Wochenschnitt gemessen, damit Lage und „x von y“ nach einer Zieländerung zusammenpassen.
        var averageTarget: Double? {
            let rated: [TargetDay] = ratedDays
            guard !rated.isEmpty else { return nil }
            return rated.reduce(0) { $0 + $1.target } / Double(rated.count)
        }
    }

    /// EINZIGE Quelle für „x von y Tagen im Tagesziel“ (Schalter aus): Wochenkarte, Wochenbericht, Abzeichen, Ringe.
    /// Dieselben Ausschlüsse wie `ratedWeek` (laufender Tag neutral, unvollständige Tage und Schutztage über `incomplete`).
    static func targetWeek(_ week: [NewProgressSummary.DayBar], isBudget: Bool, incomplete: Set<String> = [],
                           neutralToday: Bool, today: Date = .now, calendar: Calendar = .current) -> TargetWeek {
        TargetWeek(days: week.map { (day: NewProgressSummary.DayBar) -> TargetDay in
            // GP-0350: dieselbe gerundete Zahl wie die Anzeige (`Z2OneCount.shownKcal`).
            let eaten: Double = day.shownEaten
            let rated: Bool = day.hasEntries && eaten > 0 && day.target > 0
                && isRated(day.date, today: today, neutralToday: neutralToday, incomplete: incomplete, calendar: calendar)
            return TargetDay(date: day.date, eaten: eaten, target: day.target, hasEntries: day.hasEntries,
                             state: rated ? Z2Balance.state(eaten: eaten, goal: day.target, isBudget: isBudget) : nil)
        })
    }
}
