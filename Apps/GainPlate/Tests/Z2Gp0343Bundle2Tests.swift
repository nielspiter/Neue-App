import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0343 (Bündel 2 der Ablauf-Runde 10.12.2026): Wochen-Abgleich nie unter den Bedarf (Paket D, auch ohne Sollbereich).
final class Z2Gp0343Bundle2Tests: XCTestCase {
    private var year: Int { Calendar.current.component(.year, from: .now) }

    private func gainPlan() -> GainPlan {
        GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "gain", "sex": "male", "birthYear": String(year - 25), "height": "182",
            "weight": "66", "target": "74", "edHistory": "no"
        ]), now: Date(timeIntervalSince1970: 0), rangeSurplus: false)
    }

    /// Wiegungen über 21 Tage mit `perWeek` kg je Woche ab 66 kg, jeder Tag im Tagebuch.
    private func check(_ plan: GainPlan, perWeek: Double, rangeOn: Bool, now: Date = .now) -> WeeklyCheck? {
        let weights: [(date: Date, kg: Double)] = stride(from: 21, through: 0, by: -7).map { d in
            (date: now.addingTimeInterval(Double(-d) * 86_400), kg: 66 + perWeek * Double(21 - d) / 7)
        }
        let meals: [Date] = (0...21).compactMap { Calendar.current.date(byAdding: .day, value: -$0, to: now) }
        return WeeklyCheck.evaluate(plan: plan, weights: weights, mealDates: meals, anticipates: false,
                                    rangeOn: rangeOn, now: now)
    }

    // MARK: Paket D: Untergrenze des Wochen-Abgleichs

    func testLowestWeeklyTargetPerGoal() {
        let plan = gainPlan()
        let need = GoalModes.maintenanceKcal(plan: plan, currentKg: 69, expenditureMid: nil)
        XCTAssertEqual(Z2TargetRange.lowestWeeklyTarget(plan: plan, currentKg: 69), need, "Zunehmen: nie unter den Bedarf")
        let held = GoalModes.startMaintaining(plan, maintenanceKcal: need)
        XCTAssertTrue(held.isMaintaining)
        XCTAssertEqual(Z2TargetRange.lowestWeeklyTarget(plan: held, currentKg: 69), need - 200, "Halten: höchstens 200 darunter")
        var losing = plan
        losing.currentPhase = .lose
        XCTAssertNil(Z2TargetRange.lowestWeeklyTarget(plan: losing, currentKg: 69), "Abnehmen: eigene Regeln")
        var defining = plan
        defining.currentPhase = .define
        XCTAssertNil(Z2TargetRange.lowestWeeklyTarget(plan: defining, currentKg: 69), "Definieren: eigene Regeln")
    }

    func testGainNeverLoweredBelowNeedOldAndNewSurface() throws {
        var plan = gainPlan()
        // Gewicht steigt 1 kg je Woche: der Abgleich will 200 kcal weniger. Letzte Wiegung 69 kg.
        let need = GoalModes.maintenanceKcal(plan: plan, currentKg: 69, expenditureMid: nil)
        plan.kcalTarget = need + 100
        let off = try XCTUnwrap(check(plan, perWeek: 1.0, rangeOn: false))
        XCTAssertEqual(off.kind, .lower)
        XCTAssertEqual(off.newTarget, need, "alte Oberfläche: nur bis zum Bedarf")
        XCTAssertEqual(off.deltaKcal, -100)
        let on = try XCTUnwrap(check(plan, perWeek: 1.0, rangeOn: true))
        XCTAssertGreaterThanOrEqual(on.newTarget, need, "neue Oberfläche mit Sollbereich: ebenso nie darunter")
        // Weit über dem Bedarf: der volle Schritt bleibt.
        plan.kcalTarget = need + 600
        let far = try XCTUnwrap(check(plan, perWeek: 1.0, rangeOn: false))
        XCTAssertEqual(far.deltaKcal, -WeeklyCheck.maxLower)
        // Schon unter dem Bedarf: nicht weiter senken, aber auch nicht von selbst anheben.
        plan.kcalTarget = need - 100
        let below = try XCTUnwrap(check(plan, perWeek: 1.0, rangeOn: false))
        XCTAssertEqual(below.kind, .keep)
        XCTAssertEqual(below.newTarget, plan.kcalTarget)
    }

    func testHoldNeverLoweredMoreThan200BelowNeed() throws {
        let need = GoalModes.maintenanceKcal(plan: gainPlan(), currentKg: 69, expenditureMid: nil)
        var held = GoalModes.startMaintaining(gainPlan(), maintenanceKcal: need)
        held.kcalTarget = need - 100
        for rangeOn in [false, true] {
            let c = try XCTUnwrap(check(held, perWeek: 1.0, rangeOn: rangeOn))
            XCTAssertGreaterThanOrEqual(c.newTarget, need - 200, "rangeOn \(rangeOn)")
        }
        let off = try XCTUnwrap(check(held, perWeek: 1.0, rangeOn: false))
        XCTAssertEqual(off.kind, .lower)
        XCTAssertEqual(off.newTarget, need - 200)
    }

    func testRaiseUnchangedByLimit() throws {
        let plan = gainPlan()
        let raise = try XCTUnwrap(check(plan, perWeek: 0, rangeOn: false))
        XCTAssertEqual(raise.kind, .raise)
        XCTAssertEqual(Z2TargetRange.weeklyLimited(plan.kcalTarget + 250, plan: plan, currentKg: 66), plan.kcalTarget + 250)
    }

    // MARK: H2: eine Gewichtsquelle für den Bereich

    private func suite() -> UserDefaults {
        let name = "gp343-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: name)!
        d.removePersistentDomain(forName: name)
        return d
    }

    private var root: URL { URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent() }

    private func source(_ path: String) throws -> String {
        try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }

    func testEffectiveKgTakesNewerOfWeighingAndCalculation() {
        let earlier = Date(timeIntervalSince1970: 1_000_000)
        let later = earlier.addingTimeInterval(86_400)
        XCTAssertEqual(Z2TargetRange.effectiveKg(latest: (kg: 70, date: earlier), reference: (kg: 72, date: later),
                                                 startKg: 65), 72, "Neu-Berechnung ist neuer")
        XCTAssertEqual(Z2TargetRange.effectiveKg(latest: (kg: 70, date: later), reference: (kg: 72, date: earlier),
                                                 startKg: 65), 70, "Wiegung ist neuer")
        XCTAssertEqual(Z2TargetRange.effectiveKg(latest: nil, reference: (kg: 72, date: earlier), startKg: 65), 72)
        XCTAssertEqual(Z2TargetRange.effectiveKg(latest: (kg: 70, date: earlier), reference: nil, startKg: 65), 70)
        XCTAssertEqual(Z2TargetRange.effectiveKg(latest: nil, reference: nil, startKg: 65), 65, "sonst Startgewicht")
    }

    func testCurrentRangeUsesCalculationWeight() throws {
        let d = suite()
        let plan = gainPlan()
        let now = Date()
        XCTAssertNil(Z2TargetRange.reference(defaults: d), "ohne Neu-Berechnung kein Rechen-Gewicht")
        d.set(80.0, forKey: Z2TargetRange.referenceKgKey)
        XCTAssertNil(Z2TargetRange.reference(defaults: d), "ältere Fassung ohne Datum zählt nicht als Quelle")
        d.set(now.timeIntervalSince1970, forKey: Z2TargetRange.referenceDateKey)
        let old = (kg: 66.0, date: now.addingTimeInterval(-86_400))
        let viaReference = try XCTUnwrap(Z2TargetRange.current(plan: plan, latest: old, protection: false, defaults: d))
        let expected = try XCTUnwrap(Z2TargetRange.current(plan: plan, latestKg: 80, protection: false, defaults: d))
        XCTAssertEqual(viaReference, expected, "Bereich wie im Ergebnis von „Ziel neu berechnen“")
        let newer = (kg: 67.0, date: now.addingTimeInterval(3_600))
        let viaWeighing = try XCTUnwrap(Z2TargetRange.current(plan: plan, latest: newer, protection: false, defaults: d))
        XCTAssertEqual(viaWeighing, try XCTUnwrap(Z2TargetRange.current(plan: plan, latestKg: 67, protection: false, defaults: d)),
                       "eine spätere Wiegung gilt wieder")
    }

    func testReminderOnlyCountsWeighingsAfterRecalculation() {
        let at = Date(timeIntervalSince1970: 2_000_000)
        let reference = (kg: 70.0, date: at)
        XCTAssertFalse(Z2TargetRange.countsForReminder(latest: (kg: 75, date: at.addingTimeInterval(-60)), reference: reference))
        XCTAssertFalse(Z2TargetRange.countsForReminder(latest: (kg: 75, date: at), reference: reference))
        XCTAssertTrue(Z2TargetRange.countsForReminder(latest: (kg: 75, date: at.addingTimeInterval(60)), reference: reference))
        XCTAssertTrue(Z2TargetRange.countsForReminder(latest: (kg: 75, date: at), reference: nil))
        XCTAssertFalse(Z2TargetRange.reminderDue(plan: gainPlan(), latest: (kg: 90, date: .now), defaults: suite()),
                       "Schalter ab Werk aus")
    }

    func testRecalculationStoresDateButNoWeighing() throws {
        let text = try source("Sources/Z2Recalculate.swift")
        XCTAssertTrue(text.contains("Z2TargetRange.referenceKgKey"))
        XCTAssertTrue(text.contains("Z2TargetRange.referenceDateKey"))
        XCTAssertFalse(text.contains("WeightEntry("), "Gewicht ist keine Wiegung")
        XCTAssertTrue(text.contains("Z2TargetRange.clearBrake("), "neu berechnet ist keine Bremse")
    }

    func testAllRangeCallersUseOneWeightSource() throws {
        for path in ["Sources/Views/NewTodayView.swift", "Sources/Views/Z2ProfilePlanCard.swift",
                     "Sources/Views/Z2MealsTabView.swift", "Sources/Views/NewProgressView.swift",
                     "Sources/Views/Z2RecalculateView.swift", "Sources/Views/Z2GoalRangeView.swift",
                     "Sources/WeeklyDigest.swift"] {
            let text = try source(path)
            XCTAssertFalse(text.contains("latestKg: weights.first?.kg, protection"), path)
            XCTAssertFalse(text.contains("latestKg: weights.last?.kg, protection"), path)
            XCTAssertFalse(text.contains("needsRecalculation(latestKg: weights"), path)
        }
        XCTAssertTrue(try source("Sources/WeeklyCheck.swift").contains("Z2TargetRange.effectiveKg(plan: plan, latest: latest)"))
    }

    // MARK: H3: Tempo und Tagesziel bleiben im Bereich

    private func rangeAround(_ plan: GainPlan) -> Z2TargetRange.Range {
        Z2TargetRange.Range(goal: .gain, need: plan.kcalTarget - 200, low: plan.kcalTarget - 100,
                            high: plan.kcalTarget + 100, raisedByFloor: false)
    }

    func testPaceSliderOnlyOffersPacesInsideRange() {
        let plan = gainPlan()
        let range = rangeAround(plan)
        let limits = Z2TargetRange.paceRange(plan: plan, within: range)
        let base = GoalLimits.paceRange(plan: plan)
        XCTAssertLessThan(limits.upperBound, base.upperBound, "schnellstes Tempo läge über dem Bereich")
        XCTAssertGreaterThanOrEqual(limits.lowerBound, base.lowerBound)
        XCTAssertTrue(limits.contains(plan.weeklyGainKg), "das jetzige Tempo bleibt wählbar")
        var pace = limits.lowerBound
        while pace <= limits.upperBound + 0.0001 {
            let preview = GoalChange.preview(plan: plan, targetWeight: plan.targetWeight, pace: pace,
                                             currentKg: plan.startWeight, targetRange: range)
            XCTAssertGreaterThanOrEqual(preview.kcalTarget, range.low, "\(pace)")
            XCTAssertLessThanOrEqual(preview.kcalTarget, range.high, "\(pace)")
            pace += GoalLimits.paceStep
        }
        // Zu schnell gewünscht: Tempo und kcal bleiben zusammen im Bereich.
        let fast = GoalChange.preview(plan: plan, targetWeight: plan.targetWeight, pace: base.upperBound,
                                      currentKg: plan.startWeight, targetRange: range)
        XCTAssertLessThanOrEqual(fast.kcalTarget, range.high)
        XCTAssertLessThanOrEqual(fast.pace, limits.upperBound + 0.0001)
        // Ohne Bereich wie bisher.
        XCTAssertEqual(Z2TargetRange.paceRange(plan: plan, within: nil), base)
        XCTAssertEqual(Z2StartPace.range(plan: plan), base)
    }

    func testStartPaceApplyStaysInRange() {
        let plan = gainPlan()
        let range = rangeAround(plan)
        let applied = Z2StartPace.apply(plan: plan, pace: 5, targetRange: range)
        XCTAssertLessThanOrEqual(applied.kcalTarget, range.high)
        XCTAssertGreaterThanOrEqual(applied.kcalTarget, range.low)
        XCTAssertTrue(Z2StartPace.range(plan: plan, targetRange: range).contains(applied.weeklyGainKg))
        XCTAssertTrue(Z2TargetRange.sliderMovable(Z2StartPace.range(plan: plan, targetRange: range)))
    }

    func testNoPaceInsideKeepsPlan() {
        let plan = gainPlan()
        // Bereich weit unter dem Ziel: kein Tempo passt, das jetzige bleibt, kcal ändern sich nicht.
        let far = Z2TargetRange.Range(goal: .gain, need: 1_500, low: 1_500, high: 1_600, raisedByFloor: false)
        let limits = Z2TargetRange.paceRange(plan: plan, within: far)
        XCTAssertEqual(limits.lowerBound, limits.upperBound)
        XCTAssertFalse(Z2TargetRange.sliderMovable(limits))
        XCTAssertEqual(Z2TargetRange.sliderRange(limits, plan: plan), GoalLimits.paceRange(plan: plan), "nie ohne Spannweite")
        let preview = GoalChange.preview(plan: plan, targetWeight: plan.targetWeight, pace: 0.6, currentKg: plan.startWeight,
                                         targetRange: far)
        XCTAssertEqual(preview.deltaKcal, 0)
    }

    func testSyncSetsMatchingPaceAndNotice() throws {
        var plan = gainPlan()
        plan.kcalTarget = 2_450
        let range = Z2TargetRange.Range(goal: .gain, need: 2_000, low: 2_100, high: 2_300, raisedByFloor: false)
        let next = try XCTUnwrap(Z2TargetRange.synced(plan: plan, range: range, protection: false))
        XCTAssertEqual(next.kcalTarget, 2_200)
        XCTAssertLessThan(next.weeklyGainKg, plan.weeklyGainKg, "weniger kcal, langsameres Tempo")
        let implied = GoalChange.kcalDelta(fromPace: plan.weeklyGainKg, toPace: next.weeklyGainKg)
        XCTAssertEqual(implied, next.kcalTarget - plan.kcalTarget, accuracy: 60, "Tempo passt zum neuen Tagesziel")
        XCTAssertTrue(GoalLimits.paceRange(plan: plan).contains(next.weeklyGainKg))
        let today = try source("Sources/Views/NewTodayView.swift")
        XCTAssertTrue(today.contains("rangeSyncNote = true"), "Angleichung nie still")
        XCTAssertTrue(today.contains("Z2RangeSyncNoteCard"))
        for key in ["gp343.sync.title", "gp343.sync.text", "gp343.sync.ok", "gp343.range.targetAbove"] {
            XCTAssertNotEqual(T(key), key, key)
        }
    }

    // MARK: H4: „zum Schutz“ nur nach echter Bremse

    func testBrakeFlagFollowsTarget() {
        let d = suite()
        var plan = gainPlan()
        plan.kcalTarget = 2_800
        XCTAssertFalse(Z2TargetRange.brakeRaised(plan: plan, defaults: d))
        Z2TargetRange.noteWeeklyResult(braking: true, newTarget: 2_800, defaults: d)
        XCTAssertTrue(Z2TargetRange.brakeRaised(plan: plan, defaults: d))
        var changed = plan
        changed.kcalTarget = 2_900
        XCTAssertFalse(Z2TargetRange.brakeRaised(plan: changed, defaults: d), "anders geändert: kein Schutz-Satz")
        Z2TargetRange.noteWeeklyResult(braking: false, newTarget: 2_800, defaults: d)
        XCTAssertFalse(Z2TargetRange.brakeRaised(plan: plan, defaults: d), "Abgleich ohne Bremse löscht den Merker")
        Z2TargetRange.noteBrake(target: 2_800, defaults: d)
        Z2TargetRange.clearBrake(defaults: d)
        XCTAssertFalse(Z2TargetRange.brakeRaised(plan: plan, defaults: d))
        XCTAssertFalse(Z2TargetRange.brakeRaised(plan: nil, defaults: d))
    }

    func testBrakeWiring() throws {
        XCTAssertTrue(try source("Sources/Views/ProgressAreas.swift").contains("Z2TargetRange.noteWeeklyResult("))
        XCTAssertTrue(try source("Sources/Views/P9ProtectionViews.swift").contains("Z2TargetRange.noteBrake("))
        let card = try source("Sources/Views/Z2RangeViews.swift")
        XCTAssertTrue(card.contains("braked: targetBraked"))
        XCTAssertTrue(card.contains("T(\"gp343.range.targetAbove\")"))
        XCTAssertTrue(try source("Sources/Views/NewTodayView.swift").contains("targetBraked: Z2TargetRange.brakeRaised(plan: planStore.plan)"))
    }

    // MARK: H5: eine Zählung

    func testRatedWeekMatchesMonthCalendarAndDigest() throws {
        let cal = Calendar.current
        let today = cal.startOfDay(for: .now)
        let current = Z2TargetRange.Range(goal: .gain, need: 1_900, low: 2_000, high: 2_400, raisedByFloor: false)
        let oldRange = Z2TargetRange.Range(goal: .gain, need: 1_700, low: 1_800, high: 2_100, raisedByFloor: false)
        let changed = try XCTUnwrap(cal.date(byAdding: .day, value: -2, to: today))
        let history = [Z2RangeHistory.Entry(since: .distantPast, goal: "gain", need: oldRange.need, low: oldRange.low,
                                            high: oldRange.high),
                       Z2RangeHistory.Entry(since: changed, goal: "gain", need: current.need, low: current.low,
                                            high: current.high)]
        // Tage −6 … 0: −6 und −5 mit dem alten Bereich (1.900 dort im Bereich, im neuen darunter), −3 unvollständig,
        // −1 über dem neuen Bereich, heute läuft.
        let eaten: [Int: Double] = [-6: 2_000, -5: 1_900, -3: 2_200, -1: 2_500, 0: 600]
        let week: [NewProgressSummary.DayBar] = try (-6...0).map { (offset: Int) throws -> NewProgressSummary.DayBar in
            let date = try XCTUnwrap(cal.date(byAdding: .day, value: offset, to: today))
            return NewProgressSummary.DayBar(date: date, eaten: eaten[offset] ?? 0, target: 2_200,
                                             hasEntries: eaten[offset] != nil, isToday: offset == 0)
        }
        let incompleteDay = try XCTUnwrap(cal.date(byAdding: .day, value: -3, to: today))
        let incomplete: Set<String> = [DayCompleteness.dayKey(incompleteDay, calendar: cal)]
        let rated = Z2ProgressBoard.ratedWeek(week, range: current, history: history, incomplete: incomplete,
                                              neutralToday: true, today: today, calendar: cal)
        XCTAssertEqual(rated.ratedCount, 3, "ohne laufenden Tag und ohne unvollständigen Tag")
        XCTAssertEqual(rated.inside, 2, "−6 und −5 (mit dem damaligen Bereich) im Bereich, −1 darüber")
        let average: Double = try XCTUnwrap(rated.average)
        XCTAssertEqual(average, 6_400.0 / 3.0, accuracy: 0.01, "Schnitt ohne den angefangenen Tag")
        XCTAssertNil(rated.days.last?.position, "heute neutral")
        // Mit laufendem Tag (Schalter aus) zählt heute mit.
        XCTAssertEqual(Z2ProgressBoard.ratedWeek(week, range: current, history: history, incomplete: incomplete,
                                                 neutralToday: false, today: today, calendar: cal).ratedCount, 4)

        // Kalender: dieselbe Wertung je Tag (nur Tage im selben Monat).
        let byDay: [Date: Double] = Dictionary(uniqueKeysWithValues: week.filter(\.hasEntries).map { ($0.date, $0.eaten) })
        let month = Z2ProgressBoard.monthDays(month: today, eatenByDay: byDay, range: current, today: today,
                                              neutralToday: true, history: history, incomplete: incomplete, calendar: cal)
        for day in rated.days where cal.isDate(day.date, equalTo: today, toGranularity: .month) {
            let cell = try XCTUnwrap(month.first { cal.isDate($0.date, inSameDayAs: day.date) })
            XCTAssertEqual(cell.position, day.position, "\(day.date)")
        }

        // Wochenbericht: alte Tage ebenfalls mit dem damaligen Bereich.
        let noon: Date = try XCTUnwrap(cal.date(byAdding: .hour, value: 12, to: week[1].date))
        let meal = Meal(date: noon, name: "Essen", kcal: 1_900, protein: 80)
        let from = week[0].date
        let to = today
        let withHistory = WeeklyDigest.summary(meals: [meal], weights: [], plan: nil, from: from, to: to, range: current,
                                               history: history, calendar: cal)
        XCTAssertEqual(withHistory.daysInRange, 1)
        let without = WeeklyDigest.summary(meals: [meal], weights: [], plan: nil, from: from, to: to, range: current,
                                           calendar: cal)
        XCTAssertEqual(without.daysInRange, 0)
    }

    func testProgressUsesRatedWeek() throws {
        let progress = try source("Sources/Views/NewProgressView.swift")
        XCTAssertFalse(progress.contains("Z2ProgressBoard.daysInRange("), "keine zweite Zählung")
        XCTAssertTrue(progress.contains("Z2ProgressBoard.ratedWeek("))
        XCTAssertTrue(progress.contains("averageIntake: weekAverage(data)"))
        XCTAssertTrue(progress.contains("rated: ratedWeek(data, range: range)"))
        XCTAssertTrue(progress.contains("incomplete: DayCompleteness.incompleteDays(DayCompleteness.load())), month: .now)"))
    }

    // MARK: Prüfbefunde 10.12.

    func testCurrentPaceStaysSelectableAboveTheRange() {
        let plan = gainPlan()
        // Tagesziel nach einer Schutz-Bremse über dem Bereich: das jetzige Tempo bleibt wählbar, nichts wird still gesenkt.
        let below = Z2TargetRange.Range(goal: .gain, need: 2_600, low: 2_700, high: plan.kcalTarget - 200, raisedByFloor: false)
        let limits = Z2TargetRange.paceRange(plan: plan, within: below)
        XCTAssertTrue(limits.contains(GoalLimits.clamp(plan.weeklyGainKg, to: GoalLimits.paceRange(plan: plan))))
    }

    func testOldReferenceDoesNotCountForANewPlan() {
        let suite = "gp343b-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        d.removePersistentDomain(forName: suite)
        var plan = gainPlan()
        plan.startDate = Date(timeIntervalSince1970: 2_000_000_000)
        d.set(80.0, forKey: Z2TargetRange.referenceKgKey)
        d.set(1_900_000_000.0, forKey: Z2TargetRange.referenceDateKey)
        XCTAssertNil(Z2TargetRange.reference(for: plan, defaults: d), "Rechen-Gewicht vor dem neuen Plan zählt nicht")
        XCTAssertEqual(Z2TargetRange.effectiveKg(plan: plan, latest: nil, defaults: d), plan.startWeight)
        d.set(2_100_000_000.0, forKey: Z2TargetRange.referenceDateKey)
        XCTAssertEqual(Z2TargetRange.effectiveKg(plan: plan, latest: nil, defaults: d), 80)
    }
}
