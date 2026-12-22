import Foundation

/// Zwischendateien zum Teilen (PDF, XRechnung, CSV) in einem eigenen Ordner. Sie werden beim nächsten Teilen, beim Start
/// und mit „Alle Daten löschen“ entfernt, damit keine alten Rechnungen im Zwischenspeicher liegen bleiben.
enum SharedFiles {
    static var root: URL { FileManager.default.temporaryDirectory.appendingPathComponent("teilen", isDirectory: true) }

    /// Schreibt eine Datei zum Teilen; `folder` trennt gleichnamige Dateien verschiedener Dokumente.
    static func write(_ data: Data, name: String, folder: String) -> URL? {
        let directory = root.appendingPathComponent(folder, isDirectory: true)
        let url = directory.appendingPathComponent(name)
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            try data.write(to: url, options: .atomic)
            return url
        } catch {
            return nil
        }
    }

    static func removeAll() {
        let files = FileManager.default
        try? files.removeItem(at: root)
        // Reste älterer Fassungen: „send-<id>“-Ordner und „Rechnungen_<Jahr>.csv“ direkt im Zwischenspeicher.
        let old = (try? files.contentsOfDirectory(at: files.temporaryDirectory, includingPropertiesForKeys: nil)) ?? []
        for url in old where url.lastPathComponent.hasPrefix("send-") || url.lastPathComponent.hasPrefix("Rechnungen_") {
            try? files.removeItem(at: url)
        }
    }
}
