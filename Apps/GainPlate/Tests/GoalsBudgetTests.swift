import XCTest
import PhotoCore
@testable import GainPlate

/// Ziele, Wochenbudget, Abgleich-Einstellungen, Verbrauch-Wahl und Rückblick (Abgleich MacroFactor Nr. 10, 14,
/// 119–151). Reine Rechnungen mit festem Datum.
final class GoalsBudgetTests: XCTestCase {
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return c
    }

    /// Montag, 30.11.2026, mittags.
    private func monday() throws -> Date {
        try XCTUnwrap(cal.date(from: DateComponents(year: 2026, month: 11, day: 30, hour: 12)))
    }

    private func day(_ offset: Int, hour: Int = 12) throws -> Date {
        let base = try monday()
        let d = try XCTUnwrap(cal.date(byAdding: .day, value: offset, to: cal.startOfDay(for: base)))
        return try XCTUnwrap(cal.date(bySettingHour: hour, minute: 0, second: 0, of: d))
    }

    private func plan(goal: String = "gain", weight: String = "66", ed: String = "no", height: String = "182") -> GainPlan {
        let year = Calendar.current.component(.year, from: .now) - 25
        return GainPlan.make(from: OnboardingAnswers(values: [
            "goal": goal, "sex": "male", "birthYear": String(year), "height": height,
            "weight": weight, "target": "74", "edHistory": ed
        ]), now: Date(timeIntervalSince1970: 0))
    }

    private var longAgo: Date { Date(timeIntervalSince1970: 0) }

    private func weekTotal(_ p: GainPlan) throws -> Double {
        try (0..<7).reduce(0.0) { sum, offset in sum + p.kcalTarget(on: try day(offset), calendar: cal) }
    }

    private func flatLimits(_ base: Double = 3000) -> [ClosedRange<Double>] {
        WeekBudget.limits(dayBase: Array(repeating: base, count: 7))
    }

    // MARK: Wochenbudget

    /// Verschieben ändert die Tage, aber nie die Summe der Woche, auch mit Trainingstag-Zuschlag.
    func testShiftKeepsTheWeeklySum() throws {
        var p = plan()
        p.trainingWeekdays = [2, 4, 6]
        p.trainingExtraKcal = 250
        let before = try weekTotal(p)
        p.weekShift = WeekBudget.preset(.weekend, amount: 300, trainingWeekdays: [], limits: flatLimits())
        p.weekShiftSince = longAgo
        XCTAssertEqual(try weekTotal(p), before, accuracy: 0.5)
        // Samstag (Tag 5) bekommt 300 mehr, Dienstag (Tag 1) 120 weniger.
        let saturday = try day(5)
        let tuesday = try day(1)
        var even = p
        even.weekShift = nil
        XCTAssertEqual(p.kcalTarget(on: saturday, calendar: cal), even.kcalTarget(on: saturday, calendar: cal) + 300)
        XCTAssertEqual(p.kcalTarget(on: tuesday, calendar: cal), even.kcalTarget(on: tuesday, calendar: cal) - 120)
        // Im geführten Stil geht die Verschiebung in die Kohlenhydrate, Eiweiß und Fett bleiben.
        XCTAssertEqual(p.proteinTarget(on: saturday, calendar: cal), even.proteinTarget(on: saturday, calendar: cal))
        XCTAssertEqual(p.fatTarget(on: saturday, calendar: cal), even.fatTarget(on: saturday, calendar: cal))
        XCTAssertEqual(p.carbsTarget(on: saturday, calendar: cal), even.carbsTarget(on: saturday, calendar: cal) + 75)
    }

    func testCooperativeShiftKeepsSumToo() throws {
        var p = plan()
        p.setStyle(.cooperative, now: longAgo)
        let before = try weekTotal(p)
        p.weekShift = WeekBudget.preset(.training, amount: 200, trainingWeekdays: [2, 4], limits: flatLimits())
        p.weekShiftSince = longAgo
        XCTAssertEqual(try weekTotal(p), before, accuracy: 0.5)
        XCTAssertEqual(p.kcalTarget(on: try monday(), calendar: cal), p.kcalTarget + 200)
    }

    /// Ohne Verschiebung (alte Pläne) bleibt alles wie bisher.
    func testNoShiftChangesNothing() throws {
        let p = plan()
        XCTAssertNil(p.weekShift)
        XCTAssertEqual(p.budgetShift(on: try monday(), calendar: cal), 0)
        XCTAssertEqual(p.kcalTarget(on: try monday(), calendar: cal), p.kcalTarget)
        XCTAssertFalse(p.usesWeekShift)
    }

    /// Manuelles Programm, Schutzfall und Tage vor `weekShiftSince`: keine Verschiebung.
    func testShiftIgnoredInManualProtectionAndBeforeStart() throws {
        let shift = WeekBudget.preset(.weekend, amount: 300, trainingWeekdays: [], limits: flatLimits())
        var manual = plan()
        manual.setStyle(.manual, now: longAgo)
        manual.weekShift = shift
        XCTAssertEqual(manual.budgetShift(on: try day(5), calendar: cal), 0)

        for (weight, ed) in [("50", "no"), ("66", "yes")] {
            var protected = plan(weight: weight, ed: ed)
            XCTAssertTrue(Protection(plan: protected).isActive)
            protected.weekShift = shift
            XCTAssertEqual(protected.budgetShift(on: try day(5), calendar: cal), 0)
            XCTAssertFalse(Protection.allowsBudgetShift(plan: protected))
        }

        var later = plan()
        later.weekShift = shift
        later.weekShiftSince = try day(3)
        XCTAssertEqual(later.budgetShift(on: try day(-2), calendar: cal), 0, "Verlauf wird nicht umgeschrieben")
        XCTAssertEqual(later.budgetShift(on: try day(5), calendar: cal), 300)
    }

    func testAdjustingOneDayBalancesTheOthers() {
        let limits = flatLimits()
        let one = WeekBudget.adjusting(nil, weekday: 7, by: 300, limits: limits)
        XCTAssertEqual(one.reduce(0, +), 0)
        XCTAssertEqual(one[6], 300)
        XCTAssertEqual(one[0], -50)
        var many: [Double]? = nil
        for _ in 0..<20 { many = WeekBudget.adjusting(many, weekday: 7, by: 50, limits: limits) }
        let capped = many ?? []
        XCTAssertEqual(capped[6], WeekBudget.maxShift, "höchstens 600 mehr")
        XCTAssertEqual(capped.reduce(0, +), 0)
        for value in capped { XCTAssertTrue((-WeekBudget.maxShift...WeekBudget.maxShift).contains(value)) }
    }

    /// Kein Tag fällt unter 1.500 kcal: ein knapper Tag gibt nur so viel ab, wie er hat.
    func testLowDayKeepsItsFloor() {
        var base = Array(repeating: 3000.0, count: 7)
        base[1] = 1700 // Montag
        let limits = WeekBudget.limits(dayBase: base)
        let shifts = WeekBudget.preset(.weekend, amount: 600, trainingWeekdays: [], limits: limits)
        XCTAssertEqual(shifts.reduce(0, +), 0)
        XCTAssertGreaterThanOrEqual(base[1] + shifts[1], WeekBudget.minDayKcal)
        XCTAssertEqual(shifts[6], 600)
        XCTAssertEqual(shifts[0], 600)
    }

    func testOldPlanJSONHasNoShift() throws {
        let data = try JSONEncoder().encode(plan())
        var json = try XCTUnwrap(String(data: data, encoding: .utf8))
        json = json.replacingOccurrences(of: "\"weekShift\":null,", with: "")
        let back = try JSONDecoder().decode(GainPlan.self, from: Data(json.utf8))
        XCTAssertNil(back.weekShift)
        var shifted = plan()
        shifted.weekShift = WeekBudget.preset(.weekend, amount: 300, trainingWeekdays: [], limits: flatLimits())
        let again = try JSONDecoder().decode(GainPlan.self, from: JSONEncoder().encode(shifted))
        XCTAssertEqual(again.weekShift, shifted.weekShift)
    }

    // MARK: Ziel und Tempo

    func testTargetIsCappedAtBMI27() {
        let p = plan()
        let preview = GoalChange.preview(plan: p, targetWeight: 120, pace: p.weeklyGainKg, currentKg: 66)
        XCTAssertEqual(preview.targetWeight, 89)
        XCTAssertTrue(preview.targetCapped)
        XCTAssertLessThanOrEqual(GainPlan.bmi(weight: preview.targetWeight, heightCm: 182), 27)
        let low = GoalChange.preview(plan: p, targetWeight: 50, pace: p.weeklyGainKg, currentKg: 68)
        XCTAssertGreaterThan(low.targetWeight, 68, "Ziel liegt immer über dem aktuellen Gewicht")
    }

    /// 0,1 kg mehr je Woche sind etwa 110 kcal mehr am Tag; Eiweiß und Fett bleiben.
    func testPaceChangeMovesKcal() {
        let p = plan()
        XCTAssertEqual(p.weeklyGainKg, 0.4)
        let preview = GoalChange.preview(plan: p, targetWeight: p.targetWeight, pace: 0.5, currentKg: 66)
        XCTAssertEqual(preview.deltaKcal, 110)
        XCTAssertTrue(preview.paceRecommended)
        let applied = GoalChange.apply(preview, to: p, currentKg: 66, restart: false)
        XCTAssertEqual(applied.kcalTarget, p.kcalTarget + 110)
        XCTAssertEqual(applied.weeklyGainKg, 0.5)
        XCTAssertEqual(applied.proteinTarget, p.proteinTarget)
        XCTAssertEqual(applied.fatTarget, p.fatTarget)
        XCTAssertGreaterThan(applied.carbsTarget, p.carbsTarget)
        XCTAssertEqual(applied.startDate, p.startDate)
        // Tempo bleibt in den Grenzen.
        XCTAssertEqual(GoalChange.preview(plan: p, targetWeight: 74, pace: 2, currentKg: 66).pace, GoalLimits.paceRange.upperBound)
        XCTAssertFalse(GoalChange.preview(plan: p, targetWeight: 74, pace: 0.6, currentKg: 66).paceRecommended)
    }

    /// Schutzfall: Tempo nur ruhig, kcal ändern sich nie von selbst; der Schutz bleibt auch beim Neustart.
    func testProtectionKeepsKcalAndCapsPace() {
        for (weight, ed) in [("50", "no"), ("66", "yes")] {
            let p = plan(weight: weight, ed: ed)
            let preview = GoalChange.preview(plan: p, targetWeight: p.targetWeight, pace: 0.6, currentKg: p.startWeight)
            XCTAssertEqual(preview.pace, GoalLimits.calmMaxPace)
            XCTAssertEqual(preview.deltaKcal, 0)
            let applied = GoalChange.apply(preview, to: p, currentKg: p.startWeight + 1, restart: true)
            XCTAssertEqual(applied.kcalTarget, p.kcalTarget)
            XCTAssertEqual(applied.lowBMI, p.lowBMI)
            XCTAssertEqual(applied.edCaution, p.edCaution)
            XCTAssertTrue(Protection(plan: applied).isActive)
        }
    }

    func testManualProgramKeepsKcal() {
        var p = plan()
        p.setStyle(.manual, now: longAgo)
        let preview = GoalChange.preview(plan: p, targetWeight: 74, pace: 0.55, currentKg: 66)
        XCTAssertEqual(preview.deltaKcal, 0)
        XCTAssertEqual(GoalChange.apply(preview, to: p, currentKg: 66, restart: false).kcalTarget, p.kcalTarget)
    }

    func testRestartCountsFromToday() {
        let p = plan()
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let preview = GoalChange.preview(plan: p, targetWeight: 76, pace: p.weeklyGainKg, currentKg: 70, now: now)
        let applied = GoalChange.apply(preview, to: p, currentKg: 70, restart: true, now: now)
        XCTAssertEqual(applied.startWeight, 70)
        XCTAssertEqual(applied.startDate, now)
        XCTAssertEqual(applied.targetWeight, 76)
        XCTAssertEqual(applied.totalGain, 6)
        XCTAssertEqual(preview.weeks, 15)
    }

    // MARK: Zielverlauf

    func testHistoryKinds() {
        let p = plan()
        XCTAssertEqual(GoalHistory.kind(old: nil, new: p), .newPlan)
        XCTAssertNil(GoalHistory.kind(old: p, new: p))
        XCTAssertNil(GoalHistory.kind(old: p, new: nil))
        var goal = p
        goal.targetWeight = 76
        XCTAssertEqual(GoalHistory.kind(old: p, new: goal), .goal)
        var kcal = p
        kcal.kcalTarget += 100
        XCTAssertEqual(GoalHistory.kind(old: p, new: kcal), .kcal)
        XCTAssertEqual(GoalHistory.kind(old: p, new: kcal, reason: .weeklyCheck), .weeklyCheck)
        var budget = p
        budget.weekShift = WeekBudget.zero()
        XCTAssertEqual(GoalHistory.kind(old: p, new: budget), .budget)
    }

    /// Schnelles Antippen derselben Sache wird ein Eintrag; die Werte „davor“ bleiben die vom Anfang.
    func testHistoryMergesQuickSteps() {
        let p = plan()
        let t0 = Date(timeIntervalSince1970: 1_800_000_000)
        var a = p
        a.kcalTarget += 50
        var b = a
        b.kcalTarget += 50
        var list = GoalHistory.appending(GoalRecord(date: t0, kind: .kcal, plan: a, before: p), to: [])
        list = GoalHistory.appending(GoalRecord(date: t0.addingTimeInterval(20), kind: .kcal, plan: b, before: a), to: list)
        XCTAssertEqual(list.count, 1)
        XCTAssertEqual(list[0].fromKcalTarget, p.kcalTarget)
        XCTAssertEqual(list[0].kcalTarget, p.kcalTarget + 100)
        list = GoalHistory.appending(GoalRecord(date: t0.addingTimeInterval(1000), kind: .kcal, plan: b, before: b), to: list)
        XCTAssertEqual(list.count, 2)
        list = GoalHistory.appending(GoalRecord(date: t0.addingTimeInterval(1010), kind: .goal, plan: b, before: b), to: list)
        XCTAssertEqual(list.count, 3)
        XCTAssertEqual(GoalHistory.display(list, plan: p).first?.kind, .goal, "neueste zuerst")
        XCTAssertEqual(GoalHistory.display([], plan: p).first?.kind, .newPlan)
    }

    func testHistoryStoresLocally() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "gx.history.test"))
        defaults.removePersistentDomain(forName: "gx.history.test")
        let p = plan()
        GoalHistory.note(old: nil, new: p, reason: nil, defaults: defaults)
        var q = p
        q.weeklyGainKg = 0.3
        GoalHistory.note(old: p, new: q, reason: nil, defaults: defaults)
        let list = GoalHistory.load(defaults: defaults)
        XCTAssertEqual(list.map(\.kind), [.newPlan, .pace])
        XCTAssertEqual(list.last?.fromWeeklyGainKg, 0.4)
        defaults.removePersistentDomain(forName: "gx.history.test")
    }

    // MARK: Wochen-Abgleich einstellen

    func testFixedWeekdaySchedule() throws {
        let handled = try monday().timeIntervalSince1970
        let sunday = WeeklyCheckSettings(weekday: 1)
        XCTAssertEqual(sunday.nextDue(lastHandled: handled, calendar: cal), cal.startOfDay(for: try day(6)))
        XCTAssertFalse(sunday.isDue(lastHandled: handled, now: try day(5), calendar: cal))
        XCTAssertTrue(sunday.isDue(lastHandled: handled, now: try day(6, hour: 8), calendar: cal))
        XCTAssertEqual(sunday.daysUntilDue(lastHandled: handled, now: try day(2), calendar: cal), 4)
        // Donnerstag wäre nach drei Tagen zu früh: dann der Donnerstag danach.
        let thursday = WeeklyCheckSettings(weekday: 5)
        XCTAssertEqual(thursday.nextDue(lastHandled: handled, calendar: cal), cal.startOfDay(for: try day(10)))
        // Ohne festen Tag wie bisher: sieben Tage.
        let auto = WeeklyCheckSettings()
        XCTAssertEqual(auto.isDue(lastHandled: handled, now: try day(6)), WeeklyCheck.isDue(lastHandled: handled, now: try day(6)))
        XCTAssertTrue(auto.isDue(lastHandled: 0))
    }

    func testSettingsDecodeWithDefaults() throws {
        XCTAssertEqual(WeeklyCheckSettings.decode(Data()), WeeklyCheckSettings())
        let partial = try XCTUnwrap("{\"weekday\":3}".data(using: .utf8))
        let s = WeeklyCheckSettings.decode(partial)
        XCTAssertEqual(s.weekday, 3)
        XCTAssertTrue(s.adjustsTarget)
        XCTAssertTrue(s.showsScale)
        XCTAssertEqual(WeeklyCheckSettings.decode(s.encoded), s)
    }

    private func check(_ plan: GainPlan, settings: WeeklyCheckSettings) -> WeeklyCheck? {
        let now = Date()
        let entries = stride(from: 21, through: 0, by: -7).map { d -> (date: Date, kg: Double) in
            (date: now.addingTimeInterval(Double(-d) * 86_400), kg: plan.startWeight)
        }
        let mealDates = (0..<22).compactMap { Calendar.current.date(byAdding: .day, value: -$0, to: now) }
        return WeeklyCheck.evaluate(plan: plan, weights: entries, mealDates: mealDates, settings: settings, now: now)
    }

    /// Pause und „Anpassung aus“: nie ein Vorschlag; Schutz geht trotzdem vor.
    func testPauseAndAdjustmentOff() throws {
        let p = plan()
        XCTAssertEqual(check(p, settings: WeeklyCheckSettings())?.kind, .raise)
        let paused = WeeklyCheckSettings(pausedUntil: Date().addingTimeInterval(3 * 86_400))
        let c = try XCTUnwrap(check(p, settings: paused))
        XCTAssertEqual(c.kind, .paused)
        XCTAssertEqual(c.deltaKcal, 0)
        XCTAssertEqual(c.applied(to: p), p)
        let past = WeeklyCheckSettings(pausedUntil: Date().addingTimeInterval(-3 * 86_400))
        XCTAssertEqual(check(p, settings: past)?.kind, .raise, "abgelaufene Pause zählt nicht")
        let off = try XCTUnwrap(check(p, settings: WeeklyCheckSettings(adjustsTarget: false)))
        XCTAssertEqual(off.kind, .adjustmentOff)
        XCTAssertFalse(off.suggestsChange)
        XCTAssertEqual(check(plan(ed: "yes"), settings: paused)?.kind, .protected)
    }

    // MARK: Verbrauch einstellen

    private func steadyWeights(_ now: Date) -> [(date: Date, kg: Double)] {
        stride(from: -60, through: 0, by: 2).map { d in
            (date: cal.date(byAdding: .day, value: d, to: now)!, kg: 70 + 0.25 / 7 * Double(d + 60))
        }
    }

    private func steadyIntake(_ now: Date) -> [IntakeDay] {
        (-28 ... -1).map { d in
            IntakeDay(day: cal.startOfDay(for: cal.date(byAdding: .day, value: d, to: now)!), kcal: 3000, kcalLow: 3000,
                      kcalHigh: 3000, protein: 150, carbs: 400, fat: 90, hasEstimates: false)
        }
    }

    func testFixedExpenditureIsOneValue() throws {
        let now = try day(0, hour: 20)
        let e = try XCTUnwrap(Expenditure.estimate(intake: steadyIntake(now), weights: steadyWeights(now), plan: plan(),
                                                   settings: ExpenditureSettings(fixedKcal: 2810), now: now, calendar: cal))
        XCTAssertEqual(e.source, .fixed)
        XCTAssertEqual(e.low, 2800)
        XCTAssertEqual(e.high, 2800)
    }

    func testOwnStartOnlyUntilDataIsThere() throws {
        let now = try day(0, hour: 20)
        let own = ExpenditureSettings(startKcal: 2600)
        let few = Array(steadyIntake(now).suffix(3))
        let e = try XCTUnwrap(Expenditure.estimate(intake: few, weights: steadyWeights(now), plan: plan(), settings: own,
                                                   now: now, calendar: cal))
        XCTAssertEqual(e.source, .ownStart)
        XCTAssertEqual(e.low, 2350)
        XCTAssertEqual(e.high, 2850)
        let full = try XCTUnwrap(Expenditure.estimate(intake: steadyIntake(now), weights: steadyWeights(now), plan: plan(),
                                                      settings: own, now: now, calendar: cal))
        XCTAssertEqual(full.source, .data, "sobald Waage und Tagebuch reichen, rechnet GainPlate wieder selbst")
    }

    /// Neue Basis: Wiegungen davor zählen nicht; mit nur zehn Tagen reicht es noch nicht für die Rechnung.
    func testNewBasisDropsOlderData() throws {
        let now = try day(0, hour: 20)
        let since = try XCTUnwrap(cal.date(byAdding: .day, value: -10, to: now))
        let settings = ExpenditureSettings(dataSince: since)
        let e = try XCTUnwrap(Expenditure.estimate(intake: steadyIntake(now), weights: steadyWeights(now), plan: plan(),
                                                   settings: settings, now: now, calendar: cal))
        XCTAssertEqual(e.source, .formula)
        XCTAssertEqual(e.missing, .span)
        let filtered = settings.weights(steadyWeights(now), calendar: cal)
        XCTAssertTrue(filtered.allSatisfy { $0.date >= cal.startOfDay(for: since) })
        XCTAssertLessThan(filtered.count, steadyWeights(now).count)
    }

    // MARK: Rückblick

    func testReviewSpans() throws {
        let now = try monday()
        let last = ReviewSpan.lastYear.interval(now: now, calendar: cal)
        XCTAssertEqual(cal.component(.year, from: last.start), 2025)
        XCTAssertEqual(cal.component(.month, from: last.start), 1)
        XCTAssertEqual(cal.component(.year, from: last.end), 2026)
        let this = ReviewSpan.thisYear.interval(now: now, calendar: cal)
        XCTAssertEqual(cal.component(.year, from: this.start), 2026)
        XCTAssertGreaterThan(this.end, now)
        XCTAssertEqual(ReviewSpan.last3.grouping, .weekOfYear)
        XCTAssertEqual(ReviewSpan.last12.grouping, .month)
    }

    func testReviewCountsOnlyLoggedDaysAndStaysHonest() throws {
        let now = try day(0, hour: 20)
        let start = cal.startOfDay(for: try day(-59))
        let end = cal.startOfDay(for: try day(1))
        var intake: [IntakeDay] = try (-40 ... -31).map { d in
            IntakeDay(day: cal.startOfDay(for: try day(d)), kcal: 3000, kcalLow: 2800, kcalHigh: 3200,
                      protein: 140, carbs: 400, fat: 90, hasEstimates: true)
        }
        // Heute läuft noch: zählt nicht.
        intake.append(IntakeDay(day: cal.startOfDay(for: now), kcal: 500, kcalLow: 500, kcalHigh: 500,
                                protein: 20, carbs: 60, fat: 10, hasEstimates: false))
        let weights: [(date: Date, kg: Double)] = try stride(from: -58, through: 0, by: 2).map { d in
            (date: try day(d, hour: 8), kg: 66 + Double(d + 58) * 0.02)
        }
        let names: [(date: Date, name: String)] = try [(day(-40), "Skyr"), (day(-39), "Skyr"), (day(-38), "Reis"), (day(-37), "Skyr")]
        let r = PeriodReviewMath.make(interval: DateInterval(start: start, end: end), grouping: .month, intake: intake,
                                      weights: weights, mealNames: names, now: now, calendar: cal)
        XCTAssertEqual(r.loggedDays, 10)
        XCTAssertEqual(r.elapsedDays, 59)
        XCTAssertEqual(r.avgKcal, 3000, accuracy: 0.1)
        XCTAssertEqual(r.avgKcalLow, 2800, accuracy: 0.1)
        XCTAssertEqual(r.avgKcalHigh, 3200, accuracy: 0.1)
        XCTAssertTrue(r.hasEstimates)
        XCTAssertEqual(r.longestRun, 10)
        XCTAssertEqual(r.topMeals.first, ReviewMealCount(name: "Skyr", count: 3))
        let change = try XCTUnwrap(r.changeKg)
        XCTAssertGreaterThan(change.mid, 0)
        XCTAssertEqual(change.high - change.low, 2 * Expenditure.trendNoiseKg, accuracy: 0.001, "Veränderung als Spanne")
        XCTAssertEqual(r.groups.reduce(0) { $0 + $1.loggedDays }, 10)
        XCTAssertGreaterThanOrEqual(r.groups.count, 2)
        XCTAssertTrue(r.groups.allSatisfy { $0.start >= start && $0.start < end })
        XCTAssertTrue(r.groups.allSatisfy { $0.loggedDays <= max($0.days, $0.loggedDays) })
    }

    func testEmptyReviewHasNoData() throws {
        let r = PeriodReviewMath.make(span: .lastYear, intake: [], weights: [], mealNames: [], now: try monday(), calendar: cal)
        XCTAssertFalse(r.hasData)
        XCTAssertNil(r.changeKg)
        XCTAssertNil(r.topWeekday)
        XCTAssertEqual(r.groups.count, 12)
    }
}
