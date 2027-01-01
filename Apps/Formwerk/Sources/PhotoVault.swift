import Foundation
import ImageIO
import SwiftData
import UIKit

/// Eigener Ordner für die Check-in-Fotos. Nicht in der Foto-Mediathek, gesperrt, solange das iPhone gesperrt ist,
/// und nicht in der iPhone-Sicherung (außer der Nutzer schaltet das im Profil ein).
enum PhotoVault {
    static let backupKey = "formwerk.backup"

    static var support: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
    }

    static var folder: URL { support.appendingPathComponent("CheckInFotos", isDirectory: true) }
    static var storeFolder: URL { support.appendingPathComponent("Verlauf", isDirectory: true) }
    /// Zwischenspeicher der KI-Antworten im Kern (nur Text, höchstens 14 Tage).
    static var answerCache: URL { support.appendingPathComponent("PhotoCoreResults", isDirectory: true) }

    static var isInBackup: Bool { UserDefaults.standard.bool(forKey: backupKey) }

    static func save(_ data: Data, in folder: URL = PhotoVault.folder) throws -> String {
        try prepare(folder, protection: .complete)
        let name = UUID().uuidString + ".jpg"
        try data.write(to: folder.appendingPathComponent(name), options: [.atomic, .completeFileProtection])
        return name
    }

    static func load(_ name: String, in folder: URL = PhotoVault.folder) -> Data? {
        guard !name.isEmpty, !name.contains("/") else { return nil }
        return try? Data(contentsOf: folder.appendingPathComponent(name))
    }

    static func remove(_ names: [String], in folder: URL = PhotoVault.folder) {
        for name in names where !name.isEmpty && !name.contains("/") {
            try? FileManager.default.removeItem(at: folder.appendingPathComponent(name))
        }
    }

    static func removeAll(in folder: URL = PhotoVault.folder) {
        try? FileManager.default.removeItem(at: folder)
    }

    /// Ordner anlegen, sperren und aus der Sicherung nehmen (oder hinein, wenn gewünscht).
    static func prepare(_ folder: URL, protection: FileProtectionType, inBackup: Bool = PhotoVault.isInBackup) throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try? FileManager.default.setAttributes([.protectionKey: protection], ofItemAtPath: folder.path)
        var target = folder
        var values = URLResourceValues()
        values.isExcludedFromBackup = !inBackup
        try target.setResourceValues(values)
    }

    /// Nimmt Fotos und Verlauf in die iPhone-Sicherung auf oder heraus. `false`: ging nicht, dann gilt weiter die bisherige Wahl.
    @discardableResult
    static func applyBackupChoice(_ inBackup: Bool = PhotoVault.isInBackup, photos: URL = PhotoVault.folder,
                                  store: URL = PhotoVault.storeFolder) -> Bool {
        do {
            try prepare(photos, protection: .complete, inBackup: inBackup)
            try prepare(store, protection: .completeUnlessOpen, inBackup: inBackup)
            return true
        } catch {
            // Nicht nur die Hälfte umstellen.
            try? prepare(photos, protection: .complete, inBackup: !inBackup)
            return false
        }
    }

    /// Zwischendateien (Tabelle, Teilen-Bilder) und zwischengespeicherte KI-Antworten löschen.
    static func clearCaches() {
        try? FileManager.default.removeItem(at: answerCache)
        tidyAnswerCache()
        URLCache.shared.removeAllCachedResponses()
        clearTemporaryFiles()
    }

    /// Der Kern beachtet KI-Antworten nach 14 Tagen nicht mehr, lässt die Dateien aber liegen. Hier werden sie gelöscht,
    /// der Ordner gesperrt und aus der Sicherung genommen.
    static func tidyAnswerCache(now: Date = .now, in folder: URL = PhotoVault.answerCache) {
        let manager = FileManager.default
        // Auch leer anlegen: So liegt schon die erste Antwort in einem gesperrten Ordner außerhalb der Sicherung.
        try? prepare(folder, protection: .completeUnlessOpen, inBackup: false)
        let files = (try? manager.contentsOfDirectory(at: folder, includingPropertiesForKeys: [.contentModificationDateKey])) ?? []
        for file in files {
            let written = (try? file.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate ?? .distantPast
            if now.timeIntervalSince(written) >= 14 * 86_400 {
                try? manager.removeItem(at: file)
            } else {
                try? manager.setAttributes([.protectionKey: FileProtectionType.completeUnlessOpen], ofItemAtPath: file.path)
            }
        }
    }

    static func clearTemporaryFiles() {
        let manager = FileManager.default
        let files = (try? manager.contentsOfDirectory(at: manager.temporaryDirectory, includingPropertiesForKeys: nil)) ?? []
        let kinds = ["csv", "jpg", "jpeg", "png", "heic"]
        for file in files where kinds.contains(file.pathExtension.lowercased()) || file.lastPathComponent.hasPrefix(BackupArchive.fileName) {
            try? manager.removeItem(at: file)
        }
    }
}

