import XCTest
import PhotoCore
@testable import GainPlate

/// Alle drei Ziele (Entscheidung des Inhabers 3.12.2026): Muskeln aufbauen, Gewicht halten, abnehmen. Abnehmen mit
/// Schutzregeln: nie in einem Schutzfall, Ziel nie unter BMI 18,5, Tempo gedeckelt, Kalorienziel nie unter der
/// Untergrenze, keine Belohnung fürs Unterschreiten.
final class AllGoalsTests: XCTestCase {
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

    private func maintenance(_ plan: GainPlan) -> Double {
        GainPlan.bmr(sex: plan.sex, weight: plan.startWeight, heightCm: plan.heightCm, age: plan.age) * plan.activityFactor
    }

    // MARK: Fragebogen

    func testLosePlanStaysAboveTheFloorsAndBelowMaintenance() {
        let plan = GainPlan.make(from: answers("lose", weight: 90, target: 80))
        XCTAssertTrue(plan.isLosing)
        XCTAssertEqual(plan.targetWeight, 80)
        XCTAssertLessThan(plan.kcalTarget, maintenance(plan))
        let floor = GainPlan.bmr(sex: plan.sex, weight: 90, heightCm: 180, age: plan.age) * KcalFloor.standard.factor
        XCTAssertGreaterThanOrEqual(plan.kcalTarget, floor - 10)
        XCTAssertLessThan(plan.checkedPacePerWeek, 0)
        XCTAssertLessThanOrEqual(abs(plan.checkedPacePerWeek), LoseRules.maxPace)
        XCTAssertEqual(plan.totalGain, 10)
    }

    func testLoseTargetNeverBelowBMI185() {
        let plan = GainPlan.make(from: answers("lose", weight: 70, target: 45))
        XCTAssertGreaterThanOrEqual(GainPlan.bmi(weight: plan.targetWeight, heightCm: 180), 18.5)
        XCTAssertLessThan(plan.targetWeight, 70)
    }

    func testLoseIsNeverOfferedInProtectionOrNearUnderweight() {
        XCTAssertTrue(GainPlan.make(from: answers("lose", ed: "yes")).isMaintaining)
        XCTAssertTrue(GainPlan.make(from: answers("lose", ed: "skip")).isMaintaining)
        // BMI 18,7: kein Kilo Abstand mehr zu BMI 18,5.
        XCTAssertTrue(GainPlan.make(from: answers("lose", weight: 60.5, height: 180)).isMaintaining)
    }

    func testMaintainPlanHoldsTheCurrentWeight() {
        let plan = GainPlan.make(from: answers("maintain", weight: 75, target: 80))
        XCTAssertTrue(plan.isMaintaining)
        XCTAssertEqual(plan.targetWeight, 75)
        XCTAssertEqual(plan.checkedPacePerWeek, 0)
        XCTAssertEqual(plan.kcalTarget, (maintenance(plan) / 10).rounded() * 10, accuracy: 10)
    }

    func testGainPlansStayAsBefore() {
        let plan = GainPlan.make(from: answers("gain", weight: 65, target: 75))
        XCTAssertEqual(plan.currentPhase, .gain)
        XCTAssertGreaterThan(plan.kcalTarget, maintenance(plan))
        XCTAssertGreaterThan(plan.checkedPacePerWeek, 0)
    }

    // MARK: Phasen

    func testStartLosingIsBlockedInProtectionAndEndLosingNeverLowers() {
        var protected = GainPlan.make(from: answers("gain", weight: 80, target: 85))
        protected.edCaution = true
        XCTAssertEqual(GoalModes.startLosing(protected, maintenanceKcal: 2600, currentKg: 80), protected)

        let gain = GainPlan.make(from: answers("gain", weight: 80, target: 85))
        let losing = GoalModes.startLosing(gain, maintenanceKcal: 2600, currentKg: 80)
        XCTAssertTrue(losing.isLosing)
        XCTAssertLessThan(losing.targetWeight, 80)
        XCTAssertLessThan(losing.kcalTarget, 2600)
        let held = GoalModes.endLosing(losing, maintenanceKcal: 2600)
        XCTAssertTrue(held.isMaintaining)
        XCTAssertGreaterThanOrEqual(held.kcalTarget, losing.kcalTarget)
    }

    func testProtectionTurnsLosingIntoHoldingOnLoad() {
        var plan = GainPlan.make(from: answers("lose", weight: 90, target: 80))
        plan.edCaution = true
        let loaded = GoalModes.leavingDefineIfProtected(plan)
        XCTAssertEqual(loaded?.isMaintaining, true)
        XCTAssertGreaterThanOrEqual(loaded?.kcalTarget ?? 0, plan.kcalTarget)
    }

