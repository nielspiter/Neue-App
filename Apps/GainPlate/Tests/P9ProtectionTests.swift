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
        let defining = GoalModes.startDefining(gain, maintenanceKcal: maintenance(gain), released: true)
        XCTAssertTrue(defining.isDefining)
        XCTAssertTrue(EffectProtection.actsLikeLosing(plan: defining, maintenanceKcal: nil), "Definieren will weniger Gewicht")
        assertSameRulesByEffect(defining)
        // Ende nach Wirkung: unter BMI 18,5 endet das Definieren wie das Abnehmen, unter 17,5 kommt der Schutzfall dazu.
        let ended = try XCTUnwrap(EffectProtection.adjusted(defining, trendKg: 59, released: true))
        XCTAssertFalse(ended.isDefining)
        XCTAssertFalse(ended.lowBMI)
        XCTAssertEqual(EffectProtection.adjustNotice(old: defining, new: ended, released: true), .defineEnded)
        let protected = try XCTUnwrap(EffectProtection.adjusted(defining, trendKg: 55, released: true))
        XCTAssertTrue(protected.lowBMI)
        XCTAssertFalse(protected.isDefining)
        XCTAssertNil(EffectProtection.adjusted(defining, trendKg: 69, released: true))
        // Tempo nach Wirkung: dieselbe Bremse wie beim Halten (0,5 % je Woche).
        XCTAssertTrue(EffectProtection.brakes(plan: defining, perWeek: -0.5, spanDays: 21, currentKg: 70))
        XCTAssertFalse(EffectProtection.brakes(plan: defining, perWeek: -0.2, spanDays: 21, currentKg: 70))
    }

    /// Inhaber 4.12.2026 11:48 UTC: Abnehmen bleibt aus, bis jemand vom Fach es angesehen hat (Prüfer-Auflage).
    /// Wer den Schalter umlegt, muss diesen Test bewusst ändern.
    func testLoseStaysOffUntilExpertReview() {
        XCTAssertFalse(LoseRules.released)
    }

    /// Prüfer 4.12.2026: Definieren hängt am selben Schalter wie Abnehmen. Aus: nicht erlaubt, nicht startbar, ein
    /// laufendes Definieren endet (zurück zum Aufbau mit dem gespeicherten Tagesziel) und nennt den Grund ruhig.
    func testDefineFollowsLoseSwitch() throws {
        let gain = GainPlan.make(from: answers("gain", weight: 70, target: 76))
        let erhalt = maintenance(gain)
        // Aus: keine Freigabe, kein Start, Plan unverändert.
        XCTAssertFalse(Protection.allowsDefinePhase(plan: gain, currentKg: 70, released: false))
        XCTAssertEqual(GoalModes.startDefining(gain, maintenanceKcal: erhalt, currentKg: 70, released: false), gain)
        // An und BMI ab 18,5 (70 kg bei 180 cm: BMI 21,6): erlaubt.
        XCTAssertGreaterThanOrEqual(GainPlan.bmi(weight: 70, heightCm: gain.heightCm), LoseRules.minBMI)
        XCTAssertTrue(Protection.allowsDefinePhase(plan: gain, currentKg: 70, released: true))
        // Ein laufendes Definieren endet beim Laden, wenn der Schalter aus ist; das frühere Tagesziel kommt zurück.
        let defining = GoalModes.startDefining(gain, maintenanceKcal: erhalt, currentKg: 70, released: true)
        XCTAssertTrue(defining.isDefining)
        XCTAssertNotEqual(defining.kcalTarget, gain.kcalTarget)
        let left = try XCTUnwrap(GoalModes.leavingDefineIfProtected(defining, released: false))
        XCTAssertEqual(left.currentPhase, .gain)
        XCTAssertEqual(left.kcalTarget, gain.kcalTarget)
        XCTAssertEqual(left.carbsTarget, gain.carbsTarget)
        XCTAssertNil(left.defineUntil)
        XCTAssertNil(left.gainKcalTarget)
        XCTAssertEqual(GoalModes.leavingDefineIfProtected(defining, released: true), defining)
        // Ruhige Meldung nur, wenn der Schalter der Grund war; nicht bei eingeschaltetem Schalter oder im Schutzfall.
        XCTAssertEqual(GoalModes.defineOffNotice(old: defining, new: left, released: false), .defineOff)
        XCTAssertNil(GoalModes.defineOffNotice(old: defining, new: left, released: true))
        XCTAssertNil(GoalModes.defineOffNotice(old: gain, new: gain, released: false))
        var protected = defining
        protected.edCaution = true
        XCTAssertNil(GoalModes.defineOffNotice(old: protected, new: GoalModes.leavingDefineIfProtected(protected, released: false),
                                               released: false))
        // Auch der Weg über die Waage (`P9SafetyAdjust`) beendet es mit demselben Grund.
        let adjusted = try XCTUnwrap(EffectProtection.adjusted(defining, trendKg: 69, released: false))
        XCTAssertFalse(adjusted.isDefining)
        XCTAssertEqual(EffectProtection.adjustNotice(old: defining, new: adjusted, released: false), .defineOff)
        // Text DE und EN, ohne Zahlen.
        let app = Bundle(for: PlanStore.self)
        var texts: [String] = []
        for lang in ["de", "en"] {
            let path = try XCTUnwrap(app.path(forResource: lang, ofType: "lproj"), lang)
            let bundle = try XCTUnwrap(Bundle(path: path), lang)
            let text = bundle.localizedString(forKey: SafetyNotice.textKey(.defineOff), value: nil, table: nil)
            XCTAssertNotEqual(text, SafetyNotice.textKey(.defineOff), lang)
            XCTAssertNil(text.rangeOfCharacter(from: .decimalDigits), lang)
            texts.append(text)
        }
        XCTAssertNotEqual(texts[0], texts[1])
    }

    /// Abnehmen: dieselben Regeln nach Wirkung, egal ob `LoseRules.released` an oder aus ist.
    func testLoseGoalProtectedByEffect() throws {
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

    /// Prüfer 4.12.2026: unter BMI 18,5 in keinem Ziel ein Defizit: kein Spielraum beim Regler, kein Definieren.
    func testNoDeficitBelowBMI185() throws {
        // 58 kg bei 180 cm: BMI 17,9, also kein Schutzfall (ab 17,5), aber Untergewicht nach WHO.
        let gain = GainPlan.make(from: answers("gain", weight: 58, target: 66))
        XCTAssertFalse(Protection(plan: gain).isActive)
        let erhalt = GoalModes.maintenanceKcal(plan: gain, currentKg: 58)
        let plan = manual(gain, kcal: erhalt)
        for answer in [nil, LoseHealthCheck.none, LoseHealthCheck.applies] as [String?] {
            for released in [false, true] {
                let low = EffectProtection.manualKcalRange(plan: plan, dayKcal: erhalt, currentKg: 58,
                                                           healthAnswer: answer, released: released).lowerBound
                XCTAssertGreaterThanOrEqual(low, erhalt - 0.5, "kein Spielraum unter BMI 18,5")
            }
        }
        XCTAssertFalse(Protection.allowsDefinePhase(plan: gain, currentKg: 58, released: true))
        let defining = GoalModes.startDefining(gain, maintenanceKcal: erhalt, currentKg: 58, released: true)
        XCTAssertFalse(defining.isDefining)
        // Über 18,5 bleibt Definieren möglich.
        XCTAssertTrue(Protection.allowsDefinePhase(plan: gain, currentKg: 70, released: true))
    }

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

    /// Nach Freigabe des Abnehmens: mehr als 10 Prozent unter dem Verbrauch nur in den Grenzen des Abnehmens.
    func testHandSetDeficitInGainIsCappedLikeLosing() throws {
        let gain = GainPlan.make(from: answers("gain", weight: 80, target: 88))
        let erhalt = GoalModes.maintenanceKcal(plan: gain, currentKg: 80)
        let plan = manual(gain, kcal: erhalt - 800)
        XCTAssertTrue(EffectProtection.handDeficit(plan, currentKg: 80))
        XCTAssertTrue(EffectProtection.actsLikeLosing(plan: plan, maintenanceKcal: erhalt), "nach Wirkung, nicht nach Namen")
        // BMI über 22: höchstens der Abstand für das größte Tempo beim Abnehmen.
        let adjusted = try XCTUnwrap(EffectProtection.handAdjusted(plan, currentKg: 80, healthAnswer: LoseHealthCheck.none,
                                                                   released: true))
        XCTAssertEqual(adjusted.reason, .handCapped)
        let limit = erhalt - LoseRules.deficit(pace: LoseRules.maxPace)
        for day in try XCTUnwrap(adjusted.plan.dayTargets) { XCTAssertGreaterThanOrEqual(day.kcal, limit - 0.5) }
        XCTAssertGreaterThanOrEqual(EffectProtection.manualKcalRange(plan: plan, dayKcal: erhalt - 800, currentKg: 80,
                                                                     healthAnswer: LoseHealthCheck.none,
                                                                     released: true).lowerBound,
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
        XCTAssertNil(EffectProtection.handAdjusted(manual(gain, kcal: erhalt), currentKg: 80, healthAnswer: LoseHealthCheck.none,
                                                   released: true))
    }

    /// Nach Freigabe, unter BMI 20: weiter als der Spielraum ist nicht erlaubt, das Ziel liegt dann an dieser Grenze.
    func testHandSetDeficitWhileMaintainingIsNotAllowedBelowBMI20() throws {
        let hold = GainPlan.make(from: answers("maintain", weight: 64, height: 180))
        XCTAssertLessThan(GainPlan.bmi(weight: 64, heightCm: 180), LoseRules.startMinBMI)
        let erhalt = GoalModes.maintenanceKcal(plan: hold, currentKg: 64)
        let leeway = EffectProtection.leewayKcal(maintenanceKcal: erhalt)
        let plan = manual(hold, kcal: erhalt - 400)
        XCTAssertLessThan(erhalt - 400, leeway, "mehr als 10 Prozent darunter")
        XCTAssertTrue(EffectProtection.handDeficit(plan, currentKg: 64))
        let adjusted = try XCTUnwrap(EffectProtection.handAdjusted(plan, currentKg: 64, healthAnswer: LoseHealthCheck.none,
                                                                   released: true))
        XCTAssertEqual(adjusted.reason, .handNotAllowed)
        for day in try XCTUnwrap(adjusted.plan.dayTargets) {
            XCTAssertGreaterThanOrEqual(day.kcal, leeway - 0.5)
            XCTAssertLessThan(day.kcal, erhalt)
        }
        XCTAssertGreaterThanOrEqual(EffectProtection.manualKcalRange(plan: plan, dayKcal: erhalt - 400, currentKg: 64,
                                                                     healthAnswer: LoseHealthCheck.none,
                                                                     released: true).lowerBound,
                                    leeway - 0.5)
        // Kooperativ beim Halten: dasselbe für das Grundziel.
        var cooperative = hold
        cooperative.style = .cooperative
        cooperative.kcalTarget = erhalt - 400
        let coop = try XCTUnwrap(EffectProtection.handAdjusted(cooperative, currentKg: 64, healthAnswer: LoseHealthCheck.none,
                                                               released: true))
        XCTAssertGreaterThanOrEqual(coop.plan.kcalTarget, leeway - 0.5)
        XCTAssertEqual(coop.reason, .handNotAllowed)
    }

    /// Definieren bleibt bei seinen eigenen Grenzen: Die Regeln für von Hand gesetzte Ziele gelten nur beim Aufbau und Halten.
    func testHandSetTargetWhileDefiningIsUntouched() throws {
        let gain = GainPlan.make(from: answers("gain", weight: 70, target: 76))
        let defining = GoalModes.startDefining(gain, maintenanceKcal: maintenance(gain), released: true)
        XCTAssertTrue(defining.isDefining)
        let erhalt = GoalModes.maintenanceKcal(plan: defining, currentKg: 70)
        let plan = manual(defining, kcal: erhalt - 600)
        XCTAssertFalse(EffectProtection.setsKcalByHand(plan))
        XCTAssertFalse(EffectProtection.handDeficit(plan, currentKg: 70))
        for released in [false, true] {
            XCTAssertNil(EffectProtection.handAdjusted(plan, currentKg: 70, healthAnswer: LoseHealthCheck.none, released: released))
            XCTAssertNil(EffectProtection.handAdjusted(plan, currentKg: 58, healthAnswer: nil, released: released))
        }
        // Die Untergrenze gilt trotzdem.
        XCTAssertGreaterThanOrEqual(EffectProtection.manualKcalRange(plan: plan, dayKcal: erhalt - 600, currentKg: 70).lowerBound,
                                    KcalFloor.kcal(plan: plan, currentKg: 70) - 0.5)
        for reason in [SafetyNotice.Reason.handEnded, .handNotAllowed, .handCapped, .handLeeway] {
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

    /// a) Nach Freigabe: weiter als der Spielraum nur wie vor dem Abnehmen: Gesundheitsfrage, Alter bis 65, nie im
    /// Schutzfall. Ohne Freigabe nie.
    func testHandDeficitNeedsHealthCheckAgeAndNoProtection() throws {
        let gain = GainPlan.make(from: answers("gain", weight: 80, target: 88))
        let erhalt = GoalModes.maintenanceKcal(plan: gain, currentKg: 80)
        let leeway = EffectProtection.leewayKcal(maintenanceKcal: erhalt)
        let plan = manual(gain, kcal: erhalt - 400)
        XCTAssertLessThan(erhalt - 400, leeway, "Ausgang: mehr als 10 Prozent unter dem Verbrauch")
        // Freigegeben und „trifft nicht zu“: in den Grenzen des Abnehmens, bleibt.
        XCTAssertTrue(EffectProtection.allowsHandDeficit(plan: plan, currentKg: 80, healthAnswer: LoseHealthCheck.none,
                                                         released: true),
                      "freigegeben, Antwort „trifft nicht zu“: Minus erlaubt")
        XCTAssertNil(EffectProtection.handAdjusted(plan, currentKg: 80, healthAnswer: LoseHealthCheck.none, released: true),
                     "freigegeben, Antwort „trifft nicht zu“: in den Grenzen des Abnehmens, keine Anhebung")
        // Ohne Freigabe nie, auch mit Antwort.
        XCTAssertFalse(EffectProtection.allowsHandDeficit(plan: plan, currentKg: 80, healthAnswer: LoseHealthCheck.none,
                                                          released: false),
                       "ohne Freigabe nie ein Minus über den Spielraum hinaus")
        // Nicht beantwortet oder „trifft zu“: auf den Spielraum, mit Grund.
        for answer in [nil, LoseHealthCheck.applies] as [String?] {
            let name = answer ?? "keine Antwort"
            XCTAssertFalse(EffectProtection.allowsHandDeficit(plan: plan, currentKg: 80, healthAnswer: answer, released: true),
                           "\(name): Minus nicht erlaubt")
            let raised = try XCTUnwrap(EffectProtection.handAdjusted(plan, currentKg: 80, healthAnswer: answer, released: true),
                                       "\(name): Ziel wird angehoben")
            XCTAssertEqual(raised.reason, .handHealth, "\(name): Grund Gesundheitsfrage")
            for day in try XCTUnwrap(raised.plan.dayTargets, "\(name): Tagesziele") {
                XCTAssertGreaterThanOrEqual(day.kcal, leeway - 0.5, "\(name): angehoben bis an den Spielraum")
            }
            XCTAssertGreaterThanOrEqual(EffectProtection.lowestHandKcal(plan: plan, currentKg: 80, maintenanceKcal: erhalt,
                                                                        healthAnswer: answer, released: true), leeway - 0.5,
                                        "\(name): Untergrenze des Reglers am Spielraum")
        }
        // Über der Altersgrenze des Abnehmens: ebenso. Mit dem Alter sinkt der Verbrauch, darum hier mehr als 10 Prozent
        // unter dem Verbrauch der älteren Person (sonst läge das Ziel im Spielraum und bliebe zu Recht).
        var olderBase = gain
        olderBase.age = LoseRules.maxAge + 1
        let erhaltOlder = GoalModes.maintenanceKcal(plan: olderBase, currentKg: 80)
        let leewayOlder = EffectProtection.leewayKcal(maintenanceKcal: erhaltOlder)
        let older = manual(olderBase, kcal: (erhaltOlder * 0.85).rounded())
        XCTAssertTrue(EffectProtection.handDeficit(older, currentKg: 80), "über 65: Ausgang mehr als 10 Prozent darunter")
        XCTAssertFalse(EffectProtection.allowsHandDeficit(plan: older, currentKg: 80, healthAnswer: LoseHealthCheck.none,
                                                          released: true),
                       "über 65: Minus nicht erlaubt")
        let aged = try XCTUnwrap(EffectProtection.handAdjusted(older, currentKg: 80, healthAnswer: LoseHealthCheck.none,
                                                               released: true),
                                 "über 65: Ziel wird angehoben")
        XCTAssertEqual(aged.reason, .handHealth, "über 65: Grund Gesundheitsfrage oder Alter")
        for day in try XCTUnwrap(aged.plan.dayTargets, "über 65: Tagesziele") {
            XCTAssertGreaterThanOrEqual(day.kcal, leewayOlder - 0.5, "über 65: angehoben bis an den Spielraum")
        }
        // Schutzfall: nie unter dem Verbrauch, auch nicht im Eingabebereich, mit und ohne Freigabe.
        var protected = plan
        protected.edCaution = true
        for released in [false, true] {
            let name = released ? "Schutzfall, freigegeben" : "Schutzfall, nicht freigegeben"
            let safe = try XCTUnwrap(EffectProtection.handAdjusted(protected, currentKg: 80, healthAnswer: LoseHealthCheck.none,
                                                                   released: released),
                                     "\(name): Ziel wird angehoben")
            XCTAssertEqual(safe.reason, .handProtected, "\(name): Grund Schutzfall")
            for day in try XCTUnwrap(safe.plan.dayTargets, "\(name): Tagesziele") {
                XCTAssertGreaterThanOrEqual(day.kcal, erhalt - 0.5, "\(name): auf den Verbrauch")
            }
            XCTAssertGreaterThanOrEqual(EffectProtection.manualKcalRange(plan: protected, dayKcal: erhalt - 400, currentKg: 80,
                                                                         healthAnswer: LoseHealthCheck.none,
                                                                         released: released).lowerBound,
                                        erhalt - 0.5, "\(name): Regler nie unter dem Verbrauch")
        }
        for reason in [SafetyNotice.Reason.handHealth, .handProtected] {
            XCTAssertNotEqual(T(SafetyNotice.textKey(reason)), SafetyNotice.textKey(reason), "Text für \(reason) fehlt")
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

    // MARK: Nachtrag 3 (Entscheid des Prüfers): Spielraum von 10 Prozent für von Hand gesetzte Ziele

    /// 1) Bis 10 Prozent unter dem Verbrauch zählt nicht als Abnehmen und wird nicht angehoben; Bremse und Untergrenze
    /// gelten trotzdem.
    func testLeewayUpTo10PercentIsNotLosingButBrakeAndFloorApply() throws {
        XCTAssertEqual(EffectProtection.handLeeway, 0.10, accuracy: 0.0001)
        let gain = GainPlan.make(from: answers("gain", weight: 80, target: 88))
        let erhalt = GoalModes.maintenanceKcal(plan: gain, currentKg: 80)
        let plan = manual(gain, kcal: (erhalt * 0.95).rounded())
        XCTAssertTrue(EffectProtection.handBelowExpenditure(plan, currentKg: 80))
        XCTAssertFalse(EffectProtection.handDeficit(plan, currentKg: 80))
        XCTAssertFalse(EffectProtection.actsLikeLosing(plan: plan, maintenanceKcal: erhalt), "im Spielraum kein Abnehmen")
        for released in [false, true] {
            for answer in [nil, LoseHealthCheck.none, LoseHealthCheck.applies] as [String?] {
                XCTAssertNil(EffectProtection.handAdjusted(plan, currentKg: 80, healthAnswer: answer, released: released))
            }
        }
        var cooperative = gain
        cooperative.style = .cooperative
        cooperative.kcalTarget = (erhalt * 0.95).rounded()
        XCTAssertNil(EffectProtection.handAdjusted(cooperative, currentKg: 80, healthAnswer: nil, released: false))
        // Bremse über 0,5 % je Woche gilt auch im Spielraum.
        XCTAssertTrue(EffectProtection.brakes(plan: plan, perWeek: -0.5, spanDays: 21, currentKg: 80))
        let now = Date()
        let check = try XCTUnwrap(WeeklyCheck.evaluate(plan: plan, weights: series(from: 80, perWeek: -0.5, now: now),
                                                       mealDates: [], now: now))
        XCTAssertTrue(check.fallingBrake)
        XCTAssertNotNil(EffectProtection.brakeRaised(plan, check: check))
        // Untergrenze gilt auch im Spielraum: Der Regler geht nie darunter.
        let range = EffectProtection.manualKcalRange(plan: plan, dayKcal: plan.dayTarget(weekday: 2).kcal, currentKg: 80,
                                                     healthAnswer: nil, released: false)
        XCTAssertGreaterThanOrEqual(range.lowerBound, EffectProtection.lowestKcal(plan: plan, currentKg: 80) - 0.5)
    }

    /// 2) Abnehmen nicht freigegeben: Der Regler geht nie tiefer als Verbrauch × 0,9 (und nie unter die Untergrenze),
    /// ohne Gesundheitsfrage; ein ruhiger Satz nennt den Grund.
    func testStepperStopsAt10PercentWhileLosingIsNotReleased() throws {
        for (goal, kg) in [("gain", 80.0), ("maintain", 80.0), ("maintain", 64.0)] {
            let base = GainPlan.make(from: answers(goal, weight: kg, target: goal == "gain" ? kg + 8 : nil))
            let erhalt = GoalModes.maintenanceKcal(plan: base, currentKg: kg)
            let plan = manual(base, kcal: erhalt)
            for answer in [nil, LoseHealthCheck.none, LoseHealthCheck.applies] as [String?] {
                XCTAssertFalse(EffectProtection.allowsHandDeficit(plan: plan, currentKg: kg, healthAnswer: answer, released: false))
                let low = EffectProtection.manualKcalRange(plan: plan, dayKcal: erhalt, currentKg: kg,
                                                           healthAnswer: answer, released: false).lowerBound
                XCTAssertGreaterThanOrEqual(low, erhalt * 0.9 - 0.5, "\(goal) \(kg)")
                XCTAssertGreaterThanOrEqual(low, KcalFloor.kcal(plan: plan, currentKg: kg) - 0.5, "\(goal) \(kg)")
                XCTAssertLessThan(low, erhalt * 0.9 + ProgramRules.kcalStep, "\(goal) \(kg): bis knapp an den Spielraum")
            }
        }
        for key in ["p9.program.leeway", "p9.program.protected"] { XCTAssertNotEqual(T(key), key) }
    }

    /// 3) Nach Freigabe: am Regler zuerst die Gesundheitsfrage, danach die Grenzen des Abnehmens.
    func testAfterReleaseHealthQuestionThenLosingLimits() throws {
        let gain = GainPlan.make(from: answers("gain", weight: 80, target: 88))
        let erhalt = GoalModes.maintenanceKcal(plan: gain, currentKg: 80)
        let leeway = EffectProtection.leewayKcal(maintenanceKcal: erhalt)
        let plan = manual(gain, kcal: erhalt)
        func low(_ answer: String?) -> Double {
            EffectProtection.manualKcalRange(plan: plan, dayKcal: erhalt, currentKg: 80, healthAnswer: answer,
                                             released: true).lowerBound
        }
        // Noch keine Antwort oder „trifft zu“: nur der Spielraum.
        XCTAssertGreaterThanOrEqual(low(nil), leeway - 0.5)
        XCTAssertGreaterThanOrEqual(low(LoseHealthCheck.applies), leeway - 0.5)
        // „Trifft nicht zu“: die Grenzen des Abnehmens (Tempo, Untergrenze), tiefer als der Spielraum.
        let losing = max(erhalt - LoseRules.deficit(pace: LoseRules.maxPace(weight: 80, heightCm: 180)),
                         EffectProtection.lowestKcal(plan: plan, currentKg: 80))
        XCTAssertLessThan(low(LoseHealthCheck.none), leeway)
        XCTAssertGreaterThanOrEqual(low(LoseHealthCheck.none), losing - 0.5)
        for key in ["p9.program.healthIntro", "p9.program.released", "all1.q.health.title", "all1.q.health.none",
                    "all1.q.health.applies"] {
            XCTAssertNotEqual(T(key), key)
        }
    }

    /// 4) Bestehende Pläne mehr als 10 Prozent darunter: einmal auf den Spielraum angehoben, mit eigenem Grund, nie still.
    func testExistingPlanBelowLeewayIsRaisedOnceWithReason() throws {
        let gain = GainPlan.make(from: answers("gain", weight: 80, target: 88))
        let erhalt = GoalModes.maintenanceKcal(plan: gain, currentKg: 80)
        let leeway = EffectProtection.leewayKcal(maintenanceKcal: erhalt)
        let plan = manual(gain, kcal: (erhalt * 0.85).rounded())
        XCTAssertTrue(EffectProtection.handDeficit(plan, currentKg: 80))
        let raised = try XCTUnwrap(EffectProtection.handAdjusted(plan, currentKg: 80, healthAnswer: LoseHealthCheck.none,
                                                                 released: false))
        XCTAssertEqual(raised.reason, .handLeeway)
        for day in try XCTUnwrap(raised.plan.dayTargets) {
            XCTAssertGreaterThanOrEqual(day.kcal, leeway - 0.5)
            XCTAssertLessThan(day.kcal, leeway + 10, "nur bis an die Grenze, nicht auf den Verbrauch")
        }
        XCTAssertFalse(EffectProtection.handDeficit(raised.plan, currentKg: 80))
        // Einmal: danach liegt der Plan im Spielraum und bleibt.
        XCTAssertNil(EffectProtection.handAdjusted(raised.plan, currentKg: 80, healthAnswer: LoseHealthCheck.none, released: false))
        // Kooperativ beim Halten: dasselbe für das Grundziel.
        var hold = GainPlan.make(from: answers("maintain", weight: 80))
        let erhaltHold = GoalModes.maintenanceKcal(plan: hold, currentKg: 80)
        hold.style = .cooperative
        hold.kcalTarget = (erhaltHold * 0.85).rounded()
        let coop = try XCTUnwrap(EffectProtection.handAdjusted(hold, currentKg: 80, healthAnswer: nil, released: false))
        XCTAssertEqual(coop.reason, .handLeeway)
        XCTAssertGreaterThanOrEqual(coop.plan.kcalTarget, EffectProtection.leewayKcal(maintenanceKcal: erhaltHold) - 0.5)
        // Der Grund hat einen eigenen Text, DE und EN, und wird angezeigt.
        let app = Bundle(for: PlanStore.self)
        var texts: [String] = []
        for lang in ["de", "en"] {
            let path = try XCTUnwrap(app.path(forResource: lang, ofType: "lproj"), lang)
            let bundle = try XCTUnwrap(Bundle(path: path), lang)
            let text = bundle.localizedString(forKey: SafetyNotice.textKey(.handLeeway), value: nil, table: nil)
            XCTAssertNotEqual(text, SafetyNotice.textKey(.handLeeway), lang)
            texts.append(text)
        }
        XCTAssertNotEqual(texts[0], texts[1])
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "P9LeewayNotice"))
        defaults.removePersistentDomain(forName: "P9LeewayNotice")
        SafetyNotice.save(raised.reason, defaults: defaults)
        XCTAssertEqual(SafetyNotice.current(defaults: defaults), .handLeeway)
        defaults.removePersistentDomain(forName: "P9LeewayNotice")
    }
}
