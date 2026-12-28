import Foundation

/// Dateien aus „Teilen“ und „Öffnen mit“. iOS legt dafür eine Kopie in `Documents/Inbox`; ist sie eingelesen, geht sie wieder. Das Original
/// in Mail oder „Dateien“ rührt Folenda nie an.
enum Incoming {
    static var directory: URL {
        let base = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first ?? FileManager.default.temporaryDirectory
        return base.appendingPathComponent("Inbox", isDirectory: true)
    }

    /// Löscht die Kopie. Liegt die Datei woanders, bleibt sie.
    static func remove(_ url: URL, in dir: URL = directory) {
        guard url.deletingLastPathComponent().resolvingSymlinksInPath().path == dir.resolvingSymlinksInPath().path else { return }
        try? FileManager.default.removeItem(at: url)
    }

    /// Alle Kopien, auch solche, bei denen die App vor dem Einlesen endete.
    static func clear(in dir: URL = directory) {
        for name in (try? FileManager.default.contentsOfDirectory(atPath: dir.path)) ?? [] {
            try? FileManager.default.removeItem(at: dir.appendingPathComponent(name))
        }
    }
}