    // MARK: Ziel und Tempo, Etappen

    func testFasterLossLowersKcalButNeverBelowTheFloor() {
        let plan = GainPlan.make(from: answers("lose", weight: 90, target: 80))
        let faster = GoalChange.preview(plan: plan, targetWeight: 80, pace: 0.5, currentKg: 90)
        XCTAssertLessThanOrEqual(faster.kcalTarget, plan.kcalTarget)
        let tooFast = GoalChange.preview(plan: plan, targetWeight: 80, pace: 2, currentKg: 90)
        XCTAssertEqual(tooFast.pace, LoseRules.maxPace)
        XCTAssertGreaterThanOrEqual(tooFast.kcalTarget, KcalFloor.kcal(plan: plan, currentKg: 90))
        let range = GoalLimits.targetRange(plan: plan, currentKg: 90)
        XCTAssertLessThan(range.upperBound, 90)
        XCTAssertGreaterThanOrEqual(GainPlan.bmi(weight: range.lowerBound, heightCm: 180), 18.5)
        XCTAssertGreaterThan(faster.weeks, 0)
    }

    func testMilestonesAndProgressPointDownWhenLosing() {
        let plan = GainPlan.make(from: answers("lose", weight: 90, target: 80))
        XCTAssertEqual(InsightMath.goalProgress(plan: plan, trendKg: 85) ?? 0, 0.5, accuracy: 0.01)
        let stages = plan.milestones(currentWeight: 86)
        XCTAssertEqual(stages.last?.weight, 80)
        XCTAssertTrue(stages.first?.reached ?? false)
        XCTAssertFalse(stages.last?.reached ?? true)
    }

    // MARK: Keine Belohnung fürs Wenig-Essen

    func testNoEatMoreNudgesOrCelebrationOutsideBuilding() {
        let losing = GainPlan.make(from: answers("lose", weight: 90, target: 80))
        let holding = GainPlan.make(from: answers("maintain", weight: 75))
        let gaining = GainPlan.make(from: answers("gain", weight: 65, target: 75))
        XCTAssertFalse(Protection.allowsEatMoreNudges(plan: losing))
        XCTAssertFalse(Protection.allowsEatMoreNudges(plan: holding))
        XCTAssertTrue(Protection.allowsEatMoreNudges(plan: gaining))
        XCTAssertFalse(Protection.allowsGoalCelebration(plan: losing))
        XCTAssertTrue(Protection.allowsGoalCelebration(plan: gaining))
    }

    func testTargetDaysMeanCloseToTheTargetWhenLosing() {
        let plan = GainPlan.make(from: answers("lose", weight: 90, target: 80))
        let now = Date()
        let calendar = Calendar.current
        let target = plan.kcalTarget(on: now)
        let day1 = calendar.date(byAdding: .day, value: -1, to: now)!
        let day2 = calendar.date(byAdding: .day, value: -2, to: now)!
        let meals = [Meal(date: day1, name: "a", kcal: target * 0.98, protein: 100),
                     Meal(date: day2, name: "b", kcal: target * 0.5, protein: 40)]
        let summary = PeriodSummary.make(meals: meals, plan: plan, days: 7, now: now)
        XCTAssertEqual(summary.reachedDays, 1, "Viel zu wenig essen zählt nie als „im Ziel“.")
    }

    func testBudgetIdeasOnlyWhatStillFits() {
        let ideas = TodayIdeas.pick(own: [], list: FillUpFood.all, remainingKcal: 200, withinBudget: true)
        XCTAssertTrue(ideas.allSatisfy { $0.kcal <= 200 })
        XCTAssertFalse(ideas.contains { $0.name == T("fill.oil") })
    }

    // MARK: Wochen-Abgleich

    func testWeeklyCheckWhileLosingNeverGoesBelowTheFloor() throws {
        let plan = GainPlan.make(from: answers("lose", weight: 90, target: 80))
        let now = Date()
        let entries = stride(from: 21, through: 0, by: -3).map { d -> (date: Date, kg: Double) in
            (date: now.addingTimeInterval(Double(-d) * 86_400), kg: 90)
        }
        let mealDates = (0..<22).compactMap { Calendar.current.date(byAdding: .day, value: -$0, to: now) }
        let check = try XCTUnwrap(WeeklyCheck.evaluate(plan: plan, weights: entries, mealDates: mealDates, now: now))
        XCTAssertEqual(check.plannedPerWeek, -plan.weeklyGainKg, accuracy: 0.001)
        XCTAssertLessThanOrEqual(check.newTarget, plan.kcalTarget)
        XCTAssertGreaterThanOrEqual(check.newTarget, KcalFloor.kcal(plan: plan, currentKg: 90))
    }

