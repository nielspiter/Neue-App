import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0350 (Bündel 9): Verlauf und Feinschliff der einen Zählung (GP-0349).
/// 1. Tagesziel und Schutz-Bremse je Tag (`Z2DayTargets`): Anheben des Ziels, Setzen und Löschen der Bremse ändern keine
///    Wertung eines vergangenen Tages.
final class Z2Gp0350HistoryTests: XCTestCase {
    private let cal = Calendar.current
    private var now: Date { cal.date(byAdding: .hour, value: 20, to: cal.startOfDay(for: .now)) ?? .now }
    private var today: Date { cal.startOfDay(for: now) }
    private var year: Int { cal.component(.year, from: .now) }

    private func day(_ offset: Int) -> Date { cal.date(byAdding: .day, value: offset, to: today) ?? today }
    private func noon(_ offset: Int) -> Date { cal.date(byAdding: .hour, value: 12, to: day(offset)) ?? day(offset) }
    private func key(_ offset: Int) -> String { DayCompleteness.dayKey(day(offset), calendar: cal) }

    private func suite(rangeOn: Bool) -> UserDefaults {
        let name = "gp350-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: name)!
        d.removePersistentDomain(forName: name)
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        d.set(rangeOn, forKey: Z2TargetRange.switchKey)
        return d
    }

