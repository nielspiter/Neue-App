import XCTest
import PhotoCore
@testable import GainPlate

/// Paket P9 „Schutz für alle Ziele“ (Messlatte Nr. 42): G-A9 Schutz nach Wirkung, G-A10 Bremse auch beim Halten,
/// G-A11 fehlende Einträge sind nie null, G-A12 Zielgewicht bei jeder Änderung prüfen, G-A13 Maße im Schutzfall.
final class P9ProtectionTests: XCTestCase {
    private func answers(_ goal: String, weight: Double = 90, target: Double? = nil, height: Double = 180,
                         ed: String = "no") -> OnboardingAnswers {
        let year = Calendar.current.component(.year, from: .now) - 30
        var values: [String: String] = [
            "goal": goal, "sex": "male", "birthYear": String(year), "height": String(height),
            "weight": String(weight), "edHistory": ed
        ]
        if let target { values["target"] = String(target) }
        return OnboardingAnswers(values: values)
    }

    /// Wiegungen alle drei Tage über drei Wochen mit festem Tempo (kg je Woche).
    private func series(from start: Double, perWeek: Double, now: Date) -> [(date: Date, kg: Double)] {
        stride(from: 21, through: 0, by: -3).map { d -> (date: Date, kg: Double) in
            (date: now.addingTimeInterval(Double(-d) * 86_400), kg: start + perWeek * Double(21 - d) / 7)
        }
    }

    private func mealDates(_ now: Date) -> [Date] {
        (0..<22).compactMap { Calendar.current.date(byAdding: .day, value: -$0, to: now) }
    }

    private func maintenance(_ plan: GainPlan) -> Double {
        GoalModes.maintenanceKcal(plan: plan, currentKg: plan.startWeight)
    }

    // MARK: G-A9 Schutz nach Wirkung, nicht nach Namen

    /// Für jedes Ziel dieselben Regeln, sobald das Tagesziel unter dem Verbrauch liegt: Untergrenze und Sperre im Schutzfall.
    private func assertSameRulesByEffect(_ plan: GainPlan, file: StaticString = #filePath, line: UInt = #line) {
        let kg: Double = plan.startWeight
        let erhalt: Double = maintenance(plan)
        var below: GainPlan = plan
        below.kcalTarget = erhalt - 300
        XCTAssertTrue(EffectProtection.actsLikeLosing(plan: below, maintenanceKcal: erhalt), file: file, line: line)
        // Untergrenze nach Wirkung: nie unter Grundumsatz × Faktor, gleich welches Ziel.
        let floor: Double = KcalFloor.kcal(plan: below, currentKg: kg)
        XCTAssertFalse(EffectProtection.allowsKcal(floor - 100, plan: below, currentKcal: below.kcalTarget, currentKg: kg,
                                                   maintenanceKcal: erhalt), file: file, line: line)
        XCTAssertGreaterThanOrEqual(EffectProtection.manualKcalRange(plan: below, dayKcal: below.kcalTarget, currentKg: kg).lowerBound,
                                    floor, file: file, line: line)
        // Ohne Schutzfall darf das Ziel über der Untergrenze unter dem Verbrauch liegen …
        XCTAssertTrue(EffectProtection.allowsKcal(below.kcalTarget, plan: below, currentKcal: below.kcalTarget, currentKg: kg,
                                                  maintenanceKcal: erhalt), file: file, line: line)
        // … im Schutzfall nie tiefer als jetzt und nie neu unter den Verbrauch (Sperre im Schutzfall für jedes Ziel).
        var protected: GainPlan = below
        protected.edCaution = true
        XCTAssertFalse(EffectProtection.allowsKcal(below.kcalTarget - 50, plan: protected, currentKcal: below.kcalTarget,
                                                   currentKg: kg, maintenanceKcal: erhalt), file: file, line: line)
        var atErhalt: GainPlan = protected
        atErhalt.kcalTarget = erhalt
        XCTAssertFalse(EffectProtection.allowsKcal(erhalt - 200, plan: atErhalt, currentKcal: erhalt, currentKg: kg,
                                                   maintenanceKcal: erhalt), file: file, line: line)
        XCTAssertGreaterThanOrEqual(EffectProtection.manualKcalRange(plan: atErhalt, dayKcal: erhalt, currentKg: kg).lowerBound,
                                    erhalt - 0.5, file: file, line: line)
        // Fallendes Gewicht wirkt wie Abnehmen, auch ohne Defizit im Plan.
        XCTAssertTrue(EffectProtection.actsLikeLosing(plan: plan, maintenanceKcal: nil, perWeek: -0.3), file: file, line: line)
    }

    func testGainGoalProtectedByEffect() {
        let plan = GainPlan.make(from: answers("gain", weight: 80, target: 88))
        XCTAssertEqual(plan.currentPhase, .gain)
        XCTAssertFalse(EffectProtection.actsLikeLosing(plan: plan, maintenanceKcal: maintenance(plan)),
                       "Aufbau mit Überschuss und steigendem Gewicht wirkt nicht wie Abnehmen")
        assertSameRulesByEffect(plan)
    }

    func testMaintainGoalProtectedByEffect() throws {
        let plan = GainPlan.make(from: answers("maintain", weight: 80))
        XCTAssertTrue(plan.isMaintaining)
        assertSameRulesByEffect(plan)
        // Untergrenze auch im Wochen-Abgleich beim Halten: steigt das Gewicht, nie unter Grundumsatz × Faktor.
        var low = plan
        low.kcalTarget = KcalFloor.kcal(plan: plan, currentKg: 80) + 50
        let now = Date()
        let check = try XCTUnwrap(WeeklyCheck.evaluate(plan: low, weights: series(from: 80, perWeek: 0.6, now: now),
                                                       mealDates: mealDates(now), now: now))
        // Letzte Wiegung 81,8 kg: dort liegt die Untergrenze des Abgleichs.
        XCTAssertGreaterThanOrEqual(check.newTarget, KcalFloor.kcal(plan: low, currentKg: 81.8) - 0.5)
    }