    // MARK: Auflagen des Prüfers (3.12.2026)

    func testStartOnlyFromBMI20AgeAndHealthCheck() {
        XCTAssertTrue(GainPlan.make(from: answers("lose", weight: 63, height: 180)).isMaintaining, "BMI 19,4")
        var old = answers("lose", weight: 90, target: 80)
        old.values["birthYear"] = String(Calendar.current.component(.year, from: .now) - 70)
        XCTAssertTrue(GainPlan.make(from: old).isMaintaining, "über 65")
        var health = answers("lose", weight: 90, target: 80)
        health.values["loseHealth"] = LoseHealthCheck.applies
        XCTAssertTrue(GainPlan.make(from: health).isMaintaining, "Gesundheits-Abfrage trifft zu")
        health.values["loseHealth"] = LoseHealthCheck.none
        XCTAssertTrue(GainPlan.make(from: health).isLosing)
    }

    func testSlowPaceBelowBMI22() {
        let plan = GainPlan.make(from: answers("lose", weight: 70, target: 65))
        XCTAssertTrue(plan.isLosing)
        XCTAssertEqual(plan.weeklyGainKg, LoseRules.slowMaxPace, accuracy: 0.001)
    }

    func testLosingEndsAtTheGoalOrBelowBMI185AndSlowsDownBelowBMI22() throws {
        let plan = GainPlan.make(from: answers("lose", weight: 90, target: 80))
        let atGoal = try XCTUnwrap(LoseRules.adjusted(plan, trendKg: 80))
        XCTAssertTrue(atGoal.isMaintaining)
        XCTAssertGreaterThanOrEqual(atGoal.kcalTarget, plan.kcalTarget)
        let under = try XCTUnwrap(LoseRules.adjusted(plan, trendKg: 55))
        XCTAssertTrue(under.isMaintaining)
        XCTAssertTrue(under.lowBMI, "unter BMI 17,5 kommt der Schutzfall dazu")
        var low = plan
        low.targetWeight = 62
        let slower = try XCTUnwrap(LoseRules.adjusted(low, trendKg: 70))
        XCTAssertEqual(slower.weeklyGainKg, LoseRules.slowMaxPace, accuracy: 0.001)
        XCTAssertGreaterThan(slower.kcalTarget, low.kcalTarget)
        XCTAssertNil(LoseRules.adjusted(plan, trendKg: 88))
    }

    func testTooFastLossRaisesAndNamesMedicalAdvice() throws {
        let plan = GainPlan.make(from: answers("lose", weight: 90, target: 80))
        let now = Date()
        let entries = stride(from: 21, through: 0, by: -3).map { d -> (date: Date, kg: Double) in
            (date: now.addingTimeInterval(Double(-d) * 86_400), kg: 90 - 1.2 * Double(21 - d) / 7)
        }
        let mealDates = (0..<22).compactMap { Calendar.current.date(byAdding: .day, value: -$0, to: now) }
        let check = try XCTUnwrap(WeeklyCheck.evaluate(plan: plan, weights: entries, mealDates: mealDates, now: now))
        XCTAssertTrue(check.fastLoss)
        XCTAssertGreaterThan(check.newTarget, plan.kcalTarget)
        XCTAssertEqual(check.kind, .raise)
    }

