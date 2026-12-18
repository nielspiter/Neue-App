import Foundation

/// Horoskop-Rechnung komplett auf dem Gerät (keine Bibliothek, keine Netzverbindung).
/// Rechenwege: JPL „Approximate Positions of the Planets“ (Keplerbahnen, Tabelle 1, 1800–2050),
/// Mond nach P. Schlyter (Bahnelemente + 12 Störungsglieder), Häuser nach Placidus (Iteration über Halbbögen).
/// Geprüft gegen PyEphem (VSOP87/ELP) an 400 Zufallszeitpunkten 1925–2045, größte Abweichung in Grad:
/// Sonne 0,008 · Mond 0,085 · Merkur/Venus 0,018 · Mars 0,044 · Jupiter 0,134 · Saturn 0,169 · Uranus 0,033 ·
/// Neptun 0,018 · Pluto 0,015 · Aszendent-Höhe über dem Horizont 0,007. Referenz-Skript: Apps/Astrologie/tools/astro_ref.py
public enum Body: String, CaseIterable, Codable, Sendable {
    case sun, moon, mercury, venus, mars, jupiter, saturn, uranus, neptune, pluto, node
}

public struct EclipticPosition: Equatable, Sendable {
    public var longitude: Double   // 0..<360, tropisch, Äquinoktium des Datums
    public var latitude: Double
}

public enum Ephemeris {
    static let rad = Double.pi / 180

    @inline(__always) static func norm(_ x: Double) -> Double {
        let r = x.truncatingRemainder(dividingBy: 360)
        return r < 0 ? r + 360 : r
    }

    /// Julianisches Datum aus UTC (gregorianischer Kalender).
    public static func julianDay(year: Int, month: Int, day: Int, hour: Double) -> Double {
        var y = year, m = month
        if m <= 2 { y -= 1; m += 12 }
        let a = Int(floor(Double(y) / 100))
        let b = 2 - a + Int(floor(Double(a) / 4))
        return floor(365.25 * Double(y + 4716)) + floor(30.6001 * Double(m + 1)) + Double(day) + Double(b) - 1524.5 + hour / 24
    }

    public static func julianDay(_ date: Date) -> Double {
        date.timeIntervalSince1970 / 86400 + 2440587.5
    }

    /// ΔT = TT − UT in Sekunden (Espenak/Meeus, stückweise).
    public static func deltaT(year t: Double) -> Double {
        if t < 1900 { let u = (t - 1820) / 100; return -20 + 32 * u * u }
        if t < 1920 { let u = t - 1900; return -2.79 + 1.494119 * u - 0.0598939 * u * u + 0.0061966 * pow(u, 3) - 0.000197 * pow(u, 4) }
        if t < 1941 { let u = t - 1920; return 21.20 + 0.84493 * u - 0.076100 * u * u + 0.0020936 * pow(u, 3) }
        if t < 1961 { let u = t - 1950; return 29.07 + 0.407 * u - u * u / 233 + pow(u, 3) / 2547 }
        if t < 1986 { let u = t - 1975; return 45.45 + 1.067 * u - u * u / 260 - pow(u, 3) / 718 }
        if t < 2005 {
            let u = t - 2000
            return 63.86 + 0.3345 * u - 0.060374 * u * u + 0.0017275 * pow(u, 3) + 0.000651814 * pow(u, 4) + 0.00002373599 * pow(u, 5)
        }
        if t < 2050 { let u = t - 2000; return 62.92 + 0.32217 * u + 0.005589 * u * u }
        let u = (t - 1820) / 100; return -20 + 32 * u * u
    }

    // a, e, I, L, Perihel, Knoten – Werte J2000 und Änderung je Jahrhundert
    typealias Elements = (base: [Double], rate: [Double])
    static let elements: [String: Elements] = [
        "mercury": ([0.38709927, 0.20563593, 7.00497902, 252.25032350, 77.45779628, 48.33076593],
                    [0.00000037, 0.00001906, -0.00594749, 149472.67411175, 0.16047689, -0.12534081]),
        "venus": ([0.72333566, 0.00677672, 3.39467605, 181.97909950, 131.60246718, 76.67984255],
                  [0.00000390, -0.00004107, -0.00078890, 58517.81538729, 0.00268329, -0.27769418]),
        "earth": ([1.00000261, 0.01671123, -0.00001531, 100.46457166, 102.93768193, 0.0],
                  [0.00000562, -0.00004392, -0.01294668, 35999.37244981, 0.32327364, 0.0]),
        "mars": ([1.52371034, 0.09339410, 1.84969142, -4.55343205, -23.94362959, 49.55953891],
                 [0.00001847, 0.00007882, -0.00813131, 19140.30268499, 0.44441088, -0.29257343]),
        "jupiter": ([5.20288700, 0.04838624, 1.30439695, 34.39644051, 14.72847983, 100.47390909],
                    [-0.00011607, -0.00013253, -0.00183714, 3034.74612775, 0.21252668, 0.20469106]),
        "saturn": ([9.53667594, 0.05386179, 2.48599187, 49.95424423, 92.59887831, 113.66242448],
                   [-0.00125060, -0.00050991, 0.00193609, 1222.49362201, -0.41897216, -0.28867794]),
        "uranus": ([19.18916464, 0.04725744, 0.77263783, 313.23810451, 170.95427630, 74.01692503],
                   [-0.00196176, -0.00004397, -0.00242939, 428.48202785, 0.40805281, 0.04240589]),
        "neptune": ([30.06992276, 0.00859048, 1.77004347, -55.12002969, 44.96476227, 131.78422574],
                    [0.00026291, 0.00005105, 0.00035372, 218.45945325, -0.32241464, -0.00508664]),
        "pluto": ([39.48211675, 0.24882730, 17.14001206, 238.92903833, 224.06891629, 110.30393684],
                  [-0.00031596, 0.00005170, 0.00004818, 145.20780515, -0.04062942, -0.01183482]),
    ]

