import Foundation
import PhotoCore

/// Sonne und Mond, auf dem iPhone gerechnet (ohne Netz). Verfahren: NOAA-Näherung für Sonnenauf- und -untergang
/// (Genauigkeit etwa 1–2 Minuten in Mitteleuropa), Mond nach Montenbruck/Pfleger.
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

    static func day(_ date: Date, lat: Double, lon: Double, calendar: Calendar = TextLanguage.calendar) -> Day {
        Day(
            sunrise: time(date, lat: lat, lon: lon, event: .sun, rising: true, calendar: calendar),
            sunset: time(date, lat: lat, lon: lon, event: .sun, rising: false, calendar: calendar),
            civilDusk: time(date, lat: lat, lon: lon, event: .civil, rising: false, calendar: calendar),
            civilDawn: time(date, lat: lat, lon: lon, event: .civil, rising: true, calendar: calendar)
        )
    }

    /// Zeitpunkt eines Ereignisses am Kalendertag von `date` (in der Zeitzone des Kalenders); `nil` bei Polartag/-nacht.
    static func time(_ date: Date, lat: Double, lon: Double, event: Event, rising: Bool, calendar: Calendar = TextLanguage.calendar) -> Date? {
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = TimeZone(identifier: "UTC")!
        // Der Tag des Jahres bestimmt den Sonnenstand: Mit einem islamischen Datum wären Büchsenlicht und Nachtzeit falsch.
        let local = LanguageChoice.calendar(device: calendar).dateComponents([.year, .month, .day], from: date)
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

    /// Mondphase aus den wahren Längen von Mond und Sonne (nicht aus dem mittleren Monat, der bis zu 14 Stunden danebenliegt).
    static func moon(_ date: Date) -> Moon {
        let p = moonPosition(date)
        let elongation = p.moonLon - p.sunLon
        let illumination = (1 - cos(p.moonLat) * cos(elongation)) / 2
        return Moon(phase: fraction(elongation / (2 * .pi)), illumination: illumination)
    }

    /// Mondaufgang und -untergang an einem Kalendertag. An manchen Tagen gibt es nur eines von beiden.
    struct MoonTimes: Equatable {
        var rise: Date?
        var set: Date?
    }

    static func moonTimes(_ date: Date, lat: Double, lon: Double, calendar: Calendar = TextLanguage.calendar) -> MoonTimes {
        let start = calendar.startOfDay(for: date)
        let end = calendar.date(byAdding: .day, value: 1, to: start) ?? start.addingTimeInterval(86_400)
        // Mittlere Parallaxe, Brechung und Mondradius zusammen: Auf- und Untergang bei +8 Bogenminuten.
        let horizon = sin(rad(0.133))
        var result = MoonTimes()
        var time = start
        var previous = sinMoonAltitude(time, lat: lat, lon: lon) - horizon
        while time < end {
            let next = min(time.addingTimeInterval(600), end)
            let current = sinMoonAltitude(next, lat: lat, lon: lon) - horizon
            let step = next.timeIntervalSince(time)
            if previous < 0, current >= 0, result.rise == nil {
                result.rise = time.addingTimeInterval(step * (-previous / (current - previous)))
            }
            if previous >= 0, current < 0, result.set == nil {
                result.set = time.addingTimeInterval(step * (previous / (previous - current)))
            }
            time = next
            previous = current
        }
        return result
    }

    /// Längen und Breite in Bogenmaß. Verfahren: Montenbruck/Pfleger, „Astronomie mit dem Personal Computer“ (MiniMoon, MiniSun),
    /// Genauigkeit einige Bogenminuten. Gegen die Bibliothek „ephem“ geprüft (800 Tage, Mitteleuropa): Auf- und Untergang höchstens 1,2 Minuten daneben.
    private static func moonPosition(_ date: Date) -> (moonLon: Double, moonLat: Double, sunLon: Double) {
        let t = (daysSinceJ2000(date)) / 36_525
        let turn = 2 * Double.pi
        let arcs = 206_264.8062
        let l0 = fraction(0.606433 + 1336.855225 * t)
        let l = turn * fraction(0.374897 + 1325.552410 * t)
        let ls = turn * fraction(0.993133 + 99.997361 * t)
        let d = turn * fraction(0.827361 + 1236.853086 * t)
        let f = turn * fraction(0.259086 + 1342.227825 * t)
        var dl = 22_640 * sin(l)
        dl -= 4586 * sin(l - 2 * d)
        dl += 2370 * sin(2 * d)
        dl += 769 * sin(2 * l)
        dl -= 668 * sin(ls)
        dl -= 412 * sin(2 * f)
        dl -= 212 * sin(2 * l - 2 * d)
        dl -= 206 * sin(l + ls - 2 * d)
        dl += 192 * sin(l + 2 * d)
        dl -= 165 * sin(ls - 2 * d)
        dl -= 125 * sin(d)
        dl -= 110 * sin(l + ls)
        dl += 148 * sin(l - ls)
        dl -= 55 * sin(2 * f - 2 * d)
        let s = f + (dl + 412 * sin(2 * f) + 541 * sin(ls)) / arcs
        let h = f - 2 * d
        var n = -526 * sin(h)
        n += 44 * sin(l + h)
        n -= 31 * sin(h - l)
        n -= 23 * sin(ls + h)
        n += 11 * sin(h - ls)
        n -= 25 * sin(f - 2 * l)
        n += 21 * sin(f - l)
        let moonLon = turn * fraction(l0 + dl / 1_296_000)
        let moonLat = (18_520 * sin(s) + n) / arcs
        let sunTerm = 6893 * sin(ls) + 72 * sin(2 * ls) + 6191.2 * t
        let sunLon = turn * fraction(0.7859453 + ls / turn + sunTerm / 1_296_000)
        return (moonLon, moonLat, sunLon)
    }

    private static func sinMoonAltitude(_ date: Date, lat: Double, lon: Double) -> Double {
        let p = moonPosition(date)
        let tilt = 0.4090928
        let x = cos(p.moonLat) * cos(p.moonLon)
        let v = cos(p.moonLat) * sin(p.moonLon)
        let w = sin(p.moonLat)
        let y = cos(tilt) * v - sin(tilt) * w
        let z = sin(tilt) * v + cos(tilt) * w
        let rightAscension = atan2(y, x)
        let declination = asin(z)
        let sidereal = rad(norm360(280.46061837 + 360.98564736629 * daysSinceJ2000(date) + lon))
        return sin(rad(lat)) * sin(declination) + cos(rad(lat)) * cos(declination) * cos(sidereal - rightAscension)
    }

    private static func daysSinceJ2000(_ date: Date) -> Double { date.timeIntervalSince1970 / 86_400 + 40_587 - 51_544.5 }
    private static func fraction(_ x: Double) -> Double { x - floor(x) }

    // MARK: Büchsenlicht gerade jetzt

    /// Was die Uhr zum Büchsenlicht sagt: vor Tagesanbruch „ab“, tagsüber „bis“, abends „wieder ab“.
    enum LightStatus: Equatable {
        case before(Date)
        case until(Date)
        case over(next: Date?)
    }

    static func light(_ now: Date, lat: Double, lon: Double, calendar: Calendar = TextLanguage.calendar) -> LightStatus? {
        let today = day(now, lat: lat, lon: lon, calendar: calendar)
        guard let dawn = today.civilDawn, let dusk = today.civilDusk else { return nil }
        if now < dawn { return .before(dawn) }
        if now < dusk { return .until(dusk) }
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: now) ?? now.addingTimeInterval(86_400)
        return .over(next: day(tomorrow, lat: lat, lon: lon, calendar: calendar).civilDawn)
    }

    private static func rad(_ d: Double) -> Double { d * .pi / 180 }
    private static func deg(_ r: Double) -> Double { r * 180 / .pi }
    private static func norm360(_ x: Double) -> Double {
        let v = x.truncatingRemainder(dividingBy: 360)
        return v < 0 ? v + 360 : v
    }
}
