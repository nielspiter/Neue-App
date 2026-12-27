import XCTest
import SwiftData
import UserNotifications
@testable import SchlafTagebuch

/// Mittagsschlaf, vermutete Zeiten, Zeitzonen und die kleinen Mängel aus der Nachprüfung vom 27.12.
@MainActor
final class FunktionTests: XCTestCase {
    private func calendar(_ zone: String) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: zone)!
        return calendar
    }

    private var vienna: Calendar { calendar("Europe/Vienna") }
    private var tokyo: Calendar { calendar("Asia/Tokyo") }
    private var newYork: Calendar { calendar("America/New_York") }

    private func date(_ month: Int, _ day: Int, _ hour: Int, _ minute: Int = 0, _ calendar: Calendar) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: hour, minute: minute))!
    }

    /// In der Zukunft und in der Zeitzone des Rechners, weil der Zeitgeber des Weckers mit der echten Uhr läuft.
    private func at(_ day: Int, _ hour: Int, _ minute: Int, _ second: Int = 0) -> Date {
        let calendar = Calendar.current
        let base = calendar.date(byAdding: .day, value: day + 2, to: calendar.startOfDay(for: .now))!
        return calendar.date(bySettingHour: hour, minute: minute, second: second, of: base)!
    }

    private func night(_ bed: Date, _ wake: Date, feeling: Int = 4, zone: Calendar) -> Night {
        let night = Night(bedtime: bed)
        night.bedZoneID = zone.timeZone.identifier
        night.getUp(at: wake, zone: zone.timeZone)
        night.feeling = feeling
        return night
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

    private func texts(_ code: String) throws -> [String: String] {
        let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: code), code)
        return try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String], code)
    }

    private func cells(_ nights: [Night]) -> [[String]] {
        NightTable.csv(nights, timeZone: vienna.timeZone).components(separatedBy: "\r\n").dropFirst().filter { !$0.isEmpty }
            .map { $0.components(separatedBy: ";").map { $0.trimmingCharacters(in: CharacterSet(charactersIn: "\"")) } }
    }

    override func setUp() async throws { NightState.clear() }
    override func tearDown() async throws { NightState.clear() }

    // MARK: N1 Mittagsschlaf

    func testNapsNeverChangeTheAverageOfTheNights() {
        let nights = (1...7).map { night(date(12, $0, 23, 0, vienna), date(12, $0 + 1, 7, 0, vienna), zone: vienna) }
        let naps = [3, 5].map { night(date(12, $0, 13, 0, vienna), date(12, $0, 13, 45, vienna), feeling: 1, zone: vienna) }
        XCTAssertTrue(naps.allSatisfy(\.isNap))
        XCTAssertFalse(nights.contains(where: \.isNap))
        XCTAssertFalse(naps.contains(where: \.isUsable), "Zählt weder im Verlauf noch im Protokoll")
        let counted = (nights + naps).filter(\.isUsable).map(\.facts)
        XCTAssertEqual(counted.count, 7)
        XCTAssertEqual(SleepMath.averageInBed(counted), 8 * 3600)
        XCTAssertEqual(SleepMath.averageFeeling(counted), 4)
        // Auch wer dem Protokoll alles gibt, bekommt nur Nächte.
        XCTAssertEqual(SleepProtocol.recent((nights + naps).map(\.facts)).count, 7)
        XCTAssertEqual(SleepProtocol.rows(SleepProtocol.recent((nights + naps).map(\.facts))).count, 7)
    }

    func testNapStandsInTheTableWithItsKind() {
        let rows = cells([night(date(12, 3, 13, 0, vienna), date(12, 3, 13, 45, vienna), zone: vienna),
                          night(date(12, 3, 23, 0, vienna), date(12, 4, 7, 0, vienna), zone: vienna)])
        XCTAssertEqual(rows.filter { $0.contains(T("kind.nap")) }.count, 1)
        XCTAssertEqual(rows.filter { $0.contains(T("kind.night")) }.count, 1)
    }

    func testNapDoesNotHideTheNightInTheCalendar() {
        let real = night(date(12, 13, 23, 0, vienna), date(12, 14, 7, 0, vienna), zone: vienna)
        let nap = night(date(12, 14, 13, 0, vienna), date(12, 14, 13, 45, vienna), zone: vienna)
        let days = DiaryCalendar.byDay([nap, real], calendar: vienna)
        XCTAssertEqual(days[date(12, 14, 0, 0, vienna)]?.id, real.id)
        XCTAssertEqual(days.count, 1)
    }

    func testShiftWorkersChooseTheKindThemselves() throws {
        let context = try store()
        let short = night(date(12, 14, 10, 0, vienna), date(12, 14, 13, 0, vienna), zone: vienna)
        context.insert(short)
        XCTAssertTrue(short.isNap)
        var draft = MorningDraft(night: short)
        draft.choose(.night)
        draft.save(in: context)
        XCTAssertFalse(short.isNap)
        XCTAssertTrue(short.isUsable)
        draft = MorningDraft(night: short)
        XCTAssertFalse(draft.isNap, "Die Wahl bleibt")
        draft.choose(.nap)
        XCTAssertNil(draft.kind, "Wieder wie die Zeiten")
        // Langer Schlaf am Tag nach der Nachtschicht ist von selbst eine Nacht.
        XCTAssertEqual(SleepKind.suggested(bed: date(12, 14, 9, 0, vienna), wake: date(12, 14, 15, 0, vienna), calendar: vienna), .night)
        XCTAssertEqual(SleepKind.suggested(bed: date(12, 14, 23, 0, vienna), wake: date(12, 15, 1, 0, vienna), calendar: vienna), .night)
    }

    func testAlarmAtNoonIsOnlyASuggestion() throws {
        let defaults = try suite("test.mittag"), context = try store()
        let engine = AlarmEngine(plansBackups: false)
        defaults.set(EveningDraft.encode([.sport], now: at(0, 12, 0)), forKey: AlarmSettings.eveningKey)
        var draft = AlarmDraft(defaults)
        draft.hour = 13
        draft.minute = 45
        XCTAssertTrue(draft.isForNap(now: at(0, 13, 0)))
        draft.save(defaults, keepsTime: !draft.isForNap(now: at(0, 13, 0)))
        XCTAssertEqual(AlarmDraft(defaults).hour, 7, "Morgen früh steht wieder die gewohnte Weckzeit")
        XCTAssertFalse(AlarmDraft().isForNap(now: at(0, 13, 0)), "Der Wecker für morgen früh")

        XCTAssertTrue(NightStart.set(draft, engine: engine, defaults: defaults, now: at(0, 13, 0)))
        XCTAssertEqual(engine.currentAlarm, at(0, 13, 45))
        let nap = try XCTUnwrap(NightStart.wake(in: context, engine: engine, defaults: defaults, now: at(0, 13, 46)))
        XCTAssertTrue(nap.isNap)
        XCTAssertEqual(nap.bedtime, at(0, 13, 0))
        XCTAssertTrue(nap.bedtimeIsOpen, "Nur ein Vorschlag")
        XCTAssertFalse(nap.isUsable)
        XCTAssertTrue(nap.notes.isEmpty)
        XCTAssertNotNil(defaults.string(forKey: AlarmSettings.eveningKey), "Die Notiz gehört zur kommenden Nacht")
        XCTAssertTrue(MorningDraft(night: nap, isFresh: true).asksBedtime)
        NightStart.decline(nap, in: context)
        XCTAssertEqual(try count(context), 0, "„Nicht eintragen“: Tagebuch unverändert")
    }

    // MARK: N2 und K1 „So klingelt der Wecker“

    func testVolumeAndRestartAreNamedWithEveryPermission() throws {
        for level in [SafetyLevel?.none, .system, .notification, .open, .missing] {
            let never = AlarmFactsSheet.facts(rings: false, level: level, backup: "7:01")
            XCTAssertTrue(never.contains { $0.title == T("facts.volume") && $0.detail == T("facts.volume.sub") })
            XCTAssertTrue(never.contains { $0.title == T("facts.restart") })
        }
        for code in AppSprache.supported {
            let table = try texts(code)
            for key in ["facts.volume", "facts.volume.sub", "facts.once", "facts.restart", "facts.restart.sub"] {
                XCTAssertFalse(table[key]?.isEmpty ?? true, "\(code): \(key)")
            }
            XCTAssertTrue(table["facts.volume.sub"]?.contains("Tintono") == true, "\(code): sagt, was die App nicht sieht")
        }
    }

    func testHomeNamesTheLimitOfNotifications() {
        let when = at(1, 7, 0)
        XCTAssertEqual(NightHomeView.limit(.init(checked: true, notification: when)), NightScreen.backup(.init(checked: true, notification: when)))
        XCTAssertNotNil(NightHomeView.limit(.init(checked: true, notification: when)))
        XCTAssertNil(NightHomeView.limit(.init(checked: true, system: when, notification: when)))
        XCTAssertNil(NightHomeView.limit(.init(checked: true)))
    }

    // MARK: N3 Zeitzonen

    func testNightInTokyoReadsTheSameInViennaAndNewYork() throws {
        let night = night(date(12, 6, 23, 0, tokyo), date(12, 7, 7, 0, tokyo), zone: tokyo)
        let evening = NightFacts(bedtime: date(12, 6, 23, 0, tokyo), wakeTime: date(12, 7, 7, 0, tokyo), feeling: 4)
        XCTAssertNotEqual(evening.wakeDay(newYork), date(12, 7, 0, 0, newYork), "Ohne Zeitzone rutschte der Tag")
        for home in [vienna, newYork, tokyo] {
            let facts = night.facts
            XCTAssertEqual(facts.wakeDay(home), date(12, 7, 0, 0, home), "Tag 7 in \(home.timeZone.identifier)")
            XCTAssertEqual(DiaryCalendar.byDay([night], calendar: home)[date(12, 7, 0, 0, home)]?.id, night.id)
            XCTAssertEqual(SleepMath.bedtimeRegularity([facts, facts, facts], calendar: home)?.eveningMinutes, 300)
            XCTAssertEqual(try XCTUnwrap(BedSpan.nights([facts], short: true, calendar: home).first).start, 5, accuracy: 0.01)
            XCTAssertTrue(TrendStatement.isEarly(facts, calendar: home))
            XCTAssertFalse(night.isNap)
        }
        let row = try XCTUnwrap(cells([night]).first)
        XCTAssertEqual(Array(row[0...2]), ["2026-12-06 23:00", "2026-12-07 07:00", "480"])
        XCTAssertTrue(row.contains("Asia/Tokyo"))
        let clock = night.bedtime.local(date: .omitted, time: .shortened, zone: tokyo.timeZone)
        XCTAssertTrue(SleepProtocol.rows([night.facts]).first?.contains(clock) == true)
    }

    func testNightInNewYorkReadsTheSameInVienna() throws {
        // 23 Uhr in New York ist 5 Uhr in Wien, 7 Uhr ist dort 13 Uhr.
        let night = night(date(12, 6, 23, 0, newYork), date(12, 7, 7, 0, newYork), zone: newYork)
        XCTAssertEqual(SleepMath.bedtimeRegularity([night.facts, night.facts, night.facts], calendar: vienna)?.eveningMinutes, 300)
        XCTAssertEqual(night.facts.wakeDay(vienna), date(12, 7, 0, 0, vienna))
        XCTAssertEqual(Array(try XCTUnwrap(cells([night]).first)[0...2]), ["2026-12-06 23:00", "2026-12-07 07:00", "480"])
    }

    func testClockChangeKeepsTheRealLength() throws {
        // Herbst: neun Stunden; Frühling: sieben.
        for (month, day, minutes) in [(10, 24, "540"), (3, 28, "420")] {
            let night = night(date(month, day, 23, 0, vienna), date(month, day + 1, 7, 0, vienna), zone: vienna)
            XCTAssertEqual(try XCTUnwrap(cells([night]).first)[2], minutes)
            XCTAssertEqual(try XCTUnwrap(BedSpan.nights([night.facts], short: true, calendar: vienna).first).start, 5, accuracy: 0.01)
            XCTAssertEqual(night.facts.wakeDay(vienna), date(month, day + 1, 0, 0, vienna))
        }
    }

    func testOldEntriesKeepTheirClockOnTheNextTrip() throws {
        let context = try store()
        let old = Night(bedtime: date(12, 6, 23, 0, vienna))
        old.wakeTime = date(12, 7, 7, 0, vienna)
        old.feeling = 4
        context.insert(old)
        XCTAssertNil(old.facts.bedZone, "So kommt er aus der alten Fassung")
        XCTAssertFalse(old.wakeTimeIsOpen)
        NightZones.adopt(in: context, zone: vienna.timeZone)
        // Später in Tokio geöffnet: Es bleibt Wien.
        NightZones.adopt(in: context, zone: tokyo.timeZone)
        XCTAssertEqual(old.bedZoneID, "Europe/Vienna")
        XCTAssertEqual(old.wakeZoneID, "Europe/Vienna")
        XCTAssertEqual(old.bedtime, date(12, 6, 23, 0, vienna))
        XCTAssertEqual(SleepMath.bedtimeRegularity([old.facts, old.facts, old.facts], calendar: tokyo)?.eveningMinutes, 300)
    }

    // MARK: N4 Vermutete Aufstehzeit

    func testGuessedWakeTimeCountsOnlyAfterAnAnswer() throws {
        let context = try store()
        let bed = date(12, 13, 23, 30, vienna), opened = date(12, 14, 22, 0, vienna)
        guard case let .finish(wake, isGuess) = NightRecovery.decide(bedtime: bed, storedAlarm: nil, state: nil, now: opened) else {
            return XCTFail("Nach 14 Stunden wird abgeschlossen")
        }
        XCTAssertTrue(isGuess)
        let night = Night(bedtime: bed)
        night.bedZoneID = vienna.timeZone.identifier
        night.getUp(at: wake, isGuess: isGuess, zone: vienna.timeZone)
        context.insert(night)
        XCTAssertTrue(night.wakeTimeIsOpen)
        XCTAssertFalse(night.isUsable)
        XCTAssertEqual(Array(try XCTUnwrap(cells([night]).first)[0...2]), ["2026-12-13 23:30", "", ""], "Vermutetes bleibt leer")

        var draft = MorningDraft(night: night, isFresh: true)
        XCTAssertTrue(draft.asksWake)
        let picked = try XCTUnwrap(TimeQuestion.pick(.wake, draft: draft, hour: 6, minute: 45, now: opened))
        XCTAssertEqual(picked, date(12, 14, 6, 45, vienna))
        XCTAssertNil(TimeQuestion.pick(.wake, draft: draft, hour: 23, minute: 0, now: opened), "Weder vor der Bettzeit noch in der Zukunft")
        XCTAssertFalse(night.isUsable, "Die Antwort allein ändert noch nichts")
        draft.wake = picked
        draft.asksWake = false
        draft.feeling = 3
        draft.save(in: context)
        XCTAssertFalse(night.wakeTimeIsOpen)
        XCTAssertTrue(night.isUsable)
        XCTAssertEqual(night.wakeTime, picked)
    }

    func testOpeningLongAfterTheAlarmIsNoProof() throws {
        let bed = at(0, 23, 0), alarm = at(1, 7, 0)
        XCTAssertFalse(NightRecovery.gotUp(bedtime: bed, alarm: alarm, tapped: at(1, 7, 3)).isGuess, "Selbst getippt")
        let late = NightRecovery.gotUp(bedtime: bed, alarm: alarm, tapped: at(1, 14, 0))
        XCTAssertTrue(late.isGuess)
        XCTAssertEqual(late.wake, alarm)
        XCTAssertFalse(NightRecovery.gotUp(bedtime: bed, alarm: nil, tapped: at(1, 9, 0)).isGuess)
        XCTAssertTrue(NightRecovery.gotUp(bedtime: bed, alarm: nil, tapped: at(1, 22, 0)).isGuess)

        // Nur gestellt, App beendet, abends geöffnet: beide Zeiten sind offen.
        let defaults = try suite("test.spaet"), context = try store()
        let engine = AlarmEngine(plansBackups: false)
        NightStart.set(engine: engine, defaults: defaults, now: at(0, 22, 0))
        let night = try XCTUnwrap(NightStart.wake(in: context, engine: engine, defaults: defaults, now: at(1, 20, 0), isGuess: true))
        XCTAssertTrue(night.bedtimeIsOpen)
        XCTAssertTrue(night.wakeTimeIsOpen)
        XCTAssertEqual(night.wakeTime, at(1, 7, 0))
    }

    // MARK: K2, K3, K10 Wecker

    func testAlarmAllowedLaterReplacesTheNotifications() async {
        final class Phone { var allowed = false; var planned = 0 }
        let phone = Phone()
        let engine = AlarmEngine(backup: AlarmBackup(
            schedule: { alarm, _ in
                phone.planned += 1
                return AlarmEngine.Safety(system: phone.allowed ? alarm.addingTimeInterval(60) : nil, notification: alarm)
            },
            cancel: {},
            allowsSystem: { phone.allowed }
        ))
        engine.set(alarm: at(1, 7, 0), windowMinutes: 20, now: at(0, 22, 0))
        await engine.planningDone()
        engine.secureAgain()
        await engine.planningDone()
        XCTAssertEqual(phone.planned, 1, "Ohne Erlaubnis nichts Neues")
        XCTAssertNil(engine.safety.system)
        phone.allowed = true
        engine.secureAgain()
        await engine.planningDone()
        XCTAssertEqual(engine.safety.system, at(1, 7, 1))
        engine.secureAgain()
        await engine.planningDone()
        XCTAssertEqual(phone.planned, 2)
        engine.stop()
    }

    func testRefusedAlarmStillOffersTheSettings() {
        XCTAssertTrue(AlarmFactsSheet.offersSettings(level: .notification, system: .denied))
        XCTAssertFalse(AlarmFactsSheet.offersSettings(level: .notification, system: .unsupported), "Vor iOS 26 gibt es dort nichts zu erlauben")
        XCTAssertFalse(AlarmFactsSheet.offersSettings(level: .system, system: .allowed))
    }

    func testNotificationRingsAtTheSameMomentInEveryTimeZone() throws {
        let when = at(1, 7, 0)
        let request = AlarmEngine.request(id: "x", at: when, title: "a", body: "b")
        let trigger = try XCTUnwrap(request.trigger as? UNCalendarNotificationTrigger)
        XCTAssertNotNil(trigger.dateComponents.timeZone, "Sonst gilt die Uhrzeit am Reiseziel")
        for home in [vienna, tokyo] {
            XCTAssertEqual(try XCTUnwrap(home.date(from: trigger.dateComponents)).timeIntervalSince(when), 0, accuracy: 1)
        }
    }

    func testAfterThirtyMinutesNothingKeepsTheAppAwake() {
        let engine = AlarmEngine(plansBackups: false)
        engine.set(alarm: at(1, 7, 0), windowMinutes: 0, now: at(0, 22, 0))
        engine.tick(now: at(1, 7, 0, 5))
        XCTAssertTrue(engine.isHoldingAwake)
        XCTAssertTrue(engine.isSounding)
        engine.tick(now: at(1, 7, 31))
        XCTAssertFalse(engine.isHoldingAwake)
        XCTAssertFalse(engine.isSounding)
        engine.tick(now: at(1, 7, 32))
        XCTAssertFalse(engine.isHoldingAwake, "Wirft sich nicht selbst wieder an")
        XCTAssertEqual(engine.state, .ringing(alarm: at(1, 7, 0)), "Der Bildschirm zum Aufstehen bleibt")
        XCTAssertNotNil(NightState.load())
        engine.snooze(minutes: 9, now: at(1, 7, 33))
        XCTAssertTrue(engine.isHoldingAwake, "Nach dem Schlummern muss die App wieder wach bleiben")
        engine.stop()
    }

    // MARK: K4, K5, K11 Tagebuch

    func testOverlapAndEndlessNightsAreReported() throws {
        let context = try store()
        let first = night(date(12, 13, 23, 0, vienna), date(12, 14, 7, 0, vienna), zone: vienna)
        context.insert(first)
        XCTAssertEqual(MorningDraft(bed: date(12, 14, 1, 0, vienna), wake: date(12, 14, 8, 0, vienna)).problem(in: context), .overlap(first))
        XCTAssertEqual(MorningDraft(bed: date(12, 13, 23, 0, vienna), wake: date(12, 14, 7, 0, vienna)).problem(in: context), .overlap(first))
        XCTAssertNil(MorningDraft(night: first).problem(in: context), "Sich selbst im Weg steht niemand")
        XCTAssertNil(MorningDraft(bed: date(12, 14, 7, 0, vienna), wake: date(12, 14, 8, 0, vienna)).problem(in: context), "Direkt danach geht")
        XCTAssertEqual(MorningDraft(bed: date(12, 20, 23, 0, vienna), wake: date(12, 22, 7, 0, vienna)).problem(in: context), .tooLong)
    }

    func testTableKeepsNightsWithoutBedtime() throws {
        let open = night(date(12, 13, 23, 0, vienna), date(12, 14, 7, 0, vienna), zone: vienna)
        open.bedtimeIsOpen = true
        let row = try XCTUnwrap(cells([open]).first)
        XCTAssertEqual(Array(row[0...3]), ["", "2026-12-14 07:00", "", "4"])
        let files = ShareFiles.prepare([open])
        XCTAssertNotNil(files.table)
        XCTAssertNil(files.log, "Im Protokoll stehen nur ganze Nächte")
        ShareFiles.clear()
    }

    func testFailedSaveIsReportedAndLeavesTheDiaryAsItWas() throws {
        struct Full: Error {}
        let context = try store()
        var new = MorningDraft(bed: date(12, 13, 23, 0, vienna), wake: date(12, 14, 7, 0, vienna))
        new.feeling = 4
        XCTAssertThrowsError(try new.store(in: context) { _ in throw Full() })
        XCTAssertEqual(try count(context), 0, "Kein halber Eintrag")
        let saved = try new.store(in: context)
        XCTAssertEqual(try count(context), 1, "Der zweite Versuch legt nichts doppelt an")
        var change = MorningDraft(night: saved)
        change.feeling = 1
        change.memo = "neu"
        XCTAssertThrowsError(try change.store(in: context) { _ in throw Full() })
        XCTAssertEqual(saved.feeling, 4)
        XCTAssertEqual(saved.memo, "")
    }

    // MARK: K6, K7, K9

    func testEveningStaysOpenAfterLaterInTheMorning() {
        XCTAssertFalse(NightHomeView.showsEvening(hasOpenNight: true, now: date(12, 14, 9, 0, vienna), calendar: vienna))
        XCTAssertTrue(NightHomeView.showsEvening(hasOpenNight: true, now: date(12, 14, 19, 0, vienna), calendar: vienna))
        XCTAssertTrue(NightHomeView.showsEvening(hasOpenNight: false, now: date(12, 14, 9, 0, vienna), calendar: vienna))
        let open = night(date(12, 13, 23, 0, vienna), date(12, 14, 7, 0, vienna), feeling: 0, zone: vienna)
        let nap = night(date(12, 14, 13, 0, vienna), date(12, 14, 13, 45, vienna), zone: vienna)
        XCTAssertEqual(NightHomeView.open([nap, open])?.id, open.id, "Ein Mittagsschlaf verdeckt die offene Nacht nicht")
    }

    func testPlusTitleOnlyPromisesAComparison() throws {
        for code in AppSprache.supported {
            let table = try texts(code)
            XCTAssertNotNil(table["plus.title"], code)
            XCTAssertEqual(table["plus.title"], table["trend.compare"], "\(code): keine Andeutung, der Abend sei die Ursache")
        }
    }

    func testPrivacyFileNamesFileDates() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let file = try XCTUnwrap(NSDictionary(contentsOf: url))
        let types = try XCTUnwrap(file["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        let dates = types.first { $0["NSPrivacyAccessedAPIType"] as? String == "NSPrivacyAccessedAPICategoryFileTimestamp" }
        XCTAssertEqual(dates?["NSPrivacyAccessedAPITypeReasons"] as? [String], ["C617.1"])
    }
}
