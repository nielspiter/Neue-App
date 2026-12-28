import Foundation
import PhotoCore

/// Wochen-Abgleich: passt das Kalorienziel an das echte Gewicht an (Funktionsvergleich: MacroFactor, BULKR).
/// Gerechnet wird nur auf dem iPhone aus den eigenen Gewichtseinträgen; nichts davon geht an die KI.
struct WeeklyCheck: Equatable {
    /// `tooFewLoggedDays`: Das Tagebuch hat zu viele Lücken. Dann schlägt die App nichts vor (Urteil Astra 2, Punkt 7).
    /// `protected`: Schutzfall (niedriger BMI oder Essstörung, G-14). Nie ein Vorschlag, nur die neutrale Angabe zur Waage.
    /// Auch mit genug eingetragenen Tagen schließt die App nie daraus, dass das Ziel gegessen wurde (G-12):
    /// Ein Tag mit einem Eintrag ist nur „erfasst“, nicht „vollständig“. Ein Vorschlag beruht allein auf der Waage.
    /// `manualProgram`: Der Nutzer hat ein manuelles Programm gewählt. Nie ein Vorschlag, nur was die Waage zeigt.
    /// `paused`: Der Nutzer hat den Abgleich pausiert (Einstellungen). `adjustmentOff`: Anpassung nach Gewicht ist aus.
    /// In beiden Fällen kein Vorschlag, nur was Waage und Tagebuch zeigen.
    /// `locked`: „Ziel sperren“ ist an (G-29). Nie ein Vorschlag, bis die Sperre gelöst ist.
    /// `defineEnded`: Die begrenzte Zeit „Definieren“ ist um. Kein Vorschlag, nur „Zurück zum Aufbau“ (Punkt 9).
    enum Kind: Equatable {
        case raise, lower, keep, tooFewLoggedDays, protected, manualProgram, locked, paused, adjustmentOff, defineEnded
        /// Entscheidung des Inhabers 2.12.2026 (Fragebogen 3): Erhöhen nur mit genug Wiegungen …
        case tooFewWeighIns
        /// … und nie bei ungeklärtem Gewichtsverlust (Ziel zunehmen oder halten, Waage zeigt deutlich weniger):
        /// dann kein höheres Ziel, sondern ein Hinweis, das abklären zu lassen.
        case unclearLoss
    }

    let kind: Kind
    /// Tatsächliche Zunahme in kg pro Woche (Trend aus den Einträgen).
    let actualPerWeek: Double
    let plannedPerWeek: Double
    /// Änderung des Tagesziels in kcal (mit Vorzeichen, auf 50 gerundet).
    let deltaKcal: Double
    let newTarget: Double
    /// Bisheriges Tagesziel (Grundziel ohne Trainingstag-Zuschlag).
    let oldTarget: Double
    /// Zeitraum der Auswertung: erste Wiegung im Fenster bis heute.
    let periodStart: Date
    let periodEnd: Date
    /// Kalendertage im Zeitraum (beide Enden mitgezählt).
    let periodDays: Int
    /// Wiegungen im Zeitraum.
    let weighIns: Int
    /// Brauchbare Tage im Zeitraum: mindestens ein Eintrag und nicht als „nicht alles eingetragen“ markiert (G-A3).
    /// Heißt nur „etwas erfasst“, nicht „vollständig gegessen“.
    let loggedDays: Int
    /// So viele Tage mit Einträgen braucht ein Vorschlag.
    let neededLoggedDays: Int
    /// „Ziel vorausdenken“ (122): so viele kcal sind im Vorschlag schon für den Anstieg des Verbrauchs eingeplant.
    var anticipatedKcal: Double = 0

