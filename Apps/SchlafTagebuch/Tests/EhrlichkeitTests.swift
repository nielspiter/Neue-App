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

    func testHomeLineNamesNoTimeBeforeTheAlarmIsSet() throws {
        XCTAssertEqual(AlarmEngine(plansBackups: false).state, .idle)
        for level in [SafetyLevel.system, .notification, .open, .missing] {
            XCTAssertNil(level.line.rangeOfCharacter(from: .decimalDigits), level.line)
        }
        for code in AppSprache.supported {
            let table = try texts(code)
            let button = try XCTUnwrap(table["sleep.button"])
            for key in ["evening.tip", "diary.empty.body", "facts.forgot", "bed.ask.sub"] {
                XCTAssertTrue(table[key]?.contains(button) == true, "\(code): \(key)")
            }
            // Der Plan verspricht das Klingeln ab dem Stellen, nicht erst ab „Bettzeit merken“.
            XCTAssertFalse(table["plan.promise"]?.contains(button) ?? true, code)
            for key in ["alarm.set", "night.backup.system", "night.backup.notification", "night.stays", "facts.closed.system"] {
                XCTAssertTrue(table[key]?.contains("%@") == true, "\(code): \(key) nennt die Uhrzeit")
            }
            let awake = try XCTUnwrap(table["night.awake"])
            XCTAssertTrue(table["night.free.detail"]?.contains(awake) == true, code)
            XCTAssertTrue(table["plan.promise"]?.contains("%@") == true, code)
            XCTAssertFalse(table["home.unset"]?.contains("%") ?? true, "\(code): Der Zustand nennt keine Uhrzeit")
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
            XCTAssertTrue(text.contains(try XCTUnwrap(table["paywall.headline"])), code)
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
        XCTAssertNil(draft.wakeups)
        draft.wakeups = 0
        XCTAssertNotEqual(WakeupsSheet.text(0), T("morning.wakeups.open"))
        XCTAssertEqual(draft.wakeups, 0)
        XCTAssertEqual(WakeupsSheet.text(3), T("wakeups.n", 3))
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

    // MARK: Abend-Notizen, Vorschau und Kalender

    func testEveningNotesWaitForGoodNightAndExpire() throws {
        let name = "test.abend"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let now = date(13, 20, 0)
        defaults.set(EveningDraft.encode([.sport, .coffee], now: now), forKey: AlarmSettings.eveningKey)
        XCTAssertEqual(EveningDraft.take(defaults, now: date(13, 23, 0)), [.coffee, .sport])
        XCTAssertEqual(EveningDraft.take(defaults, now: date(13, 23, 0)), [], "Nur für eine Nacht")
        let old = EveningDraft.encode([.stress], now: now)
        XCTAssertEqual(EveningDraft.notes(from: old, now: date(14, 20, 0)), [], "Gestern zählt heute nicht mehr")
        XCTAssertEqual(EveningDraft.notes(from: "kaputt", now: now), [])
        XCTAssertEqual(EveningDraft.encode([]), "")
        XCTAssertTrue(AlarmSettings.all.contains(AlarmSettings.eveningKey), "Muss beim Löschen mit weg")
    }

    /// Der lesbare Vergleich vor Tintono Plus kommt aus den eigenen Nächten und ist nie eine eigene Notiz (etwa ein Medikament).
    func testPreviewedComparisonIsReal() throws {
        let nights = [(2, true), (2, true), (4, false), (5, false)].map { feeling, stress in
            NightFacts(bedtime: date(10, 23, 0), wakeTime: date(11, 7, 0), feeling: feeling, notes: stress ? [.stress] : [])
        }
        let items = SleepMath.comparisons(nights)
        let shown = try XCTUnwrap(TrendView.previewed(items))
        XCTAssertEqual(shown.note, .stress)
        XCTAssertEqual(shown.withNote, 2, accuracy: 0.001)
        XCTAssertEqual(shown.withoutNote, 4.5, accuracy: 0.001)
        XCTAssertNil(TrendView.previewed([]))
        for code in AppSprache.supported {
            let table = try texts(code)
            XCTAssertTrue(table["trend.compare.first"]?.contains("Tintono Plus") == true, code)
        }
    }

    func testPlusPreviewUsesOwnNightsOrSaysExample() {
        let now = date(20, 12, 0)
        func night(_ day: Int) -> NightFacts {
            NightFacts(bedtime: date(day, 1, 0), wakeTime: date(day, 7, 0), feeling: 3)
        }
        let own = PlusPreview.make((1...20).map(night), days: 30, now: now, calendar: calendar())
        XCTAssertFalse(own.isExample)
        XCTAssertEqual(own.facts.count, 20)
        let few = PlusPreview.make((15...20).map(night), days: 30, now: now, calendar: calendar())
        XCTAssertTrue(few.isExample, "Ohne ältere Nächte ein Beispiel, das so heißt")
        XCTAssertEqual(few.facts.count, DemoNights.month.compactMap { $0 }.count, "Tage ohne Eintrag bleiben leer")
        XCTAssertNotNil(few.comparison)
        // Beispielmonat: 30 Tage, und der Vergleich in der Vorschau zeigt wirklich einen Unterschied.
        let example = PlusPreview.example(days: 30, step: 1, now: now, calendar: calendar())
        XCTAssertGreaterThanOrEqual(example.count, 28)
        let sport = SleepMath.compare(example, note: .sport)
        XCTAssertGreaterThan(sport?.withNote ?? 0, (sport?.withoutNote ?? 5) + TrendStatement.minimumDifference)
        // Das Ergebnis auf der Bezahlseite ist gerechnet wie im Verlauf und in zwei verschiedenen Wörtern lesbar.
        let shown = PlusPreview.paywallExample(now: now, calendar: calendar())
        XCTAssertEqual(shown?.withNote, sport?.withNote)
        XCTAssertEqual(shown?.withoutNote, sport?.withoutNote)
        let words = Feeling.contrast(shown?.withNote ?? 0, shown?.withoutNote ?? 0)
        XCTAssertEqual(words.0, Feeling.title(4))
        XCTAssertEqual(words.1, Feeling.title(3))
    }

    func testCalendarShowsEveryDayAndTheRightNight() {
        var monday = calendar()
        monday.firstWeekday = 2
        let night = Night(bedtime: date(13, 23, 0))
        night.wakeTime = date(14, 7, 0)
        let running = Night(bedtime: date(15, 23, 0))
        let entries = DiaryCalendar.byDay([night, running], calendar: monday)
        XCTAssertEqual(entries.count, 1)
        XCTAssertEqual(entries[date(14, 0, 0)]?.id, night.id, "Eine Nacht steht am Tag des Aufstehens")
        // Dezember 2026 beginnt an einem Dienstag und hat 31 Tage.
        let days = DiaryCalendar.wholeMonth(date(20, 0, 0), calendar: monday)
        XCTAssertEqual(days.count, 32)
        XCTAssertNil(days[0])
        XCTAssertEqual(days[1], date(1, 0, 0))
        XCTAssertEqual(days.last, date(31, 0, 0))
        // Samstag, 26.: Vorwoche ab Montag, 14., bis Sonntag, 27.
        let weeks = DiaryCalendar.twoWeeks(today: date(26, 0, 0), calendar: monday)
        XCTAssertEqual(weeks.count, 14)
        XCTAssertEqual(weeks.first, date(14, 0, 0))
        XCTAssertEqual(weeks.last, date(27, 0, 0))
        XCTAssertEqual(DiaryCalendar.weekdays(monday).first?.element, monday.shortStandaloneWeekdaySymbols[1])
    }

    // MARK: Satz im Verlauf

    func testTrendStatementSaysOnlyWhatTheEntriesShow() {
        func night(_ day: Int, _ hour: Int, _ minute: Int, _ feeling: Int) -> NightFacts {
            let bed = date(day, hour, minute)
            return NightFacts(bedtime: bed, wakeTime: bed.addingTimeInterval(8 * 3600), feeling: feeling)
        }
        let early = [night(1, 23, 0, 4), night(2, 23, 30, 5)]
        let late = [night(4, 0, 30, 2), night(5, 1, 0, 3)]
        XCTAssertEqual(TrendStatement.make(early + late, calendar: calendar()), .earlyBetter(4))
        let turned = [night(1, 23, 0, 2), night(2, 23, 30, 2), night(4, 0, 30, 4), night(5, 1, 0, 4)]
        XCTAssertEqual(TrendStatement.make(turned, calendar: calendar()), .lateBetter(4))
        // Nur eine späte Nacht: kein Vergleich, dafür die übliche Zeit.
        let few = [night(1, 23, 0, 5), night(2, 23, 30, 5), night(4, 0, 0, 1)]
        XCTAssertEqual(TrendStatement.make(few, calendar: calendar()), .typical(23 * 60 + 30))
        XCTAssertNil(TrendStatement.make(few, calendar: calendar()).compared)
        XCTAssertNil(TrendStatement.halves(few, calendar: calendar()), "Ohne Vergleich auch keine zwei Gruppen")
        XCTAssertEqual(TrendStatement.halves(early + late, calendar: calendar())?.early, 4.5)
        XCTAssertEqual(TrendStatement.halves(early + late, calendar: calendar())?.late, 2.5)
        XCTAssertEqual(TrendStatement.make(early, calendar: calendar()), .tooFew)
        XCTAssertEqual(TrendStatement.make([], calendar: calendar()), .tooFew)
    }

    func testTwoAveragesNeverLookTheSame() {
        XCTAssertEqual(Feeling.contrast(4.5, 2).0, Feeling.title(5))
        XCTAssertEqual(Feeling.contrast(4.5, 2).1, Feeling.title(2))
        let close = Feeling.contrast(3.4, 2.8)
        XCTAssertEqual(close.0, 3.4.oneDecimal + "/5", "Gleiches Wort: dann die Zahl")
        XCTAssertNotEqual(close.0, close.1)
    }

    // MARK: Eintrag ohne Vorauswahl

    func testFreshEntryHasNothingChosen() {
        let night = Night(bedtime: date(13, 23, 0))
        night.wakeTime = date(14, 7, 0)
        for draft in [MorningDraft(night: night, isFresh: true), MorningDraft.missed(on: date(14, 0, 0), now: date(14, 12, 0), calendar: calendar())] {
            XCTAssertEqual(draft.feeling, 0)
            XCTAssertEqual(draft.latency, .unknown)
            XCTAssertNil(draft.wakeups)
            XCTAssertTrue(draft.notes.isEmpty)
            XCTAssertEqual(draft.wake, date(14, 7, 0))
        }
    }

    // MARK: Bezahlseite

    func testMonthlyShareIsRoundedLikeMoney() throws {
        XCTAssertEqual(PlusOffer.monthly(try XCTUnwrap(Decimal(string: "35.99"))), 3)
        XCTAssertEqual(PlusOffer.monthly(try XCTUnwrap(Decimal(string: "29.99"))), try XCTUnwrap(Decimal(string: "2.5")))
        let samples = PlusOffer.samples(AppRecipe.config.subscriptions)
        XCTAssertEqual(samples.map(\.isYearly), [true, false])
        XCTAssertTrue(samples.allSatisfy { $0.product == nil }, "Beispielpreise sind nicht kaufbar")
    }

    func testPlusScreenFindsEveryCoreText() {
        let texts = AppRecipe.config.texts
        for key in ["common.close", "common.retry", "paywall.unavailable", "paywall.devUnlock", "plan.yearly", "plan.monthly", "plan.per",
                    "plan.trialNote", "period.year", "period.month", "paywall.cta.trial", "paywall.cta.start", "paywall.cta.then",
                    "paywall.cta.price", "paywall.fine.sample", "paywall.fine.trialDate", "paywall.fine.plain", "paywall.trialNote",
                    "paywall.trialNote.ask", "paywall.restore", "paywall.terms", "paywall.privacy", "paywall.pending.title",
                    "paywall.pending.message", "paywall.error.title", "paywall.restore.none.title", "paywall.restore.none.message"] {
            XCTAssertNotNil(texts[key], key)
        }
        XCTAssertFalse(SleepProtocol.pdf(PlusPreview.example(days: 14, step: 1)).isEmpty)
    }

    // MARK: Aussehen

    func testPaywallSharesTheAppsPageColor() {
        XCTAssertEqual(AppRecipe.theme.page, Palette.ground)
        XCTAssertEqual(AppRecipe.theme.accentInk, Palette.ink)
    }
}