    func testDefineGoalProtectedByEffect() throws {
        let gain = GainPlan.make(from: answers("gain", weight: 70, target: 76))
        let defining = GoalModes.startDefining(gain, maintenanceKcal: maintenance(gain))
        XCTAssertTrue(defining.isDefining)
        XCTAssertTrue(EffectProtection.actsLikeLosing(plan: defining, maintenanceKcal: nil), "Definieren will weniger Gewicht")
        assertSameRulesByEffect(defining)
        // Ende nach Wirkung: unter BMI 18,5 endet das Definieren wie das Abnehmen, unter 17,5 kommt der Schutzfall dazu.
        let ended = try XCTUnwrap(EffectProtection.adjusted(defining, trendKg: 59))
        XCTAssertFalse(ended.isDefining)
        XCTAssertFalse(ended.lowBMI)
        XCTAssertEqual(EffectProtection.adjustNotice(old: defining, new: ended), .defineEnded)
        let protected = try XCTUnwrap(EffectProtection.adjusted(defining, trendKg: 55))
        XCTAssertTrue(protected.lowBMI)
        XCTAssertFalse(protected.isDefining)
        XCTAssertNil(EffectProtection.adjusted(defining, trendKg: 69))
        // Tempo nach Wirkung: dieselbe Bremse wie beim Halten (0,5 % je Woche).
        XCTAssertTrue(EffectProtection.brakes(plan: defining, perWeek: -0.5, spanDays: 21, currentKg: 70))
        XCTAssertFalse(EffectProtection.brakes(plan: defining, perWeek: -0.2, spanDays: 21, currentKg: 70))
    }

    /// Abnehmen ist nur im DEBUG-Weg wählbar (`LoseRules.released` bleibt aus); die Regeln gelten trotzdem gleich.
    func testLoseGoalProtectedByEffect() throws {
        XCTAssertFalse(LoseRules.released)
        let plan = GainPlan.make(from: answers("lose", weight: 90, target: 80))
        XCTAssertTrue(plan.isLosing)
        assertSameRulesByEffect(plan)
        // Tempo: Bremse über dieselbe Funktion, beim gewählten Abnehmen ab 1 % je Woche.
        XCTAssertFalse(EffectProtection.brakes(plan: plan, perWeek: -0.6, spanDays: 21, currentKg: 90))
        XCTAssertTrue(EffectProtection.brakes(plan: plan, perWeek: -1.0, spanDays: 21, currentKg: 90))
        let now = Date()
        let check = try XCTUnwrap(WeeklyCheck.evaluate(plan: plan, weights: series(from: 90, perWeek: -1.2, now: now),
                                                       mealDates: mealDates(now), now: now))
        XCTAssertTrue(check.fastLoss)
        XCTAssertFalse(check.fallingBrake, "Abnehmen hat seine eigene Anhebung")
        XCTAssertNil(EffectProtection.brakeRaised(plan, check: check))
        XCTAssertNotNil(LoseRules.fastLossRaised(plan, check: check))
        // Sperre im Schutzfall: Abnehmen endet, sobald ein Schutzfall da ist.
        var protected = plan
        protected.edCaution = true
        XCTAssertFalse(GoalModes.leavingDefineIfProtected(protected)?.isLosing ?? true)
    }

    // MARK: G-A10 Bremse auch beim Halten

    func testMaintainRaisesByItselfWhenWeightFallsTooFast() throws {
        let plan = GainPlan.make(from: answers("maintain", weight: 80))
        let now = Date()
        // 0,6 kg je Woche bei 80 kg = 0,75 % je Woche über drei Wochen.
        let check = try XCTUnwrap(WeeklyCheck.evaluate(plan: plan, weights: series(from: 80, perWeek: -0.6, now: now),
                                                       mealDates: mealDates(now), now: now))
        XCTAssertTrue(check.fallingBrake)
        XCTAssertNotEqual(check.kind, .unclearLoss, "beim Halten wird angehoben, nicht nur hingewiesen")
        XCTAssertEqual(check.kind, .raise)
        XCTAssertGreaterThanOrEqual(check.safetyRaiseKcal, 50)
        let raised = try XCTUnwrap(EffectProtection.brakeRaised(plan, check: check))
        XCTAssertEqual(raised.kcalTarget, plan.kcalTarget + check.safetyRaiseKcal, accuracy: 0.5)
        XCTAssertTrue(raised.isMaintaining)
        // Langsame Abnahme (0,25 % je Woche): keine Bremse.
        let calm = try XCTUnwrap(WeeklyCheck.evaluate(plan: plan, weights: series(from: 80, perWeek: -0.2, now: now),
                                                      mealDates: mealDates(now), now: now))
        XCTAssertFalse(calm.fallingBrake)
        XCTAssertNil(EffectProtection.brakeRaised(plan, check: calm))
        // Unter zwei Wochen: keine Bremse.
        XCTAssertFalse(EffectProtection.brakes(plan: plan, perWeek: -1, spanDays: 10, currentKg: 80))
    }

