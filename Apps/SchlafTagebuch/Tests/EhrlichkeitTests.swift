import XCTest
import SwiftData
import SwiftUI
@testable import SchlafTagebuch

/// Die App behauptet nur, was gestellt, eingetragen oder möglich ist (Nachprüfung S1 bis S11).
@MainActor
final class EhrlichkeitTests: XCTestCase {
    private func calendar(_ zone: String = "Europe/Berlin") -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: zone)!
        return calendar
    }

    private func date(_ day: Int, _ hour: Int, _ minute: Int) -> Date {
        calendar().date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    private func texts(_ code: String) throws -> [String: String] {
        let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: code), code)
        return try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String], code)
    }

    override func setUp() async throws { NightState.clear() }
    override func tearDown() async throws { NightState.clear() }

    // MARK: S1 Startseite

    func testHomeLineNamesNoTimeBeforeGoodNight() throws {
        XCTAssertEqual(AlarmEngine(plansBackups: false).state, .idle)
        for level in [SafetyLevel.system, .notification, .open, .missing] {
            XCTAssertNil(level.line.rangeOfCharacter(from: .decimalDigits), level.line)
        }
        for code in AppSprache.supported {
            let table = try texts(code)
            let button = try XCTUnwrap(table["sleep.button"])
            for key in ["home.rule", "evening.rule", "facts.start.title"] {
                XCTAssertTrue(table[key]?.contains(button) == true, "\(code): \(key)")
            }
            for key in ["safety.allowed.system", "safety.allowed.notification", "safety.open", "safety.none"] {
                XCTAssertFalse(table[key]?.contains("%") ?? true, "\(code): \(key)")
            }
        }
    }

    // MARK: S2 Erinnerung vor Testende

    func testTrialReminderNamesTheWayToCancel() throws {
        for code in AppSprache.supported {
            let table = try texts(code)
            let text = try XCTUnwrap(table["core.trial.notification"])
            XCTAssertTrue(text.contains(try XCTUnwrap(table["tab.me"])), code)
            XCTAssertTrue(text.contains(try XCTUnwrap(table["profile.sub.manage"])), code)
            XCTAssertTrue(table["core.paywall.calm.cancel"]?.contains("24") == true, code)
        }
    }

    // MARK: S4 Keine Angabe bleibt keine Angabe

    func testNightWithoutDetailsShowsDashesInsteadOfSleep() throws {
        let night = Night(bedtime: date(13, 23, 0))
        night.wakeTime = date(14, 7, 0)
        night.feeling = 4
        XCTAssertNil(night.duration)
        XCTAssertNil(night.wakeupCount)
        XCTAssertNil(SleepMath.averageDuration([night.facts]))
        XCTAssertEqual(SleepMath.averageInBed([night.facts]), 8 * 3600)
        let row = try XCTUnwrap(SleepProtocol.rows([night.facts]).first)
        XCTAssertEqual(row[3], SleepMath.durationText(8 * 3600))
        XCTAssertEqual(Array(row[4...6]), ["–", "–", "–"])
        let line = NightTable.csv([night]).components(separatedBy: "\r\n")[1]
        XCTAssertEqual(line.components(separatedBy: ";")[5], "\"\"")
    }

    func testAverageSleepUsesOnlyNightsWithEntry() {
        let known = NightFacts(bedtime: date(13, 23, 0), wakeTime: date(14, 7, 0), feeling: 4, latencyMinutes: 45)
        let open = NightFacts(bedtime: date(12, 21, 0), wakeTime: date(13, 7, 0), feeling: 4)
        XCTAssertEqual(SleepMath.averageDuration([known, open]), 8 * 3600 - 45 * 60)
        XCTAssertEqual(SleepMath.nightsWithDuration([known, open]), 1)
    }

    func testWakeupsKeepZeroApartFromNoEntry() {
        let night = Night(bedtime: date(13, 23, 0))
        for value in [0, 1, 7] {
            night.wakeupCount = value
            XCTAssertEqual(night.wakeupCount, value)
            XCTAssertEqual(night.facts.wakeups, value)
        }
        night.wakeupCount = nil
        XCTAssertNil(night.wakeupCount)

        var draft = MorningDraft(night: night)
        XCTAssertEqual(draft.wakeupsStep, -1)
        draft.wakeupsStep = 0
        XCTAssertEqual(draft.wakeups, 0)
        draft.wakeupsStep = -1
        XCTAssertNil(draft.wakeups)
    }

    // MARK: S5 Mittlere Uhrzeit

    func testMeanBedtimeHasNoBreakAtAnyHour() {
        func regularity(_ dates: [Date]) -> (clock: String, spread: Int)? {
            SleepMath.bedtimeRegularity(dates.map { NightFacts(bedtime: $0, wakeTime: nil, feeling: 3) }, calendar: calendar())
                .map { (SleepMath.clockText(eveningMinutes: $0.eveningMinutes), $0.spread) }
        }
        let shift = regularity([date(13, 17, 50), date(14, 18, 10)])
        XCTAssertEqual(shift?.clock, "18:00")
        XCTAssertEqual(shift?.spread, 10)
        let midnight = regularity([date(13, 23, 50), date(15, 0, 10)])
        XCTAssertEqual(midnight?.clock, "00:00")
        XCTAssertEqual(midnight?.spread, 10)
        XCTAssertEqual(regularity([date(13, 9, 0)])?.clock, "09:00")
        XCTAssertNil(regularity([]))
    }

    // MARK: S6 Erinnerung passt sich an

    func testNewWakeTimeOffersNewReminderOnce() {
        // 7:00 und 7½ Stunden: ins Bett 23:15, Erinnerung 23:00.
        XCTAssertNil(SleepPlan.reminderOffer(alarm: 420, need: 450, reminder: 23 * 60, basis: 23 * 60))
        XCTAssertEqual(SleepPlan.reminderOffer(alarm: 360, need: 450, reminder: 23 * 60, basis: 23 * 60), 22 * 60)
        XCTAssertEqual(SleepPlan.reminderOffer(alarm: 420, need: 480, reminder: 23 * 60, basis: 23 * 60), 22 * 60 + 30)
        XCTAssertNil(SleepPlan.reminderOffer(alarm: 360, need: 450, reminder: 23 * 60, basis: 22 * 60), "Abgelehnt heißt abgelehnt")
    }

    func testPlanRemembersTheReminderBasis() throws {
        let name = "test.basis"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        SleepPlan.apply(hour: 7, minute: 0, window: 20, need: 450, defaults: defaults)
        XCTAssertEqual(defaults.integer(forKey: AlarmSettings.reminderBasisKey), 23 * 60)
        XCTAssertTrue(AlarmSettings.all.contains(AlarmSettings.reminderBasisKey), "Muss beim Löschen mit weg")
    }

    // MARK: S7 Löschen lässt keine Dateien zurück

    func testNoNightsMeansNoShareFolder() throws {
        let container = try ModelContainer(for: Night.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = ModelContext(container)
        let night = Night(bedtime: date(13, 23, 0))
        night.wakeTime = date(14, 7, 0)
        context.insert(night)
        let files = ShareFiles.prepare([night])
        XCTAssertNotNil(files.log)
        XCTAssertNotNil(files.table)
        XCTAssertTrue(FileManager.default.fileExists(atPath: ShareFiles.folder.path))

        let empty = ShareFiles.prepare([])
        XCTAssertNil(empty.log)
        XCTAssertNil(empty.table)
        XCTAssertFalse(FileManager.default.fileExists(atPath: ShareFiles.folder.path))
    }

    // MARK: S8, S9 Wecker

    func testPreviewSoundStopsWhenTheNightStarts() {
        let engine = AlarmEngine(plansBackups: false)
        engine.preview(.bells)
        XCTAssertTrue(engine.isSounding)
        engine.start(alarm: Date.now.addingTimeInterval(3600), windowMinutes: 20)
        XCTAssertFalse(engine.isSounding)
        engine.stop()
    }

    func testSnoozeRespectsNoGentleStart() {
        XCTAssertEqual(AlarmPlan.snoozeWindow(minutes: 5, window: 0), 0)
        XCTAssertEqual(AlarmPlan.snoozeWindow(minutes: 5, window: 20), 2)
        let engine = AlarmEngine(plansBackups: false)
        let alarm = Date.now.addingTimeInterval(3600)
        engine.start(alarm: alarm, windowMinutes: 0)
        engine.tick(now: alarm.addingTimeInterval(1))
        let now = alarm.addingTimeInterval(10)
        engine.snooze(minutes: 5, now: now)
        engine.tick(now: now.addingTimeInterval(200))
        XCTAssertFalse(engine.isSounding, "Genau zur Weckzeit heißt: nicht nach drei Minuten")
        engine.tick(now: now.addingTimeInterval(301))
        XCTAssertTrue(engine.isSounding)
        engine.stop()
    }

    // MARK: S10 Zeitumstellung

    func testAlarmAfterSpringForwardKeepsItsTime() {
        let vienna = calendar("Europe/Vienna")
        func at(_ day: Int, _ hour: Int, _ minute: Int) -> Date {
            vienna.date(from: DateComponents(year: 2027, month: 3, day: day, hour: hour, minute: minute))!
        }
        XCTAssertEqual(AlarmPlan.nextAlarm(hour: 2, minute: 30, after: at(28, 20, 0), calendar: vienna), at(29, 2, 30))
        XCTAssertEqual(AlarmPlan.nextAlarm(hour: 7, minute: 0, after: at(27, 22, 0), calendar: vienna), at(28, 7, 0))
        XCTAssertEqual(AlarmPlan.nextAlarm(hour: 6, minute: 0, after: at(31, 22, 0), calendar: vienna),
                       vienna.date(from: DateComponents(year: 2027, month: 4, day: 1, hour: 6)))
    }

    // MARK: S11 Vergleich ohne Ursache

    func testComparisonCountsNightsOnBothSides() throws {
        let nights = [(2, true), (3, true), (4, false), (4, false), (5, false)].map { feeling, coffee in
            NightFacts(bedtime: date(10, 23, 0), wakeTime: date(11, 7, 0), feeling: feeling, notes: coffee ? [.coffee] : [])
        }
        let result = try XCTUnwrap(SleepMath.compare(nights, note: .coffee))
        XCTAssertEqual(result.nightsWith, 2)
        XCTAssertEqual(result.nightsWithout, 3)
        for code in AppSprache.supported {
            let table = try texts(code)
            XCTAssertEqual(table["paywall.b.compare"], table["trend.compare"], code)
        }
    }

    // MARK: Aussehen

    func testPaywallSharesTheAppsPageColor() {
        XCTAssertEqual(AppRecipe.theme.page, Palette.ground)
        XCTAssertEqual(AppRecipe.theme.accentInk, Palette.link)
    }
}
