import XCTest
import SwiftUI
import SwiftData
@testable import SchlafTagebuch

/// Sicherung ohne iOS: merkt sich, was gestellt ist, und kann eine Planung aufhalten.
@MainActor
final class FakeBackup {
    /// Gestellte Weckzeit; `nil` = nichts gestellt.
    var current: Date?
    var planned: [Date] = []
    var isHeld = false
    /// iOS nimmt nichts an (Erlaubnis fehlt).
    var isRefused = false

    var backup: AlarmBackup {
        AlarmBackup(
            schedule: { alarm, _ in
                self.planned.append(alarm)
                while self.isHeld { await Task.yield() }
                guard !self.isRefused else { return AlarmEngine.Safety() }
                self.current = alarm
                return AlarmEngine.Safety(system: alarm.addingTimeInterval(60))
            },
            cancel: { self.current = nil }
        )
    }
}

/// Zuverlässigkeit des Weckers: Stellen, Ändern, Schlummern, Ersatzwecker. Dazu die Rechnungen hinter Rad, Griff und Sonnen.
@MainActor
final class WeckerTests: XCTestCase {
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

    private func suite(_ name: String) throws -> UserDefaults {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    override func setUp() async throws { NightState.clear() }
    override func tearDown() async throws { NightState.clear() }

    // MARK: Schlummern

    func testSnoozeNeverEndsBeforeTheAlarm() {
        let alarm = date(14, 7, 0)
        XCTAssertEqual(AlarmPlan.snoozeEnd(now: date(14, 6, 42), minutes: 9, alarm: alarm), alarm, "6:42 im leisen Vorlauf: nicht schon um 6:51 voll laut")
        XCTAssertEqual(AlarmPlan.snoozeEnd(now: date(14, 6, 55), minutes: 9, alarm: alarm), date(14, 7, 4))
        XCTAssertEqual(AlarmPlan.snoozeEnd(now: date(14, 7, 1), minutes: 9, alarm: alarm), date(14, 7, 10))
        XCTAssertEqual(AlarmPlan.snoozeEnd(now: date(14, 7, 1), minutes: 9, alarm: nil), date(14, 7, 10))
    }

    func testSnoozeInTheQuietPartStaysSilentUntilShortlyBeforeTheAlarm() {
        let engine = AlarmEngine(plansBackups: false)
        let alarm = Date.now.addingTimeInterval(3600)
        engine.start(alarm: alarm, windowMinutes: 20)
        engine.tick(now: alarm.addingTimeInterval(-18 * 60))
        XCTAssertTrue(engine.isSounding)
        engine.snooze(minutes: 9, now: alarm.addingTimeInterval(-18 * 60))
        XCTAssertFalse(engine.isSounding)
        XCTAssertEqual(engine.currentAlarm, alarm, "Die gestellte Weckzeit bleibt")
        engine.tick(now: alarm.addingTimeInterval(-8 * 60))
        XCTAssertFalse(engine.isSounding, "Neun Minuten später ist es noch nicht so weit")
        engine.tick(now: alarm.addingTimeInterval(-60))
        XCTAssertTrue(engine.isSounding, "Zwei Minuten davor beginnt es wieder leise")
        XCTAssertEqual(engine.state, .sleeping(alarm: alarm, window: 2))
        engine.tick(now: alarm.addingTimeInterval(1))
        XCTAssertEqual(engine.state, .ringing(alarm: alarm))
        engine.stop()
    }

    func testSnoozeOnTheLockScreenFollowsTheSameRule() {
        UserDefaults.standard.removeObject(forKey: AlarmSettings.snoozeKey)
        let engine = AlarmEngine(plansBackups: false)
        let alarm = Date.now.addingTimeInterval(3600)
        engine.start(alarm: alarm, windowMinutes: 20)
        engine.systemSnooze(now: alarm.addingTimeInterval(-18 * 60))
        XCTAssertEqual(engine.currentAlarm, alarm)
        let late = alarm.addingTimeInterval(65)
        engine.systemSnooze(now: late)
        XCTAssertEqual(engine.currentAlarm, late.addingTimeInterval(9 * 60))
        engine.stop()
    }

    // MARK: Ersatzwecker

    func testBackupMovesWithSnoozeAndIsGoneAfterGettingUp() async {
        let fake = FakeBackup()
        let engine = AlarmEngine(backup: fake.backup)
        let alarm = Date.now.addingTimeInterval(3600)
        engine.start(alarm: alarm, windowMinutes: 0)
        await engine.planningDone()
        XCTAssertEqual(fake.current, alarm)
        XCTAssertEqual(engine.safety.system, alarm.addingTimeInterval(60))
        XCTAssertTrue(engine.safety.checked)

        let now = alarm.addingTimeInterval(30)
        engine.snooze(minutes: 9, now: now)
        XCTAssertNil(fake.current, "Der alte Ersatzwecker darf nicht ins Schlummern hineinklingeln")
        XCTAssertFalse(engine.safety.checked, "Bis iOS antwortet, wird nichts behauptet")
        await engine.planningDone()
        let next = now.addingTimeInterval(540)
        XCTAssertEqual(fake.current, next)
        XCTAssertEqual(engine.safety.system, next.addingTimeInterval(60), "Angezeigt wird die neue Zeit")

        engine.stop()
        XCTAssertNil(fake.current, "Nach „Ton aus“ klingelt nichts mehr")
        XCTAssertTrue(engine.safety.isEmpty)
    }

    func testOvertakenPlanningLeavesNoAlarmBehind() async {
        let fake = FakeBackup()
        fake.isHeld = true
        let engine = AlarmEngine(backup: fake.backup)
        let first = Date.now.addingTimeInterval(3600), second = first.addingTimeInterval(1800)
        engine.start(alarm: first, windowMinutes: 0)
        while fake.planned.isEmpty { await Task.yield() }
        // iOS hat noch nicht geantwortet, da wird die Zeit geändert.
        engine.change(alarm: second, windowMinutes: 0)
        fake.isHeld = false
        await engine.planningDone()
        XCTAssertEqual(fake.planned, [first, second])
        XCTAssertEqual(fake.current, second)
        XCTAssertEqual(engine.safety.system, second.addingTimeInterval(60))
        engine.stop()
    }

    func testStoppingDuringThePlanningLeavesNoAlarmBehind() async {
        let fake = FakeBackup()
        fake.isHeld = true
        let engine = AlarmEngine(backup: fake.backup)
        engine.start(alarm: Date.now.addingTimeInterval(3600), windowMinutes: 0)
        while fake.planned.isEmpty { await Task.yield() }
        engine.stop()
        fake.isHeld = false
        await engine.planningDone()
        XCTAssertNil(fake.current)
        XCTAssertTrue(engine.safety.isEmpty)
    }

    // MARK: Stellen und ändern

    func testOnlyTheMainButtonSetsTheAlarm() throws {
        let defaults = try suite("test.stellen")
        let context = try store()
        let engine = AlarmEngine(plansBackups: false)
        var draft = AlarmDraft(defaults)
        XCTAssertEqual(draft, AlarmDraft(), "Ohne Einstellungen gelten die Vorgaben")
        draft.hour = 6
        draft.minute = 15
        draft.window = 0
        draft.snooze = 7
        draft.vibrate = false
        // Gespeichert ist noch nicht gestellt.
        draft.save(defaults)
        XCTAssertEqual(AlarmDraft(defaults), draft)
        XCTAssertFalse(engine.isRunning, "Gespeichert ist nicht gestellt")
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Night>()), 0)

