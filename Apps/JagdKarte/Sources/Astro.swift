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

        /// Mondbild der Phase (SF Symbols).
        var symbol: String {
            switch phaseKey {
            case "moon.new": return "moonphase.new.moon"
            case "moon.waxingCrescent": return "moonphase.waxing.crescent"
            case "moon.firstQuarter": return "moonphase.first.quarter"
            case "moon.waxingGibbous": return "moonphase.waxing.gibbous"
            case "moon.full": return "moonphase.full.moon"
            case "moon.waningGibbous": return "moonphase.waning.gibbous"
            case "moon.lastQuarter": return "moonphase.last.quarter"
            default: return "moonphase.waning.crescent"
            }
        }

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

    /// Mondaufgang und -untergang am Kalendertag von `date`; `nil`, wenn der Mond an dem Tag nicht auf- bzw. untergeht.
    /// Vereinfachte Mondbahn (Montenbruck/Pfleger „MiniMoon“); gegen PyEphem über 700 Tage in Mitteleuropa höchstens 1–2 Min. Abweichung.
    static func moonTimes(_ date: Date, lat: Double, lon: Double, calendar: Calendar = .current) -> (rise: Date?, set: Date?) {
        let start = calendar.startOfDay(for: date)
        let end = calendar.date(byAdding: .day, value: 1, to: start) ?? start.addingTimeInterval(86_400)
        let step: TimeInterval = 600
        var rise: Date?, set: Date?
        var t = start
        var before = moonAltitude(t, lat: lat, lon: lon) - 0.125
        while t < end {
            let next = min(t.addingTimeInterval(step), end)
            let after = moonAltitude(next, lat: lat, lon: lon) - 0.125
            if (before < 0) != (after < 0) {
                let hit = t.addingTimeInterval(next.timeIntervalSince(t) * before / (before - after))
                if after >= 0 { rise = rise ?? hit } else { set = set ?? hit }
            }
            t = next
            before = after
        }
        return (rise, set)
    }

    /// Höhe des Mondes über dem Horizont in Grad (Erdmittelpunkt).
    private static func moonAltitude(_ date: Date, lat: Double, lon: Double) -> Double {
        let n = (date.timeIntervalSince1970 - 946_728_000) / 86_400  // Tage seit 1.1.2000, 12:00 UTC
        let c = n / 36_525
        func turn(_ base: Double, _ rate: Double) -> Double { let x = base + rate * c; return 2 * .pi * (x - floor(x)) }
        let l0 = turn(0.606433, 1336.855225), l = turn(0.374897, 1325.552410), ls = turn(0.993133, 99.997361)
        let d = turn(0.827361, 1236.853086), f = turn(0.259086, 1342.227825)
        let arcsec = 206_264.8
        // Störungen der Länge in Bogensekunden: Stärke, dann Vielfache von l, ls, d, f.
        let terms: [(Double, Double, Double, Double, Double)] = [
            (22_640, 1, 0, 0, 0), (-4_586, 1, 0, -2, 0), (2_370, 0, 0, 2, 0), (769, 2, 0, 0, 0), (-668, 0, 1, 0, 0),
            (-412, 0, 0, 0, 2), (-212, 2, 0, -2, 0), (-206, 1, 1, -2, 0), (192, 1, 0, 2, 0), (-165, 0, 1, -2, 0),
            (-125, 0, 0, 1, 0), (-110, 1, 1, 0, 0), (148, 1, -1, 0, 0), (-55, 0, 0, -2, 2)
        ]
        var dl = 0.0
        for t in terms {
            let angle = t.1 * l + t.2 * ls + t.3 * d + t.4 * f
            dl += t.0 * sin(angle)
        }
        let sun = 412 * sin(2 * f) + 541 * sin(ls)
        let s = f + (dl + sun) / arcsec
        let h = f - 2 * d
        // Störungen der Breite: Stärke, dann Vielfache von l, ls, h, f.
        let latTerms: [(Double, Double, Double, Double, Double)] = [
            (-526, 0, 0, 1, 0), (44, 1, 0, 1, 0), (-31, -1, 0, 1, 0), (-23, 0, 1, 1, 0), (11, 0, -1, 1, 0), (-25, -2, 0, 0, 1), (21, -1, 0, 0, 1)
        ]
        var nTerm = 0.0
        for t in latTerms {
            let angle = t.1 * l + t.2 * ls + t.3 * h + t.4 * f
            nTerm += t.0 * sin(angle)
        }
        let eclLon = l0 + dl / arcsec
        let eclLat = (18_520 * sin(s) + nTerm) / arcsec
        let eps = rad(23.43929)
        let x = cos(eclLat) * cos(eclLon), y = cos(eclLat) * sin(eclLon), z = sin(eclLat)
        let ra = atan2(cos(eps) * y - sin(eps) * z, x)
        let dec = asin(sin(eps) * y + cos(eps) * z)
        let hour = rad(norm360(280.46061837 + 360.98564736629 * n + lon)) - ra
        let phi = rad(lat)
        let sinAlt = sin(phi) * sin(dec) + cos(phi) * cos(dec) * cos(hour)
        return deg(asin(sinAlt))
    }

    private static func rad(_ d: Double) -> Double { d * .pi / 180 }
    private static func deg(_ r: Double) -> Double { r * 180 / .pi }
    private static func norm360(_ x: Double) -> Double {
        let v = x.truncatingRemainder(dividingBy: 360)
        return v < 0 ? v + 360 : v
    }
}