    /// Allgemeine Präzession in Länge, Grad je Jahrhundert (J2000 → Datum).
    static let precession = 5028.796195 / 3600.0

    static func heliocentric(_ name: String, _ T: Double) -> (Double, Double, Double) {
        let el = elements[name]!
        var v = [Double](repeating: 0, count: 6)
        for i in 0..<6 { v[i] = el.base[i] + el.rate[i] * T }
        let (a, e, I, L, w, O) = (v[0], v[1], v[2], v[3], v[4], v[5])
        let M = norm(L - w) * rad
        let om = (w - O) * rad
        var E = M + e * sin(M)
        for _ in 0..<8 { E -= (E - e * sin(E) - M) / (1 - e * cos(E)) }
        let xp = a * (cos(E) - e), yp = a * (1 - e * e).squareRoot() * sin(E)
        let co = cos(om), so = sin(om), cO = cos(O * rad), sO = sin(O * rad), cI = cos(I * rad), sI = sin(I * rad)
        let x = (co * cO - so * sO * cI) * xp + (-so * cO - co * sO * cI) * yp
        let y = (co * sO + so * cO * cI) * xp + (-so * sO + co * cO * cI) * yp
        let z = (so * sI) * xp + (co * sI) * yp
        return (x, y, z)
    }

    static func geocentric(_ name: String, _ T: Double) -> EclipticPosition {
        let (ex, ey, ez) = heliocentric("earth", T)
        var x = -ex, y = -ey, z = -ez
        if name != "sun" {
            let (px, py, pz) = heliocentric(name, T)
            x = px - ex; y = py - ey; z = pz - ez
        }
        let lon = norm(atan2(y, x) / rad + precession * T)
        let lat = atan2(z, (x * x + y * y).squareRoot()) / rad
        return EclipticPosition(longitude: lon, latitude: lat)
    }

    /// Mond nach Schlyter; dd = JD(TT) − 2451543,5.
    static func moon(_ dd: Double) -> EclipticPosition {
        let N = norm(125.1228 - 0.0529538083 * dd), i = 5.1454, w = norm(318.0634 + 0.1643573223 * dd)
        let e = 0.054900, M = norm(115.3654 + 13.0649929509 * dd)
        let Ms = norm(356.0470 + 0.9856002585 * dd), ws = norm(282.9404 + 4.70935e-5 * dd)
        var E = M * rad + e * sin(M * rad) * (1 + e * cos(M * rad))
        for _ in 0..<5 { E -= (E - e * sin(E) - M * rad) / (1 - e * cos(E)) }
        let xv = cos(E) - e, yv = (1 - e * e).squareRoot() * sin(E)
        let v = atan2(yv, xv) / rad
        let cN = cos(N * rad), sN = sin(N * rad), vw = (v + w) * rad
        let x = cN * cos(vw) - sN * sin(vw) * cos(i * rad)
        let y = sN * cos(vw) + cN * sin(vw) * cos(i * rad)
        let z = sin(vw) * sin(i * rad)
        var lon = atan2(y, x) / rad
        var lat = atan2(z, (x * x + y * y).squareRoot()) / rad
        let Ls = Ms + ws, Lm = M + w + N, D = Lm - Ls, F = Lm - N
        func s(_ a: Double) -> Double { sin(a * rad) }
        lon += -1.274 * s(M - 2 * D) + 0.658 * s(2 * D) - 0.186 * s(Ms) - 0.059 * s(2 * M - 2 * D)
            - 0.057 * s(M - 2 * D + Ms) + 0.053 * s(M + 2 * D) + 0.046 * s(2 * D - Ms) + 0.041 * s(M - Ms)
            - 0.035 * s(D) - 0.031 * s(M + Ms) - 0.015 * s(2 * F - 2 * D) + 0.011 * s(M - 4 * D)
        lat += -0.173 * s(F - 2 * D) - 0.055 * s(M - F - 2 * D) - 0.046 * s(M + F - 2 * D) + 0.033 * s(F + 2 * D) + 0.017 * s(2 * M + F)
        return EclipticPosition(longitude: norm(lon), latitude: lat)
    }

