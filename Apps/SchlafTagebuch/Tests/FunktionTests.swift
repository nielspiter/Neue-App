import XCTest
import SwiftData
import UserNotifications
@testable import SchlafTagebuch

/// Schläfchen, vermutete Zeiten, Zeitzonen und die kleinen Mängel aus der Nachprüfung vom 27.12.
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

    // MARK: N1 Schläfchen

    func testNapsNeverChangeTheAverageOfTheNights() {
        let nights = (1...7).map { night(date(12, $0, 23, 0, vienna), date(12, $0 + 1, 7, 0, vienna), zone: vienna) }
        let naps = [3, 5].map { night(date(12, $0, 13, 0, vienna), date(12, $0, 13, 45, vienna), feeling: 1, zone: vienna) }
        XCTAssertEqual((nights + naps).napIDs, Set(naps.map(\.id)), "Zählt weder im Verlauf noch im Protokoll")
        let counted = (nights + naps).counted.map(\.facts)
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
        XCTAssertEqual([short].counted.count, 1, "Der einzige Schlaf des Tages ist der Hauptschlaf")
        var draft = MorningDraft(night: short)
        draft.choose(.nap, among: [short])
        draft.save(in: context)
        XCTAssertEqual([short].napIDs, [short.id])
        draft = MorningDraft(night: short)
        XCTAssertTrue(draft.isNap(among: [short]), "Die Wahl bleibt")
        draft.choose(.night, among: [short])
        XCTAssertNil(draft.kind, "Wieder wie vorgeschlagen")
        // Umgekehrt: neben einer Nacht ein Schläfchen, das jemand als Hauptschlaf zählt.
        let real = night(date(12, 13, 23, 0, vienna), date(12, 14, 7, 0, vienna), zone: vienna)
        XCTAssertTrue(draft.isNap(among: [short, real]))
        draft.choose(.night, among: [short, real])
        draft.save(in: context)
        XCTAssertEqual([short, real].counted.count, 2)
    }

    // MARK: M1, M2 Schläfchen oder Hauptschlaf

    func testShortSleepBesideANightNeverCountsAtAnyHour() {
        let nights = (1...7).map { night(date(12, $0, 23, 0, vienna), date(12, $0 + 1, 7, 0, vienna), zone: vienna) }
        let naps = [night(date(12, 3, 18, 30, vienna), date(12, 3, 19, 15, vienna), zone: vienna),
                    night(date(12, 5, 8, 30, vienna), date(12, 5, 9, 15, vienna), zone: vienna),
                    // Abends eingenickt, danach ins Bett: gehört zur kommenden Nacht.
                    night(date(12, 7, 20, 30, vienna), date(12, 7, 22, 0, vienna), zone: vienna)]
        let all = nights + naps
        XCTAssertEqual(all.napIDs, Set(naps.map(\.id)))
        XCTAssertEqual(SleepMath.averageInBed(all.counted.map(\.facts)), 8 * 3600)
        XCTAssertEqual(SleepProtocol.recent(all.map(\.facts)).count, 7, "Auch im PDF")
    }

    func testOnlySleepOfTheDayCountsAlsoWhenShort() {
        let before = night(date(12, 9, 23, 0, vienna), date(12, 10, 7, 0, vienna), zone: vienna)
        for (bed, wake) in [(date(12, 10, 22, 30, vienna), date(12, 11, 1, 30, vienna)), (date(12, 10, 20, 30, vienna), date(12, 11, 0, 0, vienna)),
                            (date(12, 10, 20, 30, vienna), date(12, 10, 23, 50, vienna)), (date(12, 11, 3, 0, vienna), date(12, 11, 4, 30, vienna))] {
            XCTAssertEqual([before, night(bed, wake, zone: vienna)].counted.count, 2, "\(bed)")
        }
        // Nur ein Nickerchen eingetragen, die Nacht vergessen: Eine Dreiviertelstunde ist kein Hauptschlaf.
        XCTAssertTrue([night(date(12, 14, 18, 30, vienna), date(12, 14, 19, 15, vienna), zone: vienna)].counted.isEmpty)
    }

    func testShiftWorkersSeeTheirSleepAndWhatIsLeftOut() {
        let shifts = (7...11).map { night(date(12, $0, 9, 30, vienna), date(12, $0, 13, 0, vienna), zone: vienna) }
        XCTAssertEqual(shifts.counted.count, 5)
        XCTAssertEqual(DiaryCalendar.byDay(shifts, calendar: vienna).count, 5, "Der Kalender ist nicht leer")
        XCTAssertEqual(shifts.mainDays(vienna).count, 5, "„Nachtragen“ bietet diese Tage nicht an")
        let nap = night(date(12, 9, 18, 30, vienna), date(12, 9, 19, 15, vienna), zone: vienna)
        let open = night(date(12, 11, 23, 0, vienna), date(12, 12, 7, 0, vienna), zone: vienna)
        open.bedtimeIsOpen = true
        let left = TrendView.left(shifts + [nap, open], days: 7, now: date(12, 12, 12, 0, vienna), calendar: vienna)
        XCTAssertEqual(left.naps, 1)
        XCTAssertEqual(left.open, 1)
        let later = TrendView.left(shifts + [nap, open], days: 7, now: date(12, 30, 12, 0, vienna), calendar: vienna)
        XCTAssertEqual(later.naps + later.open, 0, "Nur aus dem gezeigten Zeitraum")
    }

    func testEveningNapKeepsTheUsualWakeTime() throws {
        let defaults = try suite("test.feierabend"), context = try store()
        let engine = AlarmEngine(plansBackups: false)
        let last = Night(bedtime: at(-1, 23, 0))
        last.getUp(at: at(0, 7, 0))
        context.insert(last)
        var draft = AlarmDraft(defaults)
        draft.hour = 19
        draft.minute = 15
        XCTAssertTrue(draft.isForNap(now: at(0, 18, 30)))
        draft.save(defaults, keepsTime: !draft.isForNap(now: at(0, 18, 30)))
        XCTAssertEqual(AlarmDraft(defaults).hour, 7)
        NightStart.set(draft, engine: engine, defaults: defaults, now: at(0, 18, 30))
        let nap = try XCTUnwrap(NightStart.wake(in: context, engine: engine, defaults: defaults, now: at(0, 19, 16)))
        XCTAssertEqual(nap.bedtime, at(0, 18, 30), "Nicht 11:30")
        XCTAssertEqual([last, nap].napIDs, [nap.id])
    }

    // MARK: M3 bis M6

    func testWrongTimeZoneIsCorrectedWithOneTap() throws {
        let context = try store()
        let old = night(date(12, 6, 23, 0, vienna), date(12, 7, 7, 0, vienna), zone: tokyo)
        context.insert(old)
        var draft = MorningDraft(night: old)
        XCTAssertEqual(draft.foreignZone(vienna.timeZone)?.identifier, "Asia/Tokyo")
        draft.use(vienna.timeZone)
        XCTAssertNil(draft.foreignZone(vienna.timeZone))
        XCTAssertNil(draft.problem(in: context))
        draft.save(in: context)
        XCTAssertEqual(old.bedtime, date(12, 6, 23, 0, vienna), "Die Nacht selbst bleibt")
        XCTAssertEqual(old.wakeZoneID, "Europe/Vienna")
        XCTAssertEqual(SleepMath.bedtimeRegularity([old.facts, old.facts, old.facts], calendar: tokyo)?.eveningMinutes, 300)
    }

    func testOldDoublesCanStillBeEdited() throws {
        let context = try store()
        let first = night(date(12, 13, 23, 0, vienna), date(12, 14, 7, 0, vienna), zone: vienna)
        let second = night(date(12, 13, 23, 30, vienna), date(12, 14, 7, 0, vienna), zone: vienna)
        [first, second].forEach { context.insert($0) }
        var draft = MorningDraft(night: second)
        draft.memo = "laut"
        draft.feeling = 2
        XCTAssertNil(draft.problem(in: context))
        XCTAssertEqual(try draft.store(in: context).memo, "laut")
        draft = MorningDraft(night: second)
        draft.bed = date(12, 13, 22, 0, vienna)
        XCTAssertEqual(draft.problem(in: context), .overlap(first), "Geänderte Zeiten werden geprüft")
    }

    func testDecliningGivesTheEveningNotesBack() throws {
        let defaults = try suite("test.ablehnen"), context = try store()
        let night = Night(bedtime: at(0, 23, 0), notes: [.sport])
        night.getUp(at: at(1, 7, 0))
        context.insert(night)
        XCTAssertTrue(NightStart.decline(night, in: context, defaults: defaults))
        XCTAssertEqual(try count(context), 0)
        let raw = try XCTUnwrap(defaults.string(forKey: AlarmSettings.eveningKey))
        XCTAssertEqual(EveningDraft.notes(from: raw, now: at(1, 7, 5)), [.sport])
        XCTAssertEqual(EveningDraft.notes(from: raw, now: at(1, 20, 0)), [], "Nicht für den nächsten Abend")
        for code in AppSprache.supported { XCTAssertFalse(try texts(code)["morning.decline.confirm"]?.isEmpty ?? true, code) }
    }

    func testNapWithoutAlarmLeavesTheNotesForTheNight() throws {
        let defaults = try suite("test.ohne"), context = try store()
        let engine = AlarmEngine(plansBackups: false)
        let last = Night(bedtime: at(-1, 23, 0))
        last.getUp(at: at(0, 7, 0))
        context.insert(last)
        defaults.set(EveningDraft.encode([.sport], now: at(0, 12, 0)), forKey: AlarmSettings.eveningKey)
        let nap = try XCTUnwrap(NightStart.beginWithoutAlarm(in: context, engine: engine, defaults: defaults, now: at(0, 13, 0)))
        engine.stop()
        NightStart.getUp(nap, at: at(0, 13, 45), isGuess: false, in: context, defaults: defaults)
        XCTAssertTrue(nap.notes.isEmpty)
        XCTAssertEqual(EveningDraft.take(defaults, now: at(0, 23, 0)), [.sport])
        // Eine Nacht behält ihre Notizen.
        defaults.set(EveningDraft.encode([.sport], now: at(0, 21, 0)), forKey: AlarmSettings.eveningKey)
        let real = try XCTUnwrap(NightStart.beginWithoutAlarm(in: context, engine: engine, defaults: defaults, now: at(0, 23, 0)))
        engine.stop()
        NightStart.getUp(real, at: at(1, 7, 0), isGuess: false, in: context, defaults: defaults)
        XCTAssertEqual(real.notes, [.sport])
    }

    func testSnoozingDoesNotTurnANapIntoANight() {
        let last = night(date(12, 13, 23, 0, vienna), date(12, 14, 7, 0, vienna), zone: vienna)
        let nap = night(date(12, 14, 10, 0, vienna), date(12, 14, 14, 10, vienna), zone: vienna)
        nap.alarmTime = date(12, 14, 13, 50, vienna)
        XCTAssertEqual([last, nap].napIDs, [nap.id])
        nap.alarmTime = nil
        XCTAssertTrue([last, nap].napIDs.isEmpty, "Ohne Wecker zählt die ganze Zeit")
    }

    // MARK: K11 Sichern und Löschen

    func testEveryFailedSaveIsReported() throws {
        struct Full: Error {}
        let defaults = try suite("test.voll"), context = try store()
        let engine = AlarmEngine(plansBackups: false)
        let kept = Night(bedtime: at(-1, 23, 0), notes: [.sport])
        kept.getUp(at: at(0, 7, 0))
        context.insert(kept)
        try context.save()
        let normal = DiaryStore.commit
        defer {
            DiaryStore.commit = normal
            DiaryStore.shared.hasFailed = false
        }
        DiaryStore.commit = { _ in throw Full() }
        func fails(_ name: String, _ action: () throws -> Void) rethrows {
            DiaryStore.shared.hasFailed = false
            try action()
            XCTAssertTrue(DiaryStore.shared.hasFailed, name)
        }
        XCTAssertFalse(NightStart.decline(kept, in: context, defaults: defaults))
        XCTAssertFalse(DataEraser.eraseNights(in: context))
        XCTAssertEqual(try count(context), 1, "Misslungenes Löschen lässt alles stehen")
        XCTAssertNil(defaults.string(forKey: AlarmSettings.eveningKey))
        NightStart.set(engine: engine, defaults: defaults, now: at(0, 22, 0))
        var night: Night?
        fails("Gute Nacht") { night = NightStart.begin(in: context, engine: engine, defaults: defaults, now: at(0, 23, 0)) }
        let running = try XCTUnwrap(night)
        fails("Ändern") { NightStart.change(running, to: AlarmDraft(defaults), in: context, engine: engine, now: at(0, 23, 5)) }
        fails("Aufstehen") { NightStart.getUp(running, at: at(1, 7, 0), isGuess: false, in: context, defaults: defaults) }
        DiaryStore.commit = normal
        XCTAssertTrue(DiaryStore.save(context))
        XCTAssertFalse(DiaryStore.shared.hasFailed, "Nachgeholt, keine Meldung mehr")
        engine.stop()
    }

    // MARK: Tagebuch der alten Fassung

    func testDiaryFileOfTheOldVersionOpensUnchanged() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("alt-" + UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appendingPathComponent("alt.store")
        let beds = (1...3).map { date(12, $0, 23, $0, vienna) }
        try autoreleasepool {
            let container = try ModelContainer(for: Alt.Night.self, configurations: ModelConfiguration(url: url))
            let context = ModelContext(container)
            for bed in beds {
                let old = Alt.Night(bedtime: bed)
                old.wakeTime = bed.addingTimeInterval(8 * 3600)
                old.notesRaw = "sport"
                old.feeling = 4
                old.memo = "alt"
                context.insert(old)
            }
            try context.save()
        }
        let context = ModelContext(try ModelContainer(for: Night.self, configurations: ModelConfiguration(url: url)))
        NightZones.adopt(in: context, zone: vienna.timeZone)
        let nights = try context.fetch(FetchDescriptor<Night>(sortBy: [SortDescriptor(\.bedtime)]))
        XCTAssertEqual(nights.map(\.bedtime), beds)
        XCTAssertEqual(nights.compactMap(\.wakeTime), beds.map { $0.addingTimeInterval(8 * 3600) })
        XCTAssertTrue(nights.allSatisfy { $0.feeling == 4 && $0.memo == "alt" && $0.notes == [.sport] && $0.bedZoneID == "Europe/Vienna" })
        XCTAssertEqual(nights.counted.count, 3)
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
        XCTAssertEqual([nap].napIDs, [nap.id])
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
            let faint = AlarmFactsSheet.facts(.faint, level: level, backup: "7:01"), never = AlarmFactsSheet.facts(.never, level: level, backup: "7:01")
            XCTAssertEqual(faint.map(\.title), [T("facts.volume"), T("facts.headphones")])
            XCTAssertEqual(AlarmFactsSheet.note(.faint, level: level), T("facts.volume.sub"))
            XCTAssertTrue(never.contains { $0.title == T("facts.restart") })
        }
        for code in AppSprache.supported {
            let table = try texts(code)
            for key in ["facts.volume", "facts.headphones", "facts.notification.sub", "facts.volume.sub", "facts.once", "facts.restart", "facts.restart.sub"] {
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
            XCTAssertTrue([night].napIDs.isEmpty)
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

    /// Lässt sich die Datei nicht schreiben, führt die Zeile mit Plus nie zur Bezahlseite.
    func testUnwritableLogIsAFailureNotALock() throws {
        ShareFiles.clear()
        // Eine Datei an der Stelle des Ordners: Darin lässt sich nichts anlegen.
        try Data("x".utf8).write(to: URL(fileURLWithPath: ShareFiles.folder.path))
        defer { ShareFiles.clear() }
        let files = ShareFiles.prepare([night(date(12, 13, 23, 0, vienna), date(12, 14, 7, 0, vienna), zone: vienna)])
        XCTAssertNil(files.log)
        XCTAssertNil(files.table)
        XCTAssertEqual(ShareFiles.logRow(hasNights: true, hasAccess: true, file: files.log), .failed)
        XCTAssertEqual(ShareFiles.logRow(hasNights: true, hasAccess: false, file: files.log), .locked)
        XCTAssertEqual(ShareFiles.logRow(hasNights: false, hasAccess: true, file: nil), .empty)
    }

    /// Unter „Ich“ über „Vorhandenen Eintrag öffnen“ geändert: Die Zahl der Nächte bleibt gleich, Protokoll und Tabelle müssen trotzdem neu entstehen.
    func testChangedNightRenewsTheSharedFiles() throws {
        let context = try store()
        let first = night(date(12, 13, 23, 0, vienna), date(12, 14, 7, 0, vienna), zone: vienna)
        context.insert(first)
        let before = ShareFiles.contents([first])
        XCTAssertEqual(ShareFiles.contents([first]), before, "Ohne Änderung wird nichts neu geschrieben")
        var draft = MorningDraft(night: first)
        draft.feeling = 2
        _ = try draft.store(in: context)
        let rated = ShareFiles.contents([first])
        XCTAssertNotEqual(rated, before)
        draft.memo = "Gewitter"
        _ = try draft.store(in: context)
        XCTAssertNotEqual(ShareFiles.contents([first]), rated, "Auch die Notiz steht in der Tabelle")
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
        XCTAssertEqual(NightHomeView.open([nap, open])?.id, open.id, "Ein Schläfchen verdeckt die offene Nacht nicht")
    }

    func testPlusTitleOnlyPromisesAComparison() throws {
        for code in AppSprache.supported {
            let table = try texts(code)
            XCTAssertNotNil(table["plus.title"], code)
            XCTAssertEqual(table["plus.title"], table["trend.compare"], "\(code): keine Andeutung, der Abend sei die Ursache")
        }
    }

    // MARK: Kleine Punkte aus der Nachprüfung (Lauf 3)

    func testInterruptedNightKeepsBothPartsWhenOneIsSwitched() {
        let first = night(date(12, 6, 23, 0, vienna), date(12, 7, 2, 0, vienna), zone: vienna)
        let second = night(date(12, 7, 3, 0, vienna), date(12, 7, 6, 30, vienna), zone: vienna)
        XCTAssertEqual([first, second].napIDs, [first.id], "Ohne Wahl zählt der längere Teil")
        first.kindRaw = SleepKind.night.rawValue
        XCTAssertEqual([first, second].counted.count, 2, "Beide Teile zählen")
        let siesta = night(date(12, 7, 13, 0, vienna), date(12, 7, 16, 30, vienna), zone: vienna)
        XCTAssertTrue([first, siesta].napIDs.contains(siesta.id), "Weit weg von der Nacht bleibt es ein Schläfchen")
    }

    func testProtocolSaysWhatIsLeftOut() {
        let nights = (1...7).map { night(date(12, $0, 23, 0, vienna), date(12, $0 + 1, 7, 0, vienna), zone: vienna) }
        let nap = night(date(12, 4, 13, 0, vienna), date(12, 4, 13, 45, vienna), zone: vienna)
        XCTAssertNil(SleepProtocol.left(nights, calendar: vienna))
        XCTAssertEqual(SleepProtocol.left(nights + [nap], calendar: vienna), "1 × " + T("kind.nap"))
        let old = night(date(11, 4, 13, 0, vienna), date(11, 4, 13, 45, vienna), zone: vienna)
        XCTAssertNil(SleepProtocol.left(nights + [old], calendar: vienna), "Vor dem Zeitraum des Protokolls")
    }

    func testCalendarShowsTheNightAndNotTheEveningNap() {
        let real = night(date(12, 5, 23, 0, vienna), date(12, 6, 7, 0, vienna), zone: vienna)
        let dozed = night(date(12, 6, 20, 30, vienna), date(12, 6, 22, 45, vienna), zone: vienna)
        let days = DiaryCalendar.byDay([real, dozed], calendar: vienna)
        XCTAssertEqual(days[date(12, 6, 0, 0, vienna)]?.id, real.id)
        let alone = DiaryCalendar.byDay([dozed], calendar: vienna)
        XCTAssertEqual(alone[date(12, 6, 0, 0, vienna)]?.id, dozed.id, "Allein steht er heute da, nicht erst morgen")
    }

    func testNotesMoveFromTheEveningNapToTheNight() throws {
        let context = try store(), defaults = try suite("schlaf.notiz"), home = Calendar.current
        let dozed = Night(bedtime: date(12, 6, 20, 30, home), notes: [.sport])
        context.insert(dozed)
        NightStart.getUp(dozed, at: date(12, 6, 22, 45, home), isGuess: false, in: context, defaults: defaults)
        XCTAssertEqual(dozed.notes, [.sport], "Allein ist es noch kein Schläfchen")
        let real = Night(bedtime: date(12, 6, 23, 15, home))
        context.insert(real)
        NightStart.getUp(real, at: date(12, 7, 7, 0, home), isGuess: false, in: context, defaults: defaults)
        XCTAssertEqual(real.notes, [.sport])
        XCTAssertTrue(dozed.notes.isEmpty)
    }

    func testShortNightAlarmBecomesTheHabitOnTheSecondDay() throws {
        let defaults = try suite("schlaf.gewohnt")
        var draft = AlarmDraft()
        draft.hour = 6
        draft.minute = 30
        XCTAssertFalse(draft.becomesHabit(defaults, now: date(12, 5, 3, 10, vienna), calendar: vienna))
        XCTAssertFalse(draft.becomesHabit(defaults, now: date(12, 5, 3, 20, vienna), calendar: vienna), "Dieselbe Nacht")
        XCTAssertTrue(draft.becomesHabit(defaults, now: date(12, 6, 3, 5, vienna), calendar: vienna))
        XCTAssertFalse(draft.becomesHabit(defaults, now: date(12, 6, 4, 50, vienna).addingTimeInterval(1200), calendar: vienna), "Nach 5 Uhr")
        draft.hour = 14
        for day in [5, 6] { XCTAssertFalse(draft.becomesHabit(defaults, now: date(12, day, 13, 0, vienna), calendar: vienna), "Schläfchen am Tag") }
        XCTAssertTrue(AlarmDraft().becomesHabit(defaults, now: date(12, 5, 22, 0, vienna), calendar: vienna))
    }

    func testPlacesAreNamedInTheLanguageOfTheApp() {
        XCTAssertEqual(MorningEntryView.city(vienna.timeZone, locale: Locale(identifier: "de")), "Wien")
        XCTAssertEqual(MorningEntryView.city(newYork.timeZone, locale: Locale(identifier: "de")), "New York")
        XCTAssertFalse(MorningEntryView.city(TimeZone(secondsFromGMT: 3600)!).isEmpty)
    }

    func testCancelledNightNeverRingsAgainEvenIfDeletingFails() throws {
        struct Full: Error {}
        let normal = DiaryStore.commit
        defer {
            DiaryStore.commit = normal
            DiaryStore.shared.hasFailed = false
        }
        let context = try store()
        let night = Night(bedtime: at(0, 23, 0), alarmTime: at(1, 7, 0))
        context.insert(night)
        try context.save()
        DiaryStore.commit = { _ in throw Full() }
        NightStart.discard(night, in: context)
        XCTAssertTrue(DiaryStore.shared.hasFailed)
        XCTAssertEqual(try count(context), 1)
        XCTAssertNil(try context.fetch(FetchDescriptor<Night>()).first?.alarmTime)
        DiaryStore.commit = normal
        NightStart.discard(night, in: context)
        XCTAssertEqual(try count(context), 0)
    }

    func testMissingDayOpensTheRightEntry() {
        let day = date(12, 7, 0, 0, vienna), now = date(12, 9, 9, 0, vienna)
        let new = MorningDraft.forDay(day, among: [], now: now, calendar: vienna)
        XCTAssertNil(new.night)
        XCTAssertEqual(vienna.startOfDay(for: new.wake), day)
        let open = night(date(12, 6, 23, 0, vienna), date(12, 7, 7, 0, vienna), zone: vienna)
        open.bedtimeIsOpen = true
        XCTAssertEqual(MorningDraft.forDay(day, among: [open], now: now, calendar: vienna).night?.id, open.id, "Kein zweiter Eintrag")
    }

    func testPrivacyFileNamesFileDates() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let file = try XCTUnwrap(NSDictionary(contentsOf: url))
        let types = try XCTUnwrap(file["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        let dates = types.first { $0["NSPrivacyAccessedAPIType"] as? String == "NSPrivacyAccessedAPICategoryFileTimestamp" }
        XCTAssertEqual(dates?["NSPrivacyAccessedAPITypeReasons"] as? [String], ["C617.1"])
    }
}

/// Aufbau des Tagebuchs in der Fassung vor dem 27.12. (Stand 0e94c8a07), nur für den Test mit einer alten Datei.
enum Alt {
    @Model
    final class Night {
        var id: UUID = UUID()
        var bedtime: Date = Date.now
        var wakeTime: Date?
        var alarmTime: Date?
        var windowMinutes: Int = 0
        var notesRaw: String = ""
        var feeling: Int = 0
        var latencyRaw: Int = 0
        var wakeups: Int = 0
        var memo: String = ""
        var bedtimeIsOpen: Bool = false

        init(bedtime: Date) { self.bedtime = bedtime }
    }
}
