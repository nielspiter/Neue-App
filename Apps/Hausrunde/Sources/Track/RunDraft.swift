import Foundation

/// Zwischenstand der laufenden Einheit als Datei auf diesem iPhone: Nach Absturz oder leerem Akku lässt sie sich speichern
/// oder fortsetzen. Gelöscht wird sie erst nach „Speichern“ oder „Verwerfen“.
enum RunDraft {
    private static let queue = DispatchQueue(label: "hr.draft", qos: .utility)

    private static let url: URL = {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("laufende-einheit.json")
    }()

    static func save(_ recording: Recording) {
        queue.async {
            guard let data = try? JSONEncoder().encode(recording) else { return }
            try? data.write(to: url, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        }
    }

    static func load() -> Recording? {
        queue.sync {
            guard let data = try? Data(contentsOf: url) else { return nil }
            return try? JSONDecoder().decode(Recording.self, from: data)
        }
    }

    static func clear() { queue.async { try? FileManager.default.removeItem(at: url) } }
}
