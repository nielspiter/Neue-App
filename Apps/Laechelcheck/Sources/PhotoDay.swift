import Foundation
import ImageIO
import Observation
import PhotosUI
import SwiftUI

/// Aufnahmetag eines Fotos aus der Mediathek, damit alte Lächel-Fotos an der richtigen Stelle im Verlauf liegen.
/// Gelesen wird auf dem iPhone aus der Bilddatei; der Tag wird nicht mitgeschickt.
@MainActor
@Observable
final class PhotoDay {
    /// `nil` = Foto von heute, aus der Kamera oder ohne Datum in der Datei.
    private(set) var day: Date?
    @ObservationIgnored private var reading: Task<Void, Never>?

    func reset() {
        reading?.cancel()
        reading = nil
        day = nil
    }

    func read(_ item: PhotosPickerItem) {
        reset()
        reading = Task {
            guard let data = try? await item.loadTransferable(type: Data.self), !Task.isCancelled else { return }
            day = Self.taken(in: data)
        }
    }

    /// Aufnahmezeitpunkt aus der Bilddatei. `nil` ohne Datum, bei einem Foto von heute und bei einer falsch gestellten Kamera-Uhr.
    nonisolated static func taken(in data: Data, now: Date = .now, calendar: Calendar = .current) -> Date? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let info = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [String: Any],
              let exif = info[kCGImagePropertyExifDictionary as String] as? [String: Any],
              let text = exif[kCGImagePropertyExifDateTimeOriginal as String] as? String else { return nil }
        return taken(at: text, now: now, calendar: calendar)
    }

    /// „2026:03:14 09:26:53“ in der Zeitzone des iPhones.
    nonisolated static func taken(at text: String, now: Date = .now, calendar: Calendar = .current) -> Date? {
        let format = DateFormatter()
        format.locale = Locale(identifier: "en_US_POSIX")
        format.calendar = Calendar(identifier: .gregorian)
        format.timeZone = calendar.timeZone
        format.dateFormat = "yyyy:MM:dd HH:mm:ss"
        guard let date = format.date(from: text), let oldest = calendar.date(byAdding: .year, value: -20, to: now),
              date > oldest, date < calendar.startOfDay(for: now) else { return nil }
        return date
    }
}
