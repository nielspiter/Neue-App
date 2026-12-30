import XCTest
import SwiftData
@testable import SchlafTagebuch

/// Rückgängig statt Nachfrage, nichts geht beim Löschen mit verloren (Spitzenplan vom 30.12.2026).
@MainActor
final class SpitzenTests: XCTestCase {
    private struct Full: Error {}
    private let start = Date(timeIntervalSince1970: 1_796_000_000)

    override func tearDown() async throws {
        DiaryStore.commit = { try $0.save() }
        DiaryStore.shared.hasFailed = false
    }

    private func store() throws -> ModelContext {
        ModelContext(try ModelContainer(for: Night.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true)))
    }

    private func all(_ context: ModelContext) throws -> [Night] { try context.fetch(FetchDescriptor<Night>()) }

    /// Jedes Feld mit einem Wert, der nicht die Vorgabe ist.
    private func fullNight() -> Night {
        let night = Night(bedtime: start, alarmTime: start.addingTimeInterval(8 * 3600), windowMinutes: 20, notes: [.sport, .coffee])
        night.bedZoneID = "Asia/Tokyo"
        night.getUp(at: start.addingTimeInterval(7 * 3600), isGuess: true, zone: TimeZone(identifier: "Europe/Vienna") ?? .current)
        night.feeling = 4
        night.latency = .to30
        night.wakeupCount = 0
        night.memo = "Gewitter"
        night.bedtimeIsOpen = true
        night.chosenKind = .nap
        return night
    }

    func testUndoBringsBackTheSameNight() throws {
        let context = try store(), night = fullNight()
        context.insert(night)
        try context.save()
        let backup = NightBackup(night)
        let undo = UndoCenter()
        XCTAssertTrue(DiaryStore.remove([night], in: context))
        XCTAssertTrue(try all(context).isEmpty)
        undo.propose("x") { try DiaryStore.restore(backup, in: context) }
        DiaryStore.commit = { _ in throw Full() }
        undo.undo()
        XCTAssertNotNil(undo.offer, "Misslingt es, bleibt das Angebot stehen")
        XCTAssertTrue(undo.hasFailed)
        XCTAssertTrue(try all(context).isEmpty, "Kein halber Eintrag")
        DiaryStore.commit = { try $0.save() }
        undo.undo()
        XCTAssertNil(undo.offer)
        XCTAssertFalse(undo.hasFailed)
        let found = try all(context)
        XCTAssertEqual(found.count, 1)
        XCTAssertEqual(found.first.map { NightBackup($0) }, backup)
    }

    /// Eine Nacht, die noch nicht gesichert werden konnte, verschwindet nicht, weil das Löschen einer anderen misslingt.
    func testFailedDeletionKeepsTheUnsavedNight() throws {
        let context = try store()
        let old = fullNight()
        context.insert(old)
        try context.save()
        DiaryStore.commit = { _ in throw Full() }
        let waiting = Night(bedtime: start.addingTimeInterval(86_400))
        context.insert(waiting)
        XCTAssertFalse(DiaryStore.save(context))
        XCTAssertFalse(DiaryStore.remove([old], in: context))
        XCTAssertEqual(try all(context).count, 2)
        DiaryStore.commit = { try $0.save() }
        XCTAssertTrue(DiaryStore.remove([old], in: context))
        XCTAssertEqual(try all(context).map(\.id), [waiting.id])
    }

    /// Vom Wecker unterbrochen: Der aufgehobene Eintrag gilt weiter als geändert.
    func testInterruptedEntryStillCountsAsChanged() {
        let draft = MorningDraft(night: fullNight())
        XCTAssertFalse(draft.wasEdited)
        var kept = draft
        kept.wasEdited = true
        XCTAssertNotEqual(kept, draft)
        XCTAssertEqual(kept.id, draft.id)
    }

    /// Eine Aufstehzeit vor der Bettzeit oder in der Zukunft gibt es nicht. Die Seite sagt dann, warum es nicht weitergeht.
    func testImpossibleWakeTimeIsExplained() throws {
        let calendar = Calendar.current
        let day = calendar.startOfDay(for: start)
        let bed = try XCTUnwrap(calendar.date(bySettingHour: 5, minute: 0, second: 0, of: day))
        let wake = try XCTUnwrap(calendar.date(bySettingHour: 7, minute: 0, second: 0, of: day))
        let now = try XCTUnwrap(calendar.date(bySettingHour: 8, minute: 0, second: 0, of: day))
        let draft = MorningDraft(bed: bed, wake: wake)
        XCTAssertNil(TimeQuestion.pick(.wake, draft: draft, hour: 9, minute: 0, now: now))
        XCTAssertNil(TimeQuestion.pick(.wake, draft: draft, hour: 4, minute: 0, now: now))
        XCTAssertEqual(TimeQuestion.pick(.wake, draft: draft, hour: 6, minute: 30, now: now), wake.addingTimeInterval(-1800))
        XCTAssertTrue(T("wake.ask.invalid", "5:00").contains("5:00"))
    }
}
