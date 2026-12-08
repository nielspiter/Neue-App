import Foundation

/// WW-0117: Die Warteschlange von „Fotos sortieren“ bleibt erhalten, bis sie leer ist (auch nach Beenden der App).
/// Nur in den App-Daten dieses iPhones (Application Support, ohne iCloud), nichts wird übertragen.
/// „Alle Daten löschen“ entfernt sie (`clear`).
enum PhotoStackStore {
    static func url(base: URL? = nil) -> URL {
        let folder = base ?? (FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory)
        return folder.appendingPathComponent("wiederwert-fotostapel.json")
    }

    static func load(base: URL? = nil) -> [PhotoStack.Entry] {
        guard let data = try? Data(contentsOf: url(base: base)),
              let entries = try? JSONDecoder().decode([PhotoStack.Entry].self, from: data) else { return [] }
        return entries
    }

    static func save(_ entries: [PhotoStack.Entry], base: URL? = nil) {
        let target = url(base: base)
        guard !entries.isEmpty else { clear(base: base); return }
        try? FileManager.default.createDirectory(at: target.deletingLastPathComponent(), withIntermediateDirectories: true)
        var resource = target
        if let data = try? JSONEncoder().encode(entries), (try? data.write(to: target, options: .atomic)) != nil {
            var values = URLResourceValues()
            values.isExcludedFromBackup = true
            try? resource.setResourceValues(values)
        }
    }

    static func clear(base: URL? = nil) {
        try? FileManager.default.removeItem(at: url(base: base))
    }
}
