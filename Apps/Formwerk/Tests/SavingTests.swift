import SwiftData
import UIKit
import XCTest
import PhotoCore
@testable import Formwerk

/// Speichern scheitert nicht still, Umzug alter Fotos ganz oder gar nicht, Doppeltipp, gregorianische Datumsanzeige.
@MainActor
final class SavingTests: XCTestCase {
    private struct Full: Error {}

    private func memory() throws -> ModelContext {
        let configuration = ModelConfiguration(schema: FormStore.schema, isStoredInMemoryOnly: true)
        return ModelContext(try ModelContainer(for: FormStore.schema, configurations: [configuration]))
    }

    override func tearDown() async throws {
        SaveNotice.shared.isShown = false
    }

    func testAFailedSaveIsToldAndUndone() throws {
        let context = try memory()
        context.insert(BodyMeasure(weightKg: 80))
        XCTAssertFalse(context.keep(by: { _ in throw Full() }))
        XCTAssertTrue(SaveNotice.shared.isShown)
        XCTAssertEqual(try context.fetch(FetchDescriptor<BodyMeasure>()).count, 0)
    }

    func testADeleteThatCannotBeSavedKeepsThePhotos() throws {
        let context = try memory()
        try CheckInStore.add(images: [ExampleBody.room(size: CGSize(width: 300, height: 400))], outline: nil, analysis: nil, in: context)
        let checkIn = try XCTUnwrap(context.fetch(FetchDescriptor<CheckIn>()).first)
        let name = checkIn.photoFile
        defer { PhotoVault.remove([name]) }
        CheckInStore.delete(checkIn, in: context, saving: { _ in throw Full() })
        XCTAssertNotNil(PhotoVault.load(name))
        XCTAssertEqual(try context.fetch(FetchDescriptor<CheckIn>()).count, 1)
    }

    /// Ein Eintrag, den der Nutzer löscht, während die Linie eines anderen gesucht wird, wird nicht mehr angefasst.
    func testDeletingWhileLinesAreSearchedIsSafe() async throws {
        let context = try memory()
        let image = ExampleBody.room(size: CGSize(width: 300, height: 400))
        for _ in 0..<2 { try CheckInStore.add(images: [image], outline: nil, analysis: nil, in: context) }
        let names = try context.fetch(FetchDescriptor<CheckIn>()).map(\.photoFile)
        defer { PhotoVault.remove(names) }
        var searched = 0
        await CheckInStore.bringUpToDate(in: context) { _ in
            searched += 1
            for checkIn in (try? context.fetch(FetchDescriptor<CheckIn>())) ?? [] { context.delete(checkIn) }
            try? context.save()
            return nil
        }
        XCTAssertEqual(searched, 1)
        XCTAssertEqual(try context.fetch(FetchDescriptor<CheckIn>()).count, 0)
    }

    func testDeletingEverythingThatFailsKeepsEntriesAndPhotos() throws {
        let context = try memory()
        try CheckInStore.add(images: [ExampleBody.room(size: CGSize(width: 300, height: 400))], outline: nil, analysis: nil, in: context)
        context.insert(BodyMeasure(weightKg: 80))
        try context.save()
        let name = try XCTUnwrap(context.fetch(FetchDescriptor<CheckIn>()).first).photoFile
        defer { PhotoVault.remove([name]) }
        XCTAssertFalse(CheckInStore.deleteEverything(in: context, saving: { _ in throw Full() }))
        XCTAssertTrue(SaveNotice.shared.isShown)
        XCTAssertNotNil(PhotoVault.load(name))
        XCTAssertEqual(try context.fetch(FetchDescriptor<CheckIn>()).count, 1)
        XCTAssertEqual(try context.fetch(FetchDescriptor<BodyMeasure>()).count, 1)
    }

    /// Die alte Datenbank zieht zuletzt um: Scheitert ein Teil, liegt sie noch am alten Platz, und der nächste Versuch macht weiter.
    func testOldDatabaseMovesLast() throws {
        let manager = FileManager.default
        let base = manager.temporaryDirectory.appendingPathComponent("umzug-\(UUID().uuidString)", isDirectory: true)
        defer { try? manager.removeItem(at: base) }
        let folder = base.appendingPathComponent("Verlauf", isDirectory: true)
        try manager.createDirectory(at: folder, withIntermediateDirectories: true)
        try Data("alt".utf8).write(to: base.appendingPathComponent("default.store"))
        try Data("neueste".utf8).write(to: base.appendingPathComponent("default.store-wal"))
        // Der Platz der Begleitdatei ist belegt: Der Umzug scheitert.
        let blocked = folder.appendingPathComponent(FormStore.fileName + "-wal")
        try Data("x".utf8).write(to: blocked)
        let new = folder.appendingPathComponent(FormStore.fileName)
        XCTAssertThrowsError(try FormStore.moveOldStore(from: base, to: folder))
        XCTAssertFalse(manager.fileExists(atPath: new.path))
        XCTAssertTrue(manager.fileExists(atPath: base.appendingPathComponent("default.store").path))
        try manager.removeItem(at: blocked)
        try FormStore.moveOldStore(from: base, to: folder)
        XCTAssertEqual(try Data(contentsOf: new), Data("alt".utf8))
        XCTAssertEqual(try Data(contentsOf: blocked), Data("neueste".utf8))
    }

    func testOldPhotosMoveAllOrNone() {
        var removed: [String] = []
        var count = 0
        let none = CheckInStore.moveOut([Data([1]), Data([2])], save: { _ in
            count += 1
            if count == 2 { throw Full() }
            return "eins.jpg"
        }, remove: { removed = $0 })
        XCTAssertNil(none)
        XCTAssertEqual(removed, ["eins.jpg"])
        XCTAssertEqual(CheckInStore.moveOut([Data([1])], save: { _ in "a.jpg" }, remove: { _ in }), ["a.jpg"])
    }

    func testDoubleTapLogsOneWorkout() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertFalse(Workout.isDoubleTap(last: nil, now: now))
        XCTAssertTrue(Workout.isDoubleTap(last: now.addingTimeInterval(-0.4), now: now))
        XCTAssertFalse(Workout.isDoubleTap(last: now.addingTimeInterval(-60), now: now))
    }

    func testDatesAreShownGregorian() {
        XCTAssertEqual(Date.dayStyle.calendar.identifier, .gregorian)
    }
}
