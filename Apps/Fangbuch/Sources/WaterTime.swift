import Foundation
import PhotoCore

/// Ortszeit des Gewässers. Uhrzeiten, Nachtflächen, Beißzeiten, Angeltage und Schonzeiten rechnen alle damit und nie mit der Zeitzone, in der
/// das iPhone gerade steht: Der Fang vom Morgen am Regen bleibt auch in New York ein Fang vom Morgen. Reine Logik, getestet.
enum WaterTime {
    /// Deutschland, Österreich und die Schweiz haben dieselbe Uhr, mit Sommerzeit. Nach ihr rechnen auch die Schonzeiten (`RuleCheck`).
    static let central: Calendar = calendar(TimeZone(identifier: "Europe/Berlin") ?? .current)

    static func calendar(_ zone: TimeZone) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = .current
        calendar.timeZone = zone
        return calendar
    }

    /// Uhr einer Region. Ohne Region ist die Uhr des iPhones das Beste, was wir wissen.
    static func calendar(for region: FishingRegion, device: TimeZone = .current) -> Calendar {
        region == .other ? calendar(device) : central
    }

    /// Uhr für „heute“ und „jetzt“: die der gewählten Region.
    static var calendar: Calendar { calendar(for: AnglerProfile(answers: OnboardingStore.load()).region) }

    /// Liegt der Ort in dem Gebiet um Deutschland, Österreich und die Schweiz, in dem überall dieselbe Uhr gilt?
    static func isCentral(latitude: Double, longitude: Double) -> Bool {
        (45.7...55.2).contains(latitude) && (3.5...17.3).contains(longitude)
    }

    /// Was am Fang gemerkt wird: leer, wenn seine Uhr schon aus Ort oder Region folgt, sonst die Zeitzone dort. `there` ist die Zeitzone des
    /// Fotos, sonst die des iPhones, das am Wasser dabei war.
    static func zoneID(latitude: Double?, longitude: Double?, region: FishingRegion, there: TimeZone = .current) -> String {
        if let latitude, let longitude { return isCentral(latitude: latitude, longitude: longitude) ? "" : there.identifier }
        return region == .other ? there.identifier : ""
    }

    /// Uhr eines Fangs. Ein Fang aus einer älteren Fassung ohne Region und ohne Ort hat nur die des iPhones.
    static func calendar(zoneID: String, latitude: Double?, longitude: Double?, region: FishingRegion, device: TimeZone = .current) -> Calendar {
        if let zone = TimeZone(identifier: zoneID) { return calendar(zone) }
        if let latitude, let longitude, isCentral(latitude: latitude, longitude: longitude) { return central }
        return calendar(for: region, device: device)
    }
}

extension Date.FormatStyle {
    /// Schreibt Tag und Uhrzeit in der Ortszeit des Gewässers, immer gregorianisch: Ohne eigenen Kalender nähme iOS den des iPhones.
    func local(_ calendar: Calendar) -> Date.FormatStyle {
        var style = self
        style.calendar = FangLanguage.calendar(device: calendar)
        style.timeZone = calendar.timeZone
        return style
    }
}
