import XCTest
@testable import PhotoCore

/// Gespeicherte Ergebnisse gehören nicht in die Geräte-Sicherung (iCloud, Computer).
final class ResultCacheBackupTests: XCTestCase {
    private func isExcluded(_ folder: URL) throws -> Bool {
        // Neue Adresse, damit kein zwischengespeicherter Wert gelesen wird.
        let fresh = URL(fileURLWithPath: folder.path, isDirectory: true)
        return try XCTUnwrap(fresh.resourceValues(forKeys: [.isExcludedFromBackupKey]).isExcludedFromBackup)
    }

    private func newFolder() -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("cache-backup-\(UUID().uuidString)", isDirectory: true)
    }

    func testNewFolderStaysOutOfBackup() throws {
        let folder = newFolder()
        defer { ResultCache.clear(in: folder) }
        ResultCache.store(Data("x".utf8), for: "k", in: folder)
        XCTAssertTrue(try isExcluded(folder))
        XCTAssertEqual(ResultCache.load("k", in: folder), Data("x".utf8))
    }

    /// Ein Ordner aus einer älteren Fassung bekommt das Kennzeichen beim nächsten Speichern, sein Inhalt bleibt.
    func testExistingFolderIsMarkedToo() throws {
        let folder = newFolder()
        defer { ResultCache.clear(in: folder) }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try Data("alt".utf8).write(to: folder.appendingPathComponent("alt.json"))
        XCTAssertFalse(try isExcluded(folder))
        ResultCache.store(Data("neu".utf8), for: "neu", in: folder)
        XCTAssertTrue(try isExcluded(folder))
        XCTAssertEqual(ResultCache.load("alt", in: folder), Data("alt".utf8))
    }
}