    /// Alle Körper für einen Zeitpunkt (JD in UT, Jahr für ΔT).
    public static func positions(jdUT: Double, year: Double) -> [Body: EclipticPosition] {
        let jd = jdUT + deltaT(year: year) / 86400
        let T = (jd - 2451545.0) / 36525.0
        var out: [Body: EclipticPosition] = [:]
        for b in Body.allCases {
            switch b {
            case .moon: out[b] = moon(jd - 2451543.5)
            case .node: out[b] = EclipticPosition(longitude: norm(125.04452 - 1934.136261 * T), latitude: 0)
            default: out[b] = geocentric(b.rawValue, T)
            }
        }
        return out
    }

    public static func positions(at date: Date) -> [Body: EclipticPosition] {
        let jd = julianDay(date)
        let year = 2000 + (jd - 2451545.0) / 365.25
        return positions(jdUT: jd, year: year)
    }

    public static func obliquity(_ T: Double) -> Double { 23.439291 - 0.0130042 * T }

    public static func gmst(_ jdUT: Double) -> Double {
        let T = (jdUT - 2451545.0) / 36525.0
        return norm(280.46061837 + 360.98564736629 * (jdUT - 2451545.0) + 0.000387933 * T * T - T * T * T / 38710000.0)
    }

    public struct Angles: Equatable, Sendable { public var ascendant, midheaven, ramc, obliquity: Double }

    /// Aszendent und MC; Breite in Grad (Nord +), Länge in Grad (Ost +).
    public static func angles(jdUT: Double, latitude: Double, longitude: Double) -> Angles {
        let T = (jdUT - 2451545.0) / 36525.0
        let eps = obliquity(T) * rad
        let ramc = norm(gmst(jdUT) + longitude) * rad
        let phi = latitude * rad
        let mc = norm(atan2(sin(ramc), cos(ramc) * cos(eps)) / rad)
        let asc = norm(atan2(cos(ramc), -(sin(ramc) * cos(eps) + tan(phi) * sin(eps))) / rad)
        return Angles(ascendant: asc, midheaven: mc, ramc: ramc / rad, obliquity: eps / rad)
    }

    public enum HouseSystem: String, Codable, CaseIterable, Sendable { case placidus, wholeSign }

    /// 12 Häuserspitzen (Index 0 = 1. Haus). Placidus über 66° Breite nicht definiert → ganze Zeichen.
    public static func houses(jdUT: Double, latitude: Double, longitude: Double, system: HouseSystem = .placidus) -> [Double] {
        let a = angles(jdUT: jdUT, latitude: latitude, longitude: longitude)
        if system == .wholeSign || abs(latitude) >= 66 {
            let start = floor(a.ascendant / 30) * 30
            return (0..<12).map { norm(start + Double($0) * 30) }
        }
        let e = a.obliquity * rad, phi = latitude * rad
        func cusp(_ f: Double, below: Bool) -> Double {
            var lam = norm(a.ramc + (below ? 180 : 0)) * rad
            for _ in 0..<50 {
                let dec = asin(sin(e) * sin(lam))
                let x = max(-1, min(1, -tan(phi) * tan(dec)))
                let dsa = acos(x) / rad
                let ra = below ? a.ramc + 180 - f * (180 - dsa) : a.ramc + f * dsa
                let new = atan2(sin(ra * rad), cos(ra * rad) * cos(e))
                var diff = (new - lam + Double.pi).truncatingRemainder(dividingBy: 2 * Double.pi)
                if diff < 0 { diff += 2 * Double.pi }
                lam = new
                if abs(diff - Double.pi) < 1e-9 { break }
            }
            return norm(lam / rad)
        }
        let c11 = cusp(1.0 / 3, below: false), c12 = cusp(2.0 / 3, below: false)
        let c2 = cusp(2.0 / 3, below: true), c3 = cusp(1.0 / 3, below: true)
        let asc = a.ascendant, mc = a.midheaven
        return [asc, c2, c3, norm(mc + 180), norm(c11 + 180), norm(c12 + 180),
                norm(asc + 180), norm(c2 + 180), norm(c3 + 180), mc, c11, c12]
    }
}

/// Planeten-Typ unter eigenem Namen für SwiftUI-Ansichten: In einer `View` bedeutet `Body` den Ansichts-Typ,
/// deshalb schreiben die Ansichten `Planet`.
typealias Planet = Body
