import Foundation

/// Der Ort, für den Himmelsbogen und Himmel gerechnet werden: der zuletzt bekannte Standort (auf 0,1° gerundet, nur auf dem iPhone),
/// sonst der Geburtsort – und dann auch in dessen Ortszeit, mit Namen, damit niemand den falschen Himmel für seinen hält.
struct SkyPlace: Equatable {
    var latitude: Double
    var longitude: Double
    var timeZone: TimeZone
    /// Name des Geburtsorts; nil = eigener Standort.
    var birthPlace: String?
    var isHere: Bool { birthPlace == nil }

    static let latKey = "sky.lastLat", lonKey = "sky.lastLon"

    static func remember(latitude: Double, longitude: Double, defaults: UserDefaults = .standard) {
        defaults.set((latitude * 10).rounded() / 10, forKey: latKey)
        defaults.set((longitude * 10).rounded() / 10, forKey: lonKey)
    }

    static func forget(defaults: UserDefaults = .standard) {
        defaults.removeObject(forKey: latKey)
        defaults.removeObject(forKey: lonKey)
    }

    /// nil, wenn weder Standort noch Geburtsort bekannt sind (dann zeigt die App keinen erfundenen Himmel).
    static func current(birth: BirthData?, defaults: UserDefaults = .standard) -> SkyPlace? {
        if let lat = defaults.object(forKey: latKey) as? Double, let lon = defaults.object(forKey: lonKey) as? Double {
            return SkyPlace(latitude: lat, longitude: lon, timeZone: .current, birthPlace: nil)
        }
        guard let birth else { return nil }
        return SkyPlace(latitude: birth.latitude, longitude: birth.longitude,
                        timeZone: TimeZone(identifier: birth.timeZoneID) ?? .current, birthPlace: birth.placeName)
    }
}
