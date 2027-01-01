import XCTest
import SwiftData
import PhotoCore
@testable import Wandklar

/// Attrappe statt iOS: merkt sich, was wirklich geplant und gestrichen wird.
final class FakeReminders: ReminderScheduling {
    var state: Reminders.Promise
    /// Was iOS nach der Frage um Erlaubnis meldet.
    var afterAsking: Reminders.Promise
    private(set) var asked = 0
    private(set) var pending: [String: (date: Date?, hour: Int?, body: String)] = [:]
    private(set) var cancelled: [String] = []
    private(set) var deliveredCleared = 0

    init(_ state: Reminders.Promise, afterAsking: Reminders.Promise = .sure) {
        self.state = state
        self.afterAsking = afterAsking
    }

    func promise() async -> Reminders.Promise { state }
    func requestPermission() async -> Bool {
        asked += 1
        state = afterAsking
        return state == .sure
    }
    func once(id: String, at date: Date, title: String, body: String) async { pending[id] = (date, nil, body) }
    func daily(id: String, hour: Int, title: String, body: String) async { pending[id] = (nil, hour, body) }
    func cancel(_ ids: [String]) {
        cancelled += ids
        ids.forEach { pending[$0] = nil }
    }
    func clearDelivered() { deliveredCleared += 1 }
}

/// Kontroll- und Lüftungs-Erinnerungen: Geplant wird nur, was iOS erlaubt, und angezeigt nur, was geplant ist.
@MainActor
final class ReminderTests: XCTestCase {
    private var container: ModelContainer!

    override func setUp() async throws {
        container = try ModelContainer(for: Spot.self, SpotCheck.self, ClimateReading.self,
                                       configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        UserDefaults.standard.removeObject(forKey: AiringLog.activeKey)
    }

    override func tearDown() async throws {
        UserDefaults.standard.removeObject(forKey: AiringLog.activeKey)
        container = nil
    }

    private func makeSpot(dueIn days: Int) -> Spot {
        let spot = Spot(room: .bathroom, label: "Fuge", kind: .mold)
        container.mainContext.insert(spot)
        spot.nextCheckAt = Calendar.current.date(byAdding: .day, value: days, to: .now)
        return spot
    }

    func testDueDayAndSecondReminder() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        // Über die Zeitumstellung am 29.3.2026 hinweg bleibt es 18 Uhr.
        let now = calendar.date(from: DateComponents(year: 2026, month: 3, day: 24, hour: 9))!
        let due = calendar.date(from: DateComponents(year: 2026, month: 3, day: 27, hour: 23, minute: 50))!
        let id = UUID()
        let items = CheckReminder.items(spot: id, due: due, isResolved: false, wanted: true, now: now, calendar: calendar)
        XCTAssertEqual(items.map(\.id), CheckReminder.ids(for: id))
        XCTAssertEqual(items.map { calendar.component(.day, from: $0.date) }, [27, 30])
        XCTAssertEqual(items.map { calendar.component(.hour, from: $0.date) }, [18, 18])
        // Am fälligen Tag nach 18 Uhr bleibt nur die zweite.
        let evening = calendar.date(from: DateComponents(year: 2026, month: 3, day: 27, hour: 19))!
        XCTAssertEqual(CheckReminder.items(spot: id, due: due, isResolved: false, wanted: true, now: evening, calendar: calendar).count, 1)
        XCTAssertTrue(CheckReminder.items(spot: id, due: due, isResolved: true, wanted: true, now: now, calendar: calendar).isEmpty)
        XCTAssertTrue(CheckReminder.items(spot: id, due: due, isResolved: false, wanted: false, now: now, calendar: calendar).isEmpty)
        XCTAssertTrue(CheckReminder.items(spot: id, due: nil, isResolved: false, wanted: true, now: now, calendar: calendar).isEmpty)
    }

    func testTappedNotificationNamesTheSpot() {
        let id = UUID()
        for identifier in CheckReminder.ids(for: id) { XCTAssertEqual(CheckReminder.spotID(from: identifier), id) }
        XCTAssertNil(CheckReminder.spotID(from: "core.trial"))
        XCTAssertNil(CheckReminder.spotID(from: AiringLog.reminderIDs[0]))
    }

    func testSyncPlansOnlyWhenAllowed() async {
        let spot = makeSpot(dueIn: 7)
        let allowed = FakeReminders(.sure)
        let center = ReminderCenter(system: allowed)
        await center.sync(spots: [spot])
        XCTAssertTrue(center.isAllowed)
        XCTAssertEqual(Set(allowed.pending.keys), Set(CheckReminder.ids(for: spot.id)))
        XCTAssertTrue(allowed.pending.values.allSatisfy { $0.body.contains("Fuge") })
        XCTAssertEqual(allowed.asked, 0)

        // Erledigt: Beim nächsten Abgleich ist nichts mehr geplant.
        spot.resolvedAt = .now
        await center.sync(spots: [spot])
        XCTAssertTrue(allowed.pending.isEmpty)

        let denied = FakeReminders(.none, afterAsking: .none)
        let silent = ReminderCenter(system: denied)
        spot.resolvedAt = nil
        await silent.sync(spots: [spot])
        XCTAssertTrue(silent.isDenied)
        XCTAssertTrue(denied.pending.isEmpty)
    }

    /// Der Lüftungs-Schalter bleibt aus, wenn iOS nein sagt.
    func testAiringRemindersFollowPermission() async {
        UserDefaults.standard.set(true, forKey: AiringLog.activeKey)
        let refused = FakeReminders(.ifAllowed, afterAsking: .none)
        let refusedCenter = ReminderCenter(system: refused)
        let refusedResult = await refusedCenter.enable(spots: [])
        XCTAssertFalse(refusedResult)
        XCTAssertEqual(refused.asked, 1)
        XCTAssertTrue(refused.pending.isEmpty)

        let granted = FakeReminders(.ifAllowed)
        let grantedCenter = ReminderCenter(system: granted)
        let grantedResult = await grantedCenter.enable(spots: [])
        XCTAssertTrue(grantedResult)
        XCTAssertEqual(granted.pending.count, AiringLog.plan.hours.count)
        XCTAssertEqual(Set(granted.pending.values.compactMap(\.hour)), Set(AiringLog.plan.hours))

        UserDefaults.standard.set(false, forKey: AiringLog.activeKey)
        await grantedCenter.sync(spots: [])
        XCTAssertTrue(granted.pending.isEmpty)
    }

    /// Doppeltippen auf „Jetzt gelüftet“ hakte auch die nächste, noch künftige Lüftung ab.
    func testDoubleTapAirsOnlyOnce() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertFalse(AiringLog.isRepeatedTap(last: nil, now: now))
        XCTAssertTrue(AiringLog.isRepeatedTap(last: now.addingTimeInterval(-0.3), now: now))
        XCTAssertFalse(AiringLog.isRepeatedTap(last: now.addingTimeInterval(-5), now: now))
    }
}