    /// Schutzregel (Prüfer 3.12.2026): zu schnelle Abnahme hebt das Ziel selbst an, auch bei gesperrtem Ziel, ohne Knopf.
    func testTooFastLossRaisesByItselfEvenWhenLocked() throws {
        let plan = GainPlan.make(from: answers("lose", weight: 90, target: 80))
        let now = Date()
        let fast = stride(from: 21, through: 0, by: -3).map { d -> (date: Date, kg: Double) in
            (date: now.addingTimeInterval(Double(-d) * 86_400), kg: 90 - 1.2 * Double(21 - d) / 7)
        }
        let locked = GoalModes.setLocked(true, plan)
        let check = try XCTUnwrap(WeeklyCheck.evaluate(plan: locked, weights: fast, mealDates: [], now: now))
        XCTAssertEqual(check.kind, .locked)
        XCTAssertGreaterThanOrEqual(check.safetyRaiseKcal, 50)
        let raised = try XCTUnwrap(LoseRules.fastLossRaised(locked, check: check))
        XCTAssertEqual(raised.kcalTarget, locked.kcalTarget + check.safetyRaiseKcal, accuracy: 0.5)
        XCTAssertTrue(raised.isLosing)
        // Ruhige Abnahme: nichts anzuheben.
        let calm = stride(from: 21, through: 0, by: -3).map { d -> (date: Date, kg: Double) in
            (date: now.addingTimeInterval(Double(-d) * 86_400), kg: 90 - 0.4 * Double(21 - d) / 7)
        }
        let calmCheck = try XCTUnwrap(WeeklyCheck.evaluate(plan: plan, weights: calm, mealDates: [], now: now))
        XCTAssertNil(LoseRules.fastLossRaised(plan, check: calmCheck))
        // Höchstens einmal je Woche, danach zeigt der Abgleich den Grund statt eines Knopfs.
        let defaults = UserDefaults(suiteName: "fast-raise-\(UUID().uuidString)")!
        FastLossRaiseNote.save(FastLossRaiseNote(date: now, deltaKcal: 250, newTarget: 2600), defaults: defaults)
        let note = try XCTUnwrap(FastLossRaiseNote.load(defaults: defaults))
        XCTAssertTrue(note.isRecent(now: now.addingTimeInterval(6 * 86_400)))
        XCTAssertFalse(note.isRecent(now: now.addingTimeInterval(8 * 86_400)))
        XCTAssertNotEqual(T("all1.weekly.raised", "250", "2600"), "all1.weekly.raised")
    }

    func testFixedFloorPerSex() {
        var plan = GainPlan.make(from: answers("lose", weight: 90, target: 80))
        plan.sex = .female
        plan.heightCm = 150
        plan.age = 60
        XCTAssertGreaterThanOrEqual(KcalFloor.kcal(plan: plan, currentKg: 45), 1200)
        plan.sex = .male
        XCTAssertGreaterThanOrEqual(KcalFloor.kcal(plan: plan, currentKg: 45), 1500)
    }

    func testCalmHintAfterThreeDaysUnderTheFloor() {
        let plan = GainPlan.make(from: answers("lose", weight: 90, target: 80))
        let now = Date()
        let calendar = Calendar.current
        let days = (1...3).map { calendar.date(byAdding: .day, value: -$0, to: calendar.startOfDay(for: now))!.addingTimeInterval(12 * 3600) }
        let meals = days.map { Meal(date: $0, name: "x", kcal: 600, protein: 30) }
        // Paket P9 (G-A11): so wenig zählt nur, wenn der Tag als vollständig bestätigt ist, sonst ist er vermutlich lückenhaft.
        XCTAssertFalse(LoseRules.showsUnderFloorHint(plan: plan, meals: meals, marks: [:], currentKg: 90, now: now))
        var confirmed: [String: Bool] = [:]
        for day in days { confirmed[DayCompleteness.dayKey(day)] = true }
        XCTAssertTrue(LoseRules.showsUnderFloorHint(plan: plan, meals: meals, marks: confirmed, currentKg: 90, now: now))
        var marks = confirmed
        marks[DayCompleteness.dayKey(days[0])] = false
        XCTAssertFalse(LoseRules.showsUnderFloorHint(plan: plan, meals: meals, marks: marks, currentKg: 90, now: now),
                       "unvollständig markierte Tage zählen nicht")
    }

    func testProtectionPlusWishToLoseShowsTheCalmViewWithoutTargets() {
        for ed in ["yes", "skip"] {
            let plan = GainPlan.make(from: answers("lose", weight: 90, target: 80, ed: ed))
            XCTAssertFalse(plan.isLosing)
            XCTAssertGreaterThanOrEqual(plan.kcalTarget, (maintenance(plan) / 10).rounded() * 10 - 10, "kein Defizit")
            let gate = GateState(status: CareStatus.current(plan: plan), fewNumbersChosen: false)
            XCTAssertTrue(gate.protection)
            XCTAssertFalse(ProtectionGate.showsNumbers(.planHeader, gate))
        }
        let thin = GainPlan.make(from: answers("lose", weight: 55, height: 180))
        XCTAssertFalse(thin.isLosing)
        XCTAssertFalse(ProtectionGate.showsNumbers(.planHeader, GateState(status: CareStatus.current(plan: thin),
                                                                          fewNumbersChosen: false)))
    }

