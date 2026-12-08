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

    /// WW-0128: Wartezeit vor dem Speichern; jede weitere Änderung startet sie neu.
    static let saveDelay: UInt64 = 600_000_000

    /// WW-0128: billige Kennung des Inhalts (Kennung, Zahl der Fotos, Prüfstand je Eintrag), ohne Fotos zu vergleichen.
    static func signature(_ entries: [PhotoStack.Entry]) -> [String] {
        entries.map { "\($0.id.uuidString)-\($0.photos.count)-\($0.uncertain)" }
    }

    /// WW-0128: außerhalb des Hauptfadens laden.
    static func loadInBackground(base: URL? = nil) async -> [PhotoStack.Entry] {
        await Task.detached(priority: .utility) { PhotoStackStore.load(base: base) }.value
    }

    /// WW-0128: außerhalb des Hauptfadens speichern.
    static func saveInBackground(_ entries: [PhotoStack.Entry], base: URL? = nil) async {
        await Task.detached(priority: .utility) { PhotoStackStore.save(entries, base: base) }.value
    }

    static func clear(base: URL? = nil) {
        try? FileManager.default.removeItem(at: url(base: base))
    }
}