    private func makePlan(target: Double) -> GainPlan {
        var plan = GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "gain", "sex": "male", "birthYear": String(year - 25), "height": "182",
            "weight": "66", "target": "74", "edHistory": "no"
        ]), now: Date(timeIntervalSince1970: 0), rangeSurplus: false)
        plan.kcalTarget = target
        return plan
    }

    private func meals(_ eaten: [Int: Double]) -> [Meal] {
        eaten.map { Meal(date: noon($0.key), name: "Essen", kcal: $0.value, protein: 100) }
    }

    private func bars(_ list: [Meal], plan: GainPlan, defaults: UserDefaults, rangeOn: Bool,
                      book: Z2DayTargets.Book? = nil) -> [NewProgressSummary.DayBar] {
        Z2OneCount.bars(for: Z2OneCount.lastSevenDays(today: now, calendar: cal), meals: list, plan: plan,
                        dayTargets: book ?? Z2DayTargets.load(defaults: defaults), rangeOn: rangeOn, today: now,
                        calendar: cal)
    }

    private func source(_ path: String) throws -> String {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        return try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }

    // MARK: 1. Tagesziel je Tag

    /// Schalter aus: Ziel 3.000, Tage mit 2.900, 3.000 und 3.400 kcal im Tagesziel. Danach Ziel 3.600: ohne Verlauf wären
    /// alle drei „unter“, mit Verlauf bleibt jede Wertung (Wochenkarte, Ringe, Wochenbericht, Abzeichen, Tagesanzeige).
    @MainActor
    func testRaisingTheTargetChangesNoPastDay() throws {
        let defaults = suite(rangeOn: false)
        let old = makePlan(target: 3_000)
        let list = meals([-3: 2_900, -2: 3_000, -1: 3_400])
        let before = Z2ProgressBoard.targetWeek(bars(list, plan: old, defaults: defaults, rangeOn: false), isBudget: false,
                                                neutralToday: true, today: now, calendar: cal)
        XCTAssertEqual(before.inTarget, 3)

        var raised = old
        raised.kcalTarget = 3_600
        Z2DayTargets.noteChange(old: old, new: raised, now: now, defaults: defaults, calendar: cal)
        let book = Z2DayTargets.load(defaults: defaults)
        XCTAssertEqual(book.entries.count, Z2DayTargets.window)
        XCTAssertNil(book.entries[key(0)], "heute wird nie festgehalten")

        let afterBars = bars(list, plan: raised, defaults: defaults, rangeOn: false)
        let after = Z2ProgressBoard.targetWeek(afterBars, isBudget: false, neutralToday: true, today: now, calendar: cal)
        XCTAssertEqual(Array(after.days.map(\.state).dropLast()), Array(before.days.map(\.state).dropLast()))
        XCTAssertEqual(Array(after.days.map(\.target).dropLast()), Array(before.days.map(\.target).dropLast()))
        XCTAssertEqual(after.days.last?.target, 3_600, "heute gilt das neue Ziel")
        XCTAssertEqual(after.inTarget, 3)

        // Gegenprobe: ohne Verlauf würde das neue Ziel alle drei Tage umwerten.
        let bare = Z2ProgressBoard.targetWeek(bars(list, plan: raised, defaults: defaults, rangeOn: false, book: .empty),
                                              isBudget: false, neutralToday: true, today: now, calendar: cal)
        XCTAssertEqual(bare.inTarget, 0)

        // Ringe, Wochenbericht, Abzeichen und Tagesanzeige eines vergangenen Tages.
        let rings = Z2OneCount.ringMarks(afterBars, mode: .target, range: nil, isBudget: false, today: now, calendar: cal)
        XCTAssertEqual(rings.filter(\.countedIn).count, 3)
        let digest = WeeklyDigest.summary(meals: list, weights: [], plan: raised, from: day(-7), to: today, zone: true,
                                          dayTargets: book, rangeOn: false, calendar: cal)
        XCTAssertEqual(digest.daysInTargetZone, 3)
        XCTAssertTrue(Achievements.kcalGoalMet(plan: raised, meals: list, weights: [], todayKcal: 0, defaults: defaults,
                                               now: now))
        let shown = NewTodaySummary.make(plan: raised, meals: list, day: day(-1), calendar: cal,
                                         kcalTarget: Z2DayTargets.target(on: day(-1), plan: raised, book: book,
                                                                         rangeOn: false, today: now, calendar: cal))
        XCTAssertEqual(shown.targets.kcal, 3_000)
        XCTAssertEqual(Z2Balance.state(eaten: 2_900, goal: shown.targets.kcal, isBudget: false), .inTarget)

        // Eine zweite Änderung am selben Tag überschreibt keinen festgehaltenen Tag.
        var again = raised
        again.kcalTarget = 2_400
        Z2DayTargets.noteChange(old: raised, new: again, now: now, defaults: defaults, calendar: cal)
        XCTAssertEqual(Z2DayTargets.load(defaults: defaults), book)
    }

    /// Schalter an: Bereich 2.630–2.880, Ziel 2.800; 3.100 kcal am Vortag ist „über“. Die Schutz-Bremse hebt das Ziel auf
    /// 3.200 (ohne Verlauf wäre der Tag neutral), danach wird sie gelöscht: der Tag bleibt „über“, Monat ebenso, und das
    /// Tagesblatt behauptet für ihn kein „zum Schutz angehoben“.
    func testSettingAndClearingTheBrakeChangesNoPastDay() throws {
        let defaults = suite(rangeOn: true)
        let old = makePlan(target: 2_800)
        defaults.set(try JSONEncoder().encode(old), forKey: "gain.plan")
        let range = Z2TargetRange.Range(goal: .gain, need: 2_500, low: 2_630, high: 2_880, raisedByFloor: false)
        let list = meals([-3: 2_700, -2: 3_100, -1: 2_600])
        func positions(_ plan: GainPlan, book: Z2DayTargets.Book? = nil) -> [Z2TargetRange.Position?] {
            Z2ProgressBoard.ratedWeek(bars(list, plan: plan, defaults: defaults, rangeOn: true, book: book), range: range,
                                      neutralToday: true, today: now, calendar: cal).days.map(\.position)
        }
        let before = positions(old)
        let index = try XCTUnwrap(Z2OneCount.lastSevenDays(today: now, calendar: cal).firstIndex {
            cal.isDate($0, inSameDayAs: day(-2))
        })
        XCTAssertEqual(before[index], .above)

        // Schutz-Bremse wie `P9ProtectionViews`: Merker setzen, dann den Plan anheben.
        Z2TargetRange.noteBrake(target: 3_200, defaults: defaults)
        var braked = old
        braked.kcalTarget = 3_200
        Z2DayTargets.noteChange(old: old, new: braked, now: now, defaults: defaults, calendar: cal)
        defaults.set(try JSONEncoder().encode(braked), forKey: "gain.plan")
        XCTAssertTrue(Z2TargetRange.brakeRaised(plan: braked, defaults: defaults))
        XCTAssertEqual(Array(positions(braked).dropLast()), Array(before.dropLast()))
        XCTAssertNil(positions(braked, book: .empty)[index], "Gegenprobe: ohne Verlauf wäre der Tag neutral")

        let book = Z2DayTargets.load(defaults: defaults)
        XCTAssertFalse(Z2DayTargets.braked(on: day(-2), plan: braked, book: book, today: now, defaults: defaults,
                                           calendar: cal), "am Vortag galt keine Bremse")
        XCTAssertTrue(Z2DayTargets.braked(on: day(0), plan: braked, book: book, today: now, defaults: defaults,
                                          calendar: cal), "heute gilt sie")
        let pastTarget = Z2DayTargets.target(on: day(-2), plan: braked, book: book, rangeOn: true, today: now, calendar: cal)
        XCTAssertEqual(pastTarget, 2_800)
        XCTAssertEqual(Z2OneCount.rangeVerdict(eaten: 3_100, range: range, target: pastTarget, braked: false,
                                               isRunningDay: false), .above)

        // Bremse löschen.
        Z2TargetRange.clearBrake(defaults: defaults)
        XCTAssertEqual(Array(positions(braked).dropLast()), Array(before.dropLast()))

        // Monat: dieselbe Wertung je Tag.
        let byDay = Z2ProgressBoard.eatenByDay(list.map { (date: $0.date, kcal: $0.kcal) }, calendar: cal)
        let current = Z2DayTargets.load(defaults: defaults)
        let month = Z2ProgressBoard.monthDays(month: today, eatenByDay: byDay, range: range, today: now, neutralToday: true,
                                              targetOn: {
                                                  Z2DayTargets.target(on: $0, plan: braked, book: current, rangeOn: true,
                                                                      today: self.now, calendar: self.cal)
                                              }, calendar: cal)
        for (offset, position) in zip(Z2OneCount.lastSevenDays(today: now, calendar: cal), before)
        where cal.isDate(offset, equalTo: today, toGranularity: .month) && !cal.isDate(offset, inSameDayAs: today) {
            XCTAssertEqual(month.first { cal.isDate($0.date, inSameDayAs: offset) }?.position, position, "\(offset)")
        }
    }

    /// Eine Bremse, die an vergangenen Tagen galt, bleibt für diese Tage festgehalten, auch nachdem sie gelöscht ist.
    func testBrakeStaysWithItsDays() throws {
        let defaults = suite(rangeOn: true)
        let braked = makePlan(target: 3_200)
        defaults.set(try JSONEncoder().encode(braked), forKey: "gain.plan")
        defaults.set(3_200.0, forKey: Z2TargetRange.brakeTargetKey)
        XCTAssertTrue(Z2TargetRange.brakeRaised(plan: braked, defaults: defaults))
        let range = Z2TargetRange.Range(goal: .gain, need: 2_500, low: 2_630, high: 2_880, raisedByFloor: false)

        // „Ziel neu berechnen“: Plan auf 2.800, danach Merker gelöscht.
        var recalculated = braked
        recalculated.kcalTarget = 2_800
        Z2DayTargets.noteChange(old: braked, new: recalculated, now: now, defaults: defaults, calendar: cal)
        defaults.set(try JSONEncoder().encode(recalculated), forKey: "gain.plan")
        Z2TargetRange.clearBrake(defaults: defaults)

        let book = Z2DayTargets.load(defaults: defaults)
        XCTAssertTrue(Z2DayTargets.braked(on: day(-1), plan: recalculated, book: book, today: now, defaults: defaults,
                                          calendar: cal))
        XCTAssertFalse(Z2DayTargets.braked(on: day(0), plan: recalculated, book: book, today: now, defaults: defaults,
                                           calendar: cal))
        let target = Z2DayTargets.target(on: day(-1), plan: recalculated, book: book, rangeOn: true, today: now, calendar: cal)
        XCTAssertEqual(target, 3_200)
        XCTAssertEqual(Z2OneCount.rangeVerdict(eaten: 3_100, range: range, target: target, braked: true,
                                               isRunningDay: false), .raisedForSafety)
    }

    /// Tage vor dem ersten festgehaltenen Tag: frühestes festgehaltenes Ziel desselben Wochentags, nie eine Bremse.
    /// Ohne jeden Eintrag: heutiger Plan, keine Bremse für vergangene Tage.
    func testDaysBeforeTheRecordsUseTheEarliestTarget() throws {
        let defaults = suite(rangeOn: false)
        defaults.set(3_000.0, forKey: Z2TargetRange.brakeTargetKey)
        let far: Date = day(-100)
        var old = makePlan(target: 3_000)
        old.trainingWeekdays = [cal.component(.weekday, from: far)]
        old.trainingExtraKcal = 300
        XCTAssertEqual(old.targets(on: far, calendar: cal, rangeOn: false).kcal, 3_300)
        XCTAssertTrue(Z2TargetRange.brakeRaised(plan: old, defaults: defaults))

        let empty = Z2DayTargets.load(defaults: defaults)
        XCTAssertEqual(empty, .empty)
        XCTAssertEqual(empty.lookup(far, today: now, calendar: cal), .unknown)
        XCTAssertEqual(empty.lookup(now, today: now, calendar: cal), .current)
        XCTAssertFalse(Z2DayTargets.braked(on: day(-1), plan: old, book: empty, today: now, defaults: defaults, calendar: cal),
                       "nichts festgehalten: keine Bremse behaupten")

        var changed = old
        changed.kcalTarget = 3_500
        changed.trainingWeekdays = nil
        Z2DayTargets.noteChange(old: old, new: changed, now: now, defaults: defaults, calendar: cal)
        let book = Z2DayTargets.load(defaults: defaults)
        guard case .beforeRecords = book.lookup(far, today: now, calendar: cal) else {
            return XCTFail("vor dem ersten Tag")
        }
        XCTAssertEqual(Z2DayTargets.target(on: far, plan: changed, book: book, rangeOn: false, today: now, calendar: cal), 3_300,
                       "Trainingstag: derselbe Wochentag")
        XCTAssertEqual(Z2DayTargets.target(on: day(-101), plan: changed, book: book, rangeOn: false, today: now,
                                           calendar: cal), 3_000)
        XCTAssertFalse(Z2DayTargets.braked(on: far, plan: changed, book: book, today: now, defaults: defaults, calendar: cal),
                       "vor dem Verlauf ist die Bremse nicht festgehalten")
        XCTAssertTrue(Z2DayTargets.braked(on: day(-1), plan: changed, book: book, today: now, defaults: defaults,
                                          calendar: cal), "festgehalten")
        XCTAssertEqual(Z2DayTargets.target(on: day(0), plan: changed, book: book, rangeOn: false, today: now, calendar: cal),
                       3_500, "heute: der Plan")
        XCTAssertEqual(Z2DayTargets.date(key(-5), calendar: cal), day(-5))
    }

    /// GP-0350b: Die erste Füllung reicht nur bis zur letzten Zieländerung vor heute. Bremse vor 3 Tagen gesetzt (Plan
    /// angehoben, im Zielverlauf), heute geändert: nur die Tage seit der Anhebung gelten als gebremst; für ältere Tage
    /// wird keine Bremse behauptet (ihr Ziel ist das früheste festgehaltene, wie dokumentiert nur angenähert).
    func testFirstFillStopsAtTheLastGoalChange() throws {
        let defaults = suite(rangeOn: true)
        let base = makePlan(target: 2_800)
        var braked = base
        braked.kcalTarget = 3_200
        GoalHistory.save([GoalRecord(date: day(-3), kind: .kcal, plan: braked, before: base),
                          GoalRecord(date: now, kind: .kcal, plan: base, before: braked)], defaults: defaults)
        defaults.set(3_200.0, forKey: Z2TargetRange.brakeTargetKey)
        XCTAssertEqual(Z2DayTargets.firstFillStart(plan: braked, today: today, defaults: defaults, calendar: cal), day(-3))

        Z2DayTargets.noteChange(old: braked, new: base, now: now, defaults: defaults, calendar: cal)
        let book = Z2DayTargets.load(defaults: defaults)
        XCTAssertEqual(Set(book.entries.keys), Set([key(-1), key(-2), key(-3)]))
        XCTAssertTrue(Z2DayTargets.braked(on: day(-2), plan: base, book: book, today: now, defaults: defaults, calendar: cal))
        XCTAssertFalse(Z2DayTargets.braked(on: day(-10), plan: base, book: book, today: now, defaults: defaults,
                                           calendar: cal), "vor der Anhebung keine Bremse behaupten")
        guard case .beforeRecords = book.lookup(day(-10), today: now, calendar: cal) else {
            return XCTFail("vor der letzten Änderung nichts festgehalten")
        }
    }

    // MARK: 2. Eine Rundung für Anzeige und Zählung

    private func photoMeals(_ eaten: [Int: Double]) -> [Meal] {
        eaten.map { Meal(date: noon($0.key), name: "Foto", kcal: $0.value, protein: 100, origin: .photo) }
    }

    /// Wie die Karte „Heute“ die Zahl eines Tages wertet (`Z2Balance.values` aus `NewTodaySummary`).
    private func cardEaten(_ list: [Meal], plan: GainPlan, offset: Int) -> Double {
        let summary = NewTodaySummary.make(plan: plan, meals: list, day: day(offset), calendar: cal)
        return Z2Balance.values(summary: summary, exercises: [], healthBurned: nil, steps: nil, showsKcal: false).eaten
    }

    func testOneRoundingFunction() {
        XCTAssertEqual(Z2OneCount.shownKcal(2_626, hasEstimates: true), 2_650)
        XCTAssertEqual(Z2OneCount.shownKcal(2_626, hasEstimates: false), 2_626)
        XCTAssertEqual(Z2OneCount.shownKcal(2_626, hasEstimates: true), ApproxDisplay.kcal(2_626))
        let bar = NewProgressSummary.DayBar(date: today, eaten: 2_878, target: 3_000, hasEntries: true, isToday: false,
                                            hasEstimates: true)
        XCTAssertEqual(bar.shownEaten, 2_900)
    }

    /// Sollbereich 2.630–2.880, Tage mit Schätzungen genau an den Grenzen: 2.626 kcal (gezeigt „ca. 2.650“) liegt in der
    /// Anzeige im Bereich und zählt darum auch so; 2.878 kcal (gezeigt „ca. 2.900“) liegt in der Anzeige darüber und zählt
    /// so. Ohne Schätzung bleiben die eingetragenen Zahlen (2.626 darunter, 2.878 darin).
    func testRangeLimitsWithEstimatesCountLikeTheyShow() throws {
        let defaults = suite(rangeOn: true)
        let plan = makePlan(target: 2_800)
        let range = Z2TargetRange.Range(goal: .gain, need: 2_500, low: 2_630, high: 2_880, raisedByFloor: false)
        let list = photoMeals([-4: 2_626, -3: 2_878]) + meals([-2: 2_626, -1: 2_878])
        let week = bars(list, plan: plan, defaults: defaults, rangeOn: true)
        let rated = Z2ProgressBoard.ratedWeek(week, range: range, neutralToday: true, today: now, calendar: cal)
        let expected: [Int: Z2TargetRange.Position] = [-4: .inside, -3: .above, -2: .below, -1: .inside]
        for (offset, position) in expected {
            let index = try XCTUnwrap(week.firstIndex { cal.isDate($0.date, inSameDayAs: day(offset)) })
            XCTAssertEqual(rated.days[index].position, position, "Zählung Tag \(offset)")
            let shown: Double = cardEaten(list, plan: plan, offset: offset)
            XCTAssertEqual(Z2TargetRange.position(eaten: shown, in: range), position, "Karte Tag \(offset)")
            XCTAssertEqual(rated.days[index].eaten, shown, "dieselbe Zahl Tag \(offset)")
            XCTAssertEqual(Z2OneCount.rangeVerdict(eaten: shown, range: range, target: 2_800, braked: false,
                                                   isRunningDay: false) == .inside, position == .inside)
        }
        XCTAssertEqual(rated.inside, 2)
        let rings = Z2OneCount.ringMarks(week, mode: .range, range: range, isBudget: false, today: now, calendar: cal)
        XCTAssertEqual(rings.filter(\.countedIn).count, 2)
        let month = Z2ProgressBoard.monthDays(month: today, eatenByDay: Z2ProgressBoard.shownByDay(list, calendar: cal),
                                              range: range, today: now, neutralToday: true, calendar: cal)
        for (offset, position) in expected where cal.isDate(day(offset), equalTo: today, toGranularity: .month) {
            XCTAssertEqual(month.first { cal.isDate($0.date, inSameDayAs: day(offset)) }?.position, position, "Monat \(offset)")
        }
        let digest = WeeklyDigest.summary(meals: list, weights: [], plan: plan, from: day(-7), to: today, range: range,
                                          dayTargets: .empty, rangeOn: true, calendar: cal)
        XCTAssertEqual(digest.daysInRange, 2)
    }

    /// Schalter aus, Ziel 3.000 (im Tagesziel ab 2.850 bis 3.450): 2.830 kcal geschätzt (gezeigt „ca. 2.850“) und 3.470 kcal
    /// geschätzt (gezeigt „ca. 3.450“) liegen in der Anzeige im Tagesziel und zählen so; eingetragen ohne Schätzung nicht.
    @MainActor
    func testTargetLimitsWithEstimatesCountLikeTheyShow() throws {
        let defaults = suite(rangeOn: false)
        let plan = makePlan(target: 3_000)
        let list = photoMeals([-4: 2_830, -3: 3_470]) + meals([-2: 2_830, -1: 3_470])
        let week = bars(list, plan: plan, defaults: defaults, rangeOn: false)
        let counted = Z2ProgressBoard.targetWeek(week, isBudget: false, neutralToday: true, today: now, calendar: cal)
        let expected: [Int: Z2Balance.State] = [-4: .inTarget, -3: .inTarget, -2: .under, -1: .over]
        for (offset, state) in expected {
            let index = try XCTUnwrap(week.firstIndex { cal.isDate($0.date, inSameDayAs: day(offset)) })
            XCTAssertEqual(counted.days[index].state, state, "Zählung Tag \(offset)")
            let shown: Double = cardEaten(list, plan: plan, offset: offset)
            XCTAssertEqual(Z2Balance.state(eaten: shown, goal: 3_000, isBudget: false), state, "Karte Tag \(offset)")
            XCTAssertEqual(Z2ProgressBoard.dayRows(week, isBudget: false)[index].state, state, "Wochenkarte Tag \(offset)")
        }
        XCTAssertEqual(counted.inTarget, 2)
        let digest = WeeklyDigest.summary(meals: list, weights: [], plan: plan, from: day(-7), to: today, zone: true,
                                          dayTargets: .empty, rangeOn: false, calendar: cal)
        XCTAssertEqual(digest.daysInTargetZone, 2)
        XCTAssertTrue(Achievements.kcalGoalMet(plan: plan, meals: photoMeals([-1: 2_830]), weights: [], todayKcal: 0,
                                               defaults: defaults, now: now), "Abzeichen wie die Anzeige")
    }

    func testOneRoundingWiring() throws {
        XCTAssertTrue(try source("Sources/Z2Balance.swift").contains("Z2OneCount.shownKcal(summary.eaten.kcal"))
        XCTAssertTrue(try source("Sources/NewTodaySummary.swift").contains("Z2OneCount.shownKcal(totals.kcal"))
        XCTAssertTrue(try source("Sources/Views/NewDaySheet.swift").contains("Z2OneCount.shownKcal(summary.eaten.kcal"))
        let board = try source("Sources/Z2ProgressBoard.swift")
        XCTAssertTrue(board.contains("let eaten: Double = day.shownEaten"))
        XCTAssertTrue(try source("Sources/Z2OneCount.swift").contains("let eaten: Double = day.shownEaten"))
        let progress = try source("Sources/Views/NewProgressView.swift")
        XCTAssertTrue(progress.contains("eatenByDay: Z2ProgressBoard.shownByDay(meals)"))
        let cards = try source("Sources/Views/Z2ProgressRangeCards.swift")
        XCTAssertFalse(cards.contains("Z2Balance.energy(day.eaten)"))
        XCTAssertFalse(cards.contains("x(day.eaten)"))
        XCTAssertFalse(cards.contains("position(eaten: day.eaten"))
    }

    // MARK: 3. Wochenrückblick ohne Schutztage

    /// Drei Tage mit Einträgen, einer davon ein Schutztag: der Rückblick zählt zwei Tage und rechnet den Schnitt ohne ihn,
    /// wie Fortschritt und Wochenbericht.
    func testWeekReviewSkipsProtectionDays() throws {
        let defaults = suite(rangeOn: false)
        let list = meals([-4: 2_000, -3: 3_000, -2: 4_000])
        Z2OneCount.noteProtectionDay(protection: true, now: noon(-2), defaults: defaults, calendar: cal)
        let protection: Set<String> = Z2OneCount.protectionDays(defaults: defaults)
        XCTAssertEqual(protection, [key(-2)])
        let plain = WeekReview.content(meals: list, weights: [], plan: nil, state: .normal, now: now, calendar: cal)
        XCTAssertEqual(plain.loggedDays, 3)
        let review = WeekReview.content(meals: list, weights: [], plan: nil, state: .normal, protectionDays: protection,
                                        now: now, calendar: cal)
        XCTAssertEqual(review.loggedDays, 2)
        XCTAssertEqual(review.averageKcal, 2_500, accuracy: 0.1)
        let digest = WeeklyDigest.summary(meals: list, weights: [], plan: nil, from: day(-7), to: today,
                                          incompleteDays: protection, calendar: cal)
        XCTAssertEqual(review.loggedDays, digest.loggedDays, "dieselbe Zahl wie der Wochenbericht")
        XCTAssertTrue(try source("Sources/Views/NewProgressView.swift")
            .contains("protectionDays: Z2OneCount.protectionDays(), now: .now))"), "Karte auf „Fortschritt“")
    }

    // MARK: 4. Wochenbericht: zwei Zahlen, zwei Namen

    private func table(_ lang: String) throws -> [String: String] {
        let bundle = Bundle(for: PlanStore.self)
        let path = try XCTUnwrap(bundle.path(forResource: lang, ofType: "lproj"), lang)
        let file = try XCTUnwrap(Bundle(path: path)?.path(forResource: "Localizable", ofType: "strings"), lang)
        return try XCTUnwrap(NSDictionary(contentsOfFile: file) as? [String: String], lang)
    }

    /// „Schnitt … an 5 Tagen mit Einträgen“ und „Im Sollbereich an 2 von 4 …“: die zweite Zahl heißt „gezählte Tage“
    /// (wie „nicht gezählt“ auf „Fortschritt“), nie noch einmal „Tage mit Einträgen“. Der Rückblick sagt, welche Woche.
    func testReportNamesBothDayCountsDifferently() throws {
        for lang in ["de", "en"] {
            let t = try table(lang)
            let logged = try XCTUnwrap(t["p5.report.average"], lang)
            let entriesWord: String = lang == "de" ? "Einträgen" : "logged"
            let countedWord: String = lang == "de" ? "gezählten Tagen" : "counted days"
            XCTAssertTrue(logged.contains(entriesWord), lang)
            for key in ["gp309.report.inRange", "gp349.report.inTarget"] {
                let value = try XCTUnwrap(t[key], "\(key) \(lang)")
                XCTAssertTrue(value.contains(countedWord), "\(key) \(lang)")
                XCTAssertFalse(value.contains("Einträgen") || value.lowercased().contains("entries")
                               || value.contains("logged"), "\(key) \(lang)")
            }
            let review = try XCTUnwrap(t["s2.weekReview.days"], lang)
            XCTAssertNotEqual(review, try XCTUnwrap(t["s2.days.title"], lang).components(separatedBy: ":").first, lang)
            XCTAssertTrue(review.contains(lang == "de" ? "letzte Woche" : "last week"), lang)
        }
        let summary = WeeklyDigest.Summary(loggedDays: 5, averageKcal: 2_500, hasEstimates: false, daysInTarget: 0,
                                           daysWithTarget: 5, budget: false, trendChangeKg: nil, daysInRange: 2,
                                           daysRated: 4)
        let body = WeeklyDigest.body(summary, state: .normal)
        XCTAssertTrue(body.contains(T("gp309.report.inRange", 2, 4)), body)
    }

    // MARK: 5. Schutztage nur auf dem iPhone

    /// Neuer Schlüssel außerhalb von „gain.“: nicht in der Sicherung (auch nicht der alte), „Alle Daten löschen“ entfernt
    /// beide; ein alter Wert wird einmal übernommen (mit neu gemerkten Tagen vereint) und gelöscht.
    func testProtectionDaysStayLocalAndMigrateOnce() throws {
        XCTAssertEqual(Z2OneCount.protectionDaysKey, "gp.z2.protectionDays")
        XCTAssertFalse(Z2OneCount.protectionDaysKey.hasPrefix(BackupSettings.prefix))
        let defaults = suite(rangeOn: false)
        defaults.set([key(-9), key(-8)], forKey: Z2OneCount.legacyProtectionDaysKey)
        defaults.set([key(-8), key(-3)], forKey: Z2OneCount.protectionDaysKey)
        XCTAssertEqual(Z2OneCount.protectionDays(defaults: defaults), [key(-9), key(-8), key(-3)])
        XCTAssertNil(defaults.object(forKey: Z2OneCount.legacyProtectionDaysKey), "alter Schlüssel gelöscht")
        XCTAssertEqual(Z2OneCount.excludedDays(defaults: defaults), [key(-9), key(-8), key(-3)])
        // Nur der alte Wert (Stand GP-0349): wird zum neuen.
        let older = suite(rangeOn: false)
        older.set([key(-2)], forKey: Z2OneCount.legacyProtectionDaysKey)
        Z2OneCount.noteProtectionDay(protection: true, now: noon(-1), defaults: older, calendar: cal)
        XCTAssertEqual(older.array(forKey: Z2OneCount.protectionDaysKey) as? [String], [key(-2), key(-1)])
        XCTAssertNil(older.object(forKey: Z2OneCount.legacyProtectionDaysKey))

        // Sicherung: weder neuer noch alter Schlüssel, auch nicht beim Einlesen.
        XCTAssertFalse(BackupSettings.includes(Z2OneCount.protectionDaysKey))
        XCTAssertFalse(BackupSettings.includes(Z2OneCount.legacyProtectionDaysKey))
        let source = suite(rangeOn: false)
        source.set([key(-4)], forKey: Z2OneCount.protectionDaysKey)
        source.set([key(-5)], forKey: Z2OneCount.legacyProtectionDaysKey)
        source.set(Data("{}".utf8), forKey: "gain.plan")
        let data = BackupSettings.collect(source)
        let values = try XCTUnwrap(try PropertyListSerialization.propertyList(from: data, options: [], format: nil)
                                   as? [String: Any])
        XCTAssertNotNil(values["gain.plan"])
        XCTAssertNil(values[Z2OneCount.protectionDaysKey])
        XCTAssertNil(values[Z2OneCount.legacyProtectionDaysKey])
        let target = suite(rangeOn: false)
        BackupSettings.restore(try PropertyListSerialization.data(fromPropertyList: [
            Z2OneCount.legacyProtectionDaysKey: [key(-6)], Z2OneCount.protectionDaysKey: [key(-7)],
        ], format: .binary, options: 0), into: target)
        XCTAssertTrue(Z2OneCount.protectionDays(defaults: target).isEmpty, "eine Sicherung bringt keine Schutztage mit")

        // „Alle Daten löschen“.
        XCTAssertTrue(AppDataWipe.removes(Z2OneCount.protectionDaysKey))
        XCTAssertTrue(AppDataWipe.removes(Z2OneCount.legacyProtectionDaysKey))
        AppDataWipe.wipe(defaults: source)
        XCTAssertNil(source.object(forKey: Z2OneCount.protectionDaysKey))
        XCTAssertNil(source.object(forKey: Z2OneCount.legacyProtectionDaysKey))
    }

    func testDayTargetsWiring() throws {
        XCTAssertTrue(Z2TargetRange.userKeys.contains(Z2DayTargets.storageKey))
        XCTAssertTrue(BackupSettings.includes(Z2DayTargets.storageKey), "kommt mit der Sicherung (gehört zum Plan)")
        XCTAssertTrue(AppDataWipe.removes(Z2DayTargets.storageKey), "„Alle Daten löschen“")
        XCTAssertTrue(try source("Sources/Plan.swift").contains("Z2DayTargets.noteChange(old: previous, new: plan)"))
        let range = try source("Sources/Z2TargetRange.swift")
        XCTAssertEqual(range.components(separatedBy: "Z2DayTargets.freezeStored(defaults: defaults)").count - 1, 2,
                       "Setzen und Löschen der Bremse")
        let today = try source("Sources/Views/NewTodayView.swift")
        XCTAssertTrue(today.contains("dayTargets: Z2DayTargets.load()"), "Ringe")
        XCTAssertTrue(today.contains("kcalTarget: pastDayTarget"), "Tagesanzeige vergangener Tage")
        XCTAssertTrue(today.contains("targetBraked: dayBraked"))
        XCTAssertTrue(today.contains("dayBraked: dayBraked,"), "Tagesblatt")
        XCTAssertTrue(try source("Sources/Views/NewProgressView.swift").contains("dayTargets: dayTargetBook"))
        XCTAssertTrue(try source("Sources/WeeklyDigest.swift").contains("dayTargets: mode == nil ? nil : Z2DayTargets.load("))
        XCTAssertTrue(try source("Sources/Achievements.swift").contains("dayTargets: Z2DayTargets.load(defaults: defaults)"))
    }
}

