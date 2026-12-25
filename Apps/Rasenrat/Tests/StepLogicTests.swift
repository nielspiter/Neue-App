import XCTest
import PhotoCore
@testable import Rasenrat

final class StepLogicTests: XCTestCase {
    private let overseed = CareTask(id: "overseed", months: [4, 5, 9], symbol: "leaf", material: .seedRepair)
    private let winter = CareTask(id: "winter_rest", months: [12, 1], symbol: "leaf", material: nil)

    private func demo() throws -> LawnAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoLawn", withExtension: "json"))
        return try JSONDecoder().decode(LawnAnalysis.self, from: Data(contentsOf: url)).cleaned
    }

    private func profile(_ values: [String: String] = [:]) -> LawnProfile { LawnProfile(answers: OnboardingAnswers(values: values)) }

    override func tearDown() {
        SpotArea.reset()
        PackValue.reset()
        super.tearDown()
    }

    // MARK: Zeitfenster

    func testWindowsSplitGapsAndJoinNewYear() {
        XCTAssertEqual(CareCalendar.windows([4, 5, 9]), [[4, 5], [9]])
        XCTAssertEqual(CareCalendar.windows([12, 1]), [[12, 1]])
        XCTAssertEqual(CareCalendar.windows([6]), [[6]])
        XCTAssertEqual(CareCalendar.windowEnd(overseed, month: 4), 5)
        XCTAssertEqual(CareCalendar.windowEnd(overseed, month: 9), 9)
    }

    /// Früher galt ein Haken fürs ganze Jahr: Wer im April nachsäte, sah den September als erledigt.
    func testDoneCountsPerWindow() {
        let april = CareCalendar.markKey(overseed, year: 2027, month: 4)
        XCTAssertEqual(april, "overseed-2027", "Alte Haken bleiben gültig")
        XCTAssertTrue(CareCalendar.isDone(overseed, marks: [april], year: 2027, month: 5))
        XCTAssertFalse(CareCalendar.isDone(overseed, marks: [april], year: 2027, month: 9))
        XCTAssertFalse(CareCalendar.isDone(overseed, marks: [april], year: 2028, month: 4))
        XCTAssertEqual(CareCalendar.markKey(overseed, year: 2027, month: 9), "overseed-w1-2027")
    }

    func testReminderForEachWindow() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
        let now = try XCTUnwrap(calendar.date(from: DateComponents(year: 2027, month: 6, day: 2)))
        let dates = CareCalendar.reminderDates(for: overseed, after: now, calendar: calendar).map { calendar.dateComponents([.year, .month], from: $0) }
        XCTAssertEqual(dates.map(\.month), [4, 9])
        XCTAssertEqual(dates.map(\.year), [2028, 2027])
        XCTAssertEqual(CareCalendar.reminderDates(for: winter, after: now, calendar: calendar).count, 1)
    }

    /// Früher stand „April – September“ bei einer Lücke dazwischen.
    func testMonthSpanNamesGaps() {
        let text = MonthSpan.text([4, 5, 9])
        for month in [4, 5, 9] { XCTAssertTrue(text.contains(MonthName.long(month)), text) }
        XCTAssertFalse(text.contains("–"), text)
        XCTAssertEqual(MonthSpan.text([6, 7, 8]), "\(MonthName.long(6)) – \(MonthName.long(8))")
    }

    // MARK: Monat und Jahr

    @MainActor
    func testDemoYearShowsNineOfFourteen() throws {
        let analysis = try demo()
        let tasks = CareCalendar.tasks(profile: profile(DemoYear.answers), problems: Set(analysis.problems.map(\.kind)), southern: false)
        XCTAssertEqual(tasks.count, 14)
        let marks = Set(DemoYear.done.compactMap { item in
            tasks.first { $0.id == item.id }.map { CareCalendar.markKey($0, year: 2027, month: item.month) }
        })
        XCTAssertEqual(tasks.filter { CareCalendar.isDone($0, marks: marks, year: 2027, month: 9) }.count, 9)

        let agenda = MonthAgenda.make(month: 9, year: 2027, tasks: tasks, marks: marks, preferred: "overseed")
        XCTAssertEqual(agenda.done.map(\.id), ["aerate"])
        XCTAssertEqual(agenda.now?.id, "overseed")
        XCTAssertEqual(agenda.later.map(\.id), ["feed_autumn"])

        let lines = MonthLine.upcoming(from: 9, year: 2027, tasks: tasks, marks: marks)
        XCTAssertEqual(lines.map(\.month), [9, 10, 12])
    }

    @MainActor
    func testSharesShowMissedMonths() throws {
        let analysis = try demo()
        let tasks = CareCalendar.tasks(profile: profile(DemoYear.answers), problems: Set(analysis.problems.map(\.kind)), southern: false)
        let marks = Set(DemoYear.done.compactMap { item in
            tasks.first { $0.id == item.id }.map { CareCalendar.markKey($0, year: 2027, month: item.month) }
        })
        let shares = YearShares.make(tasks: tasks, marks: marks, year: 2027)
        XCTAssertEqual(shares.count, 12)
        XCTAssertEqual(shares[0], 0, "Winterruhe nicht abgehakt")
        XCTAssertEqual(shares[1], 1)
        XCTAssertEqual(shares[3], 0.75, accuracy: 0.001, "Nachsäen im Frühjahr blieb offen")
        XCTAssertEqual(shares[6], 1)
        XCTAssertTrue(YearShares.hasMissed(shares, before: 9))
        XCTAssertFalse(YearShares.hasMissed(shares, before: 1))
        XCTAssertEqual(YearShares.make(tasks: [], marks: [], year: 2027), Array(repeating: 1, count: 12), "Ohne Schritte ist nichts offen")
    }

    func testHomeNamesFirstStepOfFinding() throws {
        let analysis = try demo()
        let sunny = profile(["sun": "sunny"])
        let step = try XCTUnwrap(MainStep.make(analysis: analysis, profile: sunny, month: 9, southern: false))
        let words = StepWords.make(step.task, advice: Advice.make(analysis, step: step, profile: sunny))
        XCTAssertEqual(words, StepWords(title: "advice.rake", after: ["advice.overseed.shade"]))
        XCTAssertEqual(StepWords.make(overseed, advice: nil), StepWords(title: "care.overseed.now", after: []))
        let plain = Advice(lines: [.step(shade: false)], note: nil)
        XCTAssertEqual(StepWords.make(overseed, advice: plain), StepWords(title: "care.overseed.now", after: []))
    }

    /// Startseite und Kalender: erst Moos ausrechen, dann nachsäen, jeder Schritt mit eigenem Haken.
    func testFindingSplitsSeedingIntoTwoSteps() throws {
        let analysis = try demo()
        let sunny = profile(["sun": "sunny"])
        let step = try XCTUnwrap(MainStep.make(analysis: analysis, profile: sunny, month: 9, southern: false))
        let advice = Advice.make(analysis, step: step, profile: sunny)
        let open = WorkStep.make(step.task, advice: advice, isDone: false, donePreps: [])
        XCTAssertEqual(open.map(\.titleKey), ["advice.rake", "advice.overseed.shade"])
        XCTAssertEqual(open.map(\.isDone), [false, false])
        XCTAssertEqual(Set(open.map(\.id)).count, 2)
        let raked = WorkStep.make(step.task, advice: advice, isDone: false, donePreps: ["advice.rake"])
        XCTAssertEqual(raked.map(\.isDone), [true, false])
        XCTAssertEqual(WorkStep.make(overseed, advice: nil, isDone: true, donePreps: []).map(\.titleKey), ["care.overseed"])

        let key = PrepWork.markKey("advice.rake", for: overseed, year: 2027, month: 9)
        XCTAssertEqual(key, "rake-w1-2027")
        XCTAssertTrue(PrepWork.isPrep(key))
        XCTAssertFalse(PrepWork.isPrep("overseed-w1-2027"))
        for name in PrepWork.names.values { XCTAssertNotEqual(T("care.\(name)"), "care.\(name)") }
    }

    /// Wer im September anfängt, hat von Januar bis August nichts versäumt.
    func testMonthsBeforeStartAreNotMissed() throws {
        let start = try XCTUnwrap(Heute.date("2027-09-11"))
        XCTAssertEqual(YearShares.firstMonth(start: start, year: 2027, current: 9), 9)
        XCTAssertEqual(YearShares.firstMonth(start: start, year: 2027, current: 8), 8)
        XCTAssertEqual(YearShares.firstMonth(start: start, year: 2028, current: 3), 1)
        let shares = YearShares.make(tasks: [overseed], marks: ["overseed-2027"], year: 2027, first: 9)
        XCTAssertEqual(shares[0], 0, "Ohne Arbeit vor dem Start: leer, nicht gemäht")
        XCTAssertEqual(shares[3], 1, "Nachträglich Abgehaktes zählt")
        XCTAssertFalse(YearShares.hasMissed(shares, before: 9, first: 9))
        XCTAssertTrue(YearShares.hasMissed(shares, before: 9))
    }

    func testAgendaWithoutWorkIsFullyMown() {
        let agenda = MonthAgenda.make(month: 7, year: 2027, tasks: [overseed], marks: [], preferred: nil)
        XCTAssertNil(agenda.now)
        XCTAssertEqual(agenda.progress, 1)
        let open = MonthAgenda.make(month: 9, year: 2027, tasks: [overseed], marks: [], preferred: nil)
        XCTAssertLessThan(open.progress, 1)
    }

    func testUpcomingCrossesNewYear() {
        let spring = CareTask(id: "feed_spring", months: [4], symbol: "leaf", material: .fertilizer)
        let lines = MonthLine.upcoming(from: 11, year: 2027, tasks: [spring], marks: ["feed_spring-2027"])
        XCTAssertEqual(lines.map(\.id), [202_804])
    }

    // MARK: Mengen

    func testSeedAmountForSpotAndWholeLawn() {
        SpotArea.reset()
        PackValue.reset()
        let spot = StepPlan.make(overseed, lawnArea: 150, spot: "Am Zaun", wholeLawn: false)
        XCTAssertEqual(spot?.area, 10)
        XCTAssertEqual(spot?.text, "200 g")
        let whole = StepPlan.make(overseed, lawnArea: 150, spot: "Am Zaun", wholeLawn: true)
        XCTAssertNil(whole?.spot)
        XCTAssertEqual(whole?.result.total, 3000)
        SpotArea.save(4, for: "am zaun")
        XCTAssertEqual(StepPlan.make(overseed, lawnArea: 150, spot: "Am Zaun", wholeLawn: false)?.area, 4)
        XCTAssertEqual(SpotArea.value("Garten", lawn: 6), 6, "Eine Stelle ist nie größer als der Rasen")
        // Dünger gilt immer für den ganzen Rasen.
        let feed = CareTask(id: "feed_autumn", months: [9], symbol: "leaf", material: .fertilizer)
        XCTAssertEqual(StepPlan.make(feed, lawnArea: 150, spot: "Am Zaun", wholeLawn: false)?.area, 150)
    }

    func testAreaSteps() {
        XCTAssertEqual(StepPlan.changedArea(10, up: true), 11)
        XCTAssertEqual(StepPlan.changedArea(1, up: false), 1)
        XCTAssertEqual(StepPlan.changedArea(150, up: true), 160)
        XCTAssertEqual(StepPlan.changedArea(150, up: false), 140)
        XCTAssertEqual(StepPlan.changedArea(155, up: true), 160)
        XCTAssertEqual(StepPlan.changedArea(20_000, up: true), 20_000)
    }

    // MARK: Rat zur Ursache

    func testShadeAdviceNeedsCauseKind() throws {
        let analysis = try demo()
        let sunny = profile(["sun": "sunny"])
        let step = try XCTUnwrap(MainStep.make(analysis: analysis, profile: sunny, month: 9, southern: false))
        let advice = Advice.make(analysis, step: step, profile: sunny)
        XCTAssertEqual(advice.lines, [.prepare("advice.rake"), .step(shade: true)])
        XCTAssertEqual(advice.note, "advice.sun")

        // Antwort eines älteren Vermittlers ohne `kind`: kein Schattenrasen geraten, der übrige Rat bleibt.
        var old = analysis
        for p in old.problems.indices { for c in old.problems[p].causes.indices { old.problems[p].causes[c].kind = nil } }
        let plain = Advice.make(old, step: step, profile: sunny)
        XCTAssertEqual(plain.lines, [.prepare("advice.rake"), .step(shade: false)])
        XCTAssertEqual(plain.note, "advice.cause")
    }

    func testCauseWithoutKindDecodes() throws {
        let json = #"{"name":"a","likelihood":"likely","seen":"","check":""}"#
        XCTAssertNil(try JSONDecoder().decode(Cause.self, from: Data(json.utf8)).kind)
    }

    func testWeedSeasonFollowsCalendar() {
        let tasks = CareCalendar.tasks(profile: profile(), problems: [], southern: false)
        XCTAssertEqual(WeedSeason.months(for: .byHand, tasks: tasks), [5, 6])
        XCTAssertEqual(WeedSeason.months(for: .natural, tasks: tasks), [4, 6, 9, 10])
        XCTAssertTrue(WeedSeason.months(for: .care, tasks: tasks).isEmpty)
    }

    // MARK: Zeichnung

    func testYearLanesFillWidth() {
        for current in [1, 9, 12, 13] {
            let lanes = YearGeometry.lanes(width: 353, current: current, wide: 72)
            XCTAssertEqual(lanes.count, 12)
            XCTAssertEqual((lanes.last?.x ?? 0) + (lanes.last?.width ?? 0), 353, accuracy: 0.01)
        }
        XCTAssertEqual(YearGeometry.lanes(width: 353, current: 9, wide: 72)[8].width, 72)
    }

    // MARK: Sicherung und Bezahlseite

    func testBackupKeepsSpotAreas() throws {
        var backup = Backup()
        backup.spotAreas = ["am zaun": 4]
        XCTAssertEqual(try Backup.decode(Backup.encoder.encode(backup)).spotAreas, ["am zaun": 4])
    }

    /// Früher stand in der englischen App auf einem deutschen iPhone „18. September 2027“ und „29,99 €“.
    func testDatesAndPricesFollowAppLanguage() {
        XCTAssertEqual(AppLocale.make(language: "en", region: "DE").identifier, "en_GB")
        XCTAssertEqual(AppLocale.make(language: "en", region: "US").identifier, "en_US")
        XCTAssertEqual(AppLocale.make(language: "de", region: "AT").identifier, "de_AT")
        XCTAssertEqual(AppLocale.make(language: "de", region: nil).identifier, "de_DE")
        let english = AppLocale.make(language: "en", region: "DE")
        XCTAssertEqual((29.99).formatted(.currency(code: "EUR").locale(english)), "€29.99")
    }

    func testTermsNameDayAndPrice() throws {
        let now = try XCTUnwrap(Heute.date("2027-09-11"))
        let yearly = PlanLine(id: "y", isYearly: true, price: "29,99 €", perMonth: nil, trialDays: 7)
        XCTAssertTrue(yearly.terms(now: now).contains("18"))
        XCTAssertTrue(yearly.terms(now: now).contains("29,99 €"))
        let monthly = PlanLine(id: "m", isYearly: false, price: "4,99 €", perMonth: nil, trialDays: 0)
        XCTAssertFalse(monthly.terms(now: now).contains("18"))
    }
}
