import Foundation

/// Horoskop-Rechnung komplett auf dem Gerät (keine Bibliothek, keine Netzverbindung).
/// Planeten: gekürzte VSOP87-Reihen (SeriesData.swift) mit Lichtlaufzeit, Aberration und Nutation; Mond: Brownsche Mondtheorie;
/// Pluto: Keplerbahn der NASA/JPL (Tabelle 1, 1800–2050); Häuser nach Placidus (Iteration über Halbbögen) oder ganze Zeichen.
/// Geprüft gegen Swiss Ephemeris an 3000 Zufallszeitpunkten 1920–2050 (tools/pruefung/): größte Abweichung siehe APP.md.
public enum Body: String, CaseIterable, Codable, Sendable {
    case sun, moon, mercury, venus, mars, jupiter, saturn, uranus, neptune, pluto, node
}

public struct EclipticPosition: Equatable, Sendable {
    public var longitude: Double   // 0..<360, tropisch, wahres Äquinoktium des Datums
    public var latitude: Double
    /// Abstand von der Erde in Astronomischen Einheiten (0 = unbekannt, z. B. Mondknoten).
    public var distance: Double = 0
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

    // MARK: Planeten

    /// Pluto (nicht in VSOP87 enthalten): a, e, I, L, Perihel, Knoten – Werte J2000 und Änderung je Jahrhundert.
    static let plutoBase: [Double] = [39.48211675, 0.24882730, 17.14001206, 238.92903833, 224.06891629, 110.30393684]
    static let plutoRate: [Double] = [-0.00031596, 0.00005170, 0.00004818, 145.20780515, -0.04062942, -0.01183482]

    struct Vector: Equatable, Sendable {
        var x: Double, y: Double, z: Double
        var length: Double { (x * x + y * y + z * z).squareRoot() }
    }

    /// Eine VSOP87-Größe (Länge, Breite oder Abstand) zur Zeit t in Jahrtausenden seit J2000.
    static func series(_ powers: [[Double]], _ t: Double) -> Double {
        var sum = 0.0, factor = 1.0
        for terms in powers {
            var part = 0.0
            var i = 0
            while i + 2 < terms.count {
                part += terms[i] * cos(terms[i + 1] + terms[i + 2] * t)
                i += 3
            }
            sum += part * factor
            factor *= t
        }
        return sum
    }

    /// Ort um die Sonne (Ekliptik und Äquinoktium J2000, Astronomische Einheiten); T = Jahrhunderte seit J2000 (TT).
    static func heliocentric(_ name: String, _ T: Double) -> Vector {
        if name == "pluto" { return pluto(T) }
        guard let table = SeriesData.planets[name] else { return Vector(x: 0, y: 0, z: 0) }
        let t = T / 10
        let l = series(table[0], t), b = series(table[1], t), r = series(table[2], t)
        return Vector(x: r * cos(b) * cos(l), y: r * cos(b) * sin(l), z: r * sin(b))
    }

    static func pluto(_ T: Double) -> Vector {
        var v = [Double](repeating: 0, count: 6)
        for i in 0..<6 { v[i] = plutoBase[i] + plutoRate[i] * T }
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
        return Vector(x: x, y: y, z: z)
    }

    /// Lichtlaufzeit je Astronomischer Einheit in Tagen.
    static let lightDaysPerAU = 0.005775518331

