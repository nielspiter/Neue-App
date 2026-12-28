import CryptoKit
import Foundation

/// Speichert Ergebnisse je Foto auf dem iPhone. Gleiches Foto mit gleichen Angaben liefert so
/// dasselbe Ergebnis, statt jedes Mal neu geschätzt zu werden. Nichts davon verlässt das Gerät.
/// Antworten können Gesundheitsangaben enthalten: Nach `maxAge` werden sie gelöscht (beim Start der App und bei jedem Zugriff),
/// ebenso alle zusammen, wenn die Zustimmung zur Auswertung zurückgenommen wird oder die App ihre Daten löscht.
enum ResultCache {
    /// So viele Ergebnisse bleiben höchstens gespeichert.
    static let limit = 80
    /// Danach wird neu ausgewertet (Preise und Empfehlungen ändern sich mit der Zeit).
    static let maxAge: TimeInterval = 14 * 24 * 3600

    static var directory: URL? {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?
            .appendingPathComponent("PhotoCoreResults", isDirectory: true)
    }

    /// Fassung der App mit Build. Ein Update der App kann das Rezept, die Angaben oder deren Deutung ändern.
    static var appBuild: String {
        let info = Bundle.main.infoDictionary
        return "\(info?["CFBundleShortVersionString"] ?? "") (\(info?["CFBundleVersion"] ?? ""))"
    }

    /// Zuletzt gemeldete Fassung des Rezepts, z. B. "gainplate@8". Der Dienst nennt sie mit jeder Antwort; vorher kennt die App sie nicht.
    static func recipe(for appID: String) -> String { UserDefaults.standard.string(forKey: "core.recipe." + appID) ?? "" }

    static func noteRecipe(_ recipe: String?, for appID: String) {
        guard let recipe, recipe != self.recipe(for: appID) else { return }
        UserDefaults.standard.set(recipe, forKey: "core.recipe." + appID)
    }

    /// Fingerabdruck aus App, Fassung von App und Rezept, Sprache, Land, Angaben und den Fotos selbst.
    static func key(appID: String, build: String = appBuild, recipe: String = "", locale: String, region: String, context: [String: String], images: [Data]) -> String {
        var hasher = SHA256()
        let separator = Data([0])
        for part in ["v2", appID, build, recipe, locale, region] {
            hasher.update(data: Data(part.utf8))
            hasher.update(data: separator)
        }
        for name in context.keys.sorted() {
            hasher.update(data: Data(name.utf8))
            hasher.update(data: separator)
            hasher.update(data: Data((context[name] ?? "").utf8))
            hasher.update(data: separator)
        }
        for image in images {
            hasher.update(data: image)
            hasher.update(data: separator)
        }
        return hasher.finalize().map { String(format: "%02x", $0) }.joined()
    }

    static func load(_ key: String, now: Date = .now, in folder: URL? = directory) -> Data? {
        removeExpired(now: now, in: folder)
        guard let url = folder?.appendingPathComponent(key + ".json") else { return nil }
        guard let attributes = try? FileManager.default.attributesOfItem(atPath: url.path),
              let modified = attributes[.modificationDate] as? Date,
              now.timeIntervalSince(modified) < maxAge else { return nil }
        return try? Data(contentsOf: url)
    }

    static func store(_ data: Data, for key: String, in folder: URL? = directory) {
        guard let folder else { return }
        removeExpired(in: folder)
        let manager = FileManager.default
        try? manager.createDirectory(at: folder, withIntermediateDirectories: true)
        excludeFromBackup(folder)
        try? data.write(to: folder.appendingPathComponent(key + ".json"), options: .atomic)
        prune(in: folder)
    }

    /// Die Ergebnisse bleiben auf dem iPhone: Der Ordner kommt nicht in die Geräte-Sicherung, auch einer aus älteren Fassungen.
    private static func excludeFromBackup(_ folder: URL) {
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        var url = folder
        try? url.setResourceValues(values)
    }

    /// Löscht abgelaufene Antworten wirklich, statt sie nur nicht mehr zu benutzen. Nimmt auch einen Ordner aus älteren Fassungen aus der Sicherung.
    static func removeExpired(now: Date = .now, in folder: URL? = directory) {
        let manager = FileManager.default
        guard let folder, let files = try? manager.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil) else { return }
        excludeFromBackup(folder)
        for url in files {
            let modified = (try? manager.attributesOfItem(atPath: url.path))?[.modificationDate] as? Date
            if let modified, now.timeIntervalSince(modified) < maxAge { continue }
            try? manager.removeItem(at: url)
        }
    }

    static func clear(in folder: URL? = directory) {
        guard let folder else { return }
        try? FileManager.default.removeItem(at: folder)
    }

    /// Älteste Einträge löschen, wenn es zu viele werden.
    private static func prune(in folder: URL) {
        let manager = FileManager.default
        guard let files = try? manager.contentsOfDirectory(at: folder, includingPropertiesForKeys: [.contentModificationDateKey]),
              files.count > limit else { return }
        let dated = files.map { url -> (URL, Date) in
            let date = (try? url.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate ?? .distantPast
            return (url, date)
        }
        for (url, _) in dated.sorted(by: { $0.1 > $1.1 }).dropFirst(limit) {
            try? manager.removeItem(at: url)
        }
    }
}