/// Datenbank des Verlaufs im eigenen, gesperrten Ordner.
enum FormStore {
    static let fileName = "Formwerk.store"
    static let schema = Schema([CheckIn.self, Workout.self, BodyMeasure.self])

    /// `false` = Die Datenbank ließ sich nicht öffnen; die App läuft dann ohne zu speichern und sagt das.
    static func open() -> (container: ModelContainer, isPersistent: Bool) {
        do {
            try PhotoVault.prepare(PhotoVault.storeFolder, protection: .completeUnlessOpen)
            try moveOldStore()
            let configuration = ModelConfiguration(schema: schema, url: PhotoVault.storeFolder.appendingPathComponent(fileName))
            let container = try ModelContainer(for: schema, configurations: [configuration])
            protectFiles()
            return (container, true)
        } catch {
            let memory = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
            // Ohne Datei kann das Öffnen nur an einem Fehler im Datenmodell scheitern.
            // swiftlint:disable:next force_try
            return (try! ModelContainer(for: schema, configurations: [memory]), false)
        }
    }

    /// Frühere Fassungen legten die Datenbank offen in `Application Support` ab.
    /// Die Datenbank selbst zieht zuletzt um: Klappt etwas nicht, liegt sie noch am alten Platz, und der nächste Start macht weiter.
    /// Sonst entstünde am neuen Platz eine leere, und der alte Verlauf käme nie wieder.
    static func moveOldStore(from support: URL = PhotoVault.support, to folder: URL = PhotoVault.storeFolder) throws {
        let manager = FileManager.default
        guard manager.fileExists(atPath: support.appendingPathComponent("default.store").path),
              !manager.fileExists(atPath: folder.appendingPathComponent(fileName).path) else { return }
        // Zuerst die ausgelagerten Fotos und die Begleitdateien.
        let names: [(old: String, new: String)] = [(".default_SUPPORT", ".Formwerk_SUPPORT"), ("default.store-wal", fileName + "-wal"),
                                                   ("default.store-shm", fileName + "-shm"), ("default.store", fileName)]
        for name in names {
            let old = support.appendingPathComponent(name.old)
            guard manager.fileExists(atPath: old.path) else { continue }
            try manager.moveItem(at: old, to: folder.appendingPathComponent(name.new))
        }
    }

    private static func protectFiles() {
        let manager = FileManager.default
        let files = (try? manager.contentsOfDirectory(atPath: PhotoVault.storeFolder.path)) ?? []
        for file in files {
            try? manager.setAttributes([.protectionKey: FileProtectionType.completeUnlessOpen],
                                       ofItemAtPath: PhotoVault.storeFolder.appendingPathComponent(file).path)
        }
    }
}

/// Aufnahmedatum aus einem Foto der Mediathek (steht im Bild, keine Erlaubnis nötig).
enum PhotoDate {
    static func taken(_ data: Data) -> Date? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any] else { return nil }
        let exif = properties[kCGImagePropertyExifDictionary] as? [CFString: Any]
        let tiff = properties[kCGImagePropertyTIFFDictionary] as? [CFString: Any]
        let text = (exif?[kCGImagePropertyExifDateTimeOriginal] as? String) ?? (tiff?[kCGImagePropertyTIFFDateTime] as? String)
        return text.flatMap { parse($0) }
    }

    static func parse(_ text: String, now: Date = .now) -> Date? {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy:MM:dd HH:mm:ss"
        guard let date = formatter.date(from: text), date <= now else { return nil }
        return date
    }
}