    /// Gibt es einen Vorschlag zum Übernehmen?
    /// Abnehmen (Prüfer 3.12.2026, Auflage 2): gemessene Abnahme schneller als 1 % des Körpergewichts je Woche über
    /// mindestens zwei Wochen. Der Abgleich schlägt dann nie „weniger“ vor und nennt ärztlichen Rat.
    var fastLoss: Bool = false
    /// Schutzregel (Prüfer 3.12.2026): bei zu schneller Abnahme hebt GainPlate das Ziel um so viel selbst an, ohne Knopf
    /// (`LoseRules.fastLossRaised`). 0, wenn nicht zu schnell oder im Schutzfall.
    var safetyRaiseKcal: Double = 0
    /// Bremse bei jedem Ziel außer Abnehmen (Paket P9, G-A10): Der Plan will nicht zunehmen (Halten, Definieren) und das
    /// Gewicht fällt über mindestens 14 Tage schneller als 0,5 % des Körpergewichts je Woche (unter BMI 18,5 schon bei
    /// einem spürbaren Abwärtstrend). Dann hebt GainPlate das Ziel um `safetyRaiseKcal` selbst an
    /// (`EffectProtection.brakeRaised`), auch bei Sperre, Pause und manuellem Programm, nie im Schutzfall.
    var fallingBrake: Bool = false
    /// GP-0347 (Paket-D-Wortlaut): Der Abgleich hätte gesenkt (Gewicht steigt schneller als geplant), aber das Tagesziel
    /// liegt schon an der Untergrenze aus Paket D (`Z2TargetRange.lowestWeeklyTarget`); das Senken entfiel ganz und das
    /// Ergebnis ist `.keep`. Dann zeigt die App statt „Passt“ einen ruhigen Satz je Ziel (`keepKey`). Nie im Schutzfall
    /// (dort ist das Ergebnis `.protected`).
    var heldAtLimit: Bool = false
    /// Nachprüfung 28.12. (N5): Bei „trifft zu“ (Schwangerschaft, Stillzeit, Diabetes, Erkrankung) senkt der Abgleich nie.
    /// Hier hätte er gesenkt; das Ziel bleibt (`.keep`) und die App nennt den Grund.
    var heldForHealth: Bool = false

    var suggestsChange: Bool { kind == .raise || kind == .lower }

    /// Faustwert: 1 kg Körpergewicht entspricht etwa 7.700 kcal (Hall, Int J Obes 2008: grobe Näherung).
    static let kcalPerKg = 7700.0
    /// Ab dieser Abweichung pro Woche wird etwas vorgeschlagen.
    static let tolerance = 0.1
    static let maxRaise = 250.0
    static let maxLower = 200.0
    static let window = 28
    static let minSpanDays = 10.0
    /// Mindestens jeder zweite Tag im Zeitraum und mindestens 5 Tage müssen im Tagebuch stehen.
    static let minLoggedDays = 5
    /// So viele Wiegungen im Fenster braucht ein Vorschlag (zwei geben nur eine Linie, keinen Trend).
    static let minWeighIns = 3
    /// Ab so viel Abnahme je Woche gilt sie als ungeklärt, wenn der Plan zunehmen oder halten will.
    static let unclearLossPerWeek = 0.3
    static let minLoggedShare = 0.5

    static func neededLoggedDays(periodDays: Int) -> Int {
        max(minLoggedDays, Int((Double(periodDays) * minLoggedShare).rounded(.up)))
    }

