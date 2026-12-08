import XCTest
import SwiftData
@testable import Wiederwert

/// WW-0142: Sicherung einlesen im Hintergrund, mit eigenem Datenkontext und in Schritten gespeichert.
final class WW0142BackupImportTests: XCTestCase {
    /// 8.12.2026, 12:00 UTC.
    private let now = Date(timeIntervalSince1970: 1_796_731_200)

    private func file(_ count: Int) -> StackBackup.File {
        let items = (0..<count).map { index -> ClosetItem in
            let item = ClosetItem(restoringID: UUID())
            item.title = "Teil \(index)"
            item.createdAt = now
            return item
        }
        return StackBackup.make(items, now: now)
    }

    func testSchritteUndNichtsDoppelt() {
        let backup = file(45)
        var inserted: [UUID] = []
        var commits = 0
        let skip = Set([backup.items[0].id, backup.items[1].id])
        let outcome = StackBackup.restoreStreaming(backup, existing: skip, chunk: 20,
                                                   insert: { inserted.append($0.id) }, commit: { commits += 1 })
        XCTAssertEqual(outcome, StackBackup.Outcome(added: 43, skipped: 2))
        XCTAssertEqual(inserted.count, 43)
        XCTAssertEqual(commits, 3, "nach 20, 40 und am Ende")
        XCTAssertFalse(inserted.contains(backup.items[0].id))
    }

    func testGleichesErgebnisWieRestore() {
        let backup = file(5)
        let old = StackBackup.restore(backup, existing: [backup.items[2].id], make: StackBackup.item(from:)).outcome
        let new = StackBackup.restoreStreaming(backup, existing: [backup.items[2].id], insert: { _ in }, commit: {})
        XCTAssertEqual(old, new)
    }

    func testEinlesenInSpeicher() async throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let backup = file(25)
        let json = folder.appendingPathComponent("sicherung.json")
        try StackBackup.encode(backup).write(to: json)
        let container = try ModelContainer(for: ClosetItem.self,
                                           configurations: ModelConfiguration(url: folder.appendingPathComponent("test.store")))
        let first = try await StackBackup.read(json, container: container)
        XCTAssertEqual(first, StackBackup.Outcome(added: 25, skipped: 0))
        let second = try await StackBackup.read(json, container: container)
        XCTAssertEqual(second, StackBackup.Outcome(added: 0, skipped: 25))
        let count = try ModelContext(container).fetchCount(FetchDescriptor<ClosetItem>())
        XCTAssertEqual(count, 25)
    }

    /// Echte Fotogrößen (je 300 KB), mehr Teile als ein Schritt: Hin und zurück über den Speicher ohne Verlust.
    func testEchteFotogroessenHinUndZurueck() async throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let source = try ModelContainer(for: ClosetItem.self,
                                        configurations: ModelConfiguration(url: folder.appendingPathComponent("a.store")))
        let context = ModelContext(source)
        for index in 0..<(StackBackup.chunkSize + 5) {
            let item = ClosetItem(restoringID: UUID())
            item.title = "Teil \(index)"
            item.createdAt = now.addingTimeInterval(Double(index))
            item.photo = Data(repeating: UInt8(index), count: 300_000)
            context.insert(item)
        }
        try context.save()
        let file = try await StackBackup.writeTemporary(container: source, now: now)
        defer { try? FileManager.default.removeItem(at: file) }
        let target = try ModelContainer(for: ClosetItem.self,
                                        configurations: ModelConfiguration(url: folder.appendingPathComponent("b.store")))
        let outcome = try await StackBackup.read(file, container: target)
        XCTAssertEqual(outcome, StackBackup.Outcome(added: StackBackup.chunkSize + 5, skipped: 0))
        let back = try ModelContext(target).fetch(FetchDescriptor<ClosetItem>(sortBy: [SortDescriptor(\.createdAt)]))
        XCTAssertEqual(back.map(\.title), (0..<(StackBackup.chunkSize + 5)).map { "Teil \($0)" })
        XCTAssertEqual(back.last?.photo?.count, 300_000)
    }

    func testAnsichtNutztHintergrund() throws {
        let file = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/BackupView.swift")
        let source = try String(contentsOf: file, encoding: .utf8)
        XCTAssertTrue(source.contains("StackBackup.read(url, container: context.container)"))
    }
}