    func testBrakeWorksWhenLockedPausedOrManual() throws {
        let plan = GainPlan.make(from: answers("maintain", weight: 80))
        let now = Date()
        let falling = series(from: 80, perWeek: -0.6, now: now)
        let locked = GoalModes.setLocked(true, plan)
        let lockedCheck = try XCTUnwrap(WeeklyCheck.evaluate(plan: locked, weights: falling, mealDates: [], now: now))
        XCTAssertEqual(lockedCheck.kind, .locked)
        XCTAssertNotNil(EffectProtection.brakeRaised(locked, check: lockedCheck))
        let paused = WeeklyCheckSettings(pausedUntil: now.addingTimeInterval(7 * 86_400))
        let pausedCheck = try XCTUnwrap(WeeklyCheck.evaluate(plan: plan, weights: falling, mealDates: [], settings: paused, now: now))
        XCTAssertEqual(pausedCheck.kind, .paused)
        XCTAssertNotNil(EffectProtection.brakeRaised(plan, check: pausedCheck))
        var manual = plan
        manual.style = .manual
        let base: GainPlan = manual
        manual.dayTargets = (1...7).map { base.defaultDayTarget(weekday: $0) }
        let manualCheck = try XCTUnwrap(WeeklyCheck.evaluate(plan: manual, weights: falling, mealDates: [], now: now))
        XCTAssertEqual(manualCheck.kind, .manualProgram)
        let raisedManual = try XCTUnwrap(EffectProtection.brakeRaised(manual, check: manualCheck))
        let before = try XCTUnwrap(manual.dayTargets?.first?.kcal)
        let after = try XCTUnwrap(raisedManual.dayTargets?.first?.kcal)
        XCTAssertGreaterThan(after, before, "im manuellen Programm steigen die kcal je Wochentag mit")
    }

    func testBrakeNeverChangesNumbersInProtectionButNamesHelp() throws {
        var plan = GainPlan.make(from: answers("maintain", weight: 80))
        plan.edCaution = true
        let now = Date()
        let check = try XCTUnwrap(WeeklyCheck.evaluate(plan: plan, weights: series(from: 80, perWeek: -0.6, now: now),
                                                       mealDates: mealDates(now), now: now))
        XCTAssertEqual(check.kind, .protected)
        XCTAssertTrue(check.fallingBrake)
        XCTAssertEqual(check.safetyRaiseKcal, 0)
        XCTAssertNil(EffectProtection.brakeRaised(plan, check: check))
        XCTAssertNotEqual(T("p9.weekly.protectedFalling"), "p9.weekly.protectedFalling")
    }

    func testGainKeepsTheCalmHintAndUnderweightBrakesEarlier() throws {
        let gain = GainPlan.make(from: answers("gain", weight: 65, target: 75))
        XCTAssertFalse(EffectProtection.brakes(plan: gain, perWeek: -0.6, spanDays: 21, currentKg: 65),
                       "Aufbau: ungeklärter Verlust bleibt ein ruhiger Hinweis (Entscheidung 2.12.2026)")
        // Unter BMI 18,5 bremst Halten schon bei einem spürbaren Abwärtstrend (Schutzregel wie beim Abnehmen).
        let thin = GainPlan.make(from: answers("maintain", weight: 58, height: 180))
        XCTAssertTrue(EffectProtection.brakes(plan: thin, perWeek: -0.15, spanDays: 21, currentKg: 58))
        XCTAssertFalse(EffectProtection.brakes(plan: thin, perWeek: -0.05, spanDays: 21, currentKg: 58))
        // Unter BMI 17,5 kommt bei jedem Ziel der Schutzfall dazu.
        let adjusted = try XCTUnwrap(EffectProtection.adjusted(thin, trendKg: 55))
        XCTAssertTrue(adjusted.lowBMI)
        XCTAssertEqual(EffectProtection.adjustNotice(old: thin, new: adjusted), .lowBMI)
    }

    func testRaiseNoteNamesTheReasonPerGoal() throws {
        let defaults = UserDefaults(suiteName: "p9-note-\(UUID().uuidString)")!
        let now = Date()
        FastLossRaiseNote.save(FastLossRaiseNote(date: now, deltaKcal: 150, newTarget: 2750, holding: true), defaults: defaults)
        let note = try XCTUnwrap(FastLossRaiseNote.load(defaults: defaults))
        XCTAssertEqual(note.holding, true)
        XCTAssertEqual(note.reasonKey, "p9.weekly.falling")
        XCTAssertEqual(note.changeKey, "p9.weekly.raised.change")
        XCTAssertTrue(note.isRecent(now: now.addingTimeInterval(6 * 86_400)))
        XCTAssertFalse(note.isRecent(now: now.addingTimeInterval(8 * 86_400)))
        // Alte Einträge ohne Angabe stammen vom Abnehmen.
        let old = FastLossRaiseNote(date: now, deltaKcal: 100, newTarget: 2500)
        XCTAssertEqual(old.reasonKey, "all1.weekly.fastLoss")
        for key in ["p9.weekly.falling", "p9.weekly.raised.change"] { XCTAssertNotEqual(T(key), key) }
    }

    // MARK: G-A11 Fehlende Einträge sind nie null

    private func intake(_ offset: Int, kcal: Double, incomplete: Bool = false, now: Date) -> IntakeDay {
        let day = Calendar.current.date(byAdding: .day, value: offset, to: Calendar.current.startOfDay(for: now))!
        return IntakeDay(day: day, kcal: kcal, kcalLow: kcal, kcalHigh: kcal, protein: 100, carbs: 200, fat: 60,
                         hasEstimates: false, markedIncomplete: incomplete)
    }

