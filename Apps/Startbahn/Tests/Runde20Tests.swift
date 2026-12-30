import XCTest
import SwiftData
import UserNotifications
import PhotoCore
@testable import Startbahn

/// Runde 20: andere Kalender, Erinnerungen über Zeitzonen, nichts Getipptes geht verloren, Löschen lässt sich zurücknehmen.
@MainActor
final class Runde20Tests: XCTestCase {
    private var wien: Calendar {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Europe/Vienna")!
        return cal
    }

    private func am(_ day: Int, _ hour: Int, _ minute: Int) -> Date {
        wien.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    private func flug(_ number: String, _ day: Int) -> Flight {
        Flight(number: number, origin: "VIE", destination: "FRA", scheduledDeparture: am(day, 6, 50), scheduledArrival: am(day, 8, 15))
    }

    private func speicher() throws -> ModelContext {
        ModelContext(try ModelContainer(for: Flight.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true)))
    }

    private func leer() throws -> UserDefaults {
        let name = "test.runde20.\(UUID().uuidString)"
        addTeardownBlock { UserDefaults.standard.removePersistentDomain(forName: name) }
        return try XCTUnwrap(UserDefaults(suiteName: name))
    }

    // MARK: Kalender des iPhones

    /// Buddhistischer oder islamischer Kalender: Der Flug steht trotzdem im Jahr 2026.
    func testFlightsKeepTheirYearInEveryCalendar() throws {
        for id in [Calendar.Identifier.gregorian, .buddhist, .islamicUmmAlQura, .japanese] {
            var device = Calendar(identifier: id)
            device.timeZone = wien.timeZone
            let calendar = TextLanguage.calendar(device: device)
            var draft = FlightDraft(number: "OS 111", day: am(24, 12, 0))
            draft.from = "VIE"
            draft.to = "FRA"
            draft.depText = "06:50"
            draft.arrText = "08:15"
            XCTAssertEqual(draft.times(calendar: calendar)?.departure, am(24, 6, 50), "\(id)")
            // Tag 358 der Bordkarte ist der 24. Dezember.
            let day = try XCTUnwrap(BoardingPass.date(dayOfYear: 358, near: am(20, 12, 0), calendar: calendar))
            XCTAssertEqual(wien.dateComponents([.year, .month, .day], from: day), DateComponents(year: 2026, month: 12, day: 24), "\(id)")
        }
        XCTAssertEqual(Calendar.app.identifier, .gregorian)
    }

    // MARK: Erinnerungen

    /// Ein Zeitpunkt, keine Uhrzeit: Er stimmt auch nach der Landung in einer anderen Zeitzone.
    func testReminderIsAMomentNotAClockTime() throws {
        let now = am(24, 12, 0)
        XCTAssertEqual(try XCTUnwrap(SystemReminderCenter.trigger(for: now + 7200, now: now)).timeInterval, 7200, accuracy: 0.001)
        XCTAssertNil(SystemReminderCenter.trigger(for: now, now: now))
        XCTAssertNil(SystemReminderCenter.trigger(for: now - 60, now: now))
    }

    // MARK: Nichts Getipptes geht verloren

    func testEntrySurvivesAnInterruption() throws {
        let store = try leer()
        XCTAssertNil(HeldEntry.load(store))
        var draft = FlightDraft(number: "OS 111", day: am(24, 12, 0))
        draft.depText = "06:50"
        draft.seat = "14A"
        HeldEntry(draft: draft, queue: [FlightDraft(number: "LH 400", day: am(24, 12, 0))], total: 2).store(store)
        let held = try XCTUnwrap(HeldEntry.load(store))
        XCTAssertEqual([held.draft.number, held.draft.depText, held.draft.seat], ["OS 111", "06:50", "14A"])
        XCTAssertEqual(held.draft.day, draft.day)
        XCTAssertEqual(held.queue.map(\.number), ["LH 400"])
        XCTAssertEqual(held.total, 2)
        // Ein Wisch oder „Abbrechen“ wirft es nicht ohne Frage weg.
        XCTAssertTrue(ManualFlightView.holdsInput(held.draft, opened: held.draft))
        XCTAssertTrue(ManualFlightView.isTyped(held.draft, opened: held.draft))
        HeldEntry.clear(store)
        XCTAssertNil(HeldEntry.load(store))
    }

    func testCancelAsksOnlyAfterTyping() {
        let empty = FlightDraft(number: "OS 111", day: am(24, 12, 0))
        XCTAssertFalse(ManualFlightView.isTyped(empty, opened: empty))
        var typed = empty
        typed.gate = "F 27"
        XCTAssertTrue(ManualFlightView.isTyped(typed, opened: empty))
    }

