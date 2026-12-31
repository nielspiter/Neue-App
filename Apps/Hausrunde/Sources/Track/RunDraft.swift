import Foundation

/// Zwischenstand der laufenden Einheit als Datei auf diesem iPhone: Nach Absturz oder leerem Akku lässt sie sich speichern
/// oder fortsetzen. Gelöscht wird sie erst nach „Speichern“ oder „Verwerfen“.
enum RunDraft {
    private static let queue = DispatchQueue(label: "hr.draft", qos: .utility)

    static let url: URL = {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("laufende-einheit.json")
    }()

    /// Eine Sicherung, die sich nicht lesen lässt. Sie liegt beiseite, denn der nächste Start überschreibt die eigentliche Datei.
    static let damagedURL = url.appendingPathExtension("defekt")

    static func save(_ recording: Recording) {
        queue.async {
            guard let data = try? JSONEncoder().encode(recording) else { return }
            try? data.write(to: url, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        }
    }

    static func load() -> Recording? {
        queue.sync {
            guard let data = try? Data(contentsOf: url) else { return nil }
            if let recording = try? JSONDecoder().decode(Recording.self, from: data) { return recording }
            try? FileManager.default.removeItem(at: damagedURL)
            try? FileManager.default.moveItem(at: url, to: damagedURL)
            return nil
        }
    }

    static func clear() { queue.async { try? FileManager.default.removeItem(at: url) } }

    /// „Alle Einheiten löschen“: Auch eine beiseitegelegte Sicherung enthält Orte.
    static func removeDamaged() { queue.sync { try? FileManager.default.removeItem(at: damagedURL) } }
}