/// GP-0350 (Bündel 9, Punkt 6): Vorschau „Definieren“ (`dec5.define.previewValue`, GoalModeViews): auch der Erhalt trägt
/// die Einheit, damit `T()` beide kcal-Zahlen umrechnet. Vorher stand bei kJ der Erhalt als kcal-Zahl ohne Einheit da.
/// Gespeichert wird die Wahl unter `Units.energyKey` in `UserDefaults.standard`; der Test stellt den Stand danach wieder her.
final class Z2Gp0350DefinePreviewTests: XCTestCase {
    private var saved: [String: Any?] = [:]

    override func setUp() {
        super.setUp()
        let defaults = UserDefaults.standard
        for key in Units.allKeys { saved[key] = defaults.object(forKey: key) }
        defaults.set(Units.Mass.kg.rawValue, forKey: Units.massKey)
        defaults.set(Units.Length.cm.rawValue, forKey: Units.lengthKey)
    }

    override func tearDown() {
        let defaults = UserDefaults.standard
        for key in Units.allKeys {
            if let value = saved[key] ?? nil { defaults.set(value, forKey: key) } else { defaults.removeObject(forKey: key) }
        }
        saved = [:]
        super.tearDown()
    }

    private func n(_ value: Double) -> String { Units.number(value, decimals: 0, signed: false) }