    func testInsightAverageAndSeriesSkipIncompleteDays() {
        let now = Date()
        let days = [intake(-3, kcal: 2800, now: now), intake(-2, kcal: 400, incomplete: true, now: now),
                    intake(-1, kcal: 2600, now: now)]
        let start = Calendar.current.date(byAdding: .day, value: -7, to: now)!
        let avg = InsightMath.average(days, nutrient: .kcal, from: start, now: now)
        XCTAssertEqual(avg.loggedDays, 2)
        XCTAssertEqual(avg.value, 2700, accuracy: 0.1)
        let points = InsightMath.series(days, nutrient: .kcal, from: start, now: now)
        XCTAssertEqual(points.count, 2)
        XCTAssertFalse(points.contains { $0.value < 1000 })
        let review = PeriodReviewMath.averages(days)
        XCTAssertEqual(review.kcal, 2700, accuracy: 0.1)
    }

    func testPeriodSummaryAndWeeklyDigestSkipEmptyAndIncompleteDays() {
        let plan = GainPlan.make(from: answers("maintain", weight: 80))
        let calendar = Calendar.current
        let now = Date()
        let today = calendar.startOfDay(for: now)
        func day(_ offset: Int) -> Date { calendar.date(byAdding: .day, value: -offset, to: today)!.addingTimeInterval(12 * 3600) }
        let target = plan.kcalTarget(on: day(1))
        // Tag 1 und 3 normal, Tag 2 nur ein Snack und als unvollständig markiert, Tage 4 bis 6 ohne Eintrag.
        let meals = [Meal(date: day(1), name: "a", kcal: target, protein: 120),
                     Meal(date: day(2), name: "Snack", kcal: 200, protein: 5),
                     Meal(date: day(3), name: "b", kcal: target, protein: 120)]
        let incomplete: Set<String> = [DayCompleteness.dayKey(day(2))]
        let summary = PeriodSummary.make(meals: meals, plan: plan, days: 7, incompleteDays: incomplete, now: now)
        XCTAssertEqual(summary.loggedDays, 2)
        XCTAssertEqual(summary.avgKcal, target, accuracy: 0.5)
        XCTAssertEqual(summary.reachedDays, 2)
        let digest = WeeklyDigest.summary(meals: meals, weights: [], plan: plan, from: day(7), to: today,
                                          incompleteDays: incomplete)
        XCTAssertEqual(digest.loggedDays, 2)
        XCTAssertEqual(digest.averageKcal, target, accuracy: 0.5)
        XCTAssertEqual(digest.daysWithTarget, 2)
        // Tage ohne Eintrag zählen nie, auch nicht im Wochen-Abgleich.
        XCTAssertEqual(WeeklyCheck.loggedDays(meals.map(\.date), from: day(7), to: now, excluding: incomplete), 2)
    }

    func testUnconfirmedLowDayIsNoWarning() {
        let plan = GainPlan.make(from: answers("lose", weight: 90, target: 80))
        let now = Date()
        let calendar = Calendar.current
        let days = (1...3).map { calendar.date(byAdding: .day, value: -$0, to: calendar.startOfDay(for: now))!.addingTimeInterval(12 * 3600) }
        let meals = days.map { Meal(date: $0, name: "Snack", kcal: 300, protein: 10) }
        let floor = KcalFloor.kcal(plan: plan, currentKg: 90)
        // Ohne Bestätigung ist ein so kleiner Tag vermutlich lückenhaft: kein „zu wenig gegessen“, kein Hinweis.
        XCTAssertEqual(LoseRules.underFloorDays(meals: meals, marks: [:], floorKcal: floor, now: now,
                                                target: { plan.kcalTarget(on: $0) }), 0)
        XCTAssertFalse(LoseRules.showsUnderFloorHint(plan: plan, meals: meals, marks: [:], currentKg: 90, now: now))
        // Leere Tage zählen ohnehin nie.
        XCTAssertEqual(LoseRules.underFloorDays(meals: [], marks: [:], floorKcal: floor, now: now), 0)
    }

    // MARK: G-A12 Zielgewicht bei jeder Änderung prüfen

    func testCentralTargetCheck() {
        let underBMI = TargetWeightGuard.check(50, heightCm: 180, currentKg: 70, protected: false)
        XCTAssertEqual(underBMI.kg, LoseRules.minTarget(heightCm: 180))
        XCTAssertEqual(underBMI.reason, .targetUnderBMI)
        XCTAssertGreaterThanOrEqual(GainPlan.bmi(weight: underBMI.kg, heightCm: 180), 18.5)
        let protected = TargetWeightGuard.check(66, heightCm: 180, currentKg: 70, protected: true)
        XCTAssertGreaterThanOrEqual(protected.kg, 70)
        XCTAssertEqual(protected.reason, .targetBelowCurrent)
        XCTAssertNil(TargetWeightGuard.check(66, heightCm: 180, currentKg: 70, protected: false).reason)
        for reason in [SafetyNotice.Reason.targetUnderBMI, .targetBelowCurrent, .defineEnded, .lowBMI] {
            XCTAssertNotEqual(T(SafetyNotice.textKey(reason)), SafetyNotice.textKey(reason))
        }
        for key in ["p9.goal.underBMI", "p9.goal.belowCurrent"] { XCTAssertNotEqual(T(key), key) }
    }

    /// Punkt 1: Eingabe im Fragebogen.
    func testInputIsChecked() {
        let thin = GainPlan.make(from: answers("gain", weight: 50, target: 53, height: 180))
        XCTAssertTrue(thin.lowBMI)
        XCTAssertGreaterThanOrEqual(GainPlan.bmi(weight: thin.targetWeight, heightCm: 180), 18.5)
        let lose = GainPlan.make(from: answers("lose", weight: 70, target: 40, height: 180))
        XCTAssertGreaterThanOrEqual(GainPlan.bmi(weight: lose.targetWeight, heightCm: 180), 18.5)
    }