    /// Vorschlag aus den Gewichtseinträgen der letzten vier Wochen oder nil, wenn es zu wenige sind.
    /// `mealDates`: Zeitpunkte der Tagebuch-Einträge; bei zu vielen Lücken gibt es keinen Vorschlag (`tooFewLoggedDays`).
    /// `incompleteDays`: Tage (`DayCompleteness.dayKey`), die der Nutzer als „nicht alles eingetragen“ markiert hat;
    /// sie zählen nicht als brauchbar (G-A3). Tage ohne Eintrag zählen ohnehin nie, schon gar nicht als 0 kcal.
    /// `protectionKg`: Gewicht, mit dem der Schutz danach prüft (`TargetPriority.weightKg` aus allen Wiegungen).
    static func evaluate(plan: GainPlan, weights: [(date: Date, kg: Double)], mealDates: [Date],
                         incompleteDays: Set<String> = [], settings: WeeklyCheckSettings = WeeklyCheckSettings(),
                         anticipates: Bool = ExpenditureSettings.load().anticipatesGoal,
                         rangeOn: Bool = Z2TargetRange.isOn(),
                         healthFlag: Bool = LoseHealthCheck.flagged(), protectionKg: Double? = nil,
                         now: Date = .now, calendar: Calendar = .current) -> WeeklyCheck? {
        let start = Calendar.current.date(byAdding: .day, value: -window, to: now) ?? now
        let recent = weights.filter { $0.date >= start && $0.date <= now && $0.kg > 0 }.sorted { $0.date < $1.date }
        guard let first = recent.first, let last = recent.last, recent.count >= 2 else { return nil }
        let span = last.date.timeIntervalSince(first.date) / 86_400
        guard span >= minSpanDays else { return nil }

        // Trend per kleinster Quadrate, damit ein einzelner Ausreißer (Wasser, Uhrzeit) wenig zählt.
        let xs = recent.map { $0.date.timeIntervalSince(first.date) / 86_400 }
        let ys = recent.map(\.kg)
        let mx = xs.reduce(0, +) / Double(xs.count)
        let my = ys.reduce(0, +) / Double(ys.count)
        let sxx = zip(xs, xs).map { ($0 - mx) * ($1 - mx) }.reduce(0, +)
        let sxy = zip(xs, ys).map { ($0 - mx) * ($1 - my) }.reduce(0, +)
        guard sxx > 0 else { return nil }
        let perWeek = (sxy / sxx * 7 * 100).rounded() / 100

        // Beim Halten (G-29) misst der Abgleich gegen 0 kg je Woche: Er hält das Gewicht stabil.
        let planned = plan.checkedPacePerWeek
        let diff = planned - perWeek
        var delta = 0.0
        if abs(diff) >= tolerance {
            delta = diff * kcalPerKg / 7
            delta = min(max(delta, -maxLower), maxRaise)
            delta = (delta / 50).rounded() * 50
        }
        // Bei Essstörung in der Vorgeschichte schlägt die App nie vor, weniger zu essen.
        if delta < 0, plan.edCaution { delta = 0 }
        // Definieren (Punkt 9): der Abstand ist fest gedeckelt; der Abgleich schlägt dort nie „weniger“ vor (kein Druck).
        if delta < 0, plan.isDefining { delta = 0 }
        // Nachprüfung 28.12. (N5): Schwangerschaft, Stillzeit, Diabetes oder Erkrankung: nie weniger, bei keinem Ziel.
        var heldForHealth = false
        if healthFlag && (delta < 0) {
            delta = 0
            heldForHealth = true
        }
        // Abnehmen zu schnell (Auflage 2): nie weniger, sondern mindestens so viel mehr, dass das Tempo zum Plan passt.
        // Paket P9 (G-A9): dieselbe Bremse für jedes Ziel nach Wirkung (Plan will nicht zunehmen, Gewicht fällt);
        // beim Abnehmen ab 1 %, sonst ab 0,5 % des Körpergewichts je Woche (`EffectProtection.brakes`).
        let braking: Bool = EffectProtection.brakes(plan: plan, perWeek: perWeek, spanDays: span, currentKg: last.kg)
        let fastLoss: Bool = plan.isLosing && braking
        let fallingBrake: Bool = !plan.isLosing && braking
        if braking { delta = max(delta, 50) }
        // „Ziel vorausdenken“ (122, Schalter, ab Werk aus): ein Vorschlag zum Erhöhen plant den Anstieg des Verbrauchs
        // durch das geplante Zunehmen der nächsten vier Wochen schon mit ein. Nie beim Halten oder Definieren.
        var anticipated = 0.0
        if anticipates, delta > 0 {
            anticipated = GoalAnticipation.kcal(plan: plan)
            delta += anticipated
        }

        // Untergrenze (Stufe wählbar, nie „keine“): nie unter Grundumsatz × Faktor beim aktuellen Gewicht.
        let floor = KcalFloor.kcal(plan: plan, currentKg: last.kg)
        var target = max(plan.kcalTarget + delta, floor)
        // GP-0343 (Paket D, auch ohne Sollbereich): Zunehmen nie unter den Bedarf, Halten höchstens 200 kcal darunter.
        // GP-0343 (H2): Gewicht wie überall beim Bereich: das neuere von letzter Wiegung und Rechen-Gewicht.
        let latest: (kg: Double, date: Date) = (kg: last.kg, date: last.date)
        let rangeKg: Double = Z2TargetRange.effectiveKg(plan: plan, latest: latest)
        let proposed: Double = target
        target = Z2TargetRange.weeklyLimited(target, plan: plan, currentKg: rangeKg)
        // N14: Übernommen ist der Vorschlag ein eigenes Ziel. Er liegt darum nie unter der Grenze, auf die der Schutz anhebt.
        let safeKg: Double = protectionKg ?? TargetPriority.weightKg(plan: plan, weights: weights)
        let lowestOffer: Double? = TargetPriority.lowestOffer(plan, currentKg: safeKg)
        if let lowestOffer, target < plan.kcalTarget { target = max(target, min(plan.kcalTarget, lowestOffer)) }
        let loweringHeld: Bool = Z2TargetRange.weeklyHeldAtLimit(proposed: proposed, limited: target, oldTarget: plan.kcalTarget)
        // GP-0312: mit Sollbereich bleibt der Vorschlag im Bereich (die Bremse darf darüber).
        if rangeOn, let range = Z2TargetRange.current(plan: plan, latestKg: rangeKg, protection: false) {
            target = Z2TargetRange.clampedTarget(target, in: range, braking: braking)
        }
        // N5: auch eine Grenze des Sollbereichs darf das Ziel hier nicht nach unten ziehen.
        if healthFlag && (target < plan.kcalTarget) {
            target = plan.kcalTarget
            heldForHealth = true
        }
        delta = target - plan.kcalTarget
        let brakeDelta: Double = delta
        if let lowestOffer, delta > 0 {
            target = max(target, lowestOffer)
            delta = target - plan.kcalTarget
        }
        let safetyRaise: Double = braking && Protection.allowsGoalSuggestion(plan: plan) ? max(brakeDelta - anticipated, 0) : 0
        var kind: Kind = delta > 0 ? .raise : delta < 0 ? .lower : .keep

        // Tagebuch im selben Zeitraum: Ohne genug eingetragene Tage weiß die App nicht, was gegessen wurde.
        let startDay = calendar.startOfDay(for: first.date)
        let endDay = calendar.startOfDay(for: now)
        let periodDays = (calendar.dateComponents([.day], from: startDay, to: endDay).day ?? 0) + 1
        let loggedDays = Self.loggedDays(mealDates, from: startDay, to: now, excluding: incompleteDays, calendar: calendar)
        let needed = neededLoggedDays(periodDays: periodDays)
        // Schutz geht vor: in einem Schutzfall nie ein neues Ziel, egal was Waage und Tagebuch sagen.
        if !Protection.allowsGoalSuggestion(plan: plan) {
            kind = .protected
            delta = 0
        } else if plan.style == .manual {
            // Manuelles Programm: Die Ziele legt allein der Nutzer fest, der Abgleich zeigt nur die Fakten.
            kind = .manualProgram
            delta = 0
        } else if plan.isGoalLocked {
            // Ziel gesperrt (G-29): Tatsachen ja, Änderung nie.
            kind = .locked
            delta = 0
        } else if DefineRules.isOver(plan, now: now) {
            // Definieren ist um: kein neues Ziel, nur der klare Weg zurück zum Aufbau.
            kind = .defineEnded
            delta = 0
        } else if settings.isPaused(now: now, calendar: calendar) {
            kind = .paused
            delta = 0
        } else if !settings.adjustsTarget {
            kind = .adjustmentOff
            delta = 0
        } else if kind == .raise && planned >= 0 && perWeek <= -unclearLossPerWeek && !fallingBrake {
            // Ungeklärter Gewichtsverlust: nicht einfach mehr Kalorien, sondern ein Hinweis (vor den anderen Gründen,
            // weil er auch bei Lücken im Tagebuch gilt).
            kind = .unclearLoss
            delta = 0
        } else if recent.count < minWeighIns {
            kind = .tooFewWeighIns
            delta = 0
        } else if loggedDays < needed {
            kind = .tooFewLoggedDays
            delta = 0
        }
        let shownAnticipation: Double = kind == .raise ? min(anticipated, max(delta, 0)) : 0
        return WeeklyCheck(kind: kind, actualPerWeek: perWeek, plannedPerWeek: planned, deltaKcal: delta,
                           newTarget: plan.kcalTarget + delta, oldTarget: plan.kcalTarget,
                           periodStart: first.date, periodEnd: now, periodDays: periodDays,
                           weighIns: recent.count, loggedDays: loggedDays, neededLoggedDays: needed,
                           anticipatedKcal: shownAnticipation, fastLoss: fastLoss, safetyRaiseKcal: safetyRaise,
                           fallingBrake: fallingBrake, heldAtLimit: loweringHeld && kind == .keep,
                           heldForHealth: heldForHealth && kind == .keep)
    }

