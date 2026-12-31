import Foundation

/// Sicherung fertiger Hintergrund-Auswertungen (P4, Prüfer-Bedingungen 5.12.2026): Ergebnis und Fotos nur auf diesem
/// iPhone im Ordner „Application Support/PendingMeals“, nicht in iCloud-Sicherungen, geschützt, solange das iPhone
/// gesperrt ist. Gelöscht beim Eintragen, beim Entfernen der Karte, mit „Alle Daten löschen“ und nach `maxAge` ohne Öffnen.
/// Nichts wird gesendet oder gezählt.
struct PendingStore {
    /// Zieltag und Mahlzeitenplatz eines Fotos (GP-0371); fehlt bei älteren Sicherungen und bei Fotos für heute.
    struct Target: Codable, Equatable {
        var day: Date
        var slotID: String?
    }

    struct Saved: Codable, Equatable {
        var id: UUID
        var started: Date
        var output: MealAnalysis
        var imageCount: Int
        var target: Target? = nil
        /// Nachprüfung 28.12. (N2): Zeitzone der Aufnahme; fehlt bei älteren Sicherungen.
        var zone: String? = nil
    }

    struct Loaded {
        var saved: Saved
        var jpegs: [Data]
    }

    /// Nach so langer Zeit ohne Öffnen fällt die Karte weg.
    static let maxAge: TimeInterval = 7 * 24 * 3600

    let folder: URL

    static let standard = PendingStore(
        folder: (FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                 ?? FileManager.default.temporaryDirectory).appendingPathComponent("PendingMeals", isDirectory: true)
    )

    private func entryFolder(_ id: UUID) -> URL { folder.appendingPathComponent(id.uuidString, isDirectory: true) }

    @discardableResult
    func save(id: UUID, started: Date, output: MealAnalysis, jpegs: [Data], target: Target? = nil, zone: String? = nil) -> Bool {
        let dir = entryFolder(id)
        do {
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            var root = folder
            var values = URLResourceValues()
            values.isExcludedFromBackup = true
            try? root.setResourceValues(values)
            for (index, jpeg) in jpegs.enumerated() {
                try jpeg.write(to: dir.appendingPathComponent("\(index).jpg"), options: [.atomic, .completeFileProtection])
            }
            let meta = Saved(id: id, started: started, output: output, imageCount: jpegs.count, target: target,
                             zone: zone)
            try JSONEncoder().encode(meta).write(to: dir.appendingPathComponent("meta.json"),
                                                  options: [.atomic, .completeFileProtection])
            return true
        } catch {
            remove(id)
            return false
        }
    }

    func remove(_ id: UUID) {
        try? FileManager.default.removeItem(at: entryFolder(id))
    }

    func removeAll() {
        try? FileManager.default.removeItem(at: folder)
    }

    /// Unlesbar heißt oft nur: Das iPhone ist gerade gesperrt. Dann bleibt der Ordner liegen, höchstens `maxAge` lang.
    private func removeIfOld(_ dir: URL, now: Date) {
        let attributes = try? FileManager.default.attributesOfItem(atPath: dir.path)
        guard let changed = attributes?[.modificationDate] as? Date, now.timeIntervalSince(changed) > Self.maxAge else { return }
        try? FileManager.default.removeItem(at: dir)
    }

    /// Alle gesicherten Auswertungen, älteste zuerst. Zu alte und halb geschriebene werden dabei gelöscht, unlesbare übergangen;
    /// `expired` zählt die zu alten (für einen ruhigen Hinweis).
    func load(now: Date = .now) -> (kept: [Loaded], expired: Int) {
        guard let dirs = try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil) else {
            return ([], 0)
        }
        var kept: [Loaded] = []
        var expired = 0
        for dir in dirs {
            let metaURL: URL = dir.appendingPathComponent("meta.json")
            guard FileManager.default.fileExists(atPath: metaURL.path) else {
                try? FileManager.default.removeItem(at: dir)
                continue
            }
            guard let data = try? Data(contentsOf: metaURL),
                  let meta = try? JSONDecoder().decode(Saved.self, from: data) else {
                removeIfOld(dir, now: now)
                continue
            }
            if now.timeIntervalSince(meta.started) > Self.maxAge {
                expired += 1
                try? FileManager.default.removeItem(at: dir)
                continue
            }
            let files: [URL] = (0..<meta.imageCount).map { dir.appendingPathComponent("\($0).jpg") }
            let jpegs: [Data] = files.compactMap { try? Data(contentsOf: $0) }
            guard !jpegs.isEmpty else {
                // Fotos da, aber gerade nicht lesbar: liegen lassen.
                let hasFiles: Bool = files.contains { FileManager.default.fileExists(atPath: $0.path) }
                if !hasFiles { try? FileManager.default.removeItem(at: dir) }
                continue
            }
            kept.append(Loaded(saved: meta, jpegs: jpegs))
        }
        return (kept.sorted { $0.saved.started < $1.saved.started }, expired)
    }
}