    /// Punkt 2: Zieländerung („Ziel und Tempo“).
    func testGoalChangeIsChecked() {
        var plan = GainPlan.make(from: answers("gain", weight: 70, target: 76))
        plan.edCaution = true
        let wanted = GoalChange.Preview(targetWeight: 62, pace: plan.weeklyGainKg, kcalTarget: plan.kcalTarget, deltaKcal: 0,
                                        weeks: 0, goalDate: .now, paceRecommended: true, targetCapped: false)
        let applied = GoalChange.apply(wanted, to: plan, currentKg: 72, restart: false)
        XCTAssertGreaterThanOrEqual(applied.targetWeight, 72, "im Schutzfall nie unter dem aktuellen Gewicht")
        let preview = GoalChange.preview(plan: plan, targetWeight: 50, pace: plan.weeklyGainKg, currentKg: 72)
        XCTAssertGreaterThanOrEqual(preview.targetWeight, 72)
        XCTAssertNotNil(preview.guardReason)
        let range = GoalLimits.guardedTargetRange(plan: plan, currentKg: 72)
        XCTAssertGreaterThanOrEqual(range.lowerBound, 72)
        // Abnehmen ohne Schutzfall: unter dem aktuellen Gewicht ja, unter BMI 18,5 nie.
        let lose = GainPlan.make(from: answers("lose", weight: 90, target: 80))
        let low = GoalChange.Preview(targetWeight: 40, pace: lose.weeklyGainKg, kcalTarget: lose.kcalTarget, deltaKcal: 0,
                                     weeks: 0, goalDate: .now, paceRecommended: true, targetCapped: false)
        XCTAssertGreaterThanOrEqual(GainPlan.bmi(weight: GoalChange.apply(low, to: lose, currentKg: 88, restart: false).targetWeight,
                                                 heightCm: 180), 18.5)
    }

    /// Punkt 3: Einlesen einer Sicherung.
    @MainActor
    func testRestoredBackupIsChecked() throws {
        let key = "gain.plan"
        let defaults = UserDefaults.standard
        let savedPlan = defaults.data(forKey: key)
        let savedNotice = defaults.string(forKey: SafetyNotice.storageKey)
        defer {
            if let savedPlan { defaults.set(savedPlan, forKey: key) } else { defaults.removeObject(forKey: key) }
            if let savedNotice { defaults.set(savedNotice, forKey: SafetyNotice.storageKey) } else {
                defaults.removeObject(forKey: SafetyNotice.storageKey)
            }
        }
        var plan = GainPlan.make(from: answers("maintain", weight: 70))
        plan.targetWeight = 45
        let data: Data = try JSONEncoder().encode(plan)
        defaults.set(data, forKey: key)
        let store = PlanStore()
        store.reloadFromStorage(currentKg: 70)
        let restored = try XCTUnwrap(store.plan)
        XCTAssertGreaterThanOrEqual(GainPlan.bmi(weight: restored.targetWeight, heightCm: 180), 18.5)
        XCTAssertEqual(SafetyNotice.current(), .targetUnderBMI)
    }

    /// Punkt 4: geänderte Größe.
    func testChangedHeightIsChecked() {
        var plan = GainPlan.make(from: answers("maintain", weight: 70))
        plan.targetWeight = 62
        let taller = TargetWeightGuard.changingHeight(plan, to: 192, currentKg: 70)
        XCTAssertEqual(taller.plan.heightCm, 192)
        XCTAssertGreaterThanOrEqual(GainPlan.bmi(weight: taller.plan.targetWeight, heightCm: 192), 18.5)
        XCTAssertEqual(taller.reason, .targetUnderBMI)
        // Neue Größe macht aus dem aktuellen Gewicht einen niedrigen BMI: Schutzfall, Ziel nicht unter dem Gewicht.
        let tall = TargetWeightGuard.changingHeight(plan, to: 205, currentKg: 70)
        XCTAssertTrue(tall.plan.lowBMI)
        XCTAssertGreaterThanOrEqual(tall.plan.targetWeight, 70)
    }

    // MARK: G-A13 Maße im Schutzfall

    func testMeasurementsWithoutPromptOrSuccessInProtection() {
        let normal = GainPlan.make(from: answers("gain", weight: 70, target: 76))
        let thin = GainPlan.make(from: answers("gain", weight: 50, target: 60))
        let ed = GainPlan.make(from: answers("gain", weight: 70, target: 76, ed: "yes"))
        XCTAssertTrue(Protection.showsMeasureProgress(plan: normal))
        XCTAssertTrue(Protection.promptsMeasuring(plan: normal))
        for plan in [thin, ed] {
            XCTAssertTrue(Protection(plan: plan).isActive)
            XCTAssertFalse(Protection.showsMeasureProgress(plan: plan), "keine Veränderung der Maße als Erfolg")
            XCTAssertFalse(Protection.promptsMeasuring(plan: plan), "keine Aufforderung zum Messen")
        }
        // Fotos und Vorher-Nachher-Bilder: im Schutzfall gar nicht.
        XCTAssertFalse(ProtectionGate.shows(.bodyPhotos, .protectionCase))
        XCTAssertFalse(ProtectionGate.shows(.bodyCompare, .protectionCase))
        XCTAssertFalse(BeforeAfter.allowed(.protectionCase))
        for key in ["p9.measure.purpose", "p9.measure.empty", "p9.fat.purpose", "p9.fat.empty"] {
            XCTAssertNotEqual(T(key), key)
        }
    }

    // MARK: Nachtrag 1: Aufbau mit fallendem Gewicht senkt das Ziel nie

