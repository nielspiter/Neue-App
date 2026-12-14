import Foundation

/// Sonne und Mond, auf dem iPhone gerechnet (ohne Netz). Verfahren: NOAA-Näherung für Sonnenauf- und -untergang
/// (Genauigkeit etwa 1–2 Minuten in Mitteleuropa), Mondphase aus dem mittleren synodischen Monat.
enum Astro {
    /// Höhe der Sonnenmitte unter dem Horizont: Auf-/Untergang (mit Brechung und Sonnenradius) und bürgerliche Dämmerung.
    enum Event: Double {
        case sun = 90.833
        case civil = 96
    }

    struct Day: Equatable {
        var sunrise: Date?
        var sunset: Date?
        /// Ende der bürgerlichen Dämmerung am Abend: Richtwert für das Büchsenlicht.
        var civilDusk: Date?
        /// Beginn der bürgerlichen Dämmerung am Morgen.
        var civilDawn: Date?

        /// Nachtzeit im Sinne von § 19 Abs. 1 Nr. 4 BJagdG: anderthalb Stunden nach Sonnenuntergang bis
        /// anderthalb Stunden vor Sonnenaufgang.
        var nightStarts: Date? { sunset?.addingTimeInterval(90 * 60) }
        var nightEnds: Date? { sunrise?.addingTimeInterval(-90 * 60) }
    }

    static func day(_ date: Date, lat: Double, lon: Double, calendar: Calendar = .current) -> Day {
        Day(
            sunrise: time(date, lat: lat, lon: lon, event: .sun, rising: true, calendar: calendar),
            sunset: time(date, lat: lat, lon: lon, event: .sun, rising: false, calendar: calendar),
            civilDusk: time(date, lat: lat, lon: lon, event: .civil, rising: false, calendar: calendar),
            civilDawn: time(date, lat: lat, lon: lon, event: .civil, rising: true, calendar: calendar)
        )
    }

    /// Zeitpunkt eines Ereignisses am Kalendertag von `date` (in der Zeitzone des Kalenders); `nil` bei Polartag/-nacht.
    static func time(_ date: Date, lat: Double, lon: Double, event: Event, rising: Bool, calendar: Calendar = .current) -> Date? {
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = TimeZone(identifier: "UTC")!
        let local = calendar.dateComponents([.year, .month, .day], from: date)
        guard let dayStartUTC = utc.date(from: local) else { return nil }
        let n = Double(utc.ordinality(of: .day, in: .year, for: dayStartUTC) ?? 1)

        let lngHour = lon / 15
        let t = n + ((rising ? 6 : 18) - lngHour) / 24
        let m = 0.9856 * t - 3.289
        var l = m + 1.916 * sin(rad(m)) + 0.020 * sin(rad(2 * m)) + 282.634
        l = norm360(l)
        var ra = deg(atan(0.91764 * tan(rad(l))))
        ra = norm360(ra)
        let lQuadrant = floor(l / 90) * 90
        let raQuadrant = floor(ra / 90) * 90
        ra = (ra + lQuadrant - raQuadrant) / 15
        let sinDec = 0.39782 * sin(rad(l))
        let cosDec = cos(asin(sinDec))
        let cosH = (cos(rad(event.rawValue)) - sinDec * sin(rad(lat))) / (cosDec * cos(rad(lat)))
        guard cosH >= -1, cosH <= 1 else { return nil }
        var h = rising ? 360 - deg(acos(cosH)) : deg(acos(cosH))
        h /= 15
        let localMeanTime = h + ra - 0.06571 * t - 6.622
        var ut = (localMeanTime - lngHour).truncatingRemainder(dividingBy: 24)
        if ut < 0 { ut += 24 }
        var result = dayStartUTC.addingTimeInterval(ut * 3600)
        // Auf den lokalen Kalendertag ziehen (UTC-Tagesgrenze kann um einen Tag verschieben).
        if let d = calendar.dateComponents([.day], from: calendar.startOfDay(for: date), to: calendar.startOfDay(for: result)).day, d != 0 {
            result = result.addingTimeInterval(Double(-d) * 86_400)
        }
        return result
    }

    // MARK: Mond

    struct Moon: Equatable {
        /// 0 = Neumond, 0,5 = Vollmond, 1 = Neumond.
        var phase: Double
        /// Beleuchteter Anteil 0…1.
        var illumination: Double
        var waxing: Bool { phase < 0.5 }

        var phaseKey: String {
            switch phase {
            case ..<0.03, 0.97...: return "moon.new"
            case ..<0.22: return "moon.waxingCrescent"
            case ..<0.28: return "moon.firstQuarter"
            case ..<0.47: return "moon.waxingGibbous"
            case ..<0.53: return "moon.full"
            case ..<0.72: return "moon.waningGibbous"
            case ..<0.78: return "moon.lastQuarter"
            default: return "moon.waningCrescent"
            }
        }
    }

    static let synodicMonth = 29.530588853
    /// Bezugs-Neumond 6. Januar 2000, 18:14 UTC.
    static let referenceNewMoon = Date(timeIntervalSince1970: 947_182_440)

    static func moon(_ date: Date) -> Moon {
        let days = date.timeIntervalSince(referenceNewMoon) / 86_400
        var phase = (days / synodicMonth).truncatingRemainder(dividingBy: 1)
        if phase < 0 { phase += 1 }
        let illumination = (1 - cos(2 * .pi * phase)) / 2
        return Moon(phase: phase, illumination: illumination)
    }

    private static func rad(_ d: Double) -> Double { d * .pi / 180 }
    private static func deg(_ r: Double) -> Double { r * 180 / .pi }
    private static func norm360(_ x: Double) -> Double {
        let v = x.truncatingRemainder(dividingBy: 360)
        return v < 0 ? v + 360 : v
    }
}
