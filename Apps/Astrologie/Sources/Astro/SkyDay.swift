import Foundation

/// Auf- und Untergang, Mondphase und Stand auf dem Tagesbogen – reine Rechnung auf dem Gerät.
/// Geprüft gegen Swiss Ephemeris (tools/pruefung/): Auf- und Untergänge auf unter eine Minute.
public enum SkyDay {
    static let rad = Double.pi / 180
    /// Lichtbrechung am Horizont (34 Bogenminuten).
    static let refraction = 0.5667
    /// Erdradius in Astronomischen Einheiten.
    static let earthRadius = 4.263521e-5

    /// Scheinbarer Halbmesser in Grad (Planeten: Punkt).
    static func semidiameter(_ body: Body, _ p: EclipticPosition) -> Double {
        guard p.distance > 0 else { return 0 }
        switch body {
        case .sun: return 0.26656 / p.distance
        case .moon: return asin(0.272481 * earthRadius / p.distance) / rad
        default: return 0
        }
    }

    /// Höhe des oberen Rands über dem sichtbaren Horizont in Grad; ab 0 ist der Körper zu sehen (ebener Horizont).
    public static func clearance(_ body: Body, at date: Date, latitude: Double, longitude: Double) -> Double {
        let jd = Ephemeris.julianDay(date)
        let p = Ephemeris.position(of: body, jdUT: jd)
        let h = Sky.horizontal(p, jdUT: jd, latitude: latitude, longitude: longitude, isMoon: body == .moon)
        return h.altitude + refraction + semidiameter(body, p)
    }

    /// Ein Gang über den Himmel: der laufende, wenn der Körper gerade oben steht, sonst der nächste.
    public struct Pass: Equatable, Sendable {
        public var isUp: Bool
        /// nil = geht in den nächsten (bzw. letzten) 40 Stunden nicht auf.
        public var rise: Date?
        /// nil = geht in den nächsten 40 Stunden nicht unter (oder gar nicht erst auf).
        public var set: Date?
    }

    /// Alle Horizont-Durchgänge zwischen zwei Zeitpunkten, sekundengenau gesucht.
    public static func crossings(_ body: Body, from: Date, to: Date, latitude: Double, longitude: Double) -> [(date: Date, rising: Bool)] {
        func f(_ t: Double) -> Double {
            clearance(body, at: Date(timeIntervalSinceReferenceDate: t), latitude: latitude, longitude: longitude)
        }
        var out: [(date: Date, rising: Bool)] = []
        func search(_ start: Double, _ fa: Double, _ end: Double, _ fb: Double) {
            guard (fa >= 0) != (fb >= 0) else { return }
            var a = start, b = end
            let rising = fb >= 0
            while b - a > 1 {
                let mid = (a + b) / 2
                if (f(mid) >= 0) == rising { b = mid } else { a = mid }
            }
            out.append((Date(timeIntervalSinceReferenceDate: b), rising))
        }
        let step = 900.0
        let first = from.timeIntervalSinceReferenceDate, last = to.timeIntervalSinceReferenceDate
        var t0 = first, f0 = f(first)
        var before: Double?
        while t0 < last {
            let t1 = min(t0 + step, last), f1 = f(t1)
            // Streift der Körper den Horizont nur kurz (hohe Breiten), liegt der Scheitel zwischen den Stützstellen.
            if let before, (before >= 0) == (f0 >= 0), (f0 >= 0) == (f1 >= 0), abs(f0) < 0.4, abs(f0) < abs(before), abs(f0) < abs(f1) {
                var u0 = t0 - step, g0 = before
                while u0 < t1 {
                    let u1 = min(u0 + 60, t1), g1 = f(u1)
                    search(u0, g0, u1, g1)
                    u0 = u1; g0 = g1
                }
            }
            search(t0, f0, t1, f1)
            before = f0
            t0 = t1; f0 = f1
        }
        return out.sorted { $0.date < $1.date }
    }

    /// Laufender oder nächster Gang über den Horizont.
    public static func pass(_ body: Body, at date: Date, latitude: Double, longitude: Double) -> Pass {
        let span = 40.0 * 3600
        let up = clearance(body, at: date, latitude: latitude, longitude: longitude) >= 0
        let ahead = crossings(body, from: date, to: date.addingTimeInterval(span), latitude: latitude, longitude: longitude)
        if up {
            let back = crossings(body, from: date.addingTimeInterval(-span), to: date, latitude: latitude, longitude: longitude)
            return Pass(isUp: true, rise: back.last { $0.rising }?.date, set: ahead.first { !$0.rising }?.date)
        }
        guard let rise = ahead.first(where: { $0.rising })?.date else { return Pass(isUp: false, rise: nil, set: nil) }
        let after = crossings(body, from: rise.addingTimeInterval(2), to: rise.addingTimeInterval(span), latitude: latitude, longitude: longitude)
        return Pass(isUp: false, rise: rise, set: after.first { !$0.rising }?.date)
    }

