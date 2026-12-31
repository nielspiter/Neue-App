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
    /// Zeitzone der Kamera, wenn sie in der Datei steht.
    var zone: TimeZone?

    static let none = PhotoStamp()

    static func read(from data: Data, now: Date = .now, timeZone: TimeZone? = nil) -> PhotoStamp {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let all = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any] else { return .none }
        let exif = all[kCGImagePropertyExifDictionary] as? [CFString: Any] ?? [:]
        let gps = all[kCGImagePropertyGPSDictionary] as? [CFString: Any] ?? [:]
        let spot = place(latitude: gps[kCGImagePropertyGPSLatitude] as? Double, latitudeRef: gps[kCGImagePropertyGPSLatitudeRef] as? String,
                         longitude: gps[kCGImagePropertyGPSLongitude] as? Double, longitudeRef: gps[kCGImagePropertyGPSLongitudeRef] as? String)
        let offset = exif[kCGImagePropertyExifOffsetTimeOriginal] as? String
        let taken = date(original: exif[kCGImagePropertyExifDateTimeOriginal] as? String, offset: offset, now: now,
                         timeZone: timeZone ?? localZone(spot))
        return PhotoStamp(date: taken, place: spot, zone: taken == nil ? nil : zone(offset))
    }

    /// Ohne Zeitzone in der Datei zeigt die Kamera die Ortszeit am Wasser.
    static func localZone(_ place: Place?) -> TimeZone {
        guard let place, !WaterTime.isCentral(latitude: place.latitude, longitude: place.longitude) else { return WaterTime.calendar.timeZone }
        return .current
    }

    /// „+02:00“ oder „-05:30“ als Zeitzone (getestet).
    static func zone(_ offset: String?) -> TimeZone? {
        guard let offset, let sign = offset.first, sign == "+" || sign == "-" else { return nil }
        let parts = offset.dropFirst().split(separator: ":").compactMap { Int($0) }
        guard parts.count == 2, parts[0] <= 14, parts[1] < 60 else { return nil }
        let seconds = parts[0] * 3600 + parts[1] * 60
        return TimeZone(secondsFromGMT: sign == "-" ? -seconds : seconds)
    }

    /// „2026:06:01 07:30:00“, mit Zeitzone der Kamera, wenn sie dabeisteht. Unlesbares, eine Zeit in der Zukunft und eine nie gestellte
    /// Kamera-Uhr ergeben `nil`: dann fragt die App.
    static func date(original: String?, offset: String?, now: Date, timeZone: TimeZone = WaterTime.calendar.timeZone) -> Date? {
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

/// Merkt sich je Aufnahme, wann ihre erste Auswertung begann, also kurz nach dem Auslösen. Spätere Versuche mit demselben Foto ändern
/// daran nichts. Lag die App dazwischen länger im Hintergrund, ist offen, ob es noch dasselbe Foto ist: Dann fragt die App. Getestet.
final class ShotClock {
    enum Time: Equatable {
        case at(Date)
        case unsure
    }

    /// Begonnene Auswertung, zu der es noch kein Ergebnis und keinen Fehler gibt.
    private var started: Time?
    private var wasAway = false
    private var times: [UUID: Time] = [:]
    /// Zeit und eigene Worte einer Aufnahme, die ohne Netz scheiterte und jetzt in einem neuen Ablauf noch einmal ausgewertet wird.
    private var carried: Time?
    private var carriedNote: String?

    /// Der nächste Versuch gilt derselben Aufnahme, auch wenn der Kern ihr eine neue Kennung gibt.
    func repeats(_ time: Time?, note: String) {
        carried = time
        carriedNote = note
    }

    /// Die Worte gehen nur mit diesem einen Versuch mit, nie mit einem späteren anderen Foto.
    func takeNote() -> String? {
        defer { carriedNote = nil }
        return carriedNote
    }

    func analysisStarts(_ now: Date) {
        if let carried {
            started = carried
            self.carried = nil
        } else if wasAway, let started {
            // Der Kern wiederholt nach der Rückkehr still: Die Zeit des ersten Versuchs zählt.
            if case .at(let first) = started, CatchMoment.isNow(first, now) { self.started = .at(first) } else { self.started = .unsure }
        } else {
            started = .at(now)
        }
        wasAway = false
    }

    func leftApp() { if started != nil { wasAway = true } }

    /// Zeit der Aufnahme mit dieser Kennung (`ScanResult.captureID`, `ScanFailure.captureID`); `nil` = nie ausgewertet.
    func time(of capture: UUID) -> Time? {
        let time = times[capture] ?? started
        times[capture] = time
        started = nil
        wasAway = false
        return time
    }
}

/// Zeitpunkt des Fangs und woher er stammt. Reine Logik, getestet.
struct CatchMoment: Equatable {
    /// `open`: Die Zeit ist noch unbekannt, so lange lässt sich nichts speichern.
    /// `earlier`: mit der Kamera aufgenommen, aber erst später eingetragen. Die Zeit stimmt, der Ort von jetzt nicht mehr.
    enum Source { case camera, earlier, justNow, photo, user, open }

    var date: Date
    var source: Source

    /// Der Fang passiert gerade hier: Nur dann passen Standort und Wetter von jetzt zu ihm.
    var isHere: Bool { source == .camera || source == .justNow }
    var isOpen: Bool { source == .open }

    /// So lange nach der Aufnahme gelten Standort und Wetter von jetzt noch für den Fang.
    static let hereWindow: TimeInterval = 600
    static func isNow(_ date: Date, _ now: Date) -> Bool { (-60..<hereWindow).contains(now.timeIntervalSince(date)) }

    /// Beim Speichern: Wer am See öffnet und erst zuhause sichert, ist nicht mehr dort.
    func isHere(at now: Date) -> Bool { isHere && Self.isNow(date, now) }

    /// Bis zur Antwort rechnet die Karte mit heute, gespeichert wird das nie.
    static func open(_ now: Date) -> CatchMoment { CatchMoment(date: now, source: .open) }

    /// `nil`: Die Zeit ist unbekannt, die App muss fragen.
    static func known(_ origin: PhotoOrigin, now: Date, shot: ShotClock.Time? = nil) -> CatchMoment? {
        switch origin {
        case .camera:
            switch shot {
            case .unsure?: return nil
            case .at(let taken)?: return CatchMoment(date: taken, source: isNow(taken, now) ? .camera : .earlier)
            case nil: return CatchMoment(date: now, source: .camera)
            }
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

extension WaterTime {
    /// Uhr eines Fangs, der noch nicht gespeichert ist: Ort und Zeitzone aus dem Foto, sonst die Region.
    static func calendar(stamp: PhotoStamp?, date: Date, region: FishingRegion) -> Calendar {
        let place = stamp.flatMap { CatchMoment.place(from: $0, for: date) }
        let id = zoneID(latitude: place?.latitude, longitude: place?.longitude, region: region, there: (place == nil ? nil : stamp?.zone) ?? .current)
        return calendar(zoneID: id, latitude: place?.latitude, longitude: place?.longitude, region: region)
    }
}

extension Catch {
    func store(photoPlace: PhotoStamp.Place?, zone: TimeZone? = nil) {
        guard let photoPlace else { return }
        store(place: photoPlace.coordinate, zone: zone)
        placeFromPhoto = true
    }
}
