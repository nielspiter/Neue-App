import PhotoCore
import SwiftData
import XCTest
@testable import Zyklus

/// Tagebuch: beginnen, beenden, fortführen, speichern, einlesen. Alles in einer Datenbank nur im Speicher.
@MainActor
final class TagebuchTests: XCTestCase {
    private var container: ModelContainer?
    private var endedBefore: [String]?
    private var undoBefore: Data?

    override func setUp() async throws {
        endedBefore = UserDefaults.standard.stringArray(forKey: "endedPeriods")
        UserDefaults.standard.removeObject(forKey: "askEndPeriods")
        UserDefaults.standard.removeObject(forKey: "endedPeriods")
        undoBefore = UserDefaults.standard.data(forKey: "startUndo")
        UserDefaults.standard.removeObject(forKey: "startUndo")
        container = try ModelContainer(for: DayLog.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    override func tearDown() async throws {
        container = nil
        if let endedBefore {
            UserDefaults.standard.set(endedBefore, forKey: "endedPeriods")
        } else {
            UserDefaults.standard.removeObject(forKey: "endedPeriods")
        }
        if let undoBefore {
            UserDefaults.standard.set(undoBefore, forKey: "startUndo")
        } else {
            UserDefaults.standard.removeObject(forKey: "startUndo")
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

    /// „Rückgängig“ nimmt nur den Beginn zurück; was danach eingetragen wurde, bleibt.
    func testUndoKeepsWhatWasAddedLater() throws {
        let context = try makeContext()
        let undo = Diary.startPeriod(on: d(12, 1), in: context)
        let log = try XCTUnwrap(Diary.log(for: d(12, 1), in: context))
        log.symptoms = [.tired]
        Diary.setFlow(.medium, on: d(12, 1), in: context)
        XCTAssertEqual(log.flow, .medium)
        Diary.undoStart(undo, in: context)
        let after = try XCTUnwrap(Diary.log(for: d(12, 1), in: context))
        XCTAssertFalse(after.isPeriod)
        XCTAssertNil(after.flow)
        XCTAssertEqual(after.symptoms, [.tired])
    }

    /// „Rückgängig“ bleibt den ganzen Tag, auch nach einem Neustart der App, und verschwindet am nächsten.
    func testUndoIsRememberedForTheDay() throws {
        let context = try makeContext()
        let undo = Diary.startPeriod(on: d(12, 1), in: context)
        Diary.remember(undo)
        XCTAssertEqual(Diary.rememberedUndo(today: d(12, 1), logs: Diary.all(context)), undo)
        XCTAssertNil(Diary.rememberedUndo(today: d(12, 2), logs: Diary.all(context)))
        XCTAssertNil(Diary.rememberedUndo(today: d(12, 1), logs: []), "ohne Periodentag nichts zurückzunehmen")
        Diary.undoStart(undo, in: context)
        XCTAssertNil(Diary.rememberedUndo(today: d(12, 1), logs: Diary.all(context)))
    }

    func testSetFlowOnlyOnPeriodDaysAndTogglesOff() throws {
        let context = try makeContext()
        Diary.setFlow(.heavy, on: d(12, 1), in: context)
        XCTAssertNil(Diary.log(for: d(12, 1), in: context))
        Diary.startPeriod(on: d(12, 1), in: context)
        Diary.setFlow(.spotting, on: d(12, 1), in: context)
        XCTAssertNil(Diary.log(for: d(12, 1), in: context)?.flow, "Schmierblutung ist kein Periodentag")
        Diary.setFlow(.heavy, on: d(12, 1), in: context)
        XCTAssertEqual(Diary.log(for: d(12, 1), in: context)?.flow, .heavy)
        Diary.setFlow(.heavy, on: d(12, 1), in: context)
        XCTAssertNil(Diary.log(for: d(12, 1), in: context)?.flow)
    }

    /// Beispieldaten der Bildschirmfotos: Jeder Fall zeigt den Stand, für den er da ist.
    func testDemoCasesShowTheirState() {
        func forecast(_ example: DemoData.Case) -> Forecast {
            CycleMath.forecast(periods: Diary.periodSpans(DemoData.samples(example, today: d(12, 25))), today: d(12, 25))
        }
        let usual = forecast(.usual)
        XCTAssertEqual(usual.cycleDay, 24)
        XCTAssertEqual(usual.cycleLength, 29)
        XCTAssertEqual(usual.recentCycles, [29, 30, 28, 29, 29])
        XCTAssertEqual(StartSpan.dates(usual)?.lowerBound, d(12, 30))
        XCTAssertEqual(forecast(.start).periodDay, 1)
        XCTAssertEqual(forecast(.period).periodDay, 3)
        XCTAssertEqual(TodayHead.make(forecast(.late), today: d(12, 25))?.figure, "3")
        XCTAssertEqual(forecast(.late).cycleDay, 34)
        XCTAssertEqual(forecast(.conceive).cycleDay, 9)
        XCTAssertEqual(forecast(.conceive).fertile.map { CycleMath.days(from: d(12, 25), to: $0.lowerBound) }, 2)
    }

    /// „Alle Daten löschen“ führt zurück zur Begrüßung: `StartRoot` liest dieselben Speicherplätze, die der Kern löscht.
    func testResetLeadsBackToTheWelcomePage() {
        let defaults = UserDefaults.standard
        let before = (defaults.object(forKey: StartStage.key), defaults.object(forKey: StartStage.pageKey), OnboardingStore.load())
        defaults.set(StartStage.done.rawValue, forKey: StartStage.key)
        defaults.set(StartFlow.Page.birth.rawValue, forKey: StartStage.pageKey)
        OnboardingStore.reset()
        XCTAssertNil(defaults.object(forKey: StartStage.key))
        XCTAssertNil(defaults.object(forKey: StartStage.pageKey))
        if let stage = before.0 { defaults.set(stage, forKey: StartStage.key) }
        if let page = before.1 { defaults.set(page, forKey: StartStage.pageKey) }
        OnboardingStore.save(before.2)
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
        let starts = PossibleStarts.make(f, today: d(12, 5))
        XCTAssertTrue(starts.likely.isEmpty)
        XCTAssertEqual(starts.possible.min(), d(12, 5))
        XCTAssertEqual(starts.possible.count, PossibleStarts.lateDays)
        XCTAssertTrue(projected.fertile.isEmpty)
        XCTAssertTrue(projected.ovulation.isEmpty)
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

    // MARK: Spanne der möglichen Anfänge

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
        XCTAssertEqual(real, StartSpan(first: 29, expected: 30, last: 31))
        let equal = StartSpan.make(CycleMath.forecast(periods: spans([29, 29, 29]), today: d(12, 19)))
        XCTAssertEqual(equal, StartSpan(first: 29, expected: 30, last: 31), "gleich lange Zyklen: je ein Tag Vorsicht")
        let one = StartSpan.make(CycleMath.forecast(periods: spans([29]), today: d(12, 19)))
        XCTAssertEqual(one, StartSpan(first: 27, expected: 30, last: 33), "ein Zyklus belegt noch keine Spanne")
        let none = StartSpan.make(CycleMath.forecast(periods: spans([]), today: d(12, 19)))
        XCTAssertEqual(none, StartSpan(first: 26, expected: 29, last: 32), "nur die Angabe aus dem Fragebogen (28 Tage)")
    }

    func testStartSpanDates() {
        let f = CycleMath.forecast(periods: spans([28, 29, 30, 29, 28]), today: d(12, 19))
        XCTAssertEqual(f.cycleStart, d(11, 26))
        XCTAssertEqual(StartSpan.dates(f), d(12, 24)...d(12, 26))
        XCTAssertEqual(StartSpan.expectedDate(f), d(12, 25))
        XCTAssertNil(StartSpan.dates(CycleMath.forecast(periods: [], today: d(12, 19))))
    }

    /// Heute, Kalender und Pflanze nennen dieselben Tage; mit jedem Zyklus voraus wird die Spanne breiter.
    func testPossibleStartsMatchTheSpan() {
        let f = CycleMath.forecast(periods: spans([28, 29, 30, 29, 28]), today: d(12, 19))
        let starts = PossibleStarts.make(f, today: d(12, 19))
        XCTAssertTrue(starts.likely.contains(d(12, 25)))
        XCTAssertTrue(starts.possible.isSuperset(of: [d(12, 24), d(12, 26)]))
        XCTAssertFalse(starts.possible.contains(d(12, 23)))
        XCTAssertEqual(starts.likely.count, PossibleStarts.cycles)
        XCTAssertEqual(starts.possible.count, 2 + 4 + 6)
        let later = PossibleStarts.make(f, today: d(12, 25))
        XCTAssertFalse(later.possible.contains(d(12, 24)), "vergangene Tage sind nicht mehr möglich")
        XCTAssertEqual(PossibleStarts.make(CycleMath.forecast(periods: [], today: d(12, 19)), today: d(12, 19)), PossibleStarts())
    }

    /// Vor der Spanne „5–7 Tage“, in der Spanne „jeden Tag möglich“, erst nach ihrem letzten Tag „später als geschätzt“.
    func testHeadFollowsTheSpan() {
        let p = spans([28, 29, 30, 29, 28])
        func head(_ day: Date) -> TodayHead? { TodayHead.make(CycleMath.forecast(periods: p, today: day), today: day) }
        XCTAssertEqual(head(d(12, 19))?.figure, TodayHead.range(5, 7))
        XCTAssertEqual(head(d(12, 19))?.title, T("unit.days"))
        XCTAssertEqual(head(d(12, 19))?.detail, T("today.until"))
        XCTAssertEqual(head(d(12, 24))?.title, T("today.head.any"))
        XCTAssertNil(head(d(12, 26))?.figure)
        XCTAssertEqual(head(d(12, 26))?.isLate, false)
        XCTAssertEqual(head(d(12, 27))?.figure, "1")
        XCTAssertEqual(head(d(12, 27))?.title, T("today.unit.late.one"))
        XCTAssertEqual(head(d(12, 28))?.title, T("today.unit.late"))
        XCTAssertEqual(head(d(12, 28))?.isLate, true)
        XCTAssertEqual(head(d(11, 28))?.figure, T("today.fig.period", 3))
        XCTAssertNil(TodayHead.make(CycleMath.forecast(periods: [], today: d(12, 19)), today: d(12, 19)))
        XCTAssertEqual(TodayHead.range(6, 6), "6")
        XCTAssertEqual(head(d(12, 19))?.spoken.contains("\u{200A}"), false)
    }

    /// Kinderwunsch: Erst zählt die Zahl bis zu den fruchtbaren Tagen, danach wieder bis zur Periode.
    func testHeadCountsToFertileDaysWhenTryingToConceive() {
        let p = spans([28, 29, 30, 29, 28])
        func head(_ day: Date) -> TodayHead? {
            let f = CycleMath.forecast(periods: p, today: day)
            return TodayHead.make(f, today: day, fertile: f.fertile)
        }
        // Eisprung 11. Dez., Fenster 6. bis 12. Dez.
        XCTAssertEqual(head(d(12, 4))?.figure, "2")
        XCTAssertEqual(head(d(12, 4))?.detail, T("today.untilFertile"))
        XCTAssertEqual(head(d(12, 5))?.title, T("unit.day"))
        XCTAssertNil(head(d(12, 8))?.figure)
        XCTAssertEqual(head(d(12, 8))?.title, T("phase.fertile"))
        XCTAssertEqual(head(d(12, 19))?.detail, T("today.until"))
    }

    func testLateTextGoesFromReasonsToDoctor() {
        let p = [PeriodSpan(start: d(9, 1), length: 5)]
        func text(_ day: Date) -> String { LateText.make(CycleMath.forecast(periods: p, today: day)) }
        XCTAssertEqual(text(d(10, 2)), T("phase.late.d"))
        XCTAssertEqual(text(d(10, 20)), T("today.late.missing", 50))
        XCTAssertEqual(text(d(12, 5)), T("today.late.doctor"))
    }

    // MARK: Die Pflanze

    private func model(_ day: Date, lengths: [Int] = [28, 29, 30, 29, 28], showFertile: Bool = true,
                       focus: Bool = false) throws -> PlantModel {
        let p = spans(lengths)
        return try XCTUnwrap(PlantModel.make(spans: p, flows: [d(11, 27): .heavy], forecast: CycleMath.forecast(periods: p, today: day),
                                             showFertile: showFertile, focusFertile: focus))
    }

    func testPlantModel() throws {
        let m = try model(d(12, 19))
        XCTAssertEqual(m.stage, .waiting)
        XCTAssertEqual(m.today, 24)
        XCTAssertEqual(m.flows, [nil, .heavy, nil, nil, nil])
        XCTAssertEqual(m.fertile, 11...17)
        XCTAssertEqual(m.fertilePassed, Array(11...17))
        XCTAssertTrue(m.fertileAhead.isEmpty)
        XCTAssertEqual(m.tone(3), .period)
        XCTAssertEqual(m.tone(14), .fertile)
        XCTAssertEqual(m.tone(20), .plain)
        XCTAssertEqual(m.tone(30), .possible)
        XCTAssertNil(try model(d(12, 19), showFertile: false).fertile, "ausgeblendet heißt auch hier ausgeblendet")
        let late = try model(d(12, 29))
        XCTAssertEqual(late.stage, .late)
        XCTAssertNil(late.fertile)
        XCTAssertEqual(try model(d(12, 4)).fertileAhead, Array(11...17))
        XCTAssertNil(PlantModel.make(spans: [], flows: [:], forecast: CycleMath.forecast(periods: [], today: d(12, 19)), showFertile: true))
    }

    /// An jedem Tag des Zyklus und weit darüber hinaus: Die Zeit wächst nach oben, nichts steht außerhalb des Bildes.
    func testPlantGrowsUpwardsOnEveryDay() throws {
        for lengths in [[28, 29, 30, 29, 28], [], [21, 36, 24], [45, 45]] {
            for offset in Array(0...50) + [120] {
                let layout = PlantLayout(try model(CycleMath.add(offset, to: d(11, 26)), lengths: lengths))
                let m = layout.model, name = "\(lengths) Tag \(offset + 1)"
                let ys = (1...m.today).map(layout.y)
                for (older, newer) in zip(ys, ys.dropFirst()) { XCTAssertGreaterThan(older, newer, name) }
                XCTAssertEqual(layout.y(m.today), layout.todayY, name)
                XCTAssertLessThanOrEqual(layout.height, 430, name)
                XCTAssertLessThan(layout.fork, layout.todayY, name)
                for day in m.fertileAhead {
                    XCTAssertLessThan(layout.aheadY(day), layout.todayY - 20, name)
                    XCTAssertGreaterThan(layout.aheadY(day), layout.fork, name)
                }
                for top in layout.tops {
                    XCTAssertGreaterThan(top.center.x - top.radius, 0, name)
                    XCTAssertLessThan(top.center.x + top.radius, 393, name)
                    XCTAssertLessThan(top.center.y + top.radius, layout.fork, name)
                }
                XCTAssertEqual(layout.day(at: CGPoint(x: layout.x, y: layout.todayY)), m.today, name)
            }
        }
    }

    /// Unter „Heute“ hat jedes Zeichen seine Zeile, egal an welchem Tag der letzte Eintrag war, auch auf dem kleinsten iPhone.
    func testPastRowsNeverCollide() throws {
        for isCompact in [false, true] {
            for cycleDay in 7...29 {
                let m = try model(CycleMath.add(cycleDay - 1, to: d(11, 26)))
                let entries: [Int?] = [nil] + (6...cycleDay).map { Optional($0) }
                for entry in entries {
                    let layout = PlantLayout(m, entryDay: entry, isCompact: isCompact), name = "Tag \(cycleDay), Eintrag \(entry ?? 0)"
                    let rows = try XCTUnwrap(layout.past, name)
                    let ys = (1...m.today).map(layout.y)
                    for (older, newer) in zip(ys, ys.dropFirst()) { XCTAssertGreaterThan(older, newer, name) }
                    let lines = ([layout.todayY, rows.entry, rows.fertile, rows.period] as [CGFloat?]).compactMap { $0 }.sorted()
                    for (upper, lower) in zip(lines, lines.dropFirst()) { XCTAssertGreaterThanOrEqual(lower - upper, 30, name) }
                    if let own = rows.entry { XCTAssertTrue(lines.allSatisfy { $0 <= own || $0 >= own + 42 }, name) }
                    XCTAssertEqual(rows.entry != nil, entry != nil, name)
                    if let entry, let y = rows.entry, entry < m.today { XCTAssertEqual(layout.y(entry), y, accuracy: 0.01, name) }
                    if let band = layout.fertileBand { XCTAssertLessThan(band.bottom, layout.y(m.periodDays), name) }
                    XCTAssertEqual(layout.y(1), rows.period, accuracy: 0.01, name)
                    XCTAssertLessThanOrEqual(layout.height, 430, name)
                    for top in layout.tops { XCTAssertLessThan(top.center.y + top.radius, layout.fork, name) }
                }
            }
        }
        // Der übliche Fall passt auf dem iPhone SE ganz über die Knöpfe.
        XCTAssertLessThanOrEqual(PlantLayout(try model(d(12, 19)), width: 375, entryDay: 23, isCompact: true).height, 318)
    }

    /// „Nicht zur Verhütung“ im Kopf entfällt nur, wenn der Satz darüber ihn wörtlich enthält.
    func testFertileSentenceHoldsTheWarning() {
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            inLanguage(language) {
                XCTAssertTrue(T("today.fertile.until", "1").contains(T("plant.notContraception")), language)
                XCTAssertFalse(T("today.until").contains(T("plant.notContraception")), language)
            }
        }
    }

    /// Während der Periode zeigt die Pflanze nur die Periode.
    func testPlantShowsNoFertileDaysDuringThePeriod() throws {
        let m = try model(d(11, 28))
        XCTAssertEqual(m.stage, .period)
        XCTAssertNil(m.fertile)
        XCTAssertEqual(PlantText.todayDetail(m), "", "ohne eingetragene Stärke steht auch keine da")
        XCTAssertEqual(PlantText.todayDetail(try model(d(11, 27))), Flow.heavy.title)
    }

    /// Kinderwunsch: sieben große Tage mit Abstand, die Periode klein darüber; nach dem Fenster wieder das gewohnte Bild.
    func testPlantPutsFertileDaysFirstWhenTryingToConceive() throws {
        for day in [d(12, 1), d(12, 4), d(12, 6), d(12, 9), d(12, 12)] {
            let m = try model(day, focus: true), layout = PlantLayout(m)
            XCTAssertTrue(m.isFertileFocus)
            XCTAssertEqual(m.fertilePassed.count + m.fertileAhead.count, 7)
            XCTAssertLessThanOrEqual(layout.height, 430)
            XCTAssertEqual(layout.tops.count, 1)
            let ys = m.fertilePassed.map(layout.y) + m.fertileAhead.map(layout.aheadY)
            for (older, newer) in zip(ys, ys.dropFirst()) { XCTAssertEqual(older - newer, PlantLayout.focusStep, accuracy: 0.01) }
            let all = (1...m.today).map(layout.y)
            for (older, newer) in zip(all, all.dropFirst()) { XCTAssertGreaterThan(older, newer) }
            for d in m.fertileAhead { XCTAssertEqual(layout.day(at: CGPoint(x: layout.x, y: layout.aheadY(d))), d) }
            XCTAssertEqual(layout.day(at: CGPoint(x: layout.x, y: layout.todayY)), m.today)
        }
        XCTAssertFalse(try model(d(12, 13), focus: true).isFertileFocus)
        XCTAssertFalse(try model(d(12, 4), showFertile: false, focus: true).isFertileFocus)
        XCTAssertFalse(try model(d(12, 4)).isFertileFocus)
    }

    /// Links der früheste und niedrigste, rechts der späteste und höchste Beginn, in der Mitte groß der wahrscheinlichste.
    func testPlantTopsAreOrderedAndTappable() throws {
        let layout = PlantLayout(try model(d(12, 19)))
        XCTAssertEqual(layout.tops.map(\.day), [29, 30, 31])
        XCTAssertEqual(layout.tops.filter(\.isLikely).map(\.day), [30])
        for (a, b) in zip(layout.tops, layout.tops.dropFirst()) {
            XCTAssertLessThan(a.center.x, b.center.x)
            XCTAssertGreaterThan(a.center.y, b.center.y)
        }
        for top in layout.tops { XCTAssertEqual(layout.day(at: top.center), top.day) }
    }

    /// Jeder Zyklus hat seine eigene Blüte, die immer gleich bleibt und nie größer wird als vorgesehen.
    func testBloomsDifferButStayTheSame() {
        XCTAssertNotEqual(BloomShape.seed(d(12, 2)), BloomShape.seed(d(12, 3)))
        for index in 0..<12 {
            let petal = BloomShape.petal(index, of: 12, radius: 21, outline: false, seed: 4)
            XCTAssertEqual(petal, BloomShape.petal(index, of: 12, radius: 21, outline: false, seed: 4))
            XCTAssertNotEqual(petal, BloomShape.petal(index, of: 12, radius: 21, outline: false, seed: 5))
            let box = petal.boundingRect
            XCTAssertLessThanOrEqual(max(abs(box.minX), abs(box.maxX), abs(box.minY), abs(box.maxY)), 21.5)
        }
        for value in (0..<50).map({ BloomShape.vary($0, 3) }) { XCTAssertTrue((0..<1).contains(value)) }
    }

    /// Kalender: Das Blatt gehört sichtbar zu der Ziffer darüber. Es berührt weder deren Fläche noch die der Woche darunter
    /// und ist zu dieser weiter weg als zur eigenen.
    @MainActor func testLeafBelongsToTheDigitsAbove() {
        let leaf = BloomShape.leaf(18).applying(CGAffineTransform(rotationAngle: -28 * .pi / 180)).boundingRect
        for isLarge in [false, true] {
            let scale = DayCell.scale(isLarge)
            let own = (DayCell.leafY + 4 + leaf.minY) * scale
            let next = (DayCell.strip - DayCell.leafY - 4 - leaf.maxY) * scale + (isLarge ? DayCell.largeGap : 0)
            XCTAssertGreaterThan(own, 2, "große Schrift: \(isLarge)")
            XCTAssertGreaterThan(next, own * 1.8, "große Schrift: \(isLarge)")
        }
        XCTAssertEqual(leaf.midX, 8, accuracy: 1, "mittig unter der Ziffer")
    }

    /// Fruchtbare Tage sind an der Pflanze ein Stück, das weder den Punkt für heute (davor) noch die Triebe berührt.
    func testFertileBandIsOnePiece() throws {
        XCTAssertNil(PlantLayout(try model(d(12, 19), showFertile: false)).fertileBand)
        for isFocus in [false, true] {
            for day in [d(12, 1), d(12, 4), d(12, 9), d(12, 12)] {
                let layout = PlantLayout(try model(day, focus: isFocus)), m = layout.model
                let band = try XCTUnwrap(layout.fertileBand)
                for d in m.fertilePassed { XCTAssertTrue((band.top...band.bottom).contains(layout.y(d))) }
                for d in m.fertileAhead { XCTAssertTrue((band.top...band.bottom).contains(layout.aheadY(d))) }
                // Ist heute der letzte fruchtbare Tag, endet die Fläche unter dem Punkt für heute.
                if isFocus || !m.fertileAhead.isEmpty { XCTAssertGreaterThan(band.top, layout.fork) }
                if m.fertilePassed.isEmpty { XCTAssertLessThan(band.bottom, layout.todayY - 11) }
            }
        }
    }

    /// Französisch: der Monatserste als „1er“, sonst nichts.
    func testFrenchFirstOfTheMonth() {
        func fr(_ s: String) -> String { FrenchDate.first(s, language: "fr") }
        XCTAssertEqual(fr("1 janvier"), "1er janvier")
        XCTAssertEqual(fr("ven. 1\u{00A0}janv."), "ven. 1er\u{00A0}janv.")
        XCTAssertEqual(fr("1\u{2013}3 janv."), "1er\u{2013}3 janv.")
        XCTAssertEqual(fr("30 déc. \u{2013} 1 janv."), "30 déc. \u{2013} 1er janv.")
        for s in ["11 janvier", "21 janv. 2031", "31 déc.", "1er janvier"] { XCTAssertEqual(fr(s), s) }
        XCTAssertEqual(FrenchDate.first("1 gennaio", language: "it"), "1 gennaio")
    }

    func testGoalLinesKeepWordsWhole() {
        XCTAssertEqual(GoalPicker.lines("Periode, Beschwerden, Stimmung"), ["Periode,", "Beschwerden,", "Stimmung"])
        XCTAssertEqual(GoalPicker.lines("Periode"), ["Periode"])
    }

    func testSentenceStart() {
        XCTAssertEqual("voll Energie".sentenceStart, "Voll Energie")
        XCTAssertEqual("".sentenceStart, "")
    }

    /// Auch auf dem schmalsten iPhone bleiben alle Blüten im Bild.
    func testPlantFitsTheNarrowestPhone() throws {
        let layout = PlantLayout(try model(d(12, 19)), width: 375)
        for top in layout.tops {
            XCTAssertGreaterThan(top.center.x - top.radius, 0)
            XCTAssertLessThan(top.center.x + top.radius, 375)
        }
    }

    // MARK: Kalender

    func testCalendarMarkPutsLoggedFirst() {
        func kind(_ period: Bool = false, _ flow: Flow? = nil, likely: Bool = false, possible: Bool = false, fertile: Bool = false) -> CalendarMark.Kind {
            CalendarMark.make(isPeriod: period, flow: flow, isLikely: likely, isPossible: possible, isFertile: fertile, hasEntry: false).kind
        }
        XCTAssertEqual(kind(true, .heavy, likely: true, fertile: true), .period(.heavy))
        XCTAssertEqual(kind(true), .period(nil), "ohne Stärke eingetragen")
        XCTAssertEqual(kind(false, .spotting, fertile: true), .period(.spotting))
        XCTAssertEqual(kind(likely: true, possible: true), .likely)
        XCTAssertEqual(kind(possible: true, fertile: true), .possible)
        XCTAssertEqual(kind(fertile: true), .fertile)
        XCTAssertEqual(kind(), CalendarMark.Kind.none)
    }

    /// Band und blaue Linie laufen ohne Lücke, auch über das Ende der Woche.
    func testWeekRuns() {
        func week(_ columns: Set<Int>) -> [Bool] { (-1...7).map { columns.contains($0) } }
        XCTAssertEqual(WeekRun.make(week([])), [])
        XCTAssertEqual(WeekRun.make(week([2, 3, 4])), [WeekRun(first: 2, last: 4)])
        XCTAssertEqual(WeekRun.make(week([0, 1, 5])), [WeekRun(first: 0, last: 1), WeekRun(first: 5, last: 5)])
        XCTAssertEqual(WeekRun.make(week([-1, 0, 6, 7])),
                       [WeekRun(first: 0, last: 0, continuesBefore: true), WeekRun(first: 6, last: 6, continuesAfter: true)])
        XCTAssertEqual(WeekRun.make(week([-1, 1, 5, 7])), [WeekRun(first: 1, last: 1), WeekRun(first: 5, last: 5)])
        XCTAssertTrue(CalendarMark(kind: .period(nil)).isOnBand)
        XCTAssertFalse(CalendarMark(kind: .period(.spotting)).isOnBand)
    }

    /// Je stärker, desto größer und voller, in jeder Größe gleich viele Blätter.
    func testStrongerFlowHasLargerBlooms() {
        for (a, b) in zip(Flow.allCases, Flow.allCases.dropFirst()) {
            XCTAssertLessThan(a.bloomRadius, b.bloomRadius)
            XCTAssertLessThan(a.tileRadius, b.tileRadius)
            XCTAssertLessThan(a.petals, b.petals)
        }
    }

    /// Über den Jahreswechsel stehen keine Jahreszahlen in der Spanne.
    func testRangeOverNewYearHasNoYears() throws {
        let end = try XCTUnwrap(CycleMath.calendar.date(from: DateComponents(year: 2027, month: 1, day: 2)))
        let text = DayRange.text(d(12, 27)...end)
        XCTAssertFalse(text.contains("202"), text)
        XCTAssertTrue(text.contains(d(12, 27).dayMonth) && text.contains(end.dayMonth), text)
    }

    // MARK: Verlauf

    func testHistorySentences() throws {
        let several = try XCTUnwrap(CycleSummary.make(completed: [28, 29, 30]))
        XCTAssertEqual(HistoryText.detail(several, running: 24),
                       NoBreak.numbers(T("hist.head.average", 29)) + ", " + NoBreak.numbers(T("hist.head.running", 24)))
        XCTAssertNil(HistoryText.note(several))
        XCTAssertTrue(HistoryText.detail(several, running: 1).hasSuffix(T("hist.head.running.today")))
        let one = try XCTUnwrap(CycleSummary.make(completed: [29]))
        XCTAssertEqual(HistoryText.detail(one, running: nil), "", "der Schnitt steht schon groß darüber")
        XCTAssertEqual(HistoryText.note(one), T("hist.summary.few"))
        let varying = try XCTUnwrap(CycleSummary.make(completed: [24, 36, 28]))
        XCTAssertEqual(HistoryText.note(varying), T("hist.varying.note"))
    }

    /// Muster: je Beschwerde und Zyklus der nächste Tag vor der Periode; gezählt nur Zyklen, in denen es schon Einträge gab.
    func testPatternsCountTheNearestDayPerCycle() {
        let p = [d(9, 1), d(9, 29), d(10, 27), d(11, 24)].map { PeriodSpan(start: $0, length: 4) }
        let values = [DayValue(day: d(9, 26), symptoms: [.headache]), DayValue(day: d(9, 28), symptoms: [.headache]),
                      DayValue(day: d(10, 10), symptoms: [.acne]), DayValue(day: d(11, 21), symptoms: [.headache, .dischargeNone]),
                      DayValue(day: d(11, 23), symptoms: [.tired])]
        let m = PatternModel.make(values: values, periods: p, days: 5, limit: 5)
        XCTAssertEqual(m.starts, [d(9, 1), d(9, 29), d(10, 27)])
        XCTAssertEqual(m.rows.map(\.symptom), [.headache, .tired])
        XCTAssertEqual(m.rows.first?.days, [1, nil, 3])
        XCTAssertEqual(m.rows.first?.count, 2)
        XCTAssertEqual(PatternModel.make(values: [], periods: p, days: 5, limit: 5).rows, [])
        XCTAssertEqual(PatternModel.make(values: values, periods: p, days: 5, limit: 2).starts.count, 2)
    }

    func testPaywallExampleStaysInsideTheFiveDays() {
        XCTAssertEqual(CyclePaywall.exampleDays.count, HistoryView.patternCycles)
        XCTAssertTrue(CyclePaywall.exampleDays.compactMap { $0 }.allSatisfy { (1...HistoryView.daysBefore).contains($0) })
    }

    // MARK: Kurzfassung und „Wie gestern“

    /// Intimes steht auf „Heute“ nie im Klartext.
    func testEntrySummaryHidesIntimateDetails() {
        let open = EntrySummary.make(DayValue(day: d(12, 1), flow: .medium, symptoms: [.irritable, .cravings, .eggWhite, .libidoHigh],
                                              temperature: 36.5, note: " ", declined: [.group(.sleep)]))
        XCTAssertEqual(open.shown.count, 3, "Blutung, gereizt, Heißhunger")
        XCTAssertEqual(open.hidden, 4, "Ausfluss, Lust, Temperatur, ein „nein“; leere Notiz zählt nicht")
        XCTAssertEqual(open.line, [Flow.medium.title, Symptom.irritable.title, Symptom.cravings.title].joined(separator: ", "))
        let onlyPrivate = EntrySummary.make(DayValue(day: d(12, 1), symptoms: [.sexProtected]))
        XCTAssertTrue(onlyPrivate.shown.isEmpty)
        XCTAssertEqual(onlyPrivate.line, T("today.entry.private"))
        XCTAssertEqual(EntrySummary.make(DayValue(day: d(12, 1))).line, "")
        XCTAssertEqual(EntrySummary(shown: ["a", "b", "c", "d"], hidden: 0).line, "a, b, c", "höchstens drei")
    }

    func testRepeatSuggestionTakesOnlyRecurringThings() {
        let values = [DayValue(day: d(12, 1), symptoms: [.calm]),
                      DayValue(day: d(12, 18), flow: .light, symptoms: [.tired, .cravings, .sexProtected, .pillTaken, .irritable], note: "privat"),
                      DayValue(day: d(12, 19), symptoms: [.eggWhite])]
        let s = RepeatSuggestion.make(values: values, before: d(12, 20))
        XCTAssertEqual(s?.day, d(12, 18))
        XCTAssertEqual(Set(s?.symptoms ?? []), [.tired, .cravings, .irritable])
        XCTAssertNil(RepeatSuggestion.make(values: values, before: d(12, 1)), "nichts davor")
        XCTAssertNil(RepeatSuggestion.make(values: [values[0]], before: d(12, 20)), "zu lange her")
        var draft = EntryDraft(day: d(12, 20))
        draft.toggle(Symptom.acne)
        XCTAssertEqual(s?.isTaken(by: draft), false)
        s?.apply(to: &draft)
        XCTAssertEqual(draft.symptoms, [.acne, .tired, .cravings, .irritable])
        XCTAssertNil(draft.flow)
        XCTAssertEqual(draft.note, "")
        XCTAssertEqual(s?.isTaken(by: draft), true)
        s?.apply(to: &draft)
        XCTAssertEqual(draft.symptoms.count, 4, "zweimal übernehmen wählt nichts ab")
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
        XCTAssertEqual(dates.fertile.map(CycleMath.day), d(12, 7), "ohne eigene Zyklen drei Tage früher (Nachprüfung K12)")
        XCTAssertNil(plan.dates(for: f, settings: CycleSettings(), showsFertile: false, now: d(12, 6)).fertile)
        var paused = CycleSettings()
        paused.paused = true
        XCTAssertNil(plan.dates(for: f, settings: paused, now: d(12, 6)).period)
    }

    /// Die Vorschau unter „Ich“ zeigt genau den Text, der kommt.
    func testReminderPreviewMatchesTheNotification() {
        XCTAssertEqual(ReminderPlan().preview.body, T("rem.neutral.body"))
        XCTAssertEqual(ReminderPlan(pill: true).preview.body, T("rem.neutral.daily"))
        XCTAssertEqual(ReminderPlan(periodSoon: true, discreet: false).preview.title, T("rem.period.title"))
        XCTAssertEqual(ReminderPlan(fertile: true, discreet: false).preview.body, T("rem.fertile.body"))
        XCTAssertEqual(ReminderPlan(pill: true, discreet: false).preview.title, T("rem.pill.title"))
    }

    /// Der neutrale Text auf dem Sperrbildschirm verrät nichts.
    func testNeutralNotificationsNameNothingPrivate() {
        for (code, words) in [("de", ["Periode", "Pille", "fruchtbar"]), ("en", ["period", "pill", "fertile"])] {
            inLanguage(code) {
                for word in words {
                    XCTAssertFalse(T("rem.neutral.body").localizedCaseInsensitiveContains(word), code)
                    XCTAssertFalse(T("rem.neutral.daily").localizedCaseInsensitiveContains(word), code)
                }
            }
        }
    }
}
