import XCTest
import SwiftData
import PhotoCore
@testable import Rasenrat

/// Nichts geht still verloren: Rückgängig, ehrliches Sichern, vollständige Sicherung, Mitteilung am richtigen Tag.
@MainActor
final class SpitzenplanTests: XCTestCase {
    private struct Full: Error {}

    override func tearDown() async throws {
        UndoCenter.shared.clear()
        SaveNotice.shared.isShown = false
    }

    private func makeStore() throws -> ModelContainer {
        try ModelContainer(for: LawnCheck.self, CareMark.self, DiaryEntry.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func makeCheck() throws -> LawnCheck {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoLawn", withExtension: "json"))
        let analysis = try JSONDecoder().decode(LawnAnalysis.self, from: Data(contentsOf: url))
        let check = LawnCheck(analysis: analysis, mode: .lawn, spot: "Am Zaun", photo: Data([1, 2, 3]))
        check.date = Date(timeIntervalSince1970: 1_800_000_000)
        check.answerRaw = SpotAnswer.fed.rawValue
        check.fedAgain = true
        return check
    }

    // MARK: Rückgängig

    func testDeletedCheckComesBackComplete() throws {
        let store = try makeStore(), context = store.mainContext
        let check = try makeCheck()
        context.insert(check)
        try context.save()
        let before = Backup.Check(check)

        XCTAssertTrue(LawnActions.delete(check, context: context))
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<LawnCheck>()), 0)
        UndoCenter.shared.undo()

        let back = try XCTUnwrap(context.fetch(FetchDescriptor<LawnCheck>()).first)
        XCTAssertEqual(Backup.Check(back), before)
        XCTAssertNil(UndoCenter.shared.offer)
    }