    func testGainWithFallingWeightNeverLowersTheTarget() throws {
        let plan = GainPlan.make(from: answers("gain", weight: 65, target: 75))
        let now = Date()
        let falling = series(from: 65, perWeek: -0.5, now: now)
        let base: GainPlan = plan
        var manual = plan
        manual.style = .manual
        manual.dayTargets = (1...7).map { base.defaultDayTarget(weekday: $0) }
        let cases: [(name: String, plan: GainPlan, settings: WeeklyCheckSettings)] = [
            (name: "normal", plan: plan, settings: WeeklyCheckSettings()),
            (name: "gesperrt", plan: GoalModes.setLocked(true, plan), settings: WeeklyCheckSettings()),
            (name: "manuell", plan: manual, settings: WeeklyCheckSettings()),
            (name: "pausiert", plan: plan, settings: WeeklyCheckSettings(pausedUntil: now.addingTimeInterval(7 * 86_400))),
            (name: "Anpassung aus", plan: plan, settings: WeeklyCheckSettings(adjustsTarget: false))
        ]
        for item in cases {
            let check = try XCTUnwrap(WeeklyCheck.evaluate(plan: item.plan, weights: falling, mealDates: mealDates(now),
                                                           settings: item.settings, now: now), item.name)
            XCTAssertGreaterThanOrEqual(check.deltaKcal, 0, item.name)
            XCTAssertGreaterThanOrEqual(check.newTarget, check.oldTarget, item.name)
            XCTAssertNotEqual(check.kind, .lower, item.name)
            XCTAssertFalse(check.fallingBrake, "\(item.name): Aufbau behält den ruhigen Hinweis")
            XCTAssertGreaterThanOrEqual(check.applied(to: item.plan).kcalTarget, item.plan.kcalTarget, item.name)
        }
        let normal = try XCTUnwrap(WeeklyCheck.evaluate(plan: plan, weights: falling, mealDates: mealDates(now), now: now))
        XCTAssertEqual(normal.kind, .unclearLoss, "ruhiger Hinweis „abklären lassen“ bleibt")
        XCTAssertNotEqual(T("weekly.loss.d", "0,5"), "weekly.loss.d")
    }

    // MARK: Nachtrag 3: Zielgewicht im Schutzfall still anheben, Meldung höchstens alle 30 Tage

    func testBelowCurrentNoticeAtMostEvery30Days() {
        let defaults = UserDefaults(suiteName: "p9-throttle-\(UUID().uuidString)")!
        let start = Date()
        XCTAssertTrue(SafetyNotice.note(.targetBelowCurrent, defaults: defaults, now: start), "beim ersten Mal")
        XCTAssertEqual(SafetyNotice.current(defaults: defaults), .targetBelowCurrent)
        defaults.removeObject(forKey: SafetyNotice.storageKey)
        XCTAssertFalse(SafetyNotice.note(.targetBelowCurrent, defaults: defaults, now: start.addingTimeInterval(10 * 86_400)))
        XCTAssertNil(SafetyNotice.current(defaults: defaults), "still angehoben, keine neue Meldung")
        XCTAssertFalse(SafetyNotice.note(.targetBelowCurrent, defaults: defaults, now: start.addingTimeInterval(29 * 86_400)))
        XCTAssertTrue(SafetyNotice.note(.targetBelowCurrent, defaults: defaults, now: start.addingTimeInterval(31 * 86_400)))
        XCTAssertEqual(SafetyNotice.current(defaults: defaults), .targetBelowCurrent)
        // Andere Gründe gelten immer.
        XCTAssertTrue(SafetyNotice.note(.targetUnderBMI, defaults: defaults, now: start.addingTimeInterval(32 * 86_400)))
        XCTAssertTrue(defaults.double(forKey: SafetyNotice.belowCurrentShownKey) > 0)
    }

    // MARK: Nachtrag 4: von Hand gesetztes Tagesziel unter dem Verbrauch wirkt wie Abnehmen

    /// Manuelles Programm mit derselben kcal-Zahl an jedem Wochentag.
    private func manual(_ plan: GainPlan, kcal: Double) -> GainPlan {
        let base: GainPlan = plan
        var p: GainPlan = plan
        p.style = .manual
        p.dayTargets = (1...7).map { weekday -> DayTarget in
            var day: DayTarget = base.defaultDayTarget(weekday: weekday)
            day.kcal = kcal
            return day
        }
        return p
    }

    func testHandSetDeficitInGainIsCappedLikeLosing() throws {
        let gain = GainPlan.make(from: answers("gain", weight: 80, target: 88))
        let erhalt = GoalModes.maintenanceKcal(plan: gain, currentKg: 80)
        let plan = manual(gain, kcal: erhalt - 800)
        XCTAssertTrue(EffectProtection.handDeficit(plan, currentKg: 80))
        XCTAssertTrue(EffectProtection.actsLikeLosing(plan: plan, maintenanceKcal: erhalt), "nach Wirkung, nicht nach Namen")
        // BMI über 22: höchstens der Abstand für das größte Tempo beim Abnehmen.
        let adjusted = try XCTUnwrap(EffectProtection.handAdjusted(plan, currentKg: 80, healthAnswer: LoseHealthCheck.none))
        XCTAssertEqual(adjusted.reason, .handCapped)
        let limit = erhalt - LoseRules.deficit(pace: LoseRules.maxPace)
        for day in try XCTUnwrap(adjusted.plan.dayTargets) { XCTAssertGreaterThanOrEqual(day.kcal, limit - 0.5) }
        XCTAssertGreaterThanOrEqual(EffectProtection.manualKcalRange(plan: plan, dayKcal: erhalt - 800, currentKg: 80).lowerBound,
                                    limit - 0.5)
        // Bremse über 0,5 % je Woche gilt auch für das von Hand gesetzte Ziel beim Aufbau.
        XCTAssertTrue(EffectProtection.brakes(plan: plan, perWeek: -0.5, spanDays: 21, currentKg: 80))
        XCTAssertFalse(EffectProtection.brakes(plan: gain, perWeek: -0.5, spanDays: 21, currentKg: 80))
        let now = Date()
        let check = try XCTUnwrap(WeeklyCheck.evaluate(plan: plan, weights: series(from: 80, perWeek: -0.5, now: now),
                                                       mealDates: [], now: now))
        XCTAssertTrue(check.fallingBrake)
        let raised = try XCTUnwrap(EffectProtection.brakeRaised(plan, check: check))
        XCTAssertGreaterThan(try XCTUnwrap(raised.dayTargets?.first?.kcal), erhalt - 800)
        // Ohne Minus (manuell beim Verbrauch) bleibt alles, wie es ist.
        XCTAssertNil(EffectProtection.handAdjusted(manual(gain, kcal: erhalt), currentKg: 80, healthAnswer: LoseHealthCheck.none))
    }