    /// Scheinbarer Ort von der Erde aus. Lichtlaufzeit und Aberration zusammen: Planet UND Erde zur früheren Zeit
    /// (Meeus, „planetarische Aberration“).
    static func geocentric(_ name: String, _ T: Double, nutation: Double) -> EclipticPosition {
        var delay = 0.0
        var v = Vector(x: 0, y: 0, z: 0)
        for _ in 0..<2 {
            let earlier = T - delay / 36525
            let earth = heliocentric("earth", earlier)
            if name == "sun" {
                v = Vector(x: -earth.x, y: -earth.y, z: -earth.z)
            } else {
                let p = heliocentric(name, earlier)
                v = Vector(x: p.x - earth.x, y: p.y - earth.y, z: p.z - earth.z)
            }
            delay = v.length * lightDaysPerAU
        }
        let lon = atan2(v.y, v.x) / rad
        let lat = atan2(v.z, (v.x * v.x + v.y * v.y).squareRoot()) / rad
        let ofDate = precess(longitude: lon, latitude: lat, T)
        return EclipticPosition(longitude: norm(ofDate.longitude + nutation), latitude: ofDate.latitude, distance: v.length)
    }

    /// Von der Ekliptik J2000 zur Ekliptik des Datums (Meeus, Kapitel 21).
    static func precess(longitude: Double, latitude: Double, _ T: Double) -> (longitude: Double, latitude: Double) {
        let eta = (47.0029 * T - 0.03302 * T * T) / 3600 * rad
        let node = (174.876384 + (-869.8089 * T + 0.03536 * T * T) / 3600) * rad
        let p = (5029.0966 * T + 1.11113 * T * T) / 3600 * rad
        let l = longitude * rad, b = latitude * rad
        let a = cos(eta) * cos(b) * sin(node - l) - sin(eta) * sin(b)
        let c = cos(b) * cos(node - l)
        let s = cos(eta) * sin(b) + sin(eta) * cos(b) * sin(node - l)
        return (norm((p + node - atan2(a, c)) / rad), asin(max(-1, min(1, s))) / rad)
    }

    /// Nutation in Länge und Schiefe (Grad), die vier größten Glieder (Meeus, Kapitel 22; Rest unter 0,5″).
    static func nutation(_ T: Double) -> (longitude: Double, obliquity: Double) {
        let o = (125.04452 - 1934.136261 * T) * rad
        let s = (280.4665 + 36000.7698 * T) * rad, m = (218.3165 + 481267.8813 * T) * rad
        let dl = -17.20 * sin(o) - 1.32 * sin(2 * s) - 0.23 * sin(2 * m) + 0.21 * sin(2 * o)
        let de = 9.20 * cos(o) + 0.57 * cos(2 * s) + 0.10 * cos(2 * m) - 0.09 * cos(2 * o)
        return (dl / 3600, de / 3600)
    }

    // MARK: Mond