    func testDeletedEntryComesBackComplete() throws {
        let store = try makeStore(), context = store.mainContext
        let entry = DiaryEntry(kind: .feed, date: Date(timeIntervalSince1970: 1_800_000_000), note: "Rest der Packung", nitrogen: 5)
        context.insert(entry)
        try context.save()
        let before = Backup.Entry(entry)

        XCTAssertTrue(LawnActions.delete(entry, context: context))
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<DiaryEntry>()), 0)
        UndoCenter.shared.undo()

        let back = try XCTUnwrap(context.fetch(FetchDescriptor<DiaryEntry>()).first)
        XCTAssertEqual(Backup.Entry(back), before)
    }

    /// Früher waren der Tag und die gemerkte Düngermenge nach einem Fehltipp weg.
    func testRemovedMarkKeepsDayAndNitrogen() throws {
        let store = try makeStore(), context = store.mainContext
        let mark = CareMark(key: "feed_spring-2026", date: Date(timeIntervalSince1970: 1_776_000_000), nitrogen: 4.5)
        context.insert(mark)
        try context.save()
        let before = Backup.Mark(mark)

        XCTAssertTrue(LawnActions.unmark([mark], context: context))
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<CareMark>()), 0)
        UndoCenter.shared.undo()

        let back = try context.fetch(FetchDescriptor<CareMark>())
        XCTAssertEqual(back.map { Backup.Mark($0) }, [before])
    }

    /// Wer inzwischen neu abhakt, bekommt keinen zweiten Haken.
    func testUndoDoesNotDoubleMark() throws {
        let store = try makeStore(), context = store.mainContext
        let mark = CareMark(key: "aerate-2026", date: .distantPast)
        context.insert(mark)
        try context.save()
        XCTAssertTrue(LawnActions.unmark([mark], context: context))
        context.insert(CareMark(key: "aerate-2026", date: .now))
        try context.save()
        UndoCenter.shared.undo()
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<CareMark>()), 1)
    }

    func testFailedUndoKeepsTheOffer() {
        UndoCenter.shared.propose("Weg") { throw Full() }
        UndoCenter.shared.undo()
        XCTAssertNotNil(UndoCenter.shared.offer)
        XCTAssertTrue(UndoCenter.shared.hasFailed)
    }

    // MARK: Sichern

    func testFailedSaveSaysSoAndRestores() throws {
        let store = try makeStore(), context = store.mainContext
        context.insert(DiaryEntry(kind: .mow, date: .now, note: ""))
        try context.save()

        let isKept = context.keep(by: { context in
            try context.deleteEach(DiaryEntry.self)
            throw Full()
        })
        XCTAssertFalse(isKept)
        XCTAssertTrue(SaveNotice.shared.isShown)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<DiaryEntry>()), 1)
    }

    func testBackupBringsEverythingBackOnce() throws {
        let store = try makeStore(), context = store.mainContext
        context.insert(try makeCheck())
        context.insert(CareMark(key: "feed_spring-2026", date: Date(timeIntervalSince1970: 1_776_000_000), nitrogen: 4.5))
        context.insert(DiaryEntry(kind: .water, date: Date(timeIntervalSince1970: 1_777_000_000), note: "abends"))
        try context.save()
        var backup = try Backup.make(context: context)
        // Die Angaben des Nutzers bleiben in diesem Test unberührt.
        backup.answers = [:]
        backup.packValues = [:]
        backup.spotAreas = [:]
        backup.feedPacks = [:]

        let other = try makeStore(), fresh = other.mainContext
        let counts = try backup.restore(into: fresh)
        XCTAssertEqual(counts.entries, 1)
        try backup.restore(into: fresh)
        let again = try Backup.make(context: fresh)
        XCTAssertEqual(again.checks.map(\.id), backup.checks.map(\.id))
        XCTAssertEqual(again.marks, backup.marks)
        XCTAssertEqual(again.entries, backup.entries)
    }

    /// „Alle Daten löschen“ nimmt auch die Sicherungen im Zwischenordner mit, heutige wie ältere.
    func testBackupFilesAreRemoved() throws {
        let store = try makeStore(), files = FileManager.default
        let today: URL = try Backup.writeFile(context: store.mainContext)
        let older: URL = files.temporaryDirectory.appendingPathComponent("Rasenrat-2026-05-01.json")
        let other: URL = files.temporaryDirectory.appendingPathComponent("tests-anderes.json")
        for file in [older, other] { try Data("x".utf8).write(to: file) }
        defer { try? files.removeItem(at: other) }
        Backup.removeFiles()
        for file in [today, older] { XCTAssertFalse(files.fileExists(atPath: file.path), file.lastPathComponent) }
        XCTAssertTrue(files.fileExists(atPath: other.path))
    }

    /// Früher fehlte ein unlesbarer Befund ohne ein Wort, oder es hieß sogar „Alles war schon da“.
    func testUnreadableCheckInBackupIsReported() throws {
        var backup = Backup()
        backup.checks = [Backup.Check(id: UUID(), date: Date(timeIntervalSince1970: 1_776_000_000), mode: "lawn", spot: "", headline: "",
                                      analysis: Data("kaputt".utf8), photo: nil)]
        let store = try makeStore()
        let counts = try backup.restore(into: store.mainContext)
        XCTAssertEqual(counts.checks, 0)
        XCTAssertEqual(counts.unreadable, 1)
        XCTAssertEqual(counts.message, T("backup.unreadable", 1))
        XCTAssertEqual(Backup.Counts().message, T("backup.nothing"))
        XCTAssertEqual(Backup.Counts(checks: 2, unreadable: 1).message, T("backup.done", 2, 0) + " " + T("backup.unreadable", 1))
    }

    // MARK: Mitteilung

    /// Früher fiel die Mitteilung des Tages aus, wenn jemand die App am Ersten vor 9 Uhr öffnete.
    func testReminderStaysOnTheMorningOfTheFirst() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
        let spring = CareTask(id: "feed_spring", months: [4], symbol: "leaf", material: nil)
        let early = try XCTUnwrap(calendar.date(from: DateComponents(year: 2027, month: 4, day: 1, hour: 7)))
        let late = try XCTUnwrap(calendar.date(from: DateComponents(year: 2027, month: 4, day: 1, hour: 10)))
        let sameDay = try XCTUnwrap(CareCalendar.reminderDates(for: spring, after: early, calendar: calendar).first)
        let nextYear = try XCTUnwrap(CareCalendar.reminderDates(for: spring, after: late, calendar: calendar).first)
        XCTAssertEqual(calendar.component(.year, from: sameDay), 2027)
        XCTAssertEqual(calendar.component(.year, from: nextYear), 2028)
    }
}