    func testHandSetDeficitWhileMaintainingIsNotAllowedBelowBMI20() throws {
        let hold = GainPlan.make(from: answers("maintain", weight: 64, height: 180))
        XCTAssertLessThan(GainPlan.bmi(weight: 64, heightCm: 180), LoseRules.startMinBMI)
        let erhalt = GoalModes.maintenanceKcal(plan: hold, currentKg: 64)
        let plan = manual(hold, kcal: erhalt - 400)
        XCTAssertTrue(EffectProtection.handDeficit(plan, currentKg: 64))
        let adjusted = try XCTUnwrap(EffectProtection.handAdjusted(plan, currentKg: 64, healthAnswer: LoseHealthCheck.none))
        XCTAssertEqual(adjusted.reason, .handNotAllowed)
        for day in try XCTUnwrap(adjusted.plan.dayTargets) { XCTAssertGreaterThanOrEqual(day.kcal, erhalt - 0.5) }
        XCTAssertGreaterThanOrEqual(EffectProtection.manualKcalRange(plan: plan, dayKcal: erhalt - 400, currentKg: 64).lowerBound,
                                    erhalt - 0.5)
        // Kooperativ beim Halten: dasselbe für das Grundziel.
        var cooperative = hold
        cooperative.style = .cooperative
        cooperative.kcalTarget = erhalt - 400
        let coop = try XCTUnwrap(EffectProtection.handAdjusted(cooperative, currentKg: 64, healthAnswer: LoseHealthCheck.none))
        XCTAssertGreaterThanOrEqual(coop.plan.kcalTarget, erhalt - 0.5)
        XCTAssertEqual(coop.reason, .handNotAllowed)
    }

    func testHandSetDeficitWhileDefiningIsSlowBelowBMI22AndEndsBelow185() throws {
        let gain = GainPlan.make(from: answers("gain", weight: 70, target: 76))
        let defining = GoalModes.startDefining(gain, maintenanceKcal: maintenance(gain))
        XCTAssertTrue(defining.isDefining)
        XCTAssertLessThan(GainPlan.bmi(weight: 70, heightCm: 180), LoseRules.slowBelowBMI)
        let erhalt = GoalModes.maintenanceKcal(plan: defining, currentKg: 70)
        let plan = manual(defining, kcal: erhalt - 600)
        // Unter BMI 22: höchstens der Abstand für 0,25 kg je Woche.
        let capped = try XCTUnwrap(EffectProtection.handAdjusted(plan, currentKg: 70, healthAnswer: LoseHealthCheck.none))
        XCTAssertEqual(capped.reason, .handCapped)
        let slow = erhalt - LoseRules.deficit(pace: LoseRules.slowMaxPace)
        for day in try XCTUnwrap(capped.plan.dayTargets) { XCTAssertGreaterThanOrEqual(day.kcal, slow - 0.5) }
        // Unter BMI 18,5: das Minus endet von selbst (zurück auf den Verbrauch).
        let ended = try XCTUnwrap(EffectProtection.handAdjusted(plan, currentKg: 58, healthAnswer: LoseHealthCheck.none))
        XCTAssertEqual(ended.reason, .handEnded)
        let erhaltLow = GoalModes.maintenanceKcal(plan: plan, currentKg: 58)
        for day in try XCTUnwrap(ended.plan.dayTargets) { XCTAssertGreaterThanOrEqual(day.kcal, erhaltLow - 0.5) }
        for reason in [SafetyNotice.Reason.handEnded, .handNotAllowed, .handCapped] {
            XCTAssertNotEqual(T(SafetyNotice.textKey(reason)), SafetyNotice.textKey(reason))
        }
    }

    // MARK: Nachtrag 2 (Prüfer)

    /// Meldung beim ersten stillen Anheben im Schutzfall: sagt, dass und warum das Zielgewicht geändert wurde, ohne Zahl.
    func testBelowCurrentNoticeSaysWhatAndWhyWithoutNumbers() throws {
        let app = Bundle(for: PlanStore.self)
        let keys = [SafetyNotice.textKey(.targetBelowCurrent), "p9.notice.title", "p9.notice.change", "p9.goal.belowCurrent"]
        for (lang, changed) in [("de", "geändert"), ("en", "changed")] {
            let path = try XCTUnwrap(app.path(forResource: lang, ofType: "lproj"), lang)
            let bundle = try XCTUnwrap(Bundle(path: path), lang)
            for key in keys {
                let text = bundle.localizedString(forKey: key, value: nil, table: nil)
                XCTAssertNotEqual(text, key, "\(lang): \(key)")
                XCTAssertFalse(text.contains(where: \.isNumber), "\(lang): \(key) zeigt im Schutzfall keine Zahl")
            }
            let notice = bundle.localizedString(forKey: SafetyNotice.textKey(.targetBelowCurrent), value: nil, table: nil)
            XCTAssertTrue(notice.contains(changed), "\(lang): sagt, dass das Zielgewicht geändert wurde")
        }
        XCTAssertFalse(T(SafetyNotice.textKey(.targetBelowCurrent)).contains(where: \.isNumber))
    }