    /// Stelle auf dem Tagesbogen: 0 = Aufgang, 0,5 = höchster Stand, 1 = Untergang. Steht der Körper unter dem Horizont,
    /// zählt `t` den Weg vom Untergang (0) bis zum nächsten Aufgang (1).
    public struct ArcPlace: Equatable, Sendable {
        public var isUp: Bool
        public var t: Double
    }

    public static func arcPlace(_ body: Body, at date: Date, latitude: Double, longitude: Double) -> ArcPlace {
        let jd = Ephemeris.julianDay(date)
        let p = Ephemeris.position(of: body, jdUT: jd)
        let T = (jd - 2451545.0) / 36525.0
        let e = Ephemeris.obliquity(T) * rad, l = p.longitude * rad, b = p.latitude * rad
        let ra = atan2(sin(l) * cos(e) - tan(b) * sin(e), cos(l)) / rad
        let dec = asin(sin(b) * cos(e) + cos(b) * sin(e) * sin(l))
        var hour = Ephemeris.norm(Ephemeris.apparentSiderealTime(jd) + longitude - ra)
        if hour > 180 { hour -= 360 }
        let parallax = p.distance > 0 ? asin(earthRadius / p.distance) / rad : 0
        let h0 = (parallax - refraction - semidiameter(body, p)) * rad
        let phi = latitude * rad
        let c = (sin(h0) - sin(phi) * sin(dec)) / max(1e-9, cos(phi) * cos(dec))
        let half = c <= -1 ? 180 : (c >= 1 ? 0 : acos(c) / rad)
        let up = clearance(body, at: date, latitude: latitude, longitude: longitude) >= 0
        if up {
            let t = half > 0 ? (hour + half) / (2 * half) : 0.5
            return ArcPlace(isUp: true, t: min(1, max(0, t)))
        }
        let below = 360 - 2 * half
        let t = below > 0 ? Ephemeris.norm(hour - half) / below : 0.5
        return ArcPlace(isUp: false, t: min(1, max(0, t)))
    }
}

/// Mondphase zu einem Zeitpunkt.
public struct MoonPhase: Equatable, Sendable {
    public enum Name: String, CaseIterable, Sendable {
        case new, waxingCrescent, firstQuarter, waxingGibbous, full, waningGibbous, lastQuarter, waningCrescent
        public var key: String { "phase.\(rawValue)" }
    }

    /// Winkel Mond minus Sonne in Länge (0 = Neumond, 90 = erstes Viertel, 180 = Vollmond).
    public var elongation: Double
    /// Beleuchteter Anteil 0…1.
    public var illuminated: Double
    public var isWaxing: Bool { elongation < 180 }

    public init(at date: Date) {
        let jd = Ephemeris.julianDay(date)
        let sun = Ephemeris.position(of: .sun, jdUT: jd), moon = Ephemeris.position(of: .moon, jdUT: jd)
        let rad = Double.pi / 180
        elongation = Ephemeris.norm(moon.longitude - sun.longitude)
        let psi = acos(max(-1, min(1, cos(moon.latitude * rad) * cos(elongation * rad))))
        // Winkel Sonne–Mond–Erde (Meeus, Kapitel 48).
        let i = atan2(sun.distance * sin(psi), moon.distance - sun.distance * cos(psi))
        illuminated = (1 + cos(i)) / 2
    }

    /// Name wie im Kalender: Viertel, Neu- und Vollmond gelten einen Tag lang (± 6,1° ≈ ein halber Tag).
    public var name: Name {
        let half = 6.1
        for (center, name) in [(0.0, Name.new), (90, .firstQuarter), (180, .full), (270, .lastQuarter), (360, .new)] where abs(elongation - center) <= half {
            return name
        }
        switch elongation {
        case ..<90: return .waxingCrescent
        case ..<180: return .waxingGibbous
        case ..<270: return .waningGibbous
        default: return .waningCrescent
        }
    }

    /// Richtung der hellen Seite am Himmel des Betrachters, in Grad im Uhrzeigersinn von „oben“ (90 = rechts, 270 = links).
    /// So steht die Sichel in der Zeichnung genauso schief wie draußen (auch auf der Südhalbkugel).
    public static func brightSide(at date: Date, latitude: Double, longitude: Double) -> Double {
        let sky = Sky.now(date, latitude: latitude, longitude: longitude)
        guard let sun = sky[.sun], let moon = sky[.moon] else { return 90 }
        let rad = Double.pi / 180
        let d = (sun.azimuth - moon.azimuth) * rad, hs = sun.altitude * rad, hm = moon.altitude * rad
        let right = cos(hs) * sin(d)
        let up = sin(hs) * cos(hm) - cos(hs) * sin(hm) * cos(d)
        return Ephemeris.norm(atan2(right, up) / rad)
    }
}