    /// Mond nach der verbesserten Brownschen Theorie (Improved Lunar Ephemeris), T = Jahrhunderte seit J2000 (TT).
    static func moon(_ T: Double, nutation: Double) -> EclipticPosition {
        let arc = 3600 / rad           // Bogensekunden je Bogenmaß
        func wave(_ turns: Double) -> Double { sin(2 * Double.pi * turns) }
        func turn(_ turns: Double) -> Double { 2 * Double.pi * (turns - turns.rounded(.down)) }
        let T2 = T * T
        let s1 = wave(0.19833 + 0.05611 * T), s2 = wave(0.27869 + 0.04508 * T), s3 = wave(0.16827 - 0.36903 * T)
        let s4 = wave(0.34734 - 5.37261 * T), s5 = wave(0.10498 - 5.37899 * T), s6 = wave(0.42681 - 0.41855 * T)
        let s7 = wave(0.14943 - 5.37511 * T)
        let dL0 = 0.84 * s1 + 0.31 * s2 + 14.27 * s3 + 7.26 * s4 + 0.28 * s5 + 0.24 * s6
        let dL = 2.94 * s1 + 0.31 * s2 + 14.27 * s3 + 9.34 * s4 + 1.12 * s5 + 0.83 * s6
        let dLS = -6.40 * s1 - 1.89 * s6
        let dF = 0.21 * s1 + 0.31 * s2 + 14.27 * s3 - 88.70 * s4 - 15.30 * s5 + 0.24 * s6 - 1.86 * s7
        let dD = dL0 - dLS
        let dGamma = -3332e-9 * wave(0.59734 - 5.37261 * T) - 539e-9 * wave(0.35498 - 5.37899 * T) - 64e-9 * wave(0.39943 - 5.37511 * T)
        let L0 = turn(0.60643382 + 1336.85522467 * T - 0.00000313 * T2) + dL0 / arc
        let l = turn(0.37489701 + 1325.55240982 * T + 0.00002565 * T2) + dL / arc
        let ls = turn(0.99312619 + 99.99735956 * T - 0.00000044 * T2) + dLS / arc
        let F = turn(0.25909118 + 1342.22782980 * T - 0.00000892 * T2) + dF / arc
        let D = turn(0.82736186 + 1236.85308708 * T - 0.00000397 * T2) + dD / arc
        let facL = 1.000002208, facS = 0.997504612 - 0.002495388 * T, facF = 1.000002708 + 139.978 * dGamma

        var lon = 0.0, ds = 0.0, gamma = 0.0, parallax = 3422.7
        let table = SeriesData.moon
        var i = 0
        while i + 7 < table.count {
            let p = table[i + 4], q = table[i + 5], r = table[i + 6], s = table[i + 7]
            let factor = pow(facL, abs(p)) * pow(facS, abs(q)) * pow(facF, abs(r))
            let angle = p * l + q * ls + r * F + s * D
            let si = factor * sin(angle), co = factor * cos(angle)
            lon += table[i] * si
            ds += table[i + 1] * si
            gamma += table[i + 2] * co
            parallax += table[i + 3] * co
            i += 8
        }
        // Breite: Zusatzglieder (Weite, l, l', D; F immer einfach).
        let extra: [Double] = [-526.069, 0, 0, -2, -3.352, 0, 0, -4, 44.297, 1, 0, -2, -6.0, 1, 0, -4, 20.599, -1, 0, 0,
                               -30.598, -1, 0, -2, -24.649, -2, 0, 0, -2.0, -2, 0, -2, -22.571, 0, 1, -2, 10.985, 0, -1, -2]
        var n = 0.0
        for k in stride(from: 0, to: extra.count, by: 4) {
            let factor = pow(facL, abs(extra[k + 1])) * pow(facS, abs(extra[k + 2])) * facF
            n += extra[k] * factor * sin(extra[k + 1] * l + extra[k + 2] * ls + F + extra[k + 3] * D)
        }
        // Störungen durch Venus und Jupiter.
        let planetary: [Double] = [0.82, 0.7736, -62.5512, 0.31, 0.0466, -125.1025, 0.35, 0.5785, -25.1042, 0.66, 0.4591, 1335.8075,
                                   0.64, 0.3130, -91.5680, 1.14, 0.1480, 1331.2898, 0.21, 0.5918, 1056.5859, 0.44, 0.5784, 1322.8595,
                                   0.24, 0.2275, -5.7374, 0.28, 0.2965, 2.6929, 0.33, 0.3132, 6.3368]
        for k in stride(from: 0, to: planetary.count, by: 3) { lon += planetary[k] * wave(planetary[k + 1] + planetary[k + 2] * T) }
        let S = F + ds / arc
        let lat = facF * (18518.511 + 1.189 + gamma) * sin(S) - 6.24 * sin(3 * S) + n
        let distance = arc * 4.263521e-5 / (0.999953253 * parallax)   // Erdradius in Astronomischen Einheiten
        return EclipticPosition(longitude: norm((L0 + lon / arc) / rad + nutation), latitude: lat / 3600, distance: distance)
    }

    /// Jahrhunderte seit J2000 in Terrestrischer Zeit.
    static func centuries(jdUT: Double) -> Double {
        let year = 2000 + (jdUT - 2451545.0) / 365.25
        return (jdUT + deltaT(year: year) / 86400 - 2451545.0) / 36525.0
    }