    /// GP-0347 (Paket-D-Wortlaut): Satz für das Ergebnis `.keep`. An der Grenze aus Paket D statt „Passt“ je Ziel ein
    /// eigener Satz ohne Wertung (Zunehmen: nie unter den Tagesbedarf; Halten und Körperumbau: höchstens 200 kcal darunter).
    func keepKey(goal: Z2TargetRange.Goal) -> String {
        if kind == .keep && heldForHealth { return "gp409.weekly.healthHeld" }
        guard kind == .keep, heldAtLimit else { return "weekly.keep" }
        switch goal {
        case .gain: return "gp344.weekly.heldGain"
        case .hold: return "gp344.weekly.heldHold"
        case .lose: return "weekly.keep"
        }
    }

    /// Kalendertage mit mindestens einem Eintrag zwischen `start` und `end`, ohne die Tage in `excluding`
    /// (Schlüssel wie `DayCompleteness.dayKey`).
    static func loggedDays(_ mealDates: [Date], from start: Date, to end: Date, excluding: Set<String> = [],
                           calendar: Calendar = .current) -> Int {
        let days = Set(mealDates.filter { $0 >= start && $0 <= end }.map { calendar.startOfDay(for: $0) })
        guard !excluding.isEmpty else { return days.count }
        return days.filter { !excluding.contains(DayCompleteness.dayKey($0, calendar: calendar)) }.count
    }

