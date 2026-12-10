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
