import Foundation
import SwiftData

/// Fortschrittsfoto (Körper), nur auf dem iPhone. Das Bild liegt als Datei im App-Ordner, der Eintrag merkt sich Datum
/// und Dateiname. Es geht nie zur Auswertung und wird nirgends hin gesendet.
@Model
final class ProgressPhoto {
    var date: Date = Date()
    var fileName: String = ""

    init(date: Date = .now, fileName: String) {
        self.date = date
        self.fileName = fileName
    }
}

/// Dateien der Fortschrittsfotos im Ordner „Application Support/ProgressPhotos“ der App, geschützt, solange das iPhone gesperrt ist.
struct ProgressPhotoFiles {
    let folder: URL

    static let standard = ProgressPhotoFiles(
        folder: (FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                 ?? FileManager.default.temporaryDirectory).appendingPathComponent("ProgressPhotos", isDirectory: true)
    )

    /// Speichert das Bild und liefert den Dateinamen; `nil`, wenn das Schreiben scheitert.
    func save(_ jpeg: Data) -> String? {
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            let name = UUID().uuidString + ".jpg"
            try jpeg.write(to: folder.appendingPathComponent(name), options: [.atomic, .completeFileProtection])
            return name
        } catch {
            return nil
        }
    }

    /// Schreibt ein Bild unter festem Namen (Einlesen einer Sicherung, G-28). Nur einfache Dateinamen, keine Pfade.
    @discardableResult
    func write(_ jpeg: Data, named name: String) -> Bool {
        guard !name.isEmpty, !name.contains("/"), !name.hasPrefix(".") else { return false }
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try jpeg.write(to: folder.appendingPathComponent(name), options: [.atomic, .completeFileProtection])
            return true
        } catch {
            return false
        }
    }

    func load(_ name: String) -> Data? {
        guard !name.isEmpty else { return nil }
        return try? Data(contentsOf: folder.appendingPathComponent(name))
    }

    func remove(_ name: String) {
        guard !name.isEmpty else { return }
        try? FileManager.default.removeItem(at: folder.appendingPathComponent(name))
    }

    func removeAll() {
        try? FileManager.default.removeItem(at: folder)
    }
}

/// Vergleich erstes gegen letztes Foto: wie viel Zeit liegt dazwischen und was sagte die Waage dazu.
enum ProgressPhotoCompare {
    /// Wochen zwischen zwei Fotos, auf ganze Wochen gerundet (27 Tage sind „etwa 4 Wochen“, nicht 3).
    static func weeks(from first: Date, to last: Date, calendar: Calendar = .current) -> Int {
        (max(calendar.dateComponents([.day], from: calendar.startOfDay(for: first), to: calendar.startOfDay(for: last)).day ?? 0, 0) + 3) / 7
    }

    /// Gewicht, das dem Datum am nächsten liegt (höchstens 7 Tage daneben), sonst `nil`.
    static func weight(near date: Date, in weights: [(date: Date, kg: Double)]) -> Double? {
        weights
            .filter { abs($0.date.timeIntervalSince(date)) <= 7 * 86_400 }
            .min { abs($0.date.timeIntervalSince(date)) < abs($1.date.timeIntervalSince(date)) }?
            .kg
    }
}