    /// Plan mit neuem Ziel; Eiweiß und Fett bleiben, die Änderung geht in die Kohlenhydrate.
    /// Kooperativ ändert sich nur das kcal-Grundziel (Eiweiß je kg und Verhältnis bleiben beim Nutzer),
    /// manuell und im Schutzfall nie etwas.
    func applied(to plan: GainPlan) -> GainPlan {
        guard suggestsChange, plan.style != .manual, !plan.isGoalLocked,
              Protection.allowsGoalSuggestion(plan: plan) else { return plan }
        var p = plan
        p.kcalTarget = newTarget
        let protein: Double = p.proteinTarget
        let fat: Double = p.fatTarget
        let carbs: Double = ((newTarget - protein * 4 - fat * 9) / 4).rounded()
        p.carbsTarget = max(carbs, 0)
        // Ausdrücklich übernommen: Eine spätere Rechnung aus den Angaben ersetzt diesen Wert nicht still.
        return OwnTargets.marking([.kcal], in: p)
    }

    /// Wann zuletzt übernommen oder weggeklickt; danach eine Woche Ruhe.
    static let storageKey = "gain.weeklyCheck.last"

    static func isDue(lastHandled: Double, now: Date = .now) -> Bool {
        lastHandled <= 0 || now.timeIntervalSince1970 - lastHandled >= 7 * 86_400
    }
}