    /// Voller Speicher: Es steht nicht da, als wäre es gesichert.
    func testFailedSaveKeepsEverythingAsItWas() throws {
        struct Voll: Error {}
        let context = try speicher()
        context.insert(flug("OS 111", 24))
        XCTAssertTrue(context.keep())
        context.insert(flug("OS 113", 25))
        SaveNotice.shared.isShown = false
        XCTAssertFalse(context.keep(by: { _ in throw Voll() }))
        XCTAssertTrue(SaveNotice.shared.isShown)
        SaveNotice.shared.isShown = false
        XCTAssertEqual(try context.fetch(FetchDescriptor<Flight>()).map(\.number), ["OS111"])
        XCTAssertFalse(context.keep(tells: false, by: { _ in throw Voll() }))
        XCTAssertFalse(SaveNotice.shared.isShown, "das Blatt sagt es selbst")
    }

    // MARK: Derselbe Flug zweimal

    func testSameFlightIsCompletedNotDoubled() {
        let known = flug("OS 111", 24)
        known.seat = "14A"
        known.boardingAt = am(24, 6, 10)
        XCTAssertEqual(Plan.twin(of: flug("OS 111", 24), in: [known])?.uuid, known.uuid)
        XCTAssertNil(Plan.twin(of: flug("OS 111", 25), in: [known]), "anderer Tag")
        XCTAssertNil(Plan.twin(of: flug("OS 113", 24), in: [known]), "andere Nummer")

        var scanned = FlightDraft(number: "OS 111", day: am(24, 12, 0))
        scanned.from = "VIE"
        scanned.to = "FRA"
        scanned.depText = "06:55"
        scanned.arrText = "08:15"
        scanned.bookingCode = "K7Q2MX"
        scanned.completed(from: known).apply(to: known)
        XCTAssertEqual([known.seat, known.bookingCode], ["14A", "K7Q2MX"])
        XCTAssertEqual(known.scheduledDeparture, am(24, 6, 55))
        XCTAssertEqual(known.boardingAt, am(24, 6, 10))

        known.disruption = .cancellation
        XCTAssertNil(Plan.twin(of: flug("OS 111", 24), in: [known]), "Ein ausgefallener Flug bleibt für sich")
    }

    // MARK: Löschen und zurück

    func testDeletedFlightComesBackWhole() throws {
        let context = try speicher()
        let missed = flug("OS 111", 24), new = flug("OS 113", 24)
        [missed, new].forEach { context.insert($0) }
        missed.replacedBy = new.uuid
        missed.link = .app
        new.seat = "14A"
        new.claimedAt = am(28, 9, 0)
        new.actualArrival = am(24, 12, 30)
        XCTAssertTrue(context.keep())
        let id = new.uuid

        let removal = try XCTUnwrap(Removal.remove(new, from: [missed, new], context: context))
        XCTAssertTrue(removal.text.contains("113"))
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Flight>()), 1)
        XCTAssertNil(missed.replacedBy)

        XCTAssertTrue(removal.restore(among: [missed], context: context))
        let back = try XCTUnwrap(try context.fetch(FetchDescriptor<Flight>()).first { $0.uuid == id })
        XCTAssertEqual([back.number, back.seat], ["OS113", "14A"])
        XCTAssertEqual(back.claimedAt, am(28, 9, 0))
        XCTAssertEqual(back.actualArrival, am(24, 12, 30))
        XCTAssertEqual(missed.replacedBy, id)
        XCTAssertEqual(missed.link, .app)
        // Ein zweiter Tipp trägt ihn nicht doppelt ein.
        XCTAssertTrue(removal.restore(among: [missed, back], context: context))
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Flight>()), 2)
    }

    /// Kommt ein Feld dazu, gehört es auch in `Flight.copied()`.
    func testCopyKnowsEveryField() throws {
        let entity = try XCTUnwrap(Schema([Flight.self]).entities.first)
        XCTAssertEqual(entity.attributes.count, 42)
    }

    // MARK: Wiederherstellen

    func testRestoreNeverDeniesASubscriptionOffline() {
        XCTAssertEqual(Kasse.meldung(.unreachable), T("pay.restore.unreachable"))
        XCTAssertEqual(Kasse.meldung(.notFound), T("pay.restore.none.title"))
        XCTAssertEqual(Kasse.meldung(.restored), T("ich.plusActive"))
        XCTAssertNil(Kasse.meldung(.cancelled))
    }
}
