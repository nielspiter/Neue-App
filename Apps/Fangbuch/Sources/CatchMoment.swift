import CoreLocation
import ImageIO
import UIKit

/// Was in einer Bilddatei über die Aufnahme steht: Zeit und ungefährer Ort. Wird nur auf dem iPhone gelesen, nichts davon wird verschickt.
struct PhotoStamp: Equatable {
    struct Place: Equatable {
        let latitude: Double
        let longitude: Double
        var coordinate: CLLocationCoordinate2D { CLLocationCoordinate2D(latitude: latitude, longitude: longitude) }
    }

    var date: Date?
    /// Auf etwa einen Kilometer gerundet wie jeder Ort der App.
    var place: Place?

    static let none = PhotoStamp()

    static func read(from data: Data, now: Date = .now, timeZone: TimeZone = .current) -> PhotoStamp {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let all = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any] else { return .none }
        let exif = all[kCGImagePropertyExifDictionary] as? [CFString: Any] ?? [:]
        let gps = all[kCGImagePropertyGPSDictionary] as? [CFString: Any] ?? [:]
        return PhotoStamp(
            date: date(original: exif[kCGImagePropertyExifDateTimeOriginal] as? String,
                       offset: exif[kCGImagePropertyExifOffsetTimeOriginal] as? String, now: now, timeZone: timeZone),
            place: place(latitude: gps[kCGImagePropertyGPSLatitude] as? Double, latitudeRef: gps[kCGImagePropertyGPSLatitudeRef] as? String,
                         longitude: gps[kCGImagePropertyGPSLongitude] as? Double, longitudeRef: gps[kCGImagePropertyGPSLongitudeRef] as? String))
    }

    /// „2026:06:01 07:30:00“, mit Zeitzone der Kamera, wenn sie dabeisteht. Unlesbares, eine Zeit in der Zukunft und eine nie gestellte
    /// Kamera-Uhr ergeben `nil`: dann fragt die App.
    static func date(original: String?, offset: String?, now: Date, timeZone: TimeZone = .current) -> Date? {
        guard let original else { return nil }
        let format = DateFormatter()
        format.locale = Locale(identifier: "en_US_POSIX")
        format.calendar = Calendar(identifier: .gregorian)
        format.timeZone = timeZone
        format.isLenient = false
        var found: Date?
        if let offset, !offset.isEmpty {
            format.dateFormat = "yyyy:MM:dd HH:mm:ssxxx"
            found = format.date(from: original + offset)
        }
        if found == nil {
            format.dateFormat = "yyyy:MM:dd HH:mm:ss"
            found = format.date(from: original)
        }
        guard let found, found <= now.addingTimeInterval(60), found.timeIntervalSince1970 > 978_307_200 else { return nil }
        return min(found, now)
    }

    static func place(latitude: Double?, latitudeRef: String?, longitude: Double?, longitudeRef: String?) -> Place? {
        guard let latitude, let longitude, abs(latitude) <= 90, abs(longitude) <= 180, latitude != 0 || longitude != 0 else { return nil }
        let rounded = CatchWeather.rounded(CLLocationCoordinate2D(latitude: latitudeRef == "S" ? -abs(latitude) : latitude,
                                                                 longitude: longitudeRef == "W" ? -abs(longitude) : longitude))
        return Place(latitude: rounded.latitude, longitude: rounded.longitude)
    }
}

/// Woher das ausgewertete Foto kommt. Reine Logik, getestet.
enum PhotoOrigin: Equatable {
    case camera
    case library(PhotoStamp)

    /// Das eigene Foto aus „Foto aus der Mediathek“ bringt seine Aufnahmezeit mit. Den Mediathek-Knopf der Kamera erkennt man daran, dass
    /// das Bild schon verkleinert und aufgerichtet ist; seine Aufnahmezeit ist verloren, darum fragt die App. Im Zweifel fragt sie lieber.
    static func of(_ image: UIImage, picked: LibraryPhoto?, isShot: Bool) -> PhotoOrigin {
        if let picked, picked.image === image { return .library(picked.stamp) }
        if isShot { return .camera }
        let side = max(image.size.width, image.size.height) * image.scale
        return image.imageOrientation == .up && side <= 2048 ? .library(.none) : .camera
    }
}

/// Foto aus der Mediathek mit dem, was in der Datei stand.
struct LibraryPhoto: Identifiable {
    let id = UUID()
    let image: UIImage
    let stamp: PhotoStamp
}

/// Zeitpunkt des Fangs und woher er stammt. Reine Logik, getestet.
struct CatchMoment: Equatable {
    enum Source { case camera, justNow, photo, user }

    var date: Date
    var source: Source

    /// Der Fang passiert gerade hier: Nur dann passen Standort und Wetter von jetzt zu ihm.
    var isHere: Bool { source == .camera || source == .justNow }

    /// `nil`: Die Zeit ist unbekannt, die App muss fragen.
    static func known(_ origin: PhotoOrigin, now: Date) -> CatchMoment? {
        switch origin {
        case .camera: return CatchMoment(date: now, source: .camera)
        case .library(let stamp): return stamp.date.map { CatchMoment(date: $0, source: .photo) }
        }
    }

    /// Ort aus dem Foto, wenn er zum Fang gehört: Liegt der Fang laut Nutzer mehr als zwei Stunden neben der Aufnahmezeit, zeigt das Foto
    /// womöglich einen anderen Ort.
    static func place(from stamp: PhotoStamp, for date: Date) -> PhotoStamp.Place? {
        if let taken = stamp.date, abs(taken.timeIntervalSince(date)) >= CatchWeather.freshWindow { return nil }
        return stamp.place
    }
}

extension Catch {
    func store(photoPlace: PhotoStamp.Place?) {
        guard let photoPlace else { return }
        store(place: photoPlace.coordinate)
        placeFromPhoto = true
    }
}
