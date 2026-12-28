import CoreLocation
import Foundation

/// Sonnenauf- und -untergang, auf dem iPhone gerechnet (Näherung der NOAA, auf wenige Minuten genau). Kein Netz, kein Standort:
/// Als Ort dient der gerundete Ort des letzten Fangs, sonst die Mitte des Bundeslands. Reine Logik, getestet.
enum SunTimes {
    /// Stunden des Tages (0 bis 24) in der Zeitzone des Kalenders; `nil`, wenn die Sonne nicht auf- oder untergeht.
    static func hours(on date: Date, at place: CLLocationCoordinate2D, calendar: Calendar = WaterTime.calendar) -> (rise: Double, set: Double)? {
        let day = Double(calendar.ordinality(of: .day, in: .year, for: date) ?? 1)
        let noon = calendar.date(bySettingHour: 12, minute: 0, second: 0, of: date) ?? date
        let offset = Double(calendar.timeZone.secondsFromGMT(for: noon)) / 60
        let year = 2 * Double.pi / 365 * (day - 1)
        // Zeitgleichung in Minuten und Sonnenstand im Bogenmaß.
        let once: Double = 0.000075 + 0.001868 * cos(year) - 0.032077 * sin(year)
        let twice: Double = 0.014615 * cos(2 * year) + 0.040849 * sin(2 * year)
        let equation: Double = 229.18 * (once - twice)
        let first: Double = 0.006918 - 0.399912 * cos(year) + 0.070257 * sin(year)
        let second: Double = -0.006758 * cos(2 * year) + 0.000907 * sin(2 * year)
        let third: Double = -0.002697 * cos(3 * year) + 0.00148 * sin(3 * year)
        let declination = first + second + third
        let latitude = place.latitude * .pi / 180
        // 90,833 Grad: Sonnenrand am Horizont, mit Lichtbrechung.
        let zenith = cos(90.833 * Double.pi / 180)
        let ratio: Double = zenith / (cos(latitude) * cos(declination)) - tan(latitude) * tan(declination)
        guard abs(ratio) <= 1 else { return nil }
        let half = acos(ratio) * 180 / .pi
        let rise: Double = 720 - 4 * (place.longitude + half) - equation + offset
        let set: Double = 720 - 4 * (place.longitude - half) - equation + offset
        guard rise >= 0, set <= 1440, rise < set else { return nil }
        return (rise / 60, set / 60)
    }

    /// Ort für die Rechnung: der des letzten Fangs mit Ort, sonst die Mitte der Region.
    static func place(catches: [Catch], region: FishingRegion) -> CLLocationCoordinate2D {
        let last = catches.filter { $0.latitude != nil && $0.longitude != nil }.max { $0.date < $1.date }
        if let last, let latitude = last.latitude, let longitude = last.longitude {
            return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
        }
        return region.center
    }

    /// Uhr an diesem Ort: die des letzten Fangs mit Ort, sonst die der Region.
    static func clock(catches: [Catch], region: FishingRegion) -> Calendar {
        let last = catches.filter { $0.latitude != nil && $0.longitude != nil }.max { $0.date < $1.date }
        return last?.clock ?? WaterTime.calendar(for: region)
    }

    /// „5:13“ in der Schreibweise der App-Sprache.
    static func label(_ hour: Double, on date: Date, calendar: Calendar = WaterTime.calendar) -> String {
        let start = calendar.startOfDay(for: date)
        let minutes = Int((hour * 60).rounded())
        let time = calendar.date(bySettingHour: min(minutes / 60, 23), minute: minutes % 60, second: 0, of: start) ?? start
        return time.formatted(.dateTime.hour().minute().locale(FangLanguage.locale).local(calendar))
    }
}

extension FishingRegion {
    /// Ungefähre Mitte der Region, nur für Sonnenauf- und -untergang.
    var center: CLLocationCoordinate2D {
        let point: (Double, Double)
        switch self {
        case .bw: point = (48.6, 9.0)
        case .by: point = (48.9, 11.4)
        case .be: point = (52.5, 13.4)
        case .bb: point = (52.4, 13.0)
        case .hb: point = (53.1, 8.8)
        case .hh: point = (53.6, 10.0)
        case .he: point = (50.6, 9.0)
        case .mv: point = (53.8, 12.5)
        case .ni: point = (52.8, 9.1)
        case .nw: point = (51.5, 7.6)
        case .rp: point = (49.9, 7.4)
        case .sl: point = (49.4, 7.0)
        case .sn: point = (51.0, 13.4)
        case .st: point = (52.0, 11.7)
        case .sh: point = (54.2, 9.7)
        case .th: point = (50.9, 11.0)
        case .at: point = (47.6, 14.1)
        case .ch: point = (46.8, 8.2)
        case .other: point = (51.0, 10.3)
        }
        return CLLocationCoordinate2D(latitude: point.0, longitude: point.1)
    }
}
