import PhotoCore
import SwiftData
import XCTest
@testable import Zyklus

/// Tagebuch: beginnen, beenden, fortführen, speichern, einlesen. Alles in einer Datenbank nur im Speicher.
@MainActor
final class TagebuchTests: XCTestCase {
    private var container: ModelContainer?
    private var endedBefore: [String]?

    override func setUp() async throws {
        endedBefore = UserDefaults.standard.stringArray(forKey: "endedPeriods")
        UserDefaults.standard.removeObject(forKey: "endedPeriods")
        container = try ModelContainer(for: DayLog.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    override func tearDown() async throws {
        container = nil
        if let endedBefore {
            UserDefaults.standard.set(endedBefore, forKey: "endedPeriods")
        } else {
            UserDefaults.standard.removeObject(forKey: "endedPeriods")
        }
    }

    private func makeContext() throws -> ModelContext {
        ModelContext(try XCTUnwrap(container))
    }

    private func d(_ m: Int, _ day: Int) -> Date {
        CycleMath.calendar.date(from: DateComponents(year: 2026, month: m, day: day))!
    }

    private func periodDays(_ context: ModelContext) -> [Date] {
        Diary.all(context).filter(\.isPeriod).map(\.day)
    }

    func testStartPeriodInventsNoFlowAndUndoRemovesTheDay() throws {
        let context = try makeContext()
        let undo = Diary.startPeriod(on: d(12, 1), in: context)
        let log = try XCTUnwrap(Diary.log(for: d(12, 1), in: context))
        XCTAssertTrue(log.isPeriod)
        XCTAssertNil(log.flow, "die Stärke wählt die Nutzerin selbst")
        Diary.undoStart(undo, in: context)
        XCTAssertNil(Diary.log(for: d(12, 1), in: context))
    }

    func testUndoRestoresExistingEntry() throws {
        let context = try makeContext()
        context.insert(DayLog(day: d(12, 1), flow: .spotting, symptoms: [.cramps]))
        let undo = Diary.startPeriod(on: d(12, 1), in: context)
        XCTAssertNil(Diary.log(for: d(12, 1), in: context)?.flow)
        Diary.undoStart(undo, in: context)
        let log = try XCTUnwrap(Diary.log(for: d(12, 1), in: context))
        XCTAssertFalse(log.isPeriod)
        XCTAssertEqual(log.flow, .spotting)
        XCTAssertEqual(log.symptoms, [.cramps])
    }

    func testStartAfterEndReopensThePeriod() throws {
        let context = try makeContext()
        Diary.startPeriod(on: d(12, 1), in: context)
        Diary.endPeriod(startedOn: d(12, 1))
        let undo = Diary.startPeriod(on: d(12, 2), in: context)
        XCTAssertFalse(Diary.endedFlag(d(12, 1)))
        Diary.undoStart(undo, in: context)
        XCTAssertTrue(Diary.endedFlag(d(12, 1)))
    }

    func testOpenPeriodFillsMissedDaysUntilUsualLength() throws {
        let context = try makeContext()
        Diary.startPeriod(on: d(12, 1), in: context)
        Diary.continueOpenPeriod(today: d(12, 3), usualPeriod: 5, in: context)
        XCTAssertEqual(periodDays(context), [d(12, 1), d(12, 2), d(12, 3)])
        Diary.continueOpenPeriod(today: d(12, 9), usualPeriod: 5, in: context)
        XCTAssertEqual(periodDays(context).count, 5)
    }

    func testOpenDaysStopAtNoFlow() {
        let last = PeriodSpan(start: d(12, 1), length: 1)
        XCTAssertEqual(Diary.openDays(last: last, today: d(12, 5), usualPeriod: 5, stops: [d(12, 3)]), [d(12, 2)])
        XCTAssertEqual(Diary.openDays(last: last, today: d(12, 1), usualPeriod: 5, stops: []), [])
    }

    func testFinishedPeriodDoesNotContinue() throws {
        let context = try makeContext()
        Diary.logFirstPeriod(start: d(12, 1), usualPeriod: 5, today: d(12, 3), in: context)
        XCTAssertEqual(periodDays(context).count, 3)
        XCTAssertFalse(Diary.endedFlag(d(12, 1)), "sie läuft noch")
        Diary.finishPeriod(PeriodSpan(start: d(12, 1), length: 3), lastDay: d(12, 2), in: context)
        XCTAssertEqual(periodDays(context), [d(12, 1), d(12, 2)])
        Diary.continueOpenPeriod(today: d(12, 4), usualPeriod: 5, in: context)
        XCTAssertEqual(periodDays(context), [d(12, 1), d(12, 2)])
    }

    func testFirstPeriodInThePastIsEnded() throws {
        let context = try makeContext()
        Diary.logFirstPeriod(start: d(11, 1), usualPeriod: 4, today: d(12, 1), in: context)
        XCTAssertEqual(periodDays(context).count, 4)
        XCTAssertTrue(Diary.endedFlag(d(11, 1)))
    }

    func testIsPeriodDay() {
        XCTAssertTrue(Diary.isPeriodDay(flow: .light, declined: [], was: false, hadFlow: nil))
        XCTAssertFalse(Diary.isPeriodDay(flow: .spotting, declined: [], was: true, hadFlow: nil))
        XCTAssertFalse(Diary.isPeriodDay(flow: nil, declined: [.flow], was: true, hadFlow: nil))
        XCTAssertFalse(Diary.isPeriodDay(flow: nil, declined: [], was: true, hadFlow: .heavy), "Stärke wieder abgewählt")
        XCTAssertTrue(Diary.isPeriodDay(flow: nil, declined: [], was: true, hadFlow: nil), "nur Stimmung nachgetragen")
    }

    func testSaveWritesAndClearsAnEntry() throws {
        let context = try makeContext()
        var draft = EntryDraft.from(nil, day: d(12, 1))
        draft.toggle(Symptom.cramps)
        Diary.save(draft, on: d(12, 1), today: d(12, 1), in: context)
        XCTAssertEqual(Diary.log(for: d(12, 1), in: context)?.symptoms, [.cramps])
        draft.toggle(Symptom.cramps)
        Diary.save(draft, on: d(12, 1), today: d(12, 1), in: context)
        XCTAssertNil(Diary.log(for: d(12, 1), in: context), "ein leerer Eintrag verschwindet")
    }

    func testPositiveTestPausesOnlyWhenRecentAndNew() throws {
        XCTAssertTrue(Diary.pausesForecast(added: true, day: d(12, 1), today: d(12, 2), lastPeriodStart: d(11, 1)))
        XCTAssertFalse(Diary.pausesForecast(added: false, day: d(12, 1), today: d(12, 2), lastPeriodStart: nil))
        XCTAssertFalse(Diary.pausesForecast(added: true, day: d(10, 1), today: d(12, 2), lastPeriodStart: nil), "zu lange her")
        XCTAssertFalse(Diary.pausesForecast(added: true, day: d(12, 1), today: d(12, 20), lastPeriodStart: d(12, 10)), "danach kam eine Periode")
        let context = try makeContext()
        var draft = EntryDraft.from(nil, day: d(12, 1))
        draft.toggle(Symptom.testPositive)
        XCTAssertTrue(Diary.save(draft, on: d(12, 1), today: d(12, 1), in: context))
        XCTAssertFalse(Diary.save(draft, on: d(12, 1), today: d(12, 1), in: context), "beim zweiten Speichern nicht noch einmal")
    }

    /// Nach einer Reise liegt die alte Mitternacht am Vortag; der Kalendertag bleibt trotzdem derselbe.
    func testRealignKeepsTheCalendarDay() throws {
        let context = try makeContext()
        let log = DayLog(day: d(12, 10), isPeriod: true)
        context.insert(log)
        log.day = d(12, 10).addingTimeInterval(-6 * 3600)
        Diary.realign(in: context)
        XCTAssertEqual(log.day, d(12, 10))
        log.dayKey = 0
        Diary.realign(in: context)
        XCTAssertEqual(log.dayKey, 20_261_210, "alte Einträge bekommen die feste Tageszahl")
    }

    func testImportKeepsExistingDays() throws {
        let context = try makeContext()
        context.insert(DayLog(day: d(12, 1), note: "von hier"))
        let values = [DayValue(day: d(12, 1), note: "aus der Datei"), DayValue(day: d(11, 1), isPeriod: true),
                      DayValue(day: d(11, 5))]
        XCTAssertEqual(Diary.importDays(values, today: d(12, 2), in: context), 1, "vorhandene und leere Tage zählen nicht")
        XCTAssertEqual(Diary.log(for: d(12, 1), in: context)?.note, "von hier")
        XCTAssertTrue(Diary.endedFlag(d(11, 1)), "eingelesene Perioden laufen nicht weiter")
    }

    func testDeleteAllRemovesEverything() throws {
        let context = try makeContext()
        Diary.startPeriod(on: d(12, 1), in: context)
        Diary.endPeriod(startedOn: d(12, 1))
        Diary.deleteAll(in: context)
        XCTAssertTrue(Diary.all(context).isEmpty)
        XCTAssertFalse(Diary.endedFlag(d(12, 1)))
    }

    func testLastPill() {
        let logs = [DayLog(day: d(12, 1), symptoms: [.pillTaken]), DayLog(day: d(12, 3), symptoms: [.pillMissed]),
                    DayLog(day: d(12, 5), symptoms: [.cramps])]
        XCTAssertEqual(Diary.lastPill(logs), d(12, 3))
    }
}

/// Vorausschau, Blüte, Bericht, Sicherung und Erinnerungen ohne Datenbank.
final class RechnenTests: XCTestCase {
    private func d(_ m: Int, _ day: Int) -> Date {
        CycleMath.calendar.date(from: DateComponents(year: 2026, month: m, day: day))!
    }

    // MARK: Kalender

    func testDayKeyIsIndependentOfTimeZone() throws {
        var vienna = Calendar(identifier: .gregorian), tokyo = Calendar(identifier: .gregorian)
        vienna.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Vienna"))
        tokyo.timeZone = try XCTUnwrap(TimeZone(identifier: "Asia/Tokyo"))
        let a = try XCTUnwrap(CycleMath.date(key: 20_261_224, calendar: vienna))
        let b = try XCTUnwrap(CycleMath.date(key: 20_261_224, calendar: tokyo))
        XCTAssertNotEqual(a, b)
        XCTAssertEqual(CycleMath.key(a, calendar: vienna), 20_261_224)
        XCTAssertEqual(CycleMath.key(b, calendar: tokyo), 20_261_224)
        XCTAssertNil(CycleMath.date(key: 20_260_230, calendar: vienna), "30. Februar gibt es nicht")
    }

    func testWeeksCoverTheMonthFromMonday() {
        let weeks = CycleMath.weeks(of: CycleMath.monthStart(d(12, 24)))
        XCTAssertEqual(weeks.first, d(11, 30))
        XCTAssertEqual(weeks.last, d(12, 28))
        XCTAssertEqual(weeks.count, 5)
        XCTAssertEqual(CycleMath.weekdaySymbols(Locale(identifier: "en")), ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"])
    }

    // MARK: Vorausschau

    func testRunningPeriodDoesNotShortenTheAverage() {
        let p = [PeriodSpan(start: d(11, 1), length: 6), PeriodSpan(start: d(11, 29), length: 1)]
        XCTAssertEqual(CycleMath.periodLengths(p, today: d(11, 29)), [6])
        XCTAssertEqual(CycleMath.forecast(periods: p, today: d(11, 29)).periodLength, 6)
        XCTAssertEqual(CycleMath.periodLengths(p, today: d(12, 5)), [6, 1], "vorbei: zählt mit")
    }

    func testCountedDropsGaps() {
        XCTAssertEqual(CycleMath.counted([28, 90, 7, 30]), [28, 30])
    }

    /// Bleibt die Periode aus, nennt die App keine fruchtbaren Tage und erfindet keinen neuen Zyklus.
    func testLateForecastStaysHonest() {
        let p = [PeriodSpan(start: d(9, 1), length: 5)]
        let f = CycleMath.forecast(periods: p, today: d(12, 5))
        XCTAssertEqual(f.nextStart, d(9, 29))
        XCTAssertEqual(f.lateDays, 67)
        XCTAssertNil(f.fertile)
        XCTAssertNil(f.ovulation)
        XCTAssertNil(CycleMath.upcomingFertile(f, today: d(12, 5)))
        XCTAssertTrue(f.mayMissEntry)
        XCTAssertTrue(f.suggestsDoctor)
        let projected = CycleMath.projected(periods: p, today: d(12, 5), usualCycle: 28, usualPeriod: 5)
        XCTAssertEqual(projected.period.min(), d(12, 5))
        XCTAssertEqual(projected.period.count, 5)
        XCTAssertTrue(projected.fertile.isEmpty)
        XCTAssertTrue(projected.ovulation.isEmpty)
    }

    func testLateTextGoesFromReasonsToDoctor() {
        let p = [PeriodSpan(start: d(9, 1), length: 5)]
        func more(_ day: Date) -> [String] {
            ForecastText(CycleMath.forecast(periods: p, today: day), today: day, showFertile: true, conceive: true).more
        }
        XCTAssertEqual(more(d(10, 2)), [T("phase.late.d")])
        XCTAssertEqual(more(d(10, 20)), [T("today.late.missing", 50)])
        XCTAssertEqual(more(d(12, 5)), [T("today.late.doctor")])
    }

    /// Mit Pille passt die Rechnung nach dem Kalender nicht.
    func testPillHidesFertileDays() {
        let settings = CycleSettings()
        XCTAssertTrue(FertileWindow.isShown(settings, plan: ReminderPlan(), lastPill: nil, today: d(12, 1)))
        XCTAssertFalse(FertileWindow.isShown(settings, plan: ReminderPlan(pill: true), lastPill: nil, today: d(12, 1)))
        XCTAssertFalse(FertileWindow.isShown(settings, plan: ReminderPlan(), lastPill: d(11, 20), today: d(12, 1)))
        XCTAssertTrue(FertileWindow.isShown(settings, plan: ReminderPlan(), lastPill: d(9, 1), today: d(12, 1)))
        var paused = settings
        paused.paused = true
        XCTAssertFalse(FertileWindow.isShown(paused, plan: ReminderPlan(), lastPill: nil, today: d(12, 1)))
    }

    // MARK: Die Linie, die sich teilt

    /// Zyklen mit den angegebenen Längen, die letzte Periode beginnt am 26. Nov. 2026.
    private func spans(_ lengths: [Int]) -> [PeriodSpan] {
        var start = d(11, 26)
        var result = [PeriodSpan(start: start, length: 5)]
        for length in lengths.reversed() {
            start = CycleMath.add(-length, to: start)
            result.insert(PeriodSpan(start: start, length: 5), at: 0)
        }
        return result
    }

    func testStartSpanIsNeverASingleDay() {
        let real = StartSpan.make(CycleMath.forecast(periods: spans([28, 29, 30, 29, 28]), today: d(12, 19)))
        XCTAssertEqual(real, StartSpan(first: 29, expected: 30, last: 31, firstIsMeasured: true, lastIsMeasured: true))
        let equal = StartSpan.make(CycleMath.forecast(periods: spans([29, 29, 29]), today: d(12, 19)))
        XCTAssertEqual(equal, StartSpan(first: 29, expected: 30, last: 31), "gleich lange Zyklen: je ein Tag Vorsicht")
        let one = StartSpan.make(CycleMath.forecast(periods: spans([29]), today: d(12, 19)))
        XCTAssertEqual(one, StartSpan(first: 27, expected: 30, last: 33), "ein Zyklus belegt noch keine Spanne")
        let none = StartSpan.make(CycleMath.forecast(periods: spans([]), today: d(12, 19)))
        XCTAssertEqual(none, StartSpan(first: 26, expected: 29, last: 32), "nur die Angabe aus dem Fragebogen (28 Tage)")
    }

    func testStartSpanDatesAndEarlyDays() {
        let f = CycleMath.forecast(periods: spans([28, 29, 30, 29, 28]), today: d(12, 19))
        XCTAssertEqual(f.cycleStart, d(11, 26))
        XCTAssertEqual(StartSpan.dates(f), d(12, 24)...d(12, 26))
        XCTAssertEqual(StartSpan.earlyDays(f, today: d(12, 19)), [d(12, 24)])
        XCTAssertEqual(StartSpan.earlyDays(f, today: d(12, 25)), [], "vergangene Tage sind nicht mehr möglich")
        XCTAssertNil(StartSpan.dates(CycleMath.forecast(periods: [], today: d(12, 19))))
    }

    /// Vor der Spanne „in 5–7 Tagen“, in der Spanne „jeden Tag möglich“, erst nach ihrem letzten Tag „später als geschätzt“.
    func testHeadlineFollowsTheSpan() {
        let p = spans([28, 29, 30, 29, 28])
        func head(_ day: Date) -> TodayHeadline? { TodayHeadline.make(CycleMath.forecast(periods: p, today: day)) }
        XCTAssertEqual(head(d(12, 19))?.title, NoBreak.numbers(T("today.head.in", 5, 7)))
        XCTAssertEqual(head(d(12, 24))?.title, T("today.head.any"))
        XCTAssertEqual(head(d(12, 26))?.title, T("today.head.any"))
        XCTAssertEqual(head(d(12, 26))?.isLate, false)
        XCTAssertEqual(head(d(12, 27))?.title, T("today.late.one"))
        XCTAssertEqual(head(d(12, 28))?.title, T("today.late", 2))
        XCTAssertEqual(head(d(12, 28))?.isLate, true)
        XCTAssertEqual(head(d(11, 28))?.title, NoBreak.lastWord(T("today.head.period", 3)))
        XCTAssertNil(TodayHeadline.make(CycleMath.forecast(periods: [], today: d(12, 19))))
    }

    func testBranchHasOneArmPerCycleLength() throws {
        let p = spans([28, 29, 30, 29, 28])
        let f = CycleMath.forecast(periods: p, today: d(12, 19))
        let model = try XCTUnwrap(BranchModel.make(spans: p, forecast: f, showFertile: true))
        XCTAssertEqual(model.arms.map(\.day), [29, 30, 31])
        XCTAssertEqual(model.arms.map(\.weight), [2, 2, 1])
        XCTAssertEqual(model.today, 24)
        XCTAssertEqual(model.periodDays, 5)
        XCTAssertEqual(model.fertile, 11...17)
        XCTAssertEqual(model.tone(3), .period)
        XCTAssertEqual(model.tone(14), .fertile)
        XCTAssertEqual(model.tone(30), .possible)
        XCTAssertEqual(model.tone(20), .plain)
        let hidden = BranchModel.make(spans: p, forecast: f, showFertile: false)
        XCTAssertNil(hidden?.fertile, "ausgeblendet heißt auch in der Linie ausgeblendet")
        XCTAssertNil(BranchModel.make(spans: [], forecast: CycleMath.forecast(periods: [], today: d(12, 19)), showFertile: true))
    }

    /// Von oben nach unten, an jedem Tag des Zyklus und weit darüber hinaus: Die Lage wächst mit jedem Tag.
    func testBranchLayoutRunsDownwards() throws {
        let p = spans([28, 29, 30, 29, 28])
        for offset in [0, 1, 7, 23, 27, 28, 29, 30, 31, 45, 120] {
            let day = CycleMath.add(offset, to: d(11, 26))
            let f = CycleMath.forecast(periods: p, today: day)
            let layout = BranchLayout(try XCTUnwrap(BranchModel.make(spans: p, forecast: f, showFertile: true)))
            let ys = (1...layout.model.lastDay).map(layout.y)
            for (a, b) in zip(ys, ys.dropFirst()) { XCTAssertLessThan(a, b, "Tag \(offset + 1)") }
            XCTAssertLessThan(layout.height, 420, "passt mit Überschrift und Knopf auf eine Seite")
            XCTAssertEqual(layout.day(atY: layout.y(layout.model.today)), layout.model.today, "Tipp auf den Punkt")
            let arms = layout.armLines(trunkX: 100)
            XCTAssertEqual(arms.count, layout.model.arms.filter { $0.day > layout.model.today }.count)
            XCTAssertEqual(arms.first.map { $0.fromX == $0.toX } ?? true, true, "der längste Zyklus läuft gerade weiter")
            for arm in arms { XCTAssertGreaterThan(arm.to, arm.from) }
        }
    }

    func testBranchLabelsNeverOverlap() throws {
        let layout = BranchLayout(.example(today: d(12, 19)))
        let shown = layout.fitting([24, 30, 29, 31, 1, 25, 26, 27, 28], minDistance: 20)
        XCTAssertEqual(Array(shown.prefix(4)), [24, 30, 29, 31])
        for a in shown { for b in shown where a != b { XCTAssertGreaterThanOrEqual(abs(layout.y(a) - layout.y(b)), 20) } }
        XCTAssertEqual(layout.fitting([24, 24, 99], minDistance: 20), [24], "nichts doppelt, nichts außerhalb")
    }

    func testHistoryHeadlineNamesTheRange() throws {
        let several = try XCTUnwrap(CycleSummary.make(completed: [28, 29, 30]))
        XCTAssertEqual(HistorySummaryLine.headline(several), NoBreak.numbers(T("hist.head.range", 28, 30)))
        XCTAssertTrue(HistorySummaryLine.detail(several, avgPeriod: 5).hasPrefix(NoBreak.numbers(T("hist.head.average", 29))))
        let one = try XCTUnwrap(CycleSummary.make(completed: [29]))
        XCTAssertEqual(HistorySummaryLine.headline(one), NoBreak.all(T("hist.days", 29)))
        XCTAssertEqual(HistorySummaryLine.detail(one, avgPeriod: nil), "", "der Schnitt steht schon groß darüber")
    }

    func testPaywallExampleMatchesItsSentence() {
        XCTAssertEqual(PatternPicture.hits, 4)
        XCTAssertEqual(PatternPicture.days.count, 5)
        XCTAssertTrue(PatternPicture.days.compactMap { $0 }.allSatisfy { (1...HistoryView.daysBefore).contains($0) })
    }

    func testLegendIsShort() {
        XCTAssertEqual(CalendarLegend.compact([.period, .possible, .forecast, .fertileOvulation, .entry]), [.period, .forecast, .fertile])
        XCTAssertEqual(CalendarLegend.compact([.entry]), [])
    }

    func testSummaryLineUsesCommas() {
        let line = EntrySummary(shown: ["gereizt", "Heißhunger"], hidden: 0).line
        XCTAssertEqual(line, "gereizt, Heißhunger")
    }

    // MARK: Eintragen

    func testInvalidTemperatureIsNoticed() {
        var draft = EntryDraft(day: d(12, 1))
        XCTAssertFalse(draft.hasInvalidTemperature)
        draft.temperature = "36,6"
        XCTAssertEqual(draft.temperatureValue, 36.6)
        draft.temperature = "366"
        XCTAssertTrue(draft.hasInvalidTemperature)
        XCTAssertTrue(draft.hasChanges(comparedTo: EntryDraft(day: d(12, 1))))
    }

    // MARK: Bericht und Sicherung

    private var history: [DayValue] {
        [d(7, 1), d(7, 29), d(8, 26), d(9, 23), d(10, 21)].flatMap { start in
            (0..<4).map { DayValue(day: CycleMath.add($0, to: start), isPeriod: true) }
        }
    }

    func testFreeReportHasThreeCompletedCycles() {
        let rows = CycleReport.rows(logs: history, limit: CycleReport.freeRows)
        let figures = CycleReport.figures(rows)
        XCTAssertEqual(figures.completed, 3)
        XCTAssertEqual(figures.cycles, [28, 28, 28])
        XCTAssertFalse(figures.skipsSome)
        XCTAssertEqual(CycleReport.values(history, limit: CycleReport.freeRows).map(\.day).min(), d(7, 29))
        XCTAssertEqual(CycleReport.values(history, limit: nil).count, history.count)
    }

    func testReportNamesSkippedCycles() {
        let values = [d(1, 1), d(1, 29), d(5, 1)].map { DayValue(day: $0, isPeriod: true) }
        let figures = CycleReport.figures(CycleReport.rows(logs: values, limit: nil))
        XCTAssertEqual(figures.cycles, [28])
        XCTAssertEqual(figures.completed, 2)
        XCTAssertTrue(figures.skipsSome)
        XCTAssertFalse(CycleReport.pdf(logs: values, limit: nil, today: d(6, 1)).isEmpty)
    }

    /// Die Sicherung lässt sich vollständig wieder einlesen, auch Notizen mit Semikolon, Anführungszeichen und Umbruch.
    func testBackupRoundTrip() throws {
        let values = [DayValue(day: d(12, 1), isPeriod: true, flow: .heavy, symptoms: [.cramps, .eggWhite], temperature: 36.55,
                               note: "müde; \"sehr\"\nund Kaffee", declined: [.group(.mood)]),
                      DayValue(day: d(12, 2), note: "ruhig")]
        let text = CycleReport.csv(logs: values)
        XCTAssertEqual(text.unicodeScalars.first, "\u{FEFF}")
        XCTAssertFalse(text.unicodeScalars.contains("\u{00AD}"), "keine unsichtbaren Trennstellen in der Tabelle")
        XCTAssertEqual(CycleReport.values(csv: text, today: d(12, 24)), values)
        XCTAssertEqual(CycleReport.values(csv: text, today: d(12, 1))?.count, 1, "keine Tage in der Zukunft")
        XCTAssertNil(CycleReport.values(csv: "a;b;c\n1;2;3", today: d(12, 24)), "fremde Datei")
    }

    @MainActor
    func testSharedFileIsRemovedAgain() throws {
        let file = try XCTUnwrap(SharedFile.make(Data("x".utf8), name: "probe.csv"))
        XCTAssertTrue(FileManager.default.fileExists(atPath: file.url.path))
        SharedFile.removeAll()
        XCTAssertFalse(FileManager.default.fileExists(atPath: file.url.path))
    }

    // MARK: Erinnerungen

    func testRemindersAreOffAndNeutralByDefault() throws {
        let plan = ReminderPlan()
        XCTAssertFalse(plan.isAnyOn)
        XCTAssertTrue(plan.discreet)
        // Ältere Fassung ohne das Feld „discreet“.
        let old = Data(#"{"periodSoon":true,"pillHour":7}"#.utf8)
        let read = try JSONDecoder().decode(ReminderPlan.self, from: old)
        XCTAssertEqual(read, ReminderPlan(periodSoon: true, pillHour: 7))
    }

    func testReminderDates() {
        let f = CycleMath.forecast(periods: [PeriodSpan(start: d(12, 1), length: 5)], today: d(12, 6))
        let plan = ReminderPlan(periodSoon: true, fertile: true)
        let dates = plan.dates(for: f, settings: CycleSettings(), showsFertile: true, now: d(12, 6))
        XCTAssertEqual(dates.period.map(CycleMath.day), d(12, 27), "zwei Tage vor dem 29. Dezember")
        XCTAssertEqual(dates.fertile.map(CycleMath.day), d(12, 10))
        XCTAssertNil(plan.dates(for: f, settings: CycleSettings(), showsFertile: false, now: d(12, 6)).fertile)
        var paused = CycleSettings()
        paused.paused = true
        XCTAssertNil(plan.dates(for: f, settings: paused, now: d(12, 6)).period)
    }

    /// Der neutrale Text auf dem Sperrbildschirm verrät nichts.
    func testNeutralNotificationsNameNothingPrivate() {
        for word in ["Periode", "Pille", "fruchtbar"] {
            XCTAssertFalse(T("rem.neutral.body").contains(word))
            XCTAssertFalse(T("rem.neutral.daily").contains(word))
        }
    }
}