/// Waage und Essen getrennt (G-12): was die Waage in den letzten vier Wochen zeigt und an wie vielen Tagen
/// Mahlzeiten erfasst sind. Wird immer gezeigt, sobald es Wiegungen gibt, auch ohne Vorschlag und in Schutzfällen.
/// Über das Essen sagt es nur, was erfasst ist; die übrigen Tage sind unbekannt, nicht „gegessen“ und nicht „gefastet“.
struct WeeklyFacts: Equatable {
    /// Wiegungen im Fenster.
    let weighIns: Int
    let firstKg: Double
    let lastKg: Double
    /// Kalendertage zwischen erster und letzter Wiegung.
    let spanDays: Int
    /// Zeitraum für das Essen: Tag der ersten Wiegung bis heute (wie im Wochen-Abgleich), beide Enden mitgezählt.
    let periodDays: Int
    /// Tage mit mindestens einem Eintrag. Ein Eintrag macht einen Tag nicht vollständig.
    let loggedDays: Int
    /// Davon vom Nutzer als „nicht alles eingetragen“ markiert (G-A3); zählen im Abgleich nicht.
    var markedIncomplete: Int = 0

    /// Veränderung laut Waage (letzte minus erste Wiegung, auf 0,1 kg); nil ohne zwei Tage mit Wiegung.
    var changeKg: Double? { spanDays >= 1 ? ((lastKg - firstKg) * 10).rounded() / 10 : nil }
    var unknownDays: Int { max(periodDays - loggedDays, 0) }

    /// nil ohne Wiegung im Fenster.
    static func make(weights: [(date: Date, kg: Double)], mealDates: [Date], incompleteDays: Set<String> = [],
                     now: Date = .now, calendar: Calendar = .current) -> WeeklyFacts? {
        let start = calendar.date(byAdding: .day, value: -WeeklyCheck.window, to: now) ?? now
        let recent = weights.filter { $0.date >= start && $0.date <= now && $0.kg > 0 }.sorted { $0.date < $1.date }
        guard let first = recent.first, let last = recent.last else { return nil }
        let firstDay = calendar.startOfDay(for: first.date)
        let span = calendar.dateComponents([.day], from: firstDay, to: calendar.startOfDay(for: last.date)).day ?? 0
        let period = (calendar.dateComponents([.day], from: firstDay, to: calendar.startOfDay(for: now)).day ?? 0) + 1
        let logged = WeeklyCheck.loggedDays(mealDates, from: firstDay, to: now, calendar: calendar)
        let usable = WeeklyCheck.loggedDays(mealDates, from: firstDay, to: now, excluding: incompleteDays, calendar: calendar)
        return WeeklyFacts(weighIns: recent.count, firstKg: first.kg, lastKg: last.kg, spanDays: max(span, 0),
                           periodDays: max(period, 1), loggedDays: logged, markedIncomplete: logged - usable)
    }
}

/// Gewichts-Trend statt Tageszahl (Vorlage MacroFactor): exponentielle Glättung, Abstand in Tagen berücksichtigt.
/// Wasser und Uhrzeit lassen einzelne Wiegungen um 1 kg springen; der Trend bleibt ruhig.
enum WeightTrend {
    /// Halbwertszeit der Glättung in Tagen.
    static let halfLifeDays = 5.0

    static func smooth(_ entries: [(date: Date, kg: Double)]) -> [(date: Date, kg: Double)] {
        let sorted = entries.filter { $0.kg > 0 }.sorted { $0.date < $1.date }
        guard var last = sorted.first else { return [] }
        var value = last.kg
        var out: [(date: Date, kg: Double)] = [(date: last.date, kg: value)]
        for entry in sorted.dropFirst() {
            let days = max(entry.date.timeIntervalSince(last.date) / 86_400, 0)
            let keep = pow(0.5, days / halfLifeDays)
            value = keep * value + (1 - keep) * entry.kg
            out.append((date: entry.date, kg: (value * 10).rounded() / 10))
            last = entry
        }
        return out
    }
}