    /// Ein einzelner Körper (für die Suche nach Auf- und Untergang).
    public static func position(of body: Body, jdUT: Double) -> EclipticPosition {
        let T = centuries(jdUT: jdUT), nut = nutation(T)
        switch body {
        case .moon: return moon(T, nutation: nut.longitude)
        case .node: return EclipticPosition(longitude: norm(125.04452 - 1934.136261 * T + 0.0020708 * T * T + nut.longitude), latitude: 0)
        default: return geocentric(body.rawValue, T, nutation: nut.longitude)
        }
    }

    /// Alle Körper für einen Zeitpunkt (JD in UT).
    public static func positions(jdUT: Double) -> [Body: EclipticPosition] {
        var out: [Body: EclipticPosition] = [:]
        for b in Body.allCases { out[b] = position(of: b, jdUT: jdUT) }
        return out
    }

    public static func positions(at date: Date) -> [Body: EclipticPosition] {
        positions(jdUT: julianDay(date))
    }

    /// Wahre Schiefe der Ekliptik (mit Nutation).
    public static func obliquity(_ T: Double) -> Double { 23.439291 - 0.0130042 * T + nutation(T).obliquity }

    /// Scheinbare Sternzeit in Greenwich (mit Nutation).
    public static func apparentSiderealTime(_ jdUT: Double) -> Double {
        let T = (jdUT - 2451545.0) / 36525.0
        return norm(gmst(jdUT) + nutation(T).longitude * cos(obliquity(T) * rad))
    }

    public static func gmst(_ jdUT: Double) -> Double {
        let T = (jdUT - 2451545.0) / 36525.0
        return norm(280.46061837 + 360.98564736629 * (jdUT - 2451545.0) + 0.000387933 * T * T - T * T * T / 38710000.0)
    }

    public struct Angles: Equatable, Sendable { public var ascendant, midheaven, ramc, obliquity: Double }

    /// Aszendent und MC; Breite in Grad (Nord +), Länge in Grad (Ost +).
    public static func angles(jdUT: Double, latitude: Double, longitude: Double) -> Angles {
        let T = (jdUT - 2451545.0) / 36525.0
        let eps = obliquity(T) * rad
        let ramc = norm(apparentSiderealTime(jdUT) + longitude) * rad
        let phi = latitude * rad
        let mc = norm(atan2(sin(ramc), cos(ramc) * cos(eps)) / rad)
        var asc = norm(atan2(cos(ramc), -(sin(ramc) * cos(eps) + tan(phi) * sin(eps))) / rad)
        // Nördlich und südlich der Polarkreise liefert die Formel zeitweise den untergehenden Punkt; der Aszendent steht im Osten.
        let ra = atan2(sin(asc * rad) * cos(eps), cos(asc * rad))
        if sin(ramc - ra) > 1e-9 { asc = norm(asc + 180) }
        return Angles(ascendant: asc, midheaven: mc, ramc: ramc / rad, obliquity: eps / rad)
    }

    public enum HouseSystem: String, Codable, CaseIterable, Sendable { case placidus, wholeSign }

    /// Ab dieser Breite gehen manche Grade der Ekliptik nie auf oder unter: Placidus ist dort nicht definiert.
    public static let placidusLimit = 66.0

    /// Welches System wirklich gerechnet wird (über 66° Breite immer ganze Zeichen).
    public static func usedSystem(_ wanted: HouseSystem, latitude: Double) -> HouseSystem {
        abs(latitude) >= placidusLimit ? .wholeSign : wanted
    }

    /// 12 Häuserspitzen (Index 0 = 1. Haus). Placidus über 66° Breite nicht definiert → ganze Zeichen.
    public static func houses(jdUT: Double, latitude: Double, longitude: Double, system: HouseSystem = .placidus) -> [Double] {
        let a = angles(jdUT: jdUT, latitude: latitude, longitude: longitude)
        if usedSystem(system, latitude: latitude) == .wholeSign {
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
