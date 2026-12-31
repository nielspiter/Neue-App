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

    /// Hierhin kommt eine Datei, die sich nicht lesen ließ: Der nächste Stand soll sie nicht überschreiben.
    static func damagedURL(base: URL? = nil) -> URL {
        url(base: base).deletingLastPathComponent().appendingPathComponent("wiederwert-fotostapel-beschaedigt.json")
    }

    static func load(base: URL? = nil) -> [PhotoStack.Entry] {
        guard let data = try? Data(contentsOf: url(base: base)) else { return [] }
        if let entries = try? JSONDecoder().decode([PhotoStack.Entry].self, from: data) { return entries }
        try? FileManager.default.removeItem(at: damagedURL(base: base))
        try? FileManager.default.moveItem(at: url(base: base), to: damagedURL(base: base))
        return []
    }

    /// `false`: Es ließ sich nicht sichern (Speicher voll); der vorige Stand liegt unverändert da.
    @discardableResult
    static func save(_ entries: [PhotoStack.Entry], base: URL? = nil) -> Bool {
        let target = url(base: base)
        guard !entries.isEmpty else { clear(base: base); return true }
        try? FileManager.default.createDirectory(at: target.deletingLastPathComponent(), withIntermediateDirectories: true)
        var resource = target
        guard let data = try? JSONEncoder().encode(entries), (try? data.write(to: target, options: .atomic)) != nil else { return false }
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try? resource.setResourceValues(values)
        return true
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

    /// WW-0128: außerhalb des Hauptfadens speichern. WW-0150: mit `ticket` schreibt ein älterer Auftrag nie über einen neueren.
    /// `false`: Es ließ sich nicht sichern. Ein überholter Auftrag ist kein Fehler.
    @discardableResult
    static func saveInBackground(_ entries: [PhotoStack.Entry], ticket: Int? = nil, base: URL? = nil) async -> Bool {
        await Task.detached(priority: .utility) { () -> Bool in
            guard let ticket else { return PhotoStackStore.save(entries, base: base) }
            return PhotoStackStore.save(entries, ticket: ticket, base: base) || PhotoStackStore.isOutdated(ticket)
        }.value
    }

    // MARK: WW-0150: Reihenfolge der Schreibaufträge

    private static let order = NSLock()
    private static var issued = 0
    private static var written = 0

    /// Nummer für den nächsten Schreibauftrag, in der Reihenfolge, in der die Ansicht ihn auslöst.
    static func ticket() -> Int {
        order.lock(); defer { order.unlock() }
        issued += 1
        return issued
    }

    /// Schreibt nur, wenn kein neuerer Auftrag schon geschrieben hat. Leere Liste = Datei entfernen.
    /// Gibt zurück, ob geschrieben wurde.
    @discardableResult
    static func save(_ entries: [PhotoStack.Entry], ticket: Int, base: URL? = nil) -> Bool {
        order.lock(); defer { order.unlock() }
        guard ticket > written else { return false }
        written = ticket
        return save(entries, base: base)
    }

    private static func isOutdated(_ ticket: Int) -> Bool {
        order.lock(); defer { order.unlock() }
        return ticket < written
    }

    /// WW-0150: „Alle Daten löschen“: Datei weg, ältere Schreibaufträge verfallen, die offene Liste leert sich.
    static let clearedNotification = Notification.Name("wiederwert.photoStack.cleared")

    static func clearAll() {
        save([], ticket: ticket())
        try? FileManager.default.removeItem(at: damagedURL())
        NotificationCenter.default.post(name: clearedNotification, object: nil)
    }

    static func clear(base: URL? = nil) {
        try? FileManager.default.removeItem(at: url(base: base))
    }
}