    func testTextsExistInBothLanguages() {
        for key in ["all1.q.goal.maintain", "all1.q.goal.lose", "all1.lose.title", "all1.lose.d", "all1.lose.limits",
                    "all1.lose.start", "all1.lose.hold", "all1.phase.now.lose", "all1.status.lose", "all1.badge.lose",
                    "all1.plan.words.lose", "all1.goal.target.range", "all1.goal.kcal.d", "all1.goal.capped",
                    "all1.head.state.build", "all1.history.loseLine", "all1.weekly.fastLoss", "all1.q.health.title",
                    "all1.lose.doctor", "all1.under.title", "all1.under.d", "all1.dash.full", "all1.lose.age",
                    "all1.g29.purpose", "all1.ended.title", "all1.ended.goal", "all1.ended.floor", "all1.ended.change",
                    "all1.ended.ok"] {
            XCTAssertNotEqual(T(key), key, key)
        }
    }

    func testAutomaticEndNamesItsReasonCalmly() {
        let plan = GainPlan.make(from: answers("lose", weight: 90, target: 80))
        XCTAssertEqual(LoseRules.endReason(plan, trendKg: 80), .goal)
        XCTAssertEqual(LoseRules.endReason(plan, trendKg: 55), .floor, "Untergrenze geht vor dem Zielgewicht")
        XCTAssertNil(LoseRules.endReason(plan, trendKg: 85))
        let defaults = UserDefaults(suiteName: "lose-ended-\(UUID().uuidString)")!
        LoseEndedNotice.save(.goal, defaults: defaults)
        XCTAssertEqual(LoseEndedNotice.current(defaults: defaults), .goal)
        // Ruhig, ohne Feier und Lob (Prüfer 3.12.2026, Punkt d).
        for reason in [LoseRules.EndReason.goal, .floor] {
            let text = T(LoseEndedNotice.textKey(reason)).lowercased()
            for word in ["glückwunsch", "geschafft", "super", "toll", "stolz", "congrat", "well done", "great", "proud", "🎉"] {
                XCTAssertFalse(text.contains(word), "\(reason): \(word)")
            }
        }
    }

    func testRefusalTextsSayNotHereInsteadOfWithDoctor() {
        for key in ["all1.lose.health.flagged", "all1.lose.age"] {
            XCTAssertFalse(T(key).contains("Begleitung"), key)
            XCTAssertFalse(T(key).contains("medical support"), key)
        }
    }

    /// „Was passt heute noch?“: leichte, eiweißreiche Ideen, nie über dem Rest, Ausschlüsse beachtet.
    func testWhatStillFitsUsesLightIdeasOnly() {
        for remaining in stride(from: 80.0, through: 400, by: 20) {
            let list = FillUpFood.budgetRanked(remainingKcal: remaining)
            XCTAssertTrue(list.allSatisfy { $0.kcal <= remaining }, "\(remaining)")
            XCTAssertTrue(list.allSatisfy { $0.protein / $0.kcal >= 0.05 })
            XCTAssertTrue(list.allSatisfy { $0.id.hasPrefix("light.") })
        }
        XCTAssertTrue(FillUpFood.budgetRanked(remainingKcal: 60).isEmpty)
        let plant = FillUpFood.budgetRanked(remainingKcal: 300, excluding: [.dairy, .eggs, .fish, .meat])
        // „light.soyyoghurt“ ist entfallen (keine USDA-Werte für Sojajoghurt, Messlatte Nr. 38).
        XCTAssertEqual(Set(plant.map(\.id)), ["light.edamame"])
        XCTAssertNil(FillUpFood.find("light.soyyoghurt"))
        // Alle sieben leichten Ideen kommen mit Werten aus Ingredients.json (keine fehlt still).
        XCTAssertEqual(FillUpFood.light.map(\.id), FillUpFood.lightIDs.map { $0.id })
        XCTAssertNotNil(FillUpFood.find("light.tuna"))
        XCTAssertNotNil(FillUpFood.find("shake"))
        let ideas = TodayIdeas.pick(own: [], list: FillUpFood.budgetRanked(remainingKcal: 200), remainingKcal: 200,
                                    withinBudget: true)
        XCTAssertFalse(ideas.isEmpty)
        XCTAssertTrue(ideas.allSatisfy { $0.kcal <= 200 })
        for food in FillUpFood.light { XCTAssertNotEqual(food.name, food.id, food.id) }
        XCTAssertNotEqual(T("all1.ideas.fits"), "all1.ideas.fits")
    }
}
