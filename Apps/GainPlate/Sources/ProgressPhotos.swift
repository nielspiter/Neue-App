import Foundation
import SwiftData

/// Fortschrittsfoto (Körper), nur auf dem iPhone. Das Bild liegt als Datei im App-Ordner, der Eintrag merkt sich Datum,
/// Dateiname und Winkel. Es geht nie zur Auswertung und wird nirgends hin gesendet.
@Model
final class ProgressPhoto {
    var date: Date = Date()
    var fileName: String = ""
    /// Paket P6 (Nr. 31): Winkel als Rohwert von `ProgressPhotoAngle`. Fotos von vor P6 haben keinen gespeicherten
    /// Winkel; der Speicher setzt beim Öffnen die Vorgabe „front“ (vorne), unbekannte Werte lesen sich ebenfalls als vorne.
    var angle: String = "front"

    init(date: Date = .now, fileName: String, angle: ProgressPhotoAngle = .front) {
        self.date = date
        self.fileName = fileName
        self.angle = angle.rawValue
    }
}

/// Paket P6 (Nr. 31): aus welchem Winkel ein Fortschrittsfoto gemacht ist. Verglichen wird nur innerhalb eines Winkels.
enum ProgressPhotoAngle: String, CaseIterable, Identifiable, Codable {
    case front, side, back

    var id: String { rawValue }

    /// Gespeicherter Rohwert, rückwärtsverträglich: leer, fehlend oder unbekannt heißt „vorne“.
    init(stored: String?) {
        self = stored.flatMap { ProgressPhotoAngle(rawValue: $0) } ?? .front
    }

    var title: String {
        switch self {
        case .front: return T("p6.angle.front")
        case .side: return T("p6.angle.side")
        case .back: return T("p6.angle.back")
        }
    }
}

extension ProgressPhoto {
    /// Winkel als Auswahl; liest alte oder unbekannte Werte als vorne.
    var photoAngle: ProgressPhotoAngle {
        get { ProgressPhotoAngle(stored: angle) }
        set { angle = newValue.rawValue }
    }
}

/// Paket P6 (Nr. 31): Galerie je Winkel. Reine Rechnungen, damit Tests sie ohne Ansicht prüfen.
enum ProgressPhotoGallery {
    /// Fotos eines Winkels, ältestes zuerst.
    static func photos<Photo>(_ all: [Photo], angle: ProgressPhotoAngle, angleOf: (Photo) -> ProgressPhotoAngle,
                              date: (Photo) -> Date) -> [Photo] {
        all.filter { angleOf($0) == angle }.sorted { date($0) < date($1) }
    }

    /// Anzahl Fotos je Winkel (jeder Winkel kommt vor, auch mit 0).
    static func counts<Photo>(_ all: [Photo], angleOf: (Photo) -> ProgressPhotoAngle) -> [ProgressPhotoAngle: Int] {
        var out: [ProgressPhotoAngle: Int] = [:]
        for angle in ProgressPhotoAngle.allCases { out[angle] = 0 }
        for photo in all { out[angleOf(photo), default: 0] += 1 }
        return out
    }

    /// Winkel, der ohne eigene Wahl gezeigt wird: vorne, wenn es dort Fotos gibt, sonst der erste Winkel mit Fotos.
    static func defaultAngle<Photo>(_ all: [Photo], angleOf: (Photo) -> ProgressPhotoAngle) -> ProgressPhotoAngle {
        let perAngle: [ProgressPhotoAngle: Int] = Self.counts(all, angleOf: angleOf)
        return ProgressPhotoAngle.allCases.first { (perAngle[$0] ?? 0) > 0 } ?? .front
    }

    /// Erstes und neuestes Foto desselben Winkels für den Vergleich; `nil` bei weniger als zwei Fotos in diesem Winkel.
    static func comparePair<Photo>(_ all: [Photo], angle: ProgressPhotoAngle, angleOf: (Photo) -> ProgressPhotoAngle,
                                   date: (Photo) -> Date) -> (first: Photo, last: Photo)? {
        let list = photos(all, angle: angle, angleOf: angleOf, date: date)
        guard list.count > 1, let first = list.first, let last = list.last else { return nil }
        return (first, last)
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

    static func isPlain(_ name: String) -> Bool { !name.isEmpty && !name.contains("/") && !name.hasPrefix(".") }

    /// Namen aller Fotos im Ordner.
    func names() -> Set<String> {
        Set((try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? [])
    }

    /// Schreibt ein Bild unter festem Namen (Einlesen einer Sicherung, G-28). Nur einfache Dateinamen, keine Pfade.
    @discardableResult
    func write(_ jpeg: Data, named name: String) -> Bool {
        guard Self.isPlain(name) else { return false }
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
    static func weeks(from first: Date, to last: Date, calendar: Calendar = .app) -> Int {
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
