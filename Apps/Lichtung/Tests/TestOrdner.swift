import Foundation
import XCTest

@MainActor private var folders: [String: URL] = [:]

extension XCTestCase {
    /// Eigener Ordner je Test für alles, was `LibraryStore` speichert. Er speichert im Hintergrund; ohne eigenen Ordner landete der Bericht
    /// eines früheren Tests noch verspätet in der Datei des laufenden (Nachprüfung 28.12.2026, T1).
    @MainActor var ownFolder: URL {
        if let folder = folders[name] { return folder }
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("lichtung-test-" + UUID().uuidString)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        folders[name] = folder
        return folder
    }
}