        // „Wecker auf 6:15 stellen“.
        XCTAssertNil(NightStart.begin(in: context, engine: engine, defaults: defaults), "Ohne gestellten Wecker kein „Bettzeit merken“")
        let now = Date.now
        XCTAssertTrue(NightStart.set(engine: engine, defaults: defaults, now: now))
        XCTAssertTrue(engine.isSet)
        let alarm = try XCTUnwrap(engine.currentAlarm)
        XCTAssertGreaterThan(alarm, now)
        let parts = Calendar.current.dateComponents([.hour, .minute], from: alarm)
        XCTAssertEqual(parts.hour, 6)
        XCTAssertEqual(parts.minute, 15)
        XCTAssertFalse(NightStart.set(engine: engine, defaults: defaults, now: now), "Doppelter Tipp")
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Night>()), 0, "Die Nacht beginnt erst mit „Bettzeit merken“")
        engine.stop()
    }

    func testChangingTheAlarmKeepsTheNight() throws {
        let defaults = try suite("test.aendern")
        let context = try store()
        let engine = AlarmEngine(plansBackups: false)
        let now = Date.now
        NightStart.set(engine: engine, defaults: defaults, now: now.addingTimeInterval(-60))
        let night = try XCTUnwrap(NightStart.begin(in: context, engine: engine, defaults: defaults, now: now))
        let began = night.bedtime
        var draft = AlarmDraft(defaults, running: try XCTUnwrap(night.alarmTime))
        XCTAssertEqual(draft.hour, 7)
        draft.hour = 8
        draft.minute = 20
        NightStart.change(night, to: draft, in: context, engine: engine)
        XCTAssertEqual(night.bedtime, began)
        XCTAssertEqual(engine.startedAt, began)
        XCTAssertEqual(engine.currentAlarm, night.alarmTime)
        XCTAssertEqual(NightState.load()?.alarm, night.alarmTime, "Gilt auch nach einem Neustart")
        XCTAssertEqual(Calendar.current.component(.hour, from: try XCTUnwrap(engine.currentAlarm)), 8)
        engine.stop()
    }

    func testChangeIsOfferedOnlyBeforeTheAlarm() {
        let alarm = date(14, 7, 0)
        XCTAssertTrue(NightScreen.canChange(alarmTime: alarm, now: date(14, 3, 0)))
        XCTAssertFalse(NightScreen.canChange(alarmTime: alarm, now: alarm), "Sonst hieße eine frühere Zeit morgen")
        XCTAssertFalse(NightScreen.canChange(alarmTime: nil, now: date(14, 3, 0)))
    }

    // MARK: Abends dunkel

    func testEveningIsDarkFromEightToSixUnlessSwitchedOff() {
        XCTAssertFalse(EveningLook.isEvening(date(14, 19, 59), calendar: calendar))
        XCTAssertTrue(EveningLook.isEvening(date(14, 20, 0), calendar: calendar))
        XCTAssertTrue(EveningLook.isEvening(date(14, 5, 59), calendar: calendar))
        XCTAssertFalse(EveningLook.isEvening(date(14, 6, 0), calendar: calendar))
        XCTAssertTrue(EveningLook.isDark(isOn: true, now: date(14, 23, 0), calendar: calendar))
        XCTAssertFalse(EveningLook.isDark(isOn: false, now: date(14, 23, 0), calendar: calendar))
        XCTAssertTrue(AlarmSettings.all.contains(AlarmSettings.autoDarkKey), "Muss beim Löschen mit weg")
    }

    // MARK: Rad und Griff

    func testWheelRunsInCirclesAndTakesTheShortWay() {
        let minutes = WheelScale(count: 60, start: 30)
        XCTAssertEqual(minutes.value(at: minutes.middle), 30)
        XCTAssertEqual(minutes.value(at: minutes.middle + 30), 0, "Nach 59 kommt 00")
        XCTAssertEqual(minutes.value(at: minutes.middle - 31), 59)
        XCTAssertTrue((0..<60).contains(minutes.value(at: 0)))
        XCTAssertEqual(minutes.row(for: 32, from: minutes.middle), minutes.middle + 2)
        XCTAssertEqual(minutes.row(for: 28, from: minutes.middle), minutes.middle - 2)
        XCTAssertEqual(TimeWheel.hourText(0, twelve: true), "12")
        XCTAssertEqual(TimeWheel.hourText(12, twelve: true), "12")
        XCTAssertEqual(TimeWheel.hourText(13, twelve: true), "1")
        XCTAssertEqual(TimeWheel.hourText(7, twelve: false), "7")
    }

    func testHandleAndRingsShowTheChosenMinutes() {
        XCTAssertEqual(WindowScale.window(atShare: 0), 40)
        XCTAssertEqual(WindowScale.window(atShare: 0.5), 20)
        XCTAssertEqual(WindowScale.window(atShare: 1), 0)
        XCTAssertEqual(WindowScale.window(atShare: -3), 40)
        for width in [335, 353, 400] {
            let geometry = LouderGeometry(width: CGFloat(width))
            for window in stride(from: 0, through: AlarmSettings.maxWindow, by: WindowScale.step) {
                let x = geometry.handleX(window: window)
                XCTAssertEqual(geometry.window(atX: x), window, "Griff und Minuten passen zusammen: \(window)")
                XCTAssertGreaterThanOrEqual(x, LouderGeometry.knob / 2)
                XCTAssertLessThan(x, geometry.sunX - LouderGeometry.sun)
                let arcs = geometry.arcs(window: window)
                XCTAssertEqual(arcs.isEmpty, window == 0)
                XCTAssertLessThanOrEqual(arcs.count, 5)
                XCTAssertLessThan(arcs.map(\.radius).max() ?? 0, geometry.sunX - x, "Kein Ring läuft in den Griff: \(window)")
            }
        }
    }

    // MARK: Sonnen

    func testOnlyTheRingsGrowWithTheSound() {
        XCTAssertEqual(SunScene.rings(share: 0), 1, "Der erste leise Ton ist schon zu sehen")
        XCTAssertEqual(SunScene.rings(share: 0.75), 4)
        XCTAssertEqual(SunScene.rings(share: 1), 5)
        let shares = stride(from: 0.0, through: 1, by: 0.05).map { SunScene.rings(share: $0) }
        XCTAssertEqual(shares, shares.sorted(), "Lauter heißt nie weniger Ringe")
        XCTAssertEqual(Set(shares), Set(1...5))
    }

    func testTheSameWordHasTheSameSun() {
        let first = Feeling.heights(4.3, 3.1), second = Feeling.heights(3.7, 2.2)
        XCTAssertEqual(first.0, second.0, "Zweimal „Gut“, zweimal gleich hoch")
        XCTAssertEqual(first.1, 3)
        XCTAssertEqual(second.1, 2)
        let close = Feeling.heights(3.4, 2.8)
        XCTAssertEqual([close.0, close.1], [3.4, 2.8], "Mit Zahlen statt Wörtern bleibt der Unterschied sichtbar")
    }

    func testTrendGroupsPutTheBetterEveningsFirst() {
        func night(_ day: Int, _ hour: Int, _ minute: Int, _ feeling: Int) -> NightFacts {
            let bed = date(day, hour, minute)
            return NightFacts(bedtime: bed, wakeTime: bed.addingTimeInterval(8 * 3600), feeling: feeling)
        }
        let nights = [night(1, 23, 0, 2), night(2, 23, 30, 2), night(4, 0, 30, 4), night(5, 1, 0, 5)]
        let groups = SunGroup.make(nights, calendar: calendar)
        XCTAssertEqual(groups.map(\.title), [T("trend.group.late"), T("trend.group.early")])
        XCTAssertEqual(groups.first?.items.map(\.feeling), [4, 5])
        XCTAssertEqual(groups.flatMap(\.items).count, nights.count, "Keine Nacht fehlt")
        let one = SunGroup.make([nights[0], nights[1]], paleBefore: date(2, 12, 0), calendar: calendar)
        XCTAssertEqual(one.count, 1)
        XCTAssertNil(one.first?.title, "Ohne Vergleich keine Aufteilung")
        XCTAssertEqual(one.first?.items.map(\.isPale), [true, false])
        XCTAssertEqual(SunRows.rows(groups.flatMap(\.items), columns: 3).map(\.count), [3, 1])
    }

    func testNightIsNamedByEveningAndMorning() {
        let before = NightFacts(bedtime: date(13, 23, 0), wakeTime: date(14, 7, 0), feeling: 3)
        let after = NightFacts(bedtime: date(14, 0, 30), wakeTime: date(14, 7, 0), feeling: 3)
        let label = BedSpan.nightDays(before, calendar: calendar)
        XCTAssertEqual(label, BedSpan.nightDays(after, calendar: calendar), "Nach Mitternacht ist es dieselbe Nacht")
        XCTAssertEqual(label.split(separator: "/").count, 2)
        XCTAssertFalse(label.contains("."))
    }

    /// Die große Zahl in der Mitte des Rads ist die eingestellte: beim Öffnen, nach dem Drehen und nach einer Änderung von außen.
    /// Gemessen an der echten Rollposition, nicht an der Rechnung.
    func testWheelRestsOnTheChosenTime() async throws {
        for (hour, minute) in [(7, 0), (6, 40), (0, 59)] {
            let time = WheelTime(hour: hour, minute: minute)
            let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
            window.rootViewController = UIHostingController(rootView: WheelHost(time: time))
            window.makeKeyAndVisible()
            defer { window.isHidden = true }
            try await settle(window)
            let wheels = Self.wheels(in: window)
            guard wheels.count == 2 else { return XCTFail("\(wheels.count) Räder") }
            // Bei 12-Stunden-Uhr (Region USA) ist das Rad kleiner, damit AM und PM daneben passen.
            let pitch = ((TimeWheel.usesTwelveHours(AppSprache.locale) ? 88.0 : 112.0) * 0.74).rounded()
            func shown(_ index: Int, count: Int, start: Int) -> Double {
                let wheel = wheels[index]
                let row = (wheel.contentOffset.y + wheel.bounds.height / 2) / pitch - 0.5
                let turned = (row - Double(count * WheelScale.rounds / 2) + Double(start)).truncatingRemainder(dividingBy: Double(count))
                return turned < -0.02 ? turned + Double(count) : turned
            }
            XCTAssertEqual(shown(0, count: 24, start: hour), Double(hour), accuracy: 0.05, "Öffnen, Stunde")
            XCTAssertEqual(shown(1, count: 60, start: minute), Double(minute), accuracy: 0.05, "Öffnen, Minute")

            for wheel in wheels { wheel.setContentOffset(CGPoint(x: 0, y: wheel.contentOffset.y + 3 * pitch), animated: true) }
            try await settle(window)
            XCTAssertEqual(time.hour, (hour + 3) % 24, "Drehen, Stunde")
            XCTAssertEqual(time.minute, (minute + 3) % 60, "Drehen, Minute")
            XCTAssertEqual(shown(0, count: 24, start: hour), Double(time.hour), accuracy: 0.05, "Drehen, Bild Stunde")
            XCTAssertEqual(shown(1, count: 60, start: minute), Double(time.minute), accuracy: 0.05, "Drehen, Bild Minute")

            time.hour = (time.hour + 12) % 24
            try await settle(window)
            XCTAssertEqual(shown(0, count: 24, start: hour), Double(time.hour), accuracy: 0.05, "Von außen")
        }
    }

    private func settle(_ window: UIWindow) async throws {
        for _ in 0..<10 {
            window.layoutIfNeeded()
            try await Task.sleep(for: .milliseconds(100))
        }
    }

    private static func wheels(in view: UIView) -> [UIScrollView] {
        ((view as? UIScrollView).map { [$0] } ?? []) + view.subviews.flatMap(wheels)
    }
}

@Observable @MainActor
private final class WheelTime {
    var hour: Int
    var minute: Int
    init(hour: Int, minute: Int) { self.hour = hour; self.minute = minute }
}

private struct WheelHost: View {
    @Bindable var time: WheelTime
    var body: some View { TimeWheel(hour: $time.hour, minute: $time.minute, available: 350) }
}