    private func count(_ word: String, in text: String) -> Int { text.components(separatedBy: word).count - 1 }

    /// Wie die Ansicht: `T("dec5.define.previewValue", target.whole, maintenance.whole)`.
    private func preview(target: Double, maintenance: Double) -> String {
        T("dec5.define.previewValue", target.whole, maintenance.whole)
    }

    func testKilojoulesConvertBothNumbers() {
        UserDefaults.standard.set(Units.Energy.kJ.rawValue, forKey: Units.energyKey)
        XCTAssertEqual(Units.energy, .kJ)
        let text: String = preview(target: 2_450, maintenance: 2_700)
        XCTAssertFalse(text.contains("kcal"), text)
        XCTAssertEqual(count("kJ", in: text), 2, text)
        XCTAssertTrue(text.contains(n(2_450 * Units.kJPerKcal)), text)
        XCTAssertTrue(text.contains(n(2_700 * Units.kJPerKcal)), text)
        XCTAssertFalse(text.contains(n(2_700) + " "), "Erhalt nicht als kcal-Zahl: \(text)")
    }

    func testKcalShowsBothNumbersWithUnit() {
        UserDefaults.standard.set(Units.Energy.kcal.rawValue, forKey: Units.energyKey)
        let text: String = preview(target: 2_450, maintenance: 2_700)
        XCTAssertEqual(count("kcal", in: text), 2, text)
        XCTAssertTrue(text.contains(n(2_450)) && text.contains(n(2_700)), text)
        XCTAssertFalse(text.contains("kJ"), text)
    }

    func testBothLanguagesGiveTheSecondNumberItsUnit() throws {
        for lang in ["de", "en"] {
            let bundle = Bundle(for: PlanStore.self)
            let path = try XCTUnwrap(bundle.path(forResource: lang, ofType: "lproj"), lang)
            let file = try XCTUnwrap(Bundle(path: path)?.path(forResource: "Localizable", ofType: "strings"), lang)
            let table = try XCTUnwrap(NSDictionary(contentsOfFile: file) as? [String: String], lang)
            let value = try XCTUnwrap(table["dec5.define.previewValue"], lang)
            XCTAssertEqual(count("%@ kcal", in: value), 2, "\(lang): \(value)")
        }
    }
}
