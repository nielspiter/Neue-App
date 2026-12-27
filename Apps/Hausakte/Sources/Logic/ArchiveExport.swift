import Foundation

/// Gesamt-Export: alle Papiere als ZIP, je Mappe ein Ordner, dazu ein Verzeichnis als Tabelle (CSV).
/// Entsteht nur auf dem iPhone und nur auf Tippen; verschickt oder gesichert wird die Datei vom Nutzer selbst.
enum ArchiveExport {
    enum ExportError: Error { case empty, zipFailed }

    struct Entry: Equatable {
        var doc: Doc
        /// Pfad in der ZIP, z. B. „01 Ausweise/Reisepass Jana.pdf“.
        var path: String
    }

    /// Dateinamen je Papier: lesbar, ohne verbotene Zeichen, Doppelte nummeriert.
    static func entries(for docs: [Doc], person: (UUID?) -> String?) -> [Entry] {
        var used = Set<String>()
        let sorted = docs.sorted { ($0.folder.number, $0.serial) < ($1.folder.number, $1.serial) }
        return sorted.map { doc in
            var name = doc.title
            if let p = person(doc.personID), !name.contains(p) { name += " " + p }
            let base = doc.folder.number + " " + clean(doc.folder.title) + "/" + clean(name)
            var path = base + ".pdf"
            var n = 2
            while !used.insert(path.lowercased()).inserted {
                path = base + " (\(n)).pdf"
                n += 1
            }
            return Entry(doc: doc, path: path)
        }
    }

    static func clean(_ name: String) -> String {
        let bad = CharacterSet(charactersIn: "/\\:*?\"<>|").union(.controlCharacters).union(.newlines)
        let joined = name.components(separatedBy: bad).joined(separator: "-").trimmingCharacters(in: CharacterSet(charactersIn: " ."))
        return joined.isEmpty ? "PDF" : String(joined.prefix(80))
    }

    /// Verzeichnis als CSV mit Semikolon und BOM, damit Excel Umlaute und Spalten richtig zeigt.
    static func csv(_ entries: [Entry], person: (UUID?) -> String?) -> String {
        func cell(_ s: String) -> String { "\"" + s.replacingOccurrences(of: "\"", with: "\"\"") + "\"" }
        let head = [T("filing.titlePlaceholder"), T("filing.kind"), T("filing.folder"), T("filing.person"), T("export.filed"),
                    T("filing.deadline"), T("deadline.date"), "PDF"]
        let rows = entries.map { e -> [String] in
            let d = e.doc
            return [d.title, d.kind.title, d.folder.title, person(d.personID) ?? T("person.household"), d.created.numeric,
                    d.deadline?.kind.label ?? "", d.deadline?.date.numeric ?? "", e.path]
        }
        return "\u{FEFF}" + ([head] + rows).map { $0.map(cell).joined(separator: ";") }.joined(separator: "\r\n") + "\r\n"
    }

    /// Baut die ZIP im Zwischenspeicher und liefert ihren Ort. Fehlt auch nur eine PDF, scheitert der Export laut.
    static func build(docs: [Doc], people: [Person], date: Date = .now, pdfURL: (Doc) -> URL) throws -> URL {
        guard !docs.isEmpty else { throw ExportError.empty }
        let fm = FileManager.default
        clear()
        let day = Calendar.current.dateComponents([.year, .month, .day], from: date)
        let name = AppBrand.displayName + String(format: " %04d-%02d-%02d", day.year ?? 0, day.month ?? 0, day.day ?? 0)
        let folder = workDirectory.appendingPathComponent(name, isDirectory: true)
        try fm.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? fm.removeItem(at: folder) }

        let person: (UUID?) -> String? = { id in people.first { $0.id == id }?.name }
        let list = entries(for: docs, person: person)
        for entry in list {
            let target = folder.appendingPathComponent(entry.path)
            try fm.createDirectory(at: target.deletingLastPathComponent(), withIntermediateDirectories: true)
            try fm.copyItem(at: pdfURL(entry.doc), to: target)
        }
        try Data(csv(list, person: person).utf8).write(to: folder.appendingPathComponent(clean(T("export.index")) + ".csv"))

        // Das System packt einen Ordner beim „Hochladen“ als ZIP; die Datei gilt nur innerhalb des Blocks.
        let zip = workDirectory.appendingPathComponent(name + ".zip")
        var coordinatorError: NSError?
        var copyError: Error?
        NSFileCoordinator().coordinate(readingItemAt: folder, options: .forUploading, error: &coordinatorError) { packed in
            do { try fm.copyItem(at: packed, to: zip) } catch { copyError = error }
        }
        if let error = coordinatorError ?? copyError { throw error }
        guard fm.fileExists(atPath: zip.path) else { throw ExportError.zipFailed }
        try? fm.setAttributes([.protectionKey: FileProtectionType.completeUnlessOpen], ofItemAtPath: zip.path)
        return zip
    }

    static var workDirectory: URL { FileManager.default.temporaryDirectory.appendingPathComponent("Export", isDirectory: true) }

    /// Nach dem Teilen aufräumen: Die Papiere liegen dann nicht doppelt auf dem iPhone.
    static func clear() { try? FileManager.default.removeItem(at: workDirectory) }
}

/// Alles, was Folenda neben der Akte auf dem iPhone anlegt: Dateien zum Teilen, eingelesene Seiten, Vorschaubilder.
@MainActor
enum Cleanup {
    /// Kopien zum Teilen (Export, Notfallmappe) aus dem Zwischenspeicher entfernen, auch solche aus älteren Fassungen.
    static func sharedCopies(in directory: URL = FileManager.default.temporaryDirectory) {
        ArchiveExport.clear()
        EmergencyBinder.clear()
        let files = (try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)) ?? []
        for file in files where ["pdf", "zip"].contains(file.pathExtension.lowercased()) { try? FileManager.default.removeItem(at: file) }
    }

    /// „Alle Daten löschen“: Papiere, Verzeichnis samt Kopien, Zwischenspeicher, Erinnerungen (geplant und schon zugestellt) und Einstellungen.
    /// `false`, wenn sich nicht alles löschen ließ.
    static func eraseEverything(store: DocStore, defaults: UserDefaults = .standard, inbox: URL = ScanInbox.directory,
                                center: ReminderCenter = SystemReminderCenter()) async -> Bool {
        let gone = store.wipe()
        sharedCopies()
        ScanInbox.clear(in: inbox)
        PageThumbs.clear()
        QuoteLocator.clear()
        await ReminderPlanner.forgetAll(center: center, defaults: defaults)
        // Ließ sich nicht alles löschen, erinnert Folenda an das, was noch da ist.
        if gone { Prefs.reset(defaults) } else { await ReminderPlanner.refresh(store: store, center: center, defaults: defaults) }
        return gone
    }
}
