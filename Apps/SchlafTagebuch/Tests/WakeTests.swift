import XCTest
import AVFoundation
import SwiftData
import UserNotifications
@testable import SchlafTagebuch

/// Wirkung der Funktionen: Wecker, Wiederherstellung, Eintrag, Texte, Ausgabe, Löschen.
@MainActor
final class WakeTests: XCTestCase {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return calendar
    }

    private func date(_ day: Int, _ hour: Int, _ minute: Int) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    private func store() throws -> ModelContext {
        let container = try ModelContainer(for: Night.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        return ModelContext(container)
    }

    override func setUp() async throws { NightState.clear() }
    override func tearDown() async throws { NightState.clear() }

    // MARK: Weckplan

    func testShortNightShrinksWindowInsteadOfRingingAtOnce() {
        let now = date(14, 6, 50), alarm = date(14, 7, 0)
        let window = AlarmPlan.effectiveWindow(20, alarm: alarm, now: now)
        XCTAssertEqual(window, 5)
        XCTAssertFalse(AlarmPlan.isRinging(at: now, alarm: alarm, windowMinutes: window))
        XCTAssertEqual(AlarmPlan.effectiveWindow(20, alarm: alarm, now: date(13, 23, 0)), 20)
        XCTAssertEqual(AlarmPlan.effectiveWindow(20, alarm: alarm, now: date(14, 7, 5)), 0)
    }

    func testProgressFollowsTheRamp() {
        let alarm = date(14, 7, 0)
        XCTAssertEqual(AlarmPlan.progress(at: date(14, 6, 30), alarm: alarm, windowMinutes: 20), 0)
        XCTAssertEqual(AlarmPlan.progress(at: date(14, 6, 50), alarm: alarm, windowMinutes: 20), 0.5, accuracy: 0.001)
        XCTAssertEqual(AlarmPlan.progress(at: date(14, 7, 10), alarm: alarm, windowMinutes: 20), 1)
        XCTAssertEqual(AlarmPlan.silentAfter(alarm: alarm), date(14, 7, 30))
    }

    func testRampHandlesSetWindowAndTime() {
        XCTAssertEqual(RampScale.window(atShare: 0), 40)
        XCTAssertEqual(RampScale.window(atShare: 0.5), 20)
        XCTAssertEqual(RampScale.window(atShare: 1), 0)
        XCTAssertEqual(RampScale.window(atShare: -3), 40)
        XCTAssertEqual(RampScale.level(bar: 9, window: 20), 0)
        XCTAssertEqual(RampScale.level(bar: 10, window: 20), 0.1, accuracy: 0.001)
        XCTAssertEqual(RampScale.level(bar: 19, window: 20), 1)
        XCTAssertEqual(RampScale.level(bar: 19, window: 0), 0)
    }

    func testRampDrawingMatchesTheSound() {
        let none = StepRamp.levels(window: 0)
        XCTAssertEqual(none.count, RampScale.bars)
        XCTAssertEqual(none.last, 1, "Ohne Anlauf klingt nur der letzte Strich")
        XCTAssertEqual(none.dropLast().max(), 0)
        for window in stride(from: 0, through: AlarmSettings.maxWindow, by: 2) {
            let covered = RampGeometry.covered(window: window, width: 353)
            XCTAssertFalse(covered.contains(RampScale.bars - 1), "Der letzte Strich bleibt sichtbar: \(window)")
            XCTAssertLessThanOrEqual(covered.count, 3)
            XCTAssertGreaterThanOrEqual(RampGeometry.handleX(window: window, width: 353), 15)
        }
        // Die Sonne beim Klingeln steigt mit der Lautstärke und steht erst bei vollem Ton ganz oben.
        XCTAssertEqual(ToneSun.visible(share: 0), 0.12, "Der erste leise Ton ist schon zu sehen")
        XCTAssertEqual(ToneSun.visible(share: 0.75), 0.75)
        XCTAssertEqual(ToneSun.visible(share: 1), 1)
        XCTAssertLessThan(ToneSun.visible(share: 0.99), 1)
    }

    func testRowsKeepOneTextSize() {
        XCTAssertEqual(EvenRow.widths([60, 40], total: 146, spacing: 6), [80, 60])
        XCTAssertNil(EvenRow.widths([100, 100], total: 150, spacing: 6), "Passt nicht: zwei Spalten statt kleiner Schrift")
        XCTAssertEqual(Typo.uniformSize(["Gut"], width: 300, size: 15), 15)
        XCTAssertLessThan(Typo.uniformSize(["Gut", "Benissimobenissimo"], width: 60, size: 15), 15)
        // Zwei kurze Wörter bleiben in einer Zeile, lange dürfen umbrechen statt winzig zu werden.
        let line = Typo.uniformLine(["Bien", "Très bien"], width: 60, size: 15, minimum: 12)
        XCTAssertGreaterThanOrEqual(line, 12)
        XCTAssertLessThan(line, 15)
        XCTAssertGreaterThan(Typo.uniformLine(["Mais ou menos"], width: 60, size: 15, minimum: 12), 12)
    }

    func testDayStaysWithItsMonth() {
        XCTAssertEqual("2. Januar 2027".keepingDayAndMonth, "2.\u{00A0}Januar 2027")
        XCTAssertEqual("Saturday, December 26".keepingDayAndMonth, "Saturday, December\u{00A0}26")
        XCTAssertEqual("Dezember 2026".keepingDayAndMonth, "Dezember 2026")
        XCTAssertFalse(SleepMath.durationText(7 * 3600).contains(" "), "„7 h 00“ bricht nicht um")
    }

    func testShotClockIsNineFortyOne() {
        XCTAssertEqual(ShotClock.fixed(on: date(14, 4, 21), calendar: calendar), date(14, 9, 41))
        let real = date(14, 4, 21)
        XCTAssertEqual(ShotClock.now(real, calendar: calendar), real, "Ohne Fotoschalter gilt die echte Zeit")
    }

    func testBackupTextNamesTheSystemAlarmOnlyWhereItExists() {
        let alarm = date(14, 7, 0), system = date(14, 7, 1)
        func clock(_ date: Date) -> String { date.local(date: .omitted, time: .shortened) }
        XCTAssertNil(NightScreen.backup(AlarmEngine.Safety()), "Vor der Antwort von iOS steht nichts da")
        XCTAssertNil(NightScreen.backup(AlarmEngine.Safety(checked: true)), "Nichts gestellt, nichts behauptet")
        XCTAssertEqual(NightScreen.backup(AlarmEngine.Safety(checked: true, system: system)), T("safety.system", clock(system)))
        XCTAssertEqual(NightScreen.backup(AlarmEngine.Safety(checked: true, notification: alarm)), T("night.safety.notification", clock(alarm)))
    }

    func testSunRisesWithTheFeeling() {
        XCTAssertEqual(SunShape.visible(0), 0)
        XCTAssertEqual(SunShape.visible(5), 1)
        XCTAssertEqual(SunShape.visible(4.5), 0.89, accuracy: 0.001)
        let heights = (0...5).map { SunShape.visible(Double($0)) }
        XCTAssertEqual(heights, heights.sorted())
        let area = CGRect(x: 0, y: 0, width: 56, height: 56)
        XCTAssertTrue(SunShape(visible: 0).path(in: area).isEmpty)
        for feeling in 1...5 {
            let share = SunShape.visible(Double(feeling))
            let box = SunShape(visible: share).path(in: area).boundingRect
            XCTAssertEqual(box.maxY, 56, accuracy: 0.5, "Steht auf dem Horizont: \(feeling)")
            XCTAssertEqual(box.height, 56 * CGFloat(share), accuracy: 0.5, "Sichtbare Höhe: \(feeling)")
        }
    }

    func testDayAboveTheClockFollowsMidnight() {
        let alarm = date(14, 7, 0)
        let weekday = alarm.local(.dateTime.weekday(.wide))
        XCTAssertEqual(NightHomeView.dayTitle(alarm: alarm, now: date(13, 23, 0), calendar: calendar), T("home.day.tomorrow", weekday))
        XCTAssertEqual(NightHomeView.dayTitle(alarm: alarm, now: date(14, 0, 30), calendar: calendar), T("home.day.today", weekday))
    }

    func testNightButtonAndRisingLineFollowTheTime() {
        let alarm = date(14, 7, 0)
        XCTAssertFalse(AlarmPlan.isNearlyMorning(at: date(14, 6, 9), alarm: alarm, windowMinutes: 20))
        XCTAssertTrue(AlarmPlan.isNearlyMorning(at: date(14, 6, 10), alarm: alarm, windowMinutes: 20))
        XCTAssertFalse(AlarmPlan.isRising(at: date(14, 6, 39), alarm: alarm, windowMinutes: 20))
        XCTAssertTrue(AlarmPlan.isRising(at: date(14, 6, 55), alarm: alarm, windowMinutes: 20))
        XCTAssertFalse(AlarmPlan.isRising(at: alarm, alarm: alarm, windowMinutes: 20), "Ab der Weckzeit ist der Ton voll laut")
    }

    func testDemoNightsReplaceWhatWasThere() throws {
        let context = try store()
        context.insert(Night(bedtime: date(1, 3, 33)))
        try context.save()
        let now = date(26, 12, 0)
        let all = DemoNights.month.compactMap { $0 }.count + DemoNights.older.count
        DemoNights.insert(into: context, now: now, calendar: calendar)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Night>()), all)
        DemoNights.insert(into: context, now: now, calendar: calendar)
        let nights = try context.fetch(FetchDescriptor<Night>(sortBy: [SortDescriptor(\.bedtime, order: .reverse)]))
        XCTAssertEqual(nights.count, all, "Ein zweites Mal ersetzt, nicht ergänzt")
        XCTAssertEqual(nights.first?.wakeTime, date(26, 7, 1), "Die jüngste Beispielnacht endete heute Morgen")
    }

    // MARK: Neustart in der Nacht

    func testInterruptedNightIsResumedOrFinishedNeverLost() {
        let bed = date(13, 23, 0), alarm = date(14, 7, 0)
        let running = NightState(startedAt: bed, alarm: alarm, window: 20)
        XCTAssertEqual(NightRecovery.decide(bedtime: bed, storedAlarm: alarm, state: running, now: date(14, 3, 0)), .resume(running))
        XCTAssertEqual(NightRecovery.decide(bedtime: bed, storedAlarm: alarm, state: nil, now: date(14, 7, 4)), .finish(wake: date(14, 7, 4)))
        XCTAssertEqual(NightRecovery.decide(bedtime: bed, storedAlarm: alarm, state: nil, now: date(14, 20, 0)), .finish(wake: alarm))
        var stopped = running
        stopped.stoppedAt = date(14, 7, 1)
        XCTAssertEqual(NightRecovery.decide(bedtime: bed, storedAlarm: alarm, state: stopped, now: date(14, 9, 0)), .finish(wake: date(14, 7, 1)))
        XCTAssertEqual(NightRecovery.decide(bedtime: bed, storedAlarm: nil, state: nil, now: date(14, 2, 0)),
                       .resume(NightState(startedAt: bed, alarm: nil, window: 0)))
    }

    func testNightStateSurvivesRestart() {
        let state = NightState(startedAt: date(13, 23, 0), alarm: date(14, 7, 0), window: 12)
        state.save()
        XCTAssertEqual(NightState.load(), state)
        NightState.clear()
        XCTAssertNil(NightState.load())
    }

    // MARK: Wecker

    func testEngineKeepsAppAwakeThenRingsUntilStopped() throws {
        let engine = AlarmEngine(plansBackups: false)
        let alarm = Date.now.addingTimeInterval(3600)
        engine.start(alarm: alarm, windowMinutes: 20)
        XCTAssertTrue(engine.isRunning)
        XCTAssertFalse(engine.isSounding)
        XCTAssertEqual(NightState.load()?.alarm, alarm)
        XCTAssertTrue(engine.isHoldingAwake, "Stiller Ton läuft nicht, die App würde einschlafen")

        engine.tick(now: alarm.addingTimeInterval(-600))
        XCTAssertTrue(engine.isSounding, "Im sanften Fenster muss der Ton spielen")
        XCTAssertEqual(engine.state, .sleeping(alarm: alarm, window: 20))

        engine.tick(now: alarm.addingTimeInterval(1))
        XCTAssertEqual(engine.state, .ringing(alarm: alarm))
        XCTAssertTrue(engine.isSounding)

        engine.tick(now: alarm.addingTimeInterval(31 * 60))
        XCTAssertFalse(engine.isSounding, "Nach 30 Minuten ist Schluss")

        XCTAssertNotNil(engine.stop())
        XCTAssertEqual(engine.state, .idle)
        XCTAssertFalse(engine.isHoldingAwake)
        XCTAssertNil(NightState.load())
    }

    func testWithoutAlarmNoBackgroundSound() {
        let engine = AlarmEngine(plansBackups: false)
        engine.start(alarm: nil, windowMinutes: 0)
        XCTAssertTrue(engine.isRunning)
        XCTAssertNil(engine.currentAlarm)
        XCTAssertNil(NightState.load()?.alarm)
        XCTAssertFalse(engine.isHoldingAwake)
        engine.stop()
    }

    func testSnoozeSilencesAndMovesTheAlarm() {
        let engine = AlarmEngine(plansBackups: false)
        let alarm = Date.now.addingTimeInterval(3600)
        engine.start(alarm: alarm, windowMinutes: 0)
        engine.tick(now: alarm.addingTimeInterval(1))
        XCTAssertTrue(engine.isSounding)
        let now = alarm.addingTimeInterval(30)
        engine.snooze(minutes: 9, now: now)
        XCTAssertFalse(engine.isSounding)
        XCTAssertEqual(engine.currentAlarm, now.addingTimeInterval(540))
        engine.tick(now: now.addingTimeInterval(541))
        XCTAssertTrue(engine.isSounding, "Nach dem Schlummern muss es wieder klingeln")
        engine.stop()
    }

    func testSystemAlarmButtonsReachTheApp() {
        let engine = AlarmEngine(plansBackups: false)
        let alarm = Date.now.addingTimeInterval(3600)
        engine.start(alarm: alarm, windowMinutes: 0)
        engine.tick(now: alarm.addingTimeInterval(61))
        let up = alarm.addingTimeInterval(70)
        engine.systemStop(now: up)
        XCTAssertFalse(engine.isSounding)
        XCTAssertEqual(engine.state, .idle)
        XCTAssertEqual(NightState.load()?.stoppedAt, up)
    }

    func testSoundFilesExistAndAreShortEnoughForNotifications() throws {
        for sound in AlarmSound.allCases {
            let url = try XCTUnwrap(Bundle.main.url(forResource: sound.rawValue, withExtension: "wav"), sound.rawValue)
            let file = try AVAudioFile(forReading: url)
            let seconds = Double(file.length) / file.processingFormat.sampleRate
            XCTAssertLessThan(seconds, 30, sound.rawValue)
            XCTAssertGreaterThan(seconds, 2, sound.rawValue)
        }
        XCTAssertNotNil(Bundle.main.url(forResource: "stille", withExtension: "wav"))
        XCTAssertNotNil(Bundle.main.url(forResource: "strich", withExtension: "wav"))
    }

    func testBackupNotificationHasSoundAndExactTime() throws {
        let when = Date.now.addingTimeInterval(4000)
        let request = AlarmEngine.request(id: "x", at: when, title: "a", body: "b")
        XCTAssertNotNil(request.content.sound)
        let trigger = try XCTUnwrap(request.trigger as? UNCalendarNotificationTrigger)
        XCTAssertFalse(trigger.repeats)
        XCTAssertEqual(try XCTUnwrap(trigger.nextTriggerDate()).timeIntervalSince(when), 0, accuracy: 1.5)
    }

    func testSafetyLineNeverPromisesMoreThanAllowed() {
        XCTAssertEqual(SafetyLevel.from(system: .allowed, notification: .none), .system)
        XCTAssertEqual(SafetyLevel.from(system: .denied, notification: .sure), .notification)
        XCTAssertEqual(SafetyLevel.from(system: .unsupported, notification: .ifAllowed), .open)
        XCTAssertEqual(SafetyLevel.from(system: .denied, notification: .none), .missing)
        XCTAssertTrue(SafetyLevel.missing.isWarning)
    }

    // MARK: Eintrag

    func testDraftChangesNothingUntilSaved() throws {
        let context = try store()
        let night = Night(bedtime: date(13, 23, 0))
        night.wakeTime = date(14, 7, 0)
        context.insert(night)
        var draft = MorningDraft(night: night)
        draft.feeling = 4
        draft.memo = "laut"
        XCTAssertEqual(night.feeling, 0)
        XCTAssertEqual(night.memo, "")
        draft.save(in: context)
        XCTAssertEqual(night.feeling, 4)
        XCTAssertEqual(night.memo, "laut")
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Night>()), 1)
    }

    func testMissedNightIsOnlyCreatedOnSave() throws {
        let context = try store()
        let now = date(14, 12, 0)
        var draft = MorningDraft.missed(existing: [date(14, 7, 0)], now: now, calendar: calendar)
        XCTAssertEqual(draft.bed, date(12, 23, 0))
        XCTAssertEqual(draft.wake, date(13, 7, 0))
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Night>()), 0)
        draft.feeling = 3
        draft.notes = [.coffee]
        draft.save(in: context)
        let saved = try XCTUnwrap(context.fetch(FetchDescriptor<Night>()).first)
        XCTAssertEqual(saved.inBed, 8 * 3600)
        XCTAssertEqual(saved.notes, [.coffee])
    }

    // MARK: Verlauf

    func testTimeInBedIsNotSleepTime() {
        let night = NightFacts(bedtime: date(13, 23, 0), wakeTime: date(14, 7, 0), feeling: 4, latencyMinutes: 45)
        XCTAssertEqual(SleepMath.averageInBed([night]), 8 * 3600)
        XCTAssertEqual(SleepMath.averageDuration([night]), 8 * 3600 - 45 * 60)
        XCTAssertNil(SleepMath.averageInBed([]))
    }

    func testSpansSitOnOneTimeAxis() {
        let late = NightFacts(bedtime: date(14, 0, 30), wakeTime: date(14, 7, 0), feeling: 3)
        let early = NightFacts(bedtime: date(12, 22, 0), wakeTime: date(13, 6, 0), feeling: 3)
        let spans = BedSpan.nights([late, early], short: true, calendar: calendar)
        XCTAssertEqual(spans.map(\.start), [4, 6.5])
        XCTAssertEqual(spans.map(\.end), [12, 13])
        XCTAssertEqual(spans.map(\.isLast), [false, true])
        XCTAssertEqual(spans.map(\.isEarly), [true, false])
        XCTAssertEqual(NightLine.axis(spans), 4...15)
        XCTAssertEqual(NightLine.axis([]), 4...15)
        let axis = NightColumns.axis(spans)
        XCTAssertLessThan(axis.lowerBound, 4)
        XCTAssertGreaterThan(axis.upperBound, 13)
        XCTAssertEqual(BedSpan.months([late, early], calendar: calendar).first?.start, 5.25)
    }

    func testRangesReallyLimitAndAllShowsEverything() {
        let nights = [1, 6, 7, 29, 30, 200].map { back in
            NightFacts(bedtime: date(14, 0, 0).addingTimeInterval(-Double(back) * 86400 - 3600),
                       wakeTime: date(14, 7, 0).addingTimeInterval(-Double(back) * 86400), feeling: 3)
        }
        let now = date(14, 12, 0)
        XCTAssertEqual(TrendView.select(nights, days: 7, now: now, calendar: calendar).count, 2)
        XCTAssertEqual(TrendView.select(nights, days: 30, now: now, calendar: calendar).count, 4)
        XCTAssertEqual(TrendView.select(nights, days: nil, now: now, calendar: calendar).count, 6)
    }

    // MARK: Texte und Sprache

    func testCoreTextsFollowTheAppLanguage() {
        for code in AppSprache.supported {
            XCTAssertGreaterThan(KernTexte.table(code).count, 50, code)
        }
        for key in KernTexte.ownKeys {
            let text = KernTexte.all[key] ?? ""
            XCTAssertFalse(text.isEmpty, key)
            XCTAssertFalse(text.hasPrefix("core."), key)
        }
    }

    func testClockKeepsTheIPhonesHourStyle() {
        let german24 = AppSprache.locale(code: "en", device: Locale(identifier: "de_DE"))
        XCTAssertEqual(german24.language.languageCode?.identifier, "en")
        XCTAssertEqual(german24.region?.identifier, "DE")
        let text = date(14, 19, 5).formatted(Date.FormatStyle(date: .omitted, time: .shortened, timeZone: calendar.timeZone).locale(german24))
        XCTAssertTrue(text.contains("19"), text)
    }

    // MARK: Ausgabe und Löschen

    func testTableContainsEveryNightAndIsSafe() {
        let night = Night(bedtime: date(13, 23, 0), notes: [.coffee])
        night.wakeTime = date(14, 7, 0)
        night.feeling = 4
        night.memo = "=1+1 \"laut\""
        let lines = NightTable.csv([night], timeZone: calendar.timeZone).components(separatedBy: "\r\n")
        XCTAssertEqual(lines.count, 3)
        XCTAssertTrue(lines[1].hasPrefix("\"2026-12-13 23:00\";\"2026-12-14 07:00\";\"480\";\"4\""), lines[1])
        XCTAssertTrue(lines[1].hasSuffix("\"'=1+1 \"\"laut\"\"\""), lines[1])
    }

    func testEraseAllRemovesNightsSettingsAndFiles() throws {
        let context = try store()
        context.insert(Night(bedtime: date(13, 23, 0)))
        let name = "test.erase"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        for key in AlarmSettings.all { defaults.set(1, forKey: key) }
        NightState(startedAt: .now, alarm: nil, window: 0).save(defaults)
        let file = try XCTUnwrap(ShareFiles.write(Data("x".utf8), name: "x.csv"))
        DataEraser.eraseAll(in: context, defaults: defaults)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Night>()), 0)
        for key in AlarmSettings.all { XCTAssertNil(defaults.object(forKey: key), key) }
        XCTAssertNil(NightState.load(defaults))
        XCTAssertFalse(FileManager.default.fileExists(atPath: file.path))
    }

    func testPlanAnswersSetAlarmAndReminderTime() throws {
        let name = "test.plan"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        SleepPlan.apply(hour: 6, minute: 30, window: 10, need: 480, defaults: defaults)
        XCTAssertEqual(defaults.integer(forKey: AlarmSettings.hourKey), 6)
        XCTAssertEqual(defaults.integer(forKey: AlarmSettings.windowKey), 10)
        // 6:30 − 8 h − 15 min = 22:15, Erinnerung 15 Minuten davor.
        XCTAssertEqual(defaults.integer(forKey: AlarmSettings.reminderHourKey), 22)
        XCTAssertEqual(defaults.integer(forKey: AlarmSettings.reminderMinuteKey), 0)
        XCTAssertFalse(defaults.bool(forKey: AlarmSettings.reminderKey), "Ohne Erlaubnis darf nichts versprochen sein")
    }
}
