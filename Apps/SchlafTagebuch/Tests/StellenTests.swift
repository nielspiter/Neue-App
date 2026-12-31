import XCTest
import SwiftData
@testable import SchlafTagebuch

/// „Wecker stellen“ und „Bettzeit merken“ sind zwei Schritte. Geklingelt wird in jedem Fall, auch wenn der zweite ausbleibt.
@MainActor
final class StellenTests: XCTestCase {
    private let calendar = Calendar.current

    /// Uhrzeit an einem Tag in der Zukunft: Der Zeitgeber der App läuft mit der echten Uhr und darf die Nacht im Test nicht auslösen.
    private func at(_ day: Int, _ hour: Int, _ minute: Int, _ second: Int = 0) -> Date {
        let base = calendar.date(byAdding: .day, value: day + 2, to: calendar.startOfDay(for: .now))!
        return calendar.date(bySettingHour: hour, minute: minute, second: second, of: base)!
    }

    private func store() throws -> ModelContext {
        let container = try ModelContainer(for: Night.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        return ModelContext(container)
    }

    private func suite(_ name: String) throws -> UserDefaults {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    private func count(_ context: ModelContext) throws -> Int { try context.fetchCount(FetchDescriptor<Night>()) }

    override func setUp() async throws { NightState.clear() }
    override func tearDown() async throws { NightState.clear() }

    // MARK: Der normale Abend

    func testSetEarlyAndGoodNightLaterCountsFromGoodNight() async throws {
        let defaults = try suite("test.abendsstellen"), context = try store(), fake = FakeBackup()
        let engine = AlarmEngine(backup: fake.backup)
        XCTAssertTrue(NightStart.set(engine: engine, defaults: defaults, now: at(0, 18, 40)))
        await engine.planningDone()
        XCTAssertTrue(engine.isSet)
        XCTAssertTrue(engine.isHoldingAwake, "Schon ab dem Stellen muss die App wach bleiben")
        XCTAssertEqual(try count(context), 0, "Gestellt ist noch keine Nacht")
        XCTAssertEqual(fake.current, at(1, 7, 0), "Der Ersatzwecker steht ab dem Stellen")

        let night = try XCTUnwrap(NightStart.begin(in: context, engine: engine, defaults: defaults, now: at(0, 23, 12)))
        await engine.planningDone()
        XCTAssertTrue(engine.hasNight)
        XCTAssertFalse(engine.isSet)
        XCTAssertEqual(night.bedtime, at(0, 23, 12))
        XCTAssertEqual(night.alarmTime, at(1, 7, 0))
        XCTAssertFalse(night.bedtimeIsOpen)
        XCTAssertEqual(engine.currentAlarm, at(1, 7, 0))
        XCTAssertEqual(fake.planned.count, 1, "Die Weckzeit ist dieselbe: nichts abbestellen, nichts neu planen")
        XCTAssertEqual(fake.current, at(1, 7, 0))
        engine.stop()
    }

    func testDoubleTapSetsButStartsNoNight() throws {
        let defaults = try suite("test.doppeltipp"), context = try store()
        let engine = AlarmEngine(plansBackups: false)
        let tap = at(0, 22, 0)
        XCTAssertTrue(NightStart.set(engine: engine, defaults: defaults, now: tap))
        XCTAssertFalse(NightStart.set(engine: engine, defaults: defaults, now: tap), "Zweimal stellen geht nicht")
        XCTAssertNil(NightStart.begin(in: context, engine: engine, defaults: defaults, now: tap.addingTimeInterval(0.3)))
        XCTAssertTrue(engine.isSet, "Gestellt bleibt gestellt")
        XCTAssertEqual(try count(context), 0)
        // „Bettzeit merken“ doppelt getippt: eine Nacht.
        XCTAssertNotNil(NightStart.begin(in: context, engine: engine, defaults: defaults, now: tap.addingTimeInterval(2)))
        XCTAssertNil(NightStart.begin(in: context, engine: engine, defaults: defaults, now: tap.addingTimeInterval(2.2)))
        XCTAssertNil(NightStart.beginWithoutAlarm(in: context, engine: engine, defaults: defaults, now: tap.addingTimeInterval(3)))
        XCTAssertEqual(try count(context), 1)
        engine.stop()
    }

    func testClockSetBackDoesNotLockGoodNight() throws {
        let defaults = try suite("test.uhrzurueck"), context = try store()
        let engine = AlarmEngine(plansBackups: false)
        NightStart.set(engine: engine, defaults: defaults, now: at(0, 22, 0))
        XCTAssertNotNil(NightStart.begin(in: context, engine: engine, defaults: defaults, now: at(0, 21, 0)), "Zeitzone gewechselt")
        engine.stop()
    }

    func testSettingAfterMidnightWakesTheSameMorning() throws {
        let defaults = try suite("test.nachmitternacht"), context = try store()
        let engine = AlarmEngine(plansBackups: false)
        NightStart.set(engine: engine, defaults: defaults, now: at(1, 0, 40))
        XCTAssertEqual(engine.currentAlarm, at(1, 7, 0), "Heute, nicht morgen")
        XCTAssertEqual(engine.currentWindow, 20)
        // „Bettzeit merken“ vergessen: Wer um 0:40 stellt, liegt schon.
        let night = try XCTUnwrap(NightStart.wake(in: context, engine: engine, defaults: defaults, now: at(1, 7, 2)))
        XCTAssertEqual(night.bedtime, at(1, 0, 40))
        XCTAssertEqual(night.wakeTime, at(1, 7, 2))
    }

    func testGoodNightRightBeforeTheAlarmDoesNotRingAtOnce() throws {
        let defaults = try suite("test.knapp"), context = try store()
        let engine = AlarmEngine(plansBackups: false)
        NightStart.set(engine: engine, defaults: defaults, now: at(0, 23, 0))
        // Um 6:39 liegt der Anlauf (ab 6:40) direkt vor einem: Er schrumpft auf die Hälfte der Zeit.
        NightStart.begin(in: context, engine: engine, defaults: defaults, now: at(1, 6, 39))
        XCTAssertEqual(engine.currentWindow, 10)
        XCTAssertEqual(NightState.load()?.window, 10)
        XCTAssertEqual(engine.currentAlarm, at(1, 7, 0))
        engine.stop()
    }

    // MARK: „Bettzeit merken“ vergessen

    func testForgottenGoodNightRingsAndAsksForTheBedtime() throws {
        let defaults = try suite("test.vergessen"), context = try store()
        let engine = AlarmEngine(plansBackups: false)
        defaults.set(EveningDraft.encode([.sport], now: at(0, 18, 0)), forKey: AlarmSettings.eveningKey)
        NightStart.set(engine: engine, defaults: defaults, now: at(0, 18, 40))
        engine.tick(now: at(1, 6, 39))
        XCTAssertFalse(engine.isSounding)
        engine.tick(now: at(1, 6, 45))
        XCTAssertTrue(engine.isSounding, "Klingelt leise auch ohne „Bettzeit merken“")
        XCTAssertTrue(engine.rings)
        XCTAssertTrue(engine.hasRung)
        engine.tick(now: at(1, 7, 0, 5))
        XCTAssertEqual(engine.state, .ringing(alarm: at(1, 7, 0)))
        XCTAssertNil(NightStart.begin(in: context, engine: engine, defaults: defaults, now: at(1, 7, 1)), "Morgens beginnt keine Nacht")

        let night = try XCTUnwrap(NightStart.wake(in: context, engine: engine, defaults: defaults, now: at(1, 7, 3)))
        XCTAssertFalse(engine.isSounding)
        XCTAssertFalse(engine.isRunning)
        XCTAssertNil(NightState.load())
        XCTAssertTrue(night.bedtimeIsOpen, "Die App behauptet keine Bettzeit")
        XCTAssertEqual(night.bedtime, at(0, 23, 15), "Vorschlag aus dem Schlafplan, nicht 18:40")
        XCTAssertEqual(night.wakeTime, at(1, 7, 3))
        XCTAssertEqual(night.alarmTime, at(1, 7, 0))
        XCTAssertEqual(night.notes, [.sport])
        XCTAssertEqual(try count(context), 1)
        XCTAssertNil(NightStart.wake(in: context, engine: engine, defaults: defaults), "Nur einmal")
    }

    func testNightWithOpenBedtimeCountsNowhereUntilAnswered() throws {
        let context = try store()
        let night = Night(bedtime: at(0, 23, 15))
        XCTAssertFalse(night.bedtimeIsOpen, "Alte Einträge haben eine Bettzeit")
        XCTAssertFalse(night.isUsable, "Läuft noch")
        night.wakeTime = at(1, 7, 0)
        XCTAssertTrue(night.isUsable)
        night.bedtimeIsOpen = true
        context.insert(night)
        XCTAssertFalse(night.isUsable, "Verlauf, Protokoll und Tabelle lassen sie weg")

        var draft = MorningDraft(night: night, isFresh: true)
        XCTAssertTrue(draft.asksBedtime)
        XCTAssertTrue(night.bedtimeIsOpen, "„Später“ ändert nichts")
        draft.bed = at(0, 22, 30)
        draft.asksBedtime = false
        draft.feeling = 4
        draft.save(in: context)
        XCTAssertEqual(night.bedtime, at(0, 22, 30))
        XCTAssertFalse(night.bedtimeIsOpen)
        XCTAssertTrue(night.isUsable)
        XCTAssertFalse(MorningDraft(night: night).asksBedtime)
    }

    func testSuggestedBedtime() {
        let goal = at(1, 7, 0), wake = at(1, 7, 0)
        func bed(_ set: Date?, need: Int = 450) -> Date { NightStart.suggestedBedtime(setAt: set, goal: goal, wake: wake, need: need) }
        XCTAssertEqual(bed(at(0, 22, 50)), at(0, 22, 50), "Abends gestellt: wohl schon im Bett")
        XCTAssertEqual(bed(at(1, 3, 59)), at(1, 3, 59))
        XCTAssertEqual(bed(at(0, 19, 59)), at(0, 23, 15))
        XCTAssertEqual(bed(at(1, 4, 0)), at(0, 23, 15))
        XCTAssertEqual(bed(nil), at(0, 23, 15))
        XCTAssertEqual(NightStart.suggestedBedtime(setAt: nil, goal: at(1, 9, 0), wake: at(1, 9, 5), need: 450), at(1, 1, 15), "Nach Mitternacht")
    }

    func testStoppingOnTheLockScreenWithoutGoodNight() throws {
        let defaults = try suite("test.sperrbildschirm"), context = try store()
        let engine = AlarmEngine(plansBackups: false)
        NightStart.set(engine: engine, defaults: defaults, now: at(0, 18, 40))
        engine.systemStop(now: at(1, 7, 1))
        XCTAssertFalse(engine.isRunning)
        XCTAssertEqual(NightRecovery.decide(set: NightState.load(), now: at(1, 9, 0)), .finish(wake: at(1, 7, 1)))
        let night = try XCTUnwrap(NightStart.wake(in: context, engine: engine, defaults: defaults, now: at(1, 9, 0)))
        XCTAssertEqual(night.wakeTime, at(1, 7, 1), "Aufgestanden, als getippt wurde")
        XCTAssertTrue(night.bedtimeIsOpen)
    }

    func testSnoozeWithoutGoodNightKeepsTheMorningAndTheGoal() {
        let engine = AlarmEngine(plansBackups: false)
        engine.set(alarm: at(1, 7, 0), windowMinutes: 20, now: at(0, 18, 40))
        engine.tick(now: at(1, 6, 55))
        engine.snooze(minutes: 9, now: at(1, 6, 55))
        XCTAssertFalse(engine.isSounding)
        XCTAssertFalse(engine.rings)
        XCTAssertTrue(engine.isSet)
        XCTAssertTrue(engine.hasRung, "Der Bildschirm zum Ausschalten bleibt")
        XCTAssertEqual(engine.currentAlarm, at(1, 7, 4))
        XCTAssertEqual(engine.goal, at(1, 7, 0))
        XCTAssertEqual(NightState.load()?.goal, at(1, 7, 0))
        engine.tick(now: at(1, 7, 4, 1))
        XCTAssertTrue(engine.isSounding)
        engine.stop()
    }

    // MARK: Zurück, ändern, ausschalten

    func testNotInBedYetKeepsAlarmAndBackup() async throws {
        let defaults = try suite("test.zurueck"), context = try store(), fake = FakeBackup()
        let engine = AlarmEngine(backup: fake.backup)
        defaults.set(EveningDraft.encode([.sport], now: at(0, 21, 0)), forKey: AlarmSettings.eveningKey)
        NightStart.set(engine: engine, defaults: defaults, now: at(0, 21, 0))
        await engine.planningDone()
        let night = try XCTUnwrap(NightStart.begin(in: context, engine: engine, defaults: defaults, now: at(0, 22, 0)))
        NightStart.backToSet(night, in: context, engine: engine, defaults: defaults, now: at(0, 22, 5))
        XCTAssertTrue(engine.isSet)
        XCTAssertEqual(engine.currentAlarm, at(1, 7, 0))
        XCTAssertEqual(fake.current, at(1, 7, 0))
        XCTAssertEqual(fake.planned.count, 1)
        XCTAssertEqual(try count(context), 0)
        XCTAssertNil(NightState.load()?.startedAt)
        let again = try XCTUnwrap(NightStart.begin(in: context, engine: engine, defaults: defaults, now: at(0, 23, 30)))
        XCTAssertEqual(again.bedtime, at(0, 23, 30))
        XCTAssertEqual(again.notes, [.sport], "Die Abend-Notiz geht nicht verloren")
        engine.stop()
    }

    func testChangingBeforeGoodNightMovesTheBackup() async throws {
        let defaults = try suite("test.aendernvorher"), context = try store(), fake = FakeBackup()
        let engine = AlarmEngine(backup: fake.backup)
        NightStart.set(engine: engine, defaults: defaults, now: at(0, 18, 40))
        await engine.planningDone()
        var draft = AlarmDraft(defaults)
        draft.hour = 8
        NightStart.change(nil, to: draft, in: context, engine: engine, now: at(0, 19, 0))
        await engine.planningDone()
        XCTAssertTrue(engine.isSet)
        XCTAssertEqual(engine.currentAlarm, at(1, 8, 0))
        XCTAssertEqual(engine.goal, at(1, 8, 0))
        XCTAssertEqual(fake.current, at(1, 8, 0))
        XCTAssertEqual(try count(context), 0)
        engine.stop()
        XCTAssertNil(fake.current, "Ausgeschaltet: auch der Ersatzwecker ist weg")
        XCTAssertNil(NightState.load())
        XCTAssertFalse(engine.isHoldingAwake)
    }

    func testRefusedBackupIsTriedAgain() async {
        let fake = FakeBackup()
        fake.isRefused = true
        let engine = AlarmEngine(backup: fake.backup)
        engine.set(alarm: at(1, 7, 0), windowMinutes: 20, now: at(0, 18, 40))
        await engine.planningDone()
        XCTAssertTrue(engine.safety.isEmpty)
        // Die Erlaubnis kommt nach dem Stellen.
        fake.isRefused = false
        engine.secureAgain()
        await engine.planningDone()
        XCTAssertEqual(fake.current, at(1, 7, 0))
        XCTAssertFalse(engine.safety.isEmpty)
        engine.secureAgain()
        await engine.planningDone()
        XCTAssertEqual(fake.planned.count, 2, "Steht er, wird nicht neu geplant")
        engine.stop()
    }

    // MARK: Neustart der App

    func testRestartWithOnlyTheAlarmSetGoesOnAndNeverLosesIt() throws {
        let defaults = try suite("test.neustart"), context = try store()
        let first = AlarmEngine(plansBackups: false)
        NightStart.set(engine: first, defaults: defaults, now: at(0, 18, 40))
        let stored = try XCTUnwrap(NightState.load())
        XCTAssertTrue(stored.isOnlySet)

        // Vor der Weckzeit: weiter mit derselben Zeit, noch ohne Nacht.
        XCTAssertEqual(NightRecovery.decide(set: stored, now: at(0, 21, 0)), .resume(stored))
        let second = AlarmEngine(plansBackups: false)
        second.resume(stored)
        XCTAssertTrue(second.isSet)
        XCTAssertEqual(second.currentAlarm, at(1, 7, 0))
        XCTAssertTrue(second.isHoldingAwake)
        XCTAssertNotNil(NightStart.begin(in: context, engine: second, defaults: defaults, now: at(0, 23, 0)))
        XCTAssertNil(NightRecovery.decide(set: NightState.load(), now: at(1, 3, 0)), "Ab jetzt entscheidet die Nacht")
        second.stop()

        // Nach der Weckzeit: Der Morgen geht auf.
        XCTAssertEqual(NightRecovery.decide(set: stored, now: at(1, 7, 10)), .finish(wake: at(1, 7, 10), isGuess: true))
        XCTAssertEqual(NightRecovery.decide(set: stored, now: at(1, 20, 0)), .finish(wake: at(1, 7, 0), isGuess: true))
        XCTAssertNil(NightRecovery.decide(set: nil))
    }

    func testRestartWhileSnoozingWithoutGoodNightShowsTheOffButton() throws {
        let first = AlarmEngine(plansBackups: false)
        first.set(alarm: at(1, 7, 0), windowMinutes: 0, now: at(0, 18, 40))
        first.tick(now: at(1, 7, 0, 1))
        first.snooze(minutes: 9, now: at(1, 7, 1))
        let second = AlarmEngine(plansBackups: false)
        second.resume(try XCTUnwrap(NightState.load()))
        XCTAssertTrue(second.hasRung)
        XCTAssertEqual(second.goal, at(1, 7, 0))
        second.stop()
    }

    /// Eine Nacht, die beim Update läuft: gespeichert ohne die neuen Felder.
    func testNightStateFromTheOldVersionStillLoads() throws {
        let bed = at(0, 23, 0), alarm = at(1, 7, 0)
        let old = "{\"startedAt\":\(bed.timeIntervalSinceReferenceDate),\"alarm\":\(alarm.timeIntervalSinceReferenceDate),\"window\":20}"
        UserDefaults.standard.set(Data(old.utf8), forKey: NightState.key)
        let state = try XCTUnwrap(NightState.load())
        XCTAssertEqual(state, NightState(startedAt: bed, alarm: alarm, window: 20))
        XCTAssertFalse(state.isOnlySet)
        XCTAssertNil(NightRecovery.decide(set: state, now: at(1, 3, 0)))
        XCTAssertEqual(NightRecovery.decide(bedtime: bed, storedAlarm: alarm, state: state, now: at(1, 3, 0)), .resume(state))
        let engine = AlarmEngine(plansBackups: false)
        engine.resume(state)
        XCTAssertTrue(engine.hasNight)
        XCTAssertEqual(engine.goal, alarm)
        engine.stop()
    }

    func testNightMissingInTheDiaryIsRestored() throws {
        let context = try store()
        NightState(startedAt: at(0, 23, 0), alarm: at(1, 7, 9), window: 20, goal: at(1, 7, 0)).save()
        let night = try XCTUnwrap(NightStart.openNights(in: context).first)
        XCTAssertEqual(night.bedtime, at(0, 23, 0))
        XCTAssertEqual(night.alarmTime, at(1, 7, 0))
        XCTAssertEqual(NightStart.openNights(in: context).count, 1)
        XCTAssertEqual(try count(context), 1, "Kein zweites Mal")
        // Nur gestellt: Dann gehört nichts ins Tagebuch.
        let other = try store()
        NightState(startedAt: nil, alarm: at(1, 7, 0), window: 20).save()
        XCTAssertTrue(NightStart.openNights(in: other).isEmpty)
    }

    // MARK: Was auf dem Bildschirm steht

    func testSnoozeSaysWhenItGoesPastTheAlarm() {
        let goal = at(1, 7, 0)
        XCTAssertEqual(NightScreen.late(next: at(1, 7, 4), goal: goal, now: at(1, 6, 55)), T("night.snooze.late", 4))
        XCTAssertEqual(NightScreen.late(next: at(1, 7, 1), goal: goal, now: at(1, 6, 52)), T("night.snooze.late.one"))
        XCTAssertNil(NightScreen.late(next: goal, goal: goal, now: at(1, 6, 42)), "Endet zur Weckzeit")
        XCTAssertNil(NightScreen.late(next: at(1, 7, 12), goal: goal, now: at(1, 7, 3)), "Die Weckzeit ist vorbei")
    }

    func testFactsPromiseOnlyWhatTheBackupCanDo() {
        func facts(_ rings: Bool, _ level: SafetyLevel?) -> [AlarmFactsSheet.Fact] {
            AlarmFactsSheet.facts(rings ? .rings : .never, level: level, backup: "7:01")
        }
        let closed = T("facts.closed")
        XCTAssertEqual(facts(true, .system).last, AlarmFactsSheet.Fact(title: closed, detail: T("facts.closed.system", "7:01")))
        XCTAssertFalse(facts(false, .system).contains { $0.title == closed })
        for level in [SafetyLevel.notification, .open, .missing] {
            XCTAssertFalse(facts(true, level).contains { $0.title == closed }, "Mitteilungen sind kein Klingeln")
            XCTAssertEqual(facts(false, level).first?.title, closed)
        }
        XCTAssertFalse((facts(true, nil) + facts(false, nil)).contains { $0.title == closed }, "Vor der Antwort von iOS")
        XCTAssertTrue(facts(true, nil).contains { $0.title == T("facts.forgot") }, "Klingelt auch ohne „Bettzeit merken“")
        // Kein Warnhinweis ist entfallen und keiner steht doppelt da.
        for level in [SafetyLevel?.none, .system, .notification, .open, .missing] {
            let titles = AlarmFactsSheet.Effect.allCases.flatMap { AlarmFactsSheet.facts($0, level: level, backup: "7:01") }.map(\.title)
            let keys = ["silent", "forgot", "volume", "headphones", "unset", "off", "restart"] + (level == nil ? [] : ["closed"])
            XCTAssertEqual(titles.sorted(), keys.map { T("facts." + $0) }.sorted())
            XCTAssertEqual(AlarmFactsSheet.note(.faint, level: level), T("facts.volume.sub"))
        }
        XCTAssertEqual(AlarmFactsSheet.note(.never, level: .notification), T("facts.notification.sub"), "Stumm bleiben auch Mitteilungen still")
    }

    // MARK: Verlauf

    func testLockedThirtyDaysStandAsFourBigWeeks() {
        let now = calendar.date(from: DateComponents(year: 2026, month: 12, day: 26, hour: 9))!
        let nights = (0..<30).map { back -> NightFacts in
            let wake = calendar.date(byAdding: .day, value: -back, to: now)!
            return NightFacts(bedtime: wake.addingTimeInterval(-8 * 3600), wakeTime: wake, feeling: back < 7 ? 5 : (back < 28 ? 3 : 1))
        }
        let weeks = TrendView.weekItems(nights, now: now, calendar: calendar)
        XCTAssertEqual(weeks.map(\.feeling), [3, 3, 3, 5], "Die älteste Woche zuerst")
        XCTAssertEqual(weeks.map(\.isPale), [true, true, true, false], "Nur die freien sieben Tage in Sonnenfarbe")
        XCTAssertEqual(weeks.first?.id, calendar.date(from: DateComponents(year: 2026, month: 11, day: 29)), "Der Rest über vier Wochen bleibt weg")
        XCTAssertEqual(weeks.last?.day, calendar.startOfDay(for: now), "Die letzte Woche endet heute")
        for (index, week) in weeks.enumerated() {
            let length = calendar.dateComponents([.day], from: week.id, to: week.day).day
            XCTAssertEqual(length, 6, "Je Sonne genau sieben Tage")
            guard index > 0 else { continue }
            let step = calendar.dateComponents([.day], from: weeks[index - 1].day, to: week.id).day
            XCTAssertEqual(step, 1, "Ohne Lücke und ohne Überschneidung")
        }
        XCTAssertTrue(TrendView.weekItems(Array(nights.suffix(2)), now: now, calendar: calendar).isEmpty)
        XCTAssertEqual(Set(weeks.map(\.label)).count, 4)
        XCTAssertEqual(SunRows.rows(weeks, columns: 2).map(\.count), [2, 2])
        XCTAssertEqual(TrendView.weekItems(Array(nights.prefix(3)), now: now, calendar: calendar).count, 1, "Wochen ohne Eintrag fehlen")
        XCTAssertTrue(TrendView.weekItems([], now: now, calendar: calendar).isEmpty)
    }

    func testThirtyDaysShowOneSunPerGroup() {
        func night(_ day: Int, _ hour: Int, _ feeling: Int) -> NightFacts {
            let bed = at(day, hour, 0)
            return NightFacts(bedtime: bed, wakeTime: bed.addingTimeInterval(8 * 3600), feeling: feeling)
        }
        let late = [night(1, 1, 4), night(2, 1, 5)], early = [night(2, 22, 2), night(3, 22, 2)]
        let sides = TrendView.averages(late + early, calendar: calendar)
        XCTAssertEqual(sides.map(\.average), [4.5, 2], "Die bessere Gruppe zuerst")
        XCTAssertEqual(sides.map(\.caption), [T("trend.group.late"), T("trend.group.early")])
        XCTAssertEqual(TrendView.averages(late, calendar: calendar).map(\.average), [4.5], "Ohne Vergleich ein Schnitt")
        XCTAssertTrue(TrendView.averages([night(1, 1, 0)], calendar: calendar).isEmpty, "Ohne Gefühl keine Sonne")
        let rows = SunRows.rows(SunGroup.items(late + early, calendar: calendar), columns: 3)
        XCTAssertEqual(rows.map(\.count), [3, 1])
    }

    func testLoudStepsFollowTheAlarm() {
        XCTAssertEqual(LoudSteps.steps(window: 20).map(\.before), [20, 15, 10, 5, 0])
        XCTAssertEqual(LoudSteps.steps(window: 20).map { SunScene.rings(share: $0.share) }, [1, 2, 3, 4, 5])
        XCTAssertEqual(LoudSteps.steps(window: 0), [LoudSteps.Step(before: 0, share: 1)], "Sofort laut")
        for window in 1...AlarmSettings.maxWindow {
            let steps = LoudSteps.steps(window: window)
            XCTAssertEqual(steps.first?.before, window)
            XCTAssertEqual(steps.last, LoudSteps.Step(before: 0, share: 1))
            XCTAssertEqual(Set(steps.map(\.before)).count, steps.count, "Keine Uhrzeit doppelt")
            for step in steps {
                // Das Bild zeigt denselben Anstieg, den der Wecker spielt.
                let alarm = at(1, 7, 0)
                let volume = AlarmPlan.volume(at: alarm.addingTimeInterval(-Double(step.before) * 60), alarm: alarm, windowMinutes: window)
                XCTAssertEqual(Double(volume), 0.05 + 0.95 * step.share, accuracy: 0.001)
            }
        }
    }

    func testEveryClockTimeHasItsOwnSunWithMoreRings() {
        for window in 1...AlarmSettings.maxWindow {
            let steps = LoudSteps.steps(window: window)
            let rings = steps.map { SunScene.rings(share: $0.share) }
            XCTAssertEqual(rings, rings.sorted(), "Später heißt nie weniger Ringe")
            XCTAssertEqual(rings.first, 1, "Schon der erste leise Ton hat einen Ring")
            XCTAssertEqual(rings.last, SunScene.ringSteps.count, "Zur Weckzeit alle Ringe")
        }
        XCTAssertEqual(LoudSteps.steps(window: 0).map { SunScene.rings(share: $0.share) }, [5], "Sofort laut: ein Bild mit allen Ringen")
        // Die Ringe zweier Uhrzeiten berühren sich nicht, auch auf schmalen iPhones, und oben wird nichts abgeschnitten.
        let outer = LoudSteps.radius + (107.5 + 1.25) * LoudSteps.ringScale
        XCTAssertLessThan(outer * 2, (375 - 2 * Metrics.side) / 5)
        XCTAssertLessThan(LoudSteps.radius * CGFloat(2 * NightHomeView.sunVisible - 1) + outer, LoudSteps.height)
    }

    /// Die Sonne des Weckers kennt nur zwei Höhen, Knopf und gestellt; ihre Höhe bedeutet nur ohne Ringe etwas.
    func testTheAlarmSunNeverLooksLikeAFeeling() {
        XCTAssertFalse(SunShape.steps.contains(NightHomeView.sunVisible))
        XCTAssertFalse(SunShape.steps.contains(NightHomeView.setVisible))
    }

    func testTheSetAlarmNeedsNoFurtherStep() throws {
        for code in AppSprache.supported {
            let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"))
            let table = try XCTUnwrap(NSDictionary(contentsOfFile: path + "/Localizable.strings") as? [String: String])
            XCTAssertNotNil(table["home.sun.anyway"], "\(code): VoiceOver sagt am Knopf, dass der Wecker auch so klingelt")
            XCTAssertNil(table["home.sun.night"], code)
        }
    }

    func testWordsStandInBothSunsOrAboveBoth() {
        XCTAssertTrue(PaywallSuns.wordsStandAbove([4, 2]), "In die flache Sonne passt kein Wort: dann beide darüber")
        XCTAssertFalse(PaywallSuns.wordsStandAbove([4, 3]))
        XCTAssertFalse(PaywallSuns.wordsStandAbove([5]))
    }

    func testTheWeekShowsTheTappedNightOrTheLatest() {
        let nights = (1...3).map { day -> NightFacts in
            let bed = at(day, 23, 0)
            return NightFacts(bedtime: bed, wakeTime: bed.addingTimeInterval(8 * 3600), feeling: day)
        }
        let items = SunGroup.items(nights, calendar: calendar)
        XCTAssertEqual(WeekSuns.shown(items, selected: nil)?.id, nights[2].bedtime)
        XCTAssertEqual(WeekSuns.shown(items, selected: nights[0].bedtime)?.id, nights[0].bedtime)
        XCTAssertEqual(WeekSuns.shown(items, selected: at(20, 23, 0))?.id, nights[2].bedtime, "Gelöschte Nacht")
        XCTAssertNil(WeekSuns.shown([], selected: nil))
        for item in items { XCTAssertTrue(item.spoken.contains(Feeling.title(Int(item.feeling))) && item.spoken.contains(item.detail), "VoiceOver liest alles") }
    }

    @MainActor
    func testTheEmptyWeekIsAGreyExampleWithSevenNights() {
        let example = SunGroup.items(PlusPreview.example(days: 7, step: 1, now: at(20, 9, 0), calendar: calendar), paleBefore: .distantFuture, calendar: calendar)
        XCTAssertEqual(example.count, 7)
        XCTAssertTrue(example.allSatisfy(\.isPale), "Nie in der Farbe eigener Nächte")
    }

    func testRingsOnTheHomeSunCountTheGentleRise() {
        XCTAssertEqual([0, 1, 4, 5, 12, 20, 40].map { SunScene.rings(window: $0) }, [0, 1, 1, 2, 3, 5, 5], "Je vier Minuten ein Ring")
        for window in [0, 5, 20, 40] {
            XCTAssertEqual(LouderGeometry(width: 353).arcs(window: window).count, SunScene.rings(window: window), "Wie auf der Weckzeit-Seite")
        }
        // Der äußerste Ring bleibt auf dem Bildschirm, das Bild lässt der Schrift darüber Platz.
        let screens: [(width: CGFloat, above: CGFloat)] = [(393, 597), (375, 485), (430, 690)]
        for (width, above) in screens {
            let radius = Metrics.homeSunRadius(width: width, above: above)
            let outer = radius + (107.5 + 1.25) * Metrics.homeRingScale(radius: radius)
            XCTAssertLessThan(outer, width / 2)
            XCTAssertLessThan(radius * CGFloat(2 * NightHomeView.sunVisible - 1) + outer, Metrics.homeSceneHeight(radius: radius))
            XCTAssertGreaterThan(above - Metrics.homeSceneHeight(radius: radius), 310, "Platz für die Bedingung unter „Wecker gestellt“")
            // Gestellt: kleiner als der Knopf, die Ringe bleiben im selben Bild.
            let small = Metrics.setSunRadius(radius: radius)
            let reach = small + (107.5 + 1.25) * Metrics.setRingScale(radius: radius)
            XCTAssertLessThan(small, radius * 0.75)
            XCTAssertLessThan(reach, width / 2 - Metrics.side)
            XCTAssertLessThan(reach, Metrics.homeSceneHeight(radius: radius))
            XCTAssertLessThan(reach, Metrics.setSceneHeight(radius: radius), "Gestellt schneidet das niedrigere Bild keinen Ring ab")
            XCTAssertGreaterThan(Metrics.homeSceneHeight(radius: radius) - Metrics.setSceneHeight(radius: radius), 27,
                                 "Platz für eine zweite Zeile in jeder Sprache")
        }
    }

    /// Prüfbericht E1: Gestellt steigt der Horizont, „Bettzeit merken“ hat die ganze Breite und Abstand zur Leiste.
    func testSetHorizonLeavesRoomForTheMainButton() {
        XCTAssertTrue((65...85).contains(Metrics.setLift(isSmall: false)))
        for isSmall in [false, true] {
            let below = Metrics.belowHorizon - Metrics.tabBar + Metrics.setLift(isSmall: isSmall)
            let used = Metrics.setGaps.button + Metrics.bedButton + Metrics.setGaps.note + 20 + Metrics.setGaps.ways + 44
            XCTAssertGreaterThanOrEqual(below - used, isSmall ? 16 : 24, "Luft bis zur Leiste")
        }
        XCTAssertGreaterThanOrEqual(Metrics.bedButton, 52)
    }

    /// Prüfbericht E2 und E3.
    func testMorningEntryLocksWhileTheTimesClash() {
        XCTAssertTrue(MorningEntryView.canSave(feeling: 4, problem: nil))
        XCTAssertFalse(MorningEntryView.canSave(feeling: 4, problem: .tooLong))
        XCTAssertFalse(MorningEntryView.canSave(feeling: 0, problem: nil), "Nichts vorgewählt")
        XCTAssertGreaterThanOrEqual(MorningEntryView.boldGap, MorningEntryView.boldEdge, "Das Bild verdeckt die Frage nicht")
        XCTAssertLessThan(MorningEntryView.sunRadius(isCompact: true, isSmall: false) * 2, MorningEntryView.sunRadius(isCompact: false, isSmall: false))
        for value in Feeling.range { XCTAssertNotEqual(SunShape.visible(Double(value)), SunOutline.visible, accuracy: 0.02) }
    }

    /// Prüfbericht E4: ein Beleg in einer Zeile, der nicht den Satz wiederholt.
    func testWeekProofIsOneLine() throws {
        let nights = (1...6).map { day -> NightFacts in
            let bed = calendar.date(from: DateComponents(year: 2026, month: 11, day: day, hour: day % 2 == 0 ? 22 : 23, minute: 30))!
                .addingTimeInterval(day % 2 == 0 ? 0 : 3600)
            return NightFacts(bedtime: bed, wakeTime: bed.addingTimeInterval(8 * 3600), feeling: day % 2 == 0 ? 5 : 2)
        }
        let proof = try XCTUnwrap(TrendView.proof(nights, calendar: calendar))
        XCTAssertEqual(proof.components(separatedBy: " · ").count, 2)
        XCTAssertNil(TrendView.proof([], calendar: calendar))
    }

    func testLongWordsOnTheSunShrinkInsteadOfBreaking() {
        XCTAssertEqual(NightHomeView.sunLines("Welterusten"), 1)
        XCTAssertEqual(NightHomeView.sunLines("Wecker stellen"), 2)
    }

    func testProtocolPictureShowsTheNightsOfThePDF() {
        let nights = (1...20).map { day -> NightFacts in
            let bed = calendar.date(from: DateComponents(year: 2026, month: 11, day: day, hour: 23))!
            return NightFacts(bedtime: bed, wakeTime: bed.addingTimeInterval(8 * 3600), feeling: 3)
        }
        let recent = SleepProtocol.recent(nights.reversed())
        XCTAssertEqual(recent.count, SleepProtocol.nightsCount)
        XCTAssertEqual(recent.first?.bedtime, nights[6].bedtime)
        XCTAssertEqual(recent.count, SleepProtocol.rows(nights).count)
        XCTAssertEqual(ProtocolSuns.slots(recent, calendar: calendar).count, 14, "Jeder Tag eingetragen: keine Lücke")
        let missing = recent.enumerated().filter { $0.offset != 3 && $0.offset != 4 }.map(\.element)
        let slots = ProtocolSuns.slots(missing, calendar: calendar)
        XCTAssertEqual(slots.count, 14, "Jeder fehlende Tag hat seinen Platz")
        XCTAssertEqual([1, 14, 15, 20].map { ProtocolSuns.columns($0) }, [7, 7, 8, 10], "Immer zwei Reihen")
        let gaps = slots.compactMap { slot -> Date? in if case let .missing(day) = slot { return day } else { return nil } }
        XCTAssertEqual(gaps, [3, 4].map { recent[$0].wakeDay(calendar) }, "Ein Tipp trägt genau diesen Tag nach")
        XCTAssertEqual(ProtocolSuns.slots([nights[0], nights[9]], calendar: calendar), [.night(nights[0]), .more, .night(nights[9])], "Lange Pause")
        let rare = (0..<14).map { index -> NightFacts in
            let bed = calendar.date(from: DateComponents(year: 2026, month: 10, day: 1 + index * 3, hour: 23))!
            return NightFacts(bedtime: bed, wakeTime: bed.addingTimeInterval(8 * 3600), feeling: 3)
        }
        XCTAssertEqual(ProtocolSuns.slots(rare, calendar: calendar).count, 27, "Viele Lücken: je Lücke ein Platz")
    }

    func testNeedLineGrowsWithTheNight() {
        let dots = IntroView.needs.map { NeedLine.dotX(need: $0, width: 353) }
        XCTAssertEqual(dots, dots.sorted(by: >), "Mehr Schlaf: Der Punkt rückt nach links")
        XCTAssertEqual(try XCTUnwrap(dots.last), 7, accuracy: 0.01, "Die längste Nacht beginnt am Rand")
        let outer = NeedLine.sun + (71.5 + 3.5) * 0.22
        XCTAssertLessThanOrEqual(outer, NeedLine.reach, "Die Ringe bleiben im Seitenrand")
    }

    func testPlusLeadsWithAClearComparison() {
        func item(_ note: EveningNote, _ with: Double, _ without: Double) -> SleepMath.NoteComparison {
            .init(note: note, withNote: with, withoutNote: without, nightsWith: 5, nightsWithout: 9)
        }
        let coffee = item(.coffee, 2, 4), sport = item(.sport, 4, 3), stress = item(.stress, 3, 3.01)
        XCTAssertEqual(TrendView.lead([coffee, sport, stress])?.note, .sport, "Lieber, was guttat")
        XCTAssertEqual(TrendView.lead([coffee, stress])?.note, .coffee)
        XCTAssertNil(TrendView.lead([stress]), "Kein Unterschied, kein Satz")
        XCTAssertNil(TrendView.lead([]))
    }
}