    /// a) Von Hand unter dem Verbrauch nur wie vor dem Abnehmen: Gesundheitsfrage, Alter bis 65, nie im Schutzfall.
    func testHandDeficitNeedsHealthCheckAgeAndNoProtection() throws {
        let gain = GainPlan.make(from: answers("gain", weight: 80, target: 88))
        let erhalt = GoalModes.maintenanceKcal(plan: gain, currentKg: 80)
        let plan = manual(gain, kcal: erhalt - 400)
        // Mit „trifft nicht zu“ in den Grenzen des Abnehmens: bleibt.
        XCTAssertTrue(EffectProtection.allowsHandDeficit(plan: plan, currentKg: 80, healthAnswer: LoseHealthCheck.none))
        XCTAssertNil(EffectProtection.handAdjusted(plan, currentKg: 80, healthAnswer: LoseHealthCheck.none))
        // Nicht beantwortet oder „trifft zu“: auf den Verbrauch, mit Grund.
        for answer in [nil, LoseHealthCheck.applies] as [String?] {
            XCTAssertFalse(EffectProtection.allowsHandDeficit(plan: plan, currentKg: 80, healthAnswer: answer))
            let raised = try XCTUnwrap(EffectProtection.handAdjusted(plan, currentKg: 80, healthAnswer: answer))
            XCTAssertEqual(raised.reason, .handHealth)
            for day in try XCTUnwrap(raised.plan.dayTargets) { XCTAssertGreaterThanOrEqual(day.kcal, erhalt - 0.5) }
            XCTAssertGreaterThanOrEqual(EffectProtection.lowestHandKcal(plan: plan, currentKg: 80, maintenanceKcal: erhalt,
                                                                        healthAnswer: answer), erhalt - 0.5)
        }
        // Über der Altersgrenze des Abnehmens: ebenso.
        var older = plan
        older.age = LoseRules.maxAge + 1
        let aged = try XCTUnwrap(EffectProtection.handAdjusted(older, currentKg: 80, healthAnswer: LoseHealthCheck.none))
        XCTAssertEqual(aged.reason, .handHealth)
        for day in try XCTUnwrap(aged.plan.dayTargets) { XCTAssertGreaterThanOrEqual(day.kcal, erhalt - 0.5) }
        // Schutzfall: nie unter dem Verbrauch, auch nicht im Eingabebereich.
        var protected = plan
        protected.edCaution = true
        let safe = try XCTUnwrap(EffectProtection.handAdjusted(protected, currentKg: 80, healthAnswer: LoseHealthCheck.none))
        XCTAssertEqual(safe.reason, .handProtected)
        for day in try XCTUnwrap(safe.plan.dayTargets) { XCTAssertGreaterThanOrEqual(day.kcal, erhalt - 0.5) }
        XCTAssertGreaterThanOrEqual(EffectProtection.manualKcalRange(plan: protected, dayKcal: erhalt - 400, currentKg: 80).lowerBound,
                                    erhalt - 0.5)
        for reason in [SafetyNotice.Reason.handHealth, .handProtected] {
            XCTAssertNotEqual(T(SafetyNotice.textKey(reason)), SafetyNotice.textKey(reason))
        }
    }

    /// b) Die Bremse greift bei einem von Hand gesetzten Ziel auch gesperrt, pausiert und mit ausgeschalteter Anpassung.
    func testHandDeficitBrakeWorksLockedPausedAndAdjustmentOff() throws {
        let gain = GainPlan.make(from: answers("gain", weight: 80, target: 88))
        let erhalt = GoalModes.maintenanceKcal(plan: gain, currentKg: 80)
        var cooperative = gain
        cooperative.style = .cooperative
        cooperative.kcalTarget = erhalt - 400
        XCTAssertTrue(EffectProtection.handDeficit(cooperative, currentKg: 80))
        let now = Date()
        let falling = series(from: 80, perWeek: -0.5, now: now)
        let cases: [(kind: WeeklyCheck.Kind, plan: GainPlan, settings: WeeklyCheckSettings)] = [
            (kind: .locked, plan: GoalModes.setLocked(true, cooperative), settings: WeeklyCheckSettings()),
            (kind: .paused, plan: cooperative, settings: WeeklyCheckSettings(pausedUntil: now.addingTimeInterval(7 * 86_400))),
            (kind: .adjustmentOff, plan: cooperative, settings: WeeklyCheckSettings(adjustsTarget: false)),
            (kind: .manualProgram, plan: manual(gain, kcal: erhalt - 400), settings: WeeklyCheckSettings())
        ]
        for item in cases {
            let check = try XCTUnwrap(WeeklyCheck.evaluate(plan: item.plan, weights: falling, mealDates: [],
                                                           settings: item.settings, now: now))
            XCTAssertEqual(check.kind, item.kind)
            XCTAssertTrue(check.fallingBrake, "\(item.kind)")
            XCTAssertGreaterThanOrEqual(check.safetyRaiseKcal, 50, "\(item.kind)")
            let raised = try XCTUnwrap(EffectProtection.brakeRaised(item.plan, check: check), "\(item.kind)")
            XCTAssertGreaterThan(raised.kcalTarget, item.plan.kcalTarget)
        }
    }
}
