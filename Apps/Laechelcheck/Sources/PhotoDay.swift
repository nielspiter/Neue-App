import Foundation
import ImageIO
import Observation
import PhotosUI
import SwiftUI
import PhotoCore

/// Aufnahmetag des Fotos, damit alte Lächel-Fotos an der richtigen Stelle im Verlauf liegen. Bei einem Foto aus der Mediathek
/// wird er auf dem iPhone aus der Bilddatei gelesen und nicht mitgeschickt. Ist er nicht bekannt, fragt `PhotoDayPage`:
/// etwa ohne Datum in der Datei oder ohne Kamera-Erlaubnis, denn dann zeigt der Kern seine eigene Seite und gibt nur das Bild weiter.
@MainActor
@Observable
final class PhotoDay {
    enum Origin: Equatable {
        case unknown, today
        case day(Date)
    }

    private(set) var origin: Origin = .unknown
    @ObservationIgnored private var reading: Task<Void, Never>?

    func reset() {
        reading?.cancel()
        reading = nil
        origin = .unknown
    }

    /// Gerade mit der Kamera aufgenommen.
    func shoot() {
        reset()
        origin = .today
    }

    func set(_ date: Date, calendar: Calendar = TextLanguage.calendar) {
        origin = calendar.isDateInToday(date) ? .today : .day(date)
    }

    func read(_ item: PhotosPickerItem) {
        reset()
        reading = Task {
            guard let data = try? await item.loadTransferable(type: Data.self), !Task.isCancelled,
                  let date = Self.taken(in: data) else { return }
            set(date)
        }
    }

    /// Aufnahmezeitpunkt aus der Bilddatei. `nil` ohne Datum und bei einer falsch gestellten Kamera-Uhr.
    nonisolated static func taken(in data: Data, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Date? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let info = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [String: Any],
              let exif = info[kCGImagePropertyExifDictionary as String] as? [String: Any],
              let text = exif[kCGImagePropertyExifDateTimeOriginal as String] as? String else { return nil }
        return taken(at: text, now: now, calendar: calendar)
    }

    /// „2026:03:14 09:26:53“ in der Zeitzone des iPhones.
    nonisolated static func taken(at text: String, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Date? {
        let format = DateFormatter()
        format.locale = Locale(identifier: "en_US_POSIX")
        format.calendar = Calendar(identifier: .gregorian)
        format.timeZone = calendar.timeZone
        format.dateFormat = "yyyy:MM:dd HH:mm:ss"
        guard let date = format.date(from: text), let oldest = Self.oldest(now: now, calendar: calendar),
              let tomorrow = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)),
              date > oldest, date < tomorrow else { return nil }
        return date
    }

    /// Älter ist kein Handyfoto, eher eine falsch gestellte Uhr.
    nonisolated static func oldest(now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Date? {
        calendar.date(byAdding: .year, value: -20, to: now)
    }
}
