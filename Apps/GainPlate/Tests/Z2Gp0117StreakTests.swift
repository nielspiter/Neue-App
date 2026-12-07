import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0117: Serie in Stufe 2 mit freundlicher Überbrückung (ein freier Tag unterbricht nicht), im Schutzfall ganz aus.
final class Z2Gp0117StreakTests: XCTestCase {
    private var cal: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        c.firstWeekday = 2
        return c
    }()

    private func date(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 12) -> Date {
        cal.date(from: DateComponents(year: y, month: m, day: d, hour: h))!
    }

    /// Sonntag, 6.12.2026, mittags.
    private var now: Date { date(2026, 12, 6) }

    private func daysAgo(_ n: Int, hour: Int = 12) -> Date {
        cal.date(byAdding: .day, value: -n, to: date(2026, 12, 6, hour))!
    }

    private func streak(_ dates: [Date], at: Date? = nil) -> Z2Streak.Result {
        Z2Streak.result(dates: dates, now: at ?? now, calendar: cal)
    }

    private func plan(ed: Bool = false, lowBMI: Bool = false) -> GainPlan {
        let year = Calendar.current.component(.year, from: .now) - 30
        var p = GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "maintain", "sex": "male", "birthYear": String(year), "height": "180", "weight": "80",
            "activity": "medium", "trainingDays": "3", "edHistory": "no"
        ]))
        p.edCaution = ed
        p.lowBMI = lowBMI
        return p
    }

    // MARK: Serienlänge

    func testNoEntriesNoStreak() {
        XCTAssertEqual(streak([]), Z2Streak.Result(days: 0, bridged: 0))
    }

    func testDaysInARowCountOncePerDay() {
        let dates = [daysAgo(0, hour: 8), daysAgo(0, hour: 20), daysAgo(1), daysAgo(2)]
        XCTAssertEqual(streak(dates), Z2Streak.Result(days: 3, bridged: 0))
    }

    func testWithoutGapsSameAsCoreStreaks() {
        let cases: [[Date]] = [
            [daysAgo(0)], [daysAgo(1)], [daysAgo(0), daysAgo(1), daysAgo(2), daysAgo(3)],
            [daysAgo(1), daysAgo(2)], (0..<40).map { daysAgo($0) }
        ]
        for dates in cases {
            XCTAssertEqual(Z2Streak.current(dates: dates, now: now, calendar: cal),
                           Streaks.compute(dates: dates, now: now, calendar: cal).current)
        }
    }

    func testFutureEntriesDoNotCount() {
        let tomorrow = cal.date(byAdding: .day, value: 1, to: now)!
        XCTAssertEqual(streak([tomorrow]).days, 0)
        XCTAssertEqual(streak([tomorrow, daysAgo(0)]).days, 1)
    }

    // MARK: Überbrückung

    func testSingleMissedDayIsBridged() {
        // Heute, (gestern frei), vorgestern, vor drei Tagen.
        XCTAssertEqual(streak([daysAgo(0), daysAgo(2), daysAgo(3)]), Z2Streak.Result(days: 3, bridged: 1))
    }

    func testEveryMissedSingleDayIsBridged() {
        XCTAssertEqual(streak([daysAgo(0), daysAgo(2), daysAgo(4), daysAgo(6)]), Z2Streak.Result(days: 4, bridged: 3))
    }

    func testTwoMissedDaysEndTheStreak() {
        XCTAssertEqual(streak([daysAgo(0), daysAgo(3), daysAgo(4)]), Z2Streak.Result(days: 1, bridged: 0))
    }

    func testTodayIsStillOpen() {
        // Letzter Eintrag gestern: läuft. Vorgestern: läuft noch (gestern wird überbrückt). Vor drei Tagen: vorbei.
        XCTAssertEqual(streak([daysAgo(1), daysAgo(2)]).days, 2)
        XCTAssertEqual(streak([daysAgo(2), daysAgo(3)]).days, 2)
        XCTAssertEqual(streak([daysAgo(3), daysAgo(4)]).days, 0)
    }

    func testStrictCoreStreakDiffersOnlyByBridging() {
        let dates = [daysAgo(0), daysAgo(2)]
        XCTAssertEqual(Streaks.compute(dates: dates, now: now, calendar: cal).current, 1)
        XCTAssertEqual(Z2Streak.current(dates: dates, now: now, calendar: cal), 2)
    }

    // MARK: Monats-, Jahreswechsel, Schaltjahr

    func testMonthChange() {
        let at = date(2026, 12, 1)
        XCTAssertEqual(streak([date(2026, 11, 29), date(2026, 11, 30), date(2026, 12, 1)], at: at).days, 3)
        // 30.11. frei: über den Monatswechsel überbrückt.
        XCTAssertEqual(streak([date(2026, 11, 28), date(2026, 11, 29), date(2026, 12, 1)], at: at),
                       Z2Streak.Result(days: 3, bridged: 1))
    }

    func testYearChange() {
        let at = date(2027, 1, 2)
        XCTAssertEqual(streak([date(2026, 12, 30), date(2026, 12, 31), date(2027, 1, 1), date(2027, 1, 2)], at: at).days, 4)
        // Neujahr frei: überbrückt.
        XCTAssertEqual(streak([date(2026, 12, 30), date(2026, 12, 31), date(2027, 1, 2)], at: at),
                       Z2Streak.Result(days: 3, bridged: 1))
        // Silvester und Neujahr frei: Serie beginnt neu.
        XCTAssertEqual(streak([date(2026, 12, 29), date(2026, 12, 30), date(2027, 1, 2)], at: at).days, 1)
    }

    func testLeapDay() {
        // 2028: 29.2. existiert, ist frei und wird überbrückt. 2027: 28.2. und 1.3. liegen direkt nebeneinander.
        XCTAssertEqual(streak([date(2028, 2, 28), date(2028, 3, 1)], at: date(2028, 3, 1)),
                       Z2Streak.Result(days: 2, bridged: 1))
        XCTAssertEqual(streak([date(2027, 2, 28), date(2027, 3, 1)], at: date(2027, 3, 1)),
                       Z2Streak.Result(days: 2, bridged: 0))
    }

    // MARK: Woche im Blatt

    func testWeekMarks() {
        // Woche Mo 30.11. bis So 6.12.; heute So ohne Eintrag.
        let week = NewTodayWeek.stripDays(containing: now, stage2: true, calendar: cal)
        XCTAssertEqual(week.count, 7)
        let dates = [date(2026, 11, 30), date(2026, 12, 2), date(2026, 12, 5)]
        let marks = Z2Streak.marks(for: week, dates: dates, now: now, calendar: cal)
        XCTAssertEqual(marks, [.entry, .bridged, .entry, .none, .none, .entry, .open])
    }

    func testWeekMarksYesterdayHeldOpenAndFuture() {
        let thursday = date(2026, 12, 3)
        let week = NewTodayWeek.stripDays(containing: thursday, stage2: true, calendar: cal)
        let marks = Z2Streak.marks(for: week, dates: [date(2026, 12, 1)], now: thursday, calendar: cal)
        XCTAssertEqual(marks, [.none, .entry, .bridged, .open, .future, .future, .future])
    }

    func testVoiceOverLabelsDiffer() {
        let de = Locale(identifier: "de_DE")
        let marks: [Z2Streak.DayMark] = [.entry, .bridged, .open, .none, .future]
        let labels = Set(marks.map { Z2Streak.label(date: now, mark: $0, locale: de, calendar: cal) })
        XCTAssertEqual(labels.count, marks.count)
    }

    // MARK: Abzeichen (eine Zahl mit dem Zähler)

    func testBadgeCountFollowsStage() {
        let dates = [daysAgo(0), daysAgo(2), daysAgo(3)]
        XCTAssertEqual(Z2Streak.badgeCount(dates: dates, stage2: false, now: now, calendar: cal), 1)
        XCTAssertEqual(Z2Streak.badgeCount(dates: dates, stage2: true, now: now, calendar: cal), 3)
    }

    // MARK: Sichtbarkeit und Schutzfall

    func testShownOnlyInStage2() {
        XCTAssertTrue(Z2Streak.shows(stage2: true, plan: plan(), gate: .normal))
        XCTAssertTrue(Z2Streak.shows(stage2: true, plan: nil, gate: .normal))
        XCTAssertFalse(Z2Streak.shows(stage2: false, plan: plan(), gate: .normal))
    }

    func testOffInProtectionAndPause() {
        XCTAssertFalse(Z2Streak.shows(stage2: true, plan: plan(), gate: .protectionCase))
        XCTAssertFalse(Z2Streak.shows(stage2: true, plan: plan(ed: true), gate: .normal))
        XCTAssertFalse(Z2Streak.shows(stage2: true, plan: plan(lowBMI: true), gate: .normal))
        XCTAssertFalse(Z2Streak.shows(stage2: true, plan: plan(), gate: GateState(paused: true)))
        for state in GateState.allCombinations where state.protection {
            XCTAssertFalse(Z2Streak.shows(stage2: true, plan: plan(), gate: state))
        }
    }

    func testDaysWithEntriesStaysAvailable() {
        // D196 bleibt zusätzlich: eigene Zählung, unabhängig von der Serie.
        let dates = [daysAgo(0), daysAgo(3), daysAgo(5)]
        XCTAssertEqual(DaysWithEntries.count(dates: dates, now: now, calendar: cal), 3)
        XCTAssertEqual(Z2Streak.current(dates: dates, now: now, calendar: cal), 1)
    }

    func testStage2OnlyViaSharedQuestion() {
        let suite = "gp0117.\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        defer { d.removePersistentDomain(forName: suite) }
        XCTAssertEqual(Z2Streak.isStage2(defaults: d), NewSurface.isOn(defaults: d) && SurfaceStyle.isStage2(defaults: d))
    }

    // MARK: Texte

    func testTextsHaveNoPurchaseAndNoPressure() {
        let keys = ["z2.streak.title", "z2.streak.count.one", "z2.streak.count.other", "z2.streak.hint", "z2.streak.rule",
                    "z2.streak.rule2", "z2.streak.empty", "z2.streak.week", "z2.streak.day.entry", "z2.streak.day.bridged",
                    "z2.streak.day.open", "z2.streak.day.none", "z2.streak.day.future"]
        for key in keys {
            let text = T(key).lowercased()
            XCTAssertNotEqual(text, key, "\(key) fehlt")
            for word in ["kauf", "retten", "verlier", "verpass", "nicht vergessen", "buy", "save your", "lose", "miss",
                         "don't forget", "ca."] {
                XCTAssertFalse(text.contains(word), "\(key) enthält \(word)")
            }
        }
        XCTAssertEqual(Z2Streak.countText(1), T("z2.streak.count.one"))
        XCTAssertTrue(Z2Streak.countText(4).contains("4"))
    }
}
