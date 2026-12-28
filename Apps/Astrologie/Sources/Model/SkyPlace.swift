import Foundation

/// Der Ort, für den Himmelsbogen und Himmel gerechnet werden: der eigene Standort (auf 0,1° gerundet, nur auf dem iPhone), sonst der
/// Geburtsort. Ein älterer Standort heißt „letzter Standort“ und behält seine eigene Ortszeit; nichts davon wird stillschweigend für
/// den Himmel von jetzt und hier ausgegeben.
struct SkyPlace: Equatable {
    var latitude: Double
    var longitude: Double
    var timeZone: TimeZone
    /// Name des Geburtsorts; nil = Standort.
    var birthPlace: String?
    /// Gesetzt, wenn der Standort nicht mehr aktuell ist: Zeitpunkt, zu dem er bestimmt wurde.
    var lastSeen: Date?
    var isHere: Bool { birthPlace == nil && lastSeen == nil }

    static let latKey = "sky.lastLat", lonKey = "sky.lastLon", zoneKey = "sky.lastZone", dateKey = "sky.lastDate"
    static let keys = [latKey, lonKey, zoneKey, dateKey]
    /// So lange gilt ein Standort als aktuell, solange auch die Zeitzone des iPhones dieselbe ist.
    static let freshFor: TimeInterval = 12 * 3600

    static func remember(latitude: Double, longitude: Double, defaults: UserDefaults = .standard, now: Date = .now, zone: TimeZone = .current) {
        defaults.set((latitude * 10).rounded() / 10, forKey: latKey)
        defaults.set((longitude * 10).rounded() / 10, forKey: lonKey)
        defaults.set(zone.identifier, forKey: zoneKey)
        defaults.set(now.timeIntervalSince1970, forKey: dateKey)
    }

    static func forget(defaults: UserDefaults = .standard) {
        for key in keys { defaults.removeObject(forKey: key) }
    }

    /// nil, wenn weder Standort noch Geburtsort bekannt sind (dann zeigt die App keinen erfundenen Himmel).
    /// Standorte aus älteren Fassungen haben weder Zeitzone noch Zeitpunkt: Dann gilt der Geburtsort, bis ein neuer Standort da ist.
    static func current(birth: BirthData?, defaults: UserDefaults = .standard, now: Date = .now, zone: TimeZone = .current) -> SkyPlace? {
        if let lat = defaults.object(forKey: latKey) as? Double, let lon = defaults.object(forKey: lonKey) as? Double,
           let id = defaults.string(forKey: zoneKey), let known = TimeZone(identifier: id), let seconds = defaults.object(forKey: dateKey) as? Double {
            let seen = Date(timeIntervalSince1970: seconds)
            let isCurrent = known.identifier == zone.identifier && abs(now.timeIntervalSince(seen)) < freshFor
            return SkyPlace(latitude: lat, longitude: lon, timeZone: known, birthPlace: nil, lastSeen: isCurrent ? nil : seen)
        }
        guard let birth, birth.hasPlace else { return nil }
        return SkyPlace(latitude: birth.latitude, longitude: birth.longitude,
                        timeZone: TimeZone(identifier: birth.timeZoneID) ?? .current, birthPlace: birth.placeName)
    }

    /// Name im Kopf von „Himmel“: Geburtsort, „Dein Standort“ oder, wenn er nicht mehr aktuell ist, „Letzter Standort“.
    var title: String { birthPlace ?? T(isHere ? "sky.here" : "sky.here.last") }

    /// Hinweis, für welchen Ort und welche Ortszeit gerechnet wird; nil beim aktuellen Standort.
    var note: String? {
        if let birthPlace { return T("arc.birthplace", birthPlace) }
        return lastSeen.map { T("sky.last", DateText.shortDay($0)) }
    }
}
