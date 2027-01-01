import XCTest
import SwiftData
@testable import Pulsbuch

/// Rückgängig statt Nachfrage, geordneter Abgleich mit Apple Health, der wachsende Strich (Spitzenplan vom 30.12.2026).
final class SpitzenTests: XCTestCase {
    private let suite = "pulsbuch.tests.spitze"
    private let start = Date(timeIntervalSince1970: 1_796_000_000)

    private func freshDefaults() throws -> UserDefaults {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        return defaults
    }

    @MainActor
    private func freshContainer() throws -> ModelContainer {
        try ModelContainer(for: Reading.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func export(_ id: String, _ systolic: Int) -> HealthSync.Export {
        HealthSync.Export(id: id, date: start, systolic: systolic, diastolic: 80, pulse: 0)
    }

    private struct Unreadable: Error {}

    // MARK: Reihenfolge

    /// Während die erste Fassung hinausgeht, wird die Messung geändert: Die neue folgt, nie umgekehrt, und nie laufen zwei zugleich.
    @MainActor
    func testFastChangesArriveInOrder() async throws {
        let outbox = HealthOutbox(defaults: try freshDefaults())
        var stored = ["a": export("a", 130)]
        var sent: [Int] = []
        var running = 0
        outbox.add("a")
        await outbox.run(current: { stored[$0] }, send: { id, item in
            running += 1
            XCTAssertEqual(running, 1, "Immer nur eine zugleich")
            await Task.yield()
            if sent.isEmpty {
                stored[id]?.systolic = 128
                outbox.add(id)
                // Der zweite Aufruf startet keinen zweiten Durchgang.
                await outbox.run(current: { _ in nil }, send: { _, _ in
                    XCTFail("Es läuft schon einer")
                    return true
                })
            }
            sent.append(item?.systolic ?? 0)
            running -= 1
            return true
        })
        XCTAssertEqual(sent, [130, 128], "Zuletzt der neueste Stand")
        XCTAssertTrue(outbox.pending.isEmpty)
        XCTAssertFalse(outbox.isRunning)
    }

    /// Löschen und sofort zurückholen: Am Ende steht die Messung wieder dort.
    @MainActor
    func testDeleteAndUndoEndWithTheReading() async throws {
        let outbox = HealthOutbox(defaults: try freshDefaults())
        var stored: [String: HealthSync.Export] = [:]
        let back = export("a", 130)
        var sent: [Int?] = []
        outbox.add("a")
        await outbox.run(current: { stored[$0] }, send: { id, item in
            sent.append(item?.systolic)
            stored[id] = back
            return true
        })
        XCTAssertEqual(sent, [nil, 130])
        XCTAssertTrue(outbox.pending.isEmpty)
    }

    /// Was nicht ankommt, bleibt gemerkt, auch über das Schließen der App, hält die anderen nicht auf und kommt später noch einmal dran.
    @MainActor
    func testWhatFailsIsTriedAgain() async throws {
        let defaults = try freshDefaults()
        let outbox = HealthOutbox(defaults: defaults)
        outbox.add("")
        for id in ["a", "b", "b", "c"] { outbox.add(id) }
        XCTAssertEqual(outbox.pending, ["a", "b", "c"])
        var tried: [String] = []
        await outbox.run(current: { id in
            if id == "c" { throw Unreadable() }
            return self.export(id, 130)
        }, send: { id, _ in
            tried.append(id)
            return id != "a"
        })
        XCTAssertEqual(tried, ["a", "b"], "Jede einmal; was sich nicht lesen lässt, gilt nicht als gelöscht")
        let next = HealthOutbox(defaults: defaults)
        XCTAssertEqual(next.pending, ["a", "c"])
        await next.run(current: { self.export($0, 130) }, send: { _, _ in true })
        XCTAssertTrue(next.pending.isEmpty)
    }

    /// „Alle Daten löschen“ mitten im Senden: Was in Apple Health liegt, bleibt dort, wie es dabeisteht.
    @MainActor
    func testErasingStopsTheRest() async throws {
        let defaults = try freshDefaults()
        let outbox = HealthOutbox(defaults: defaults)
        outbox.add("a")
        outbox.add("b")
        var sent = 0
        await outbox.run(current: { self.export($0, 130) }, send: { _, _ in
            sent += 1
            defaults.removeObject(forKey: HealthOutbox.key)
            return true
        })
        XCTAssertEqual(sent, 1)
        outbox.add("a")
        XCTAssertTrue(ReadingStore.ownKeys(defaults).contains(HealthOutbox.key), "Wird mit allem anderen gelöscht")
    }

    /// Gesendet wird, was gespeichert ist.
    @MainActor
    func testStoredReadingForHealth() throws {
        let container = try freshContainer()
        let context = container.mainContext
        let reading = try ReadingStore.save(ReadingDraft(systolic: 132, diastolic: 84, pulse: 68), over: nil, person: "", exports: true,
                                            in: context, now: start)
        let id = reading.exportID
        XCTAssertEqual(try HealthSync.stored(id, in: context), HealthSync.Export(id: id, date: start, systolic: 132, diastolic: 84, pulse: 68))
        _ = try ReadingStore.save(ReadingDraft(systolic: 128, diastolic: 80), over: reading, person: "", exports: true, in: context, now: start)
        XCTAssertEqual(try HealthSync.stored(id, in: context)?.systolic, 128)
        try ReadingStore.delete([reading], in: context)
        XCTAssertNil(try HealthSync.stored(id, in: context))
    }

    @MainActor
    func testWriteNote() {
        XCTAssertEqual(MeView.writeNote(mayWrite: false, isRunning: false, pending: 0), T("health.write.denied"))
        XCTAssertNil(MeView.writeNote(mayWrite: true, isRunning: false, pending: 0))
        XCTAssertNil(MeView.writeNote(mayWrite: true, isRunning: true, pending: 2), "Geht gerade hinaus")
        XCTAssertEqual(MeView.writeNote(mayWrite: true, isRunning: false, pending: 2), T("health.pending", TN("count.readings", 2)))
    }

    // MARK: Rückgängig

    /// Zurückgeholt ist die Messung dieselbe, mit Notiz, Zeit am Ort und ihren Kennungen für Apple Health.
    @MainActor
    func testUndoBringsBackTheSameReading() throws {
        let container = try freshContainer()
        let context = container.mainContext
        let old = Reading(date: start, systolic: 132, diastolic: 84, pulse: 68, weightKg: 72.5, tags: [.sitting, .leftArm], note: "müde",
                          person: "helga", utcOffset: -18_000, healthID: "h")
        old.exportID = "e"
        context.insert(old)
        try context.save()
        let backup = ReadingBackup(old)
        try ReadingStore.delete([old], in: context)
        XCTAssertThrowsError(try ReadingStore.restore(backup, in: context, commit: { _ in throw Unreadable() }))
        XCTAssertTrue(try context.fetch(FetchDescriptor<Reading>()).isEmpty)
        let undo = UndoCenter()
        undo.propose("x") { try ReadingStore.restore(backup, in: context) }
        undo.undo()
        XCTAssertNil(undo.offer)
        let found = try context.fetch(FetchDescriptor<Reading>())
        XCTAssertEqual(found.map(ReadingBackup.init), [backup])
    }

    @MainActor
    func testUndoStaysWhenItFails() {
        let undo = UndoCenter()
        var isBroken = true
        undo.propose("x") { if isBroken { throw Unreadable() } }
        XCTAssertTrue(undo.shouldAnnounce())
        XCTAssertFalse(undo.shouldAnnounce(), "Nur einmal vorlesen")
        undo.undo()
        XCTAssertNotNil(undo.offer)
        XCTAssertTrue(undo.hasFailed)
        isBroken = false
        undo.undo()
        XCTAssertNil(undo.offer)
        XCTAssertFalse(undo.hasFailed)
    }

    /// Ein sehr hoher Wert von vorgestern, noch nicht als gelesen bestätigt: Löschen und Zurückholen nimmt den Hinweis nicht weg.
    @MainActor
    func testUndoKeepsTheOpenNotice() throws {
        let notes = VeryHighNotes(defaults: try freshDefaults())
        let high = ReadingValue(date: start, systolic: 184, diastolic: 100, pulse: 0)
        let later = start.addingTimeInterval(2 * 24 * 3600)
        notes.update([high], person: "", now: start)
        XCTAssertTrue(notes.isOpen(start, person: ""))
        notes.update([], person: "", now: later)
        XCTAssertFalse(notes.isOpen(start, person: ""))
        notes.reopen(start, person: "")
        notes.update([high], person: "", now: later)
        XCTAssertEqual(notes.current([high], person: "", now: later), high)
    }

    /// Zeit einer sehr hohen Messung nachträglich auf vorgestern gestellt: Der offene Hinweis bleibt, bis ihn jemand schließt.
    @MainActor
    func testChangingTheTimeKeepsTheOpenNotice() throws {
        let notes = VeryHighNotes(defaults: try freshDefaults())
        let container = try ModelContainer(for: Reading.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let reading = try ReadingStore.save(ReadingDraft(systolic: 184, diastolic: 100), over: nil, person: "", in: context, now: start)
        notes.update([reading.value], person: "", now: start)
        let old = reading.value.instant, earlier = start.addingTimeInterval(-2 * 24 * 3600)
        _ = try ReadingStore.save(ReadingDraft(systolic: 184, diastolic: 100, date: earlier), over: reading, person: "", in: context, now: start)
        notes.move(from: old, to: reading.value.instant, person: "")
        notes.update([reading.value], person: "", now: start)
        XCTAssertEqual(notes.current([reading.value], person: "", now: start), reading.value)

        // Auf einen gewöhnlichen Wert berichtigt: kein Hinweis mehr.
        let moved = reading.value.instant
        _ = try ReadingStore.save(ReadingDraft(systolic: 134, diastolic: 80, date: start), over: reading, person: "", in: context, now: start)
        notes.move(from: moved, to: reading.value.instant, person: "")
        notes.update([reading.value], person: "", now: start)
        XCTAssertFalse(notes.hasOpen)

        // Schon geschlossen: Ändern öffnet einen alten Hinweis nicht neu.
        notes.move(from: earlier, to: start, person: "")
        XCTAssertFalse(notes.hasOpen)
    }

    @MainActor
    func testUndoOfAMedicationAndOfIgnoring() throws {
        let defaults = try freshDefaults()
        let people = People(defaults: defaults)
        let all = ["A", "B", "C"].map { Medication(name: $0) }
        for entry in all { people.save(entry, for: "") }
        people.removeMedication(all[1].id, for: "")
        people.restore(all[1], at: 1, for: "")
        people.restore(all[1], at: 0, for: "")
        XCTAssertEqual(People(defaults: defaults).active.medications, all, "Am alten Platz und nur einmal")
        HealthSync.ignore("h", defaults: defaults)
        HealthSync.ignore("i", defaults: defaults)
        HealthSync.unignore("h", defaults: defaults)
        XCTAssertEqual(defaults.stringArray(forKey: HealthSync.ignoredKey), ["i"])
    }

    // MARK: Der Strich

    @MainActor
    func testStrokeGrowsOnlyForANewReading() {
        let later = start.addingTimeInterval(60)
        XCTAssertTrue(TodayView.grows(from: nil, to: start), "Auch bei der allerersten")
        XCTAssertTrue(TodayView.grows(from: start, to: later))
        XCTAssertFalse(TodayView.grows(from: later, to: start), "Neueste gelöscht")
        XCTAssertFalse(TodayView.grows(from: start, to: nil))
    }
}
