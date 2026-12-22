import Foundation

/// Tierkreiszeichen, Aspekte und Geburtshoroskop – reine Rechnung, ohne Oberfläche.
public enum Sign: Int, CaseIterable, Codable, Sendable {
    case aries, taurus, gemini, cancer, leo, virgo, libra, scorpio, sagittarius, capricorn, aquarius, pisces
    public init(longitude: Double) { self = Sign(rawValue: Int(Ephemeris.norm(longitude) / 30) % 12)! }
    public var key: String { "sign.\(self)" }
}

public enum AspectKind: Double, CaseIterable, Codable, Sendable {
    case conjunction = 0, sextile = 60, square = 90, trine = 120, opposition = 180
    /// Orbis für Geburtshoroskop/Vergleich (Grad); Transite nutzen die Hälfte.
    public var orb: Double {
        switch self {
        case .conjunction, .opposition: return 8
        case .square, .trine: return 7
        case .sextile: return 5
        }
    }
    /// Kommt je Umlauf zweimal vor (60° und 300°, 90° und 270°, 120° und 240°).
    public var isDouble: Bool { self != .conjunction && self != .opposition }
    /// Fordernd (Quadrat, Opposition); Trigon, Sextil und Konjunktion sind es nicht.
    public var isTense: Bool { self == .square || self == .opposition }
}

public struct Aspect: Equatable, Sendable {
    public var a: Body, b: Body, kind: AspectKind
    public var exactness: Double  // Abstand zum genauen Winkel in Grad
}

public struct BirthData: Codable, Equatable, Sendable {
    public var name: String
    /// Geburtszeitpunkt als echter Zeitpunkt (UTC); die Ortszeit-Umrechnung macht `TimeZone` des Geburtsorts.
    public var instant: Date
    public var timeKnown: Bool
    public var latitude: Double
    public var longitude: Double
    public var placeName: String
    public var timeZoneID: String
    /// Personen zum Vergleich ohne Uhrzeit dürfen ohne Ort gespeichert sein (dann Weltzeit, siehe `BirthDraft.birthData`).
    public var hasPlace: Bool { !placeName.isEmpty || timeZoneID != "GMT" }
}

public struct NatalChart: Sendable {
    public var positions: [Body: EclipticPosition]
    public var houses: [Double]?        // nil, wenn die Geburtszeit fehlt
    public var ascendant: Double?
    public var midheaven: Double?

    public init(birth: BirthData, system: Ephemeris.HouseSystem = .placidus) {
        var date = birth.instant
        if !birth.timeKnown {
            // Ohne Zeit: Mittag Ortszeit (übliche Annahme), keine Häuser/Aszendent.
            var cal = Calendar(identifier: .gregorian)
            cal.timeZone = TimeZone(identifier: birth.timeZoneID) ?? .gmt
            date = cal.date(bySettingHour: 12, minute: 0, second: 0, of: birth.instant) ?? birth.instant
        }
        positions = Ephemeris.positions(at: date)
        if birth.timeKnown {
            let jd = Ephemeris.julianDay(date)
            let a = Ephemeris.angles(jdUT: jd, latitude: birth.latitude, longitude: birth.longitude)
            ascendant = a.ascendant; midheaven = a.midheaven
            houses = Ephemeris.houses(jdUT: jd, latitude: birth.latitude, longitude: birth.longitude, system: system)
        }
        if birth.timeKnown {
            uncertainSigns = [:]
            reliable = positions
        } else {
            uncertainSigns = Self.signChanges(on: date, timeZoneID: birth.hasPlace ? birth.timeZoneID : nil)
            // Der Mond läuft am Tag bis zu 15° weit: Ohne Uhrzeit wären seine Winkel geraten.
            reliable = positions.filter { $0.key != .moon }
        }
    }

    /// Ohne Geburtszeit: Körper, die an diesem Kalendertag das Zeichen gewechselt haben, mit allen möglichen Zeichen (zwei; ohne Ort beim
    /// Mond manchmal drei).
    public var uncertainSigns: [Body: [Sign]]
    /// Stellungen, aus denen Aspekte und Transite gerechnet werden dürfen (ohne Geburtszeit fehlt der Mond).
    public var reliable: [Body: EclipticPosition]

    /// Mögliche Zeichen eines Körpers: fast immer eines, ohne Geburtszeit am Tag eines Wechsels mehrere.
    public func signs(of body: Body) -> [Sign] {
        if let several = uncertainSigns[body] { return several }
        return positions[body].map { [Sign(longitude: $0.longitude)] } ?? []
    }

    /// Ohne Ort (`timeZoneID` nil) ist auch die Zeitzone offen: Dann zählt der Kalendertag überall auf der Erde (UTC+14 bis UTC−12).
    static func signChanges(on date: Date, timeZoneID: String?) -> [Body: [Sign]] {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = timeZoneID.flatMap(TimeZone.init(identifier:)) ?? .gmt
        var start = cal.startOfDay(for: date)
        var end = cal.date(byAdding: .day, value: 1, to: start) ?? start.addingTimeInterval(86_400)
        if timeZoneID == nil {
            start = start.addingTimeInterval(-14 * 3600)
            end = end.addingTimeInterval(12 * 3600)
        }
        let first = Ephemeris.positions(at: start), last = Ephemeris.positions(at: end)
        var out: [Body: [Sign]] = [:]
        for body in Body.allCases {
            guard let a = first[body], let b = last[body] else { continue }
            let from = Sign(longitude: a.longitude), to = Sign(longitude: b.longitude)
            guard from != to else { continue }
            let steps = (to.rawValue - from.rawValue + 12) % 12
            // Vorwärts über ein oder zwei Zeichengrenzen; alles andere ist ein rückläufiger Planet an einer Grenze.
            out[body] = steps <= 2 ? (0...steps).compactMap { Sign(rawValue: (from.rawValue + $0) % 12) } : [from, to]
        }
        return out
    }

    /// Haus (1–12) eines Längengrads.
    public func house(of longitude: Double) -> Int? {
        guard let h = houses else { return nil }
        for i in 0..<12 {
            let start = h[i], end = h[(i + 1) % 12]
            let span = Ephemeris.norm(end - start), d = Ephemeris.norm(longitude - start)
            if d < span { return i + 1 }
        }
        return nil
    }
}

public enum Aspects {
    public static func separation(_ x: Double, _ y: Double) -> Double {
        let d = abs(Ephemeris.norm(x - y)); return d > 180 ? 360 - d : d
    }

    public static func find(_ x: Double, _ y: Double, orbFactor: Double = 1) -> (AspectKind, Double)? {
        let s = separation(x, y)
        return AspectKind.allCases
            .map { ($0, abs(s - $0.rawValue)) }
            .filter { $0.1 <= $0.0.orb * orbFactor }
            .min { $0.1 < $1.1 }
    }

    /// Aspekte zwischen zwei Positionslisten (Geburt–Geburt, Transit–Geburt oder Vergleich zweier Personen).
    public static func between(_ p: [Body: EclipticPosition], _ q: [Body: EclipticPosition], orbFactor: Double = 1, sameChart: Bool = false) -> [Aspect] {
        var out: [Aspect] = []
        let bodies = Body.allCases
        for (i, a) in bodies.enumerated() {
            for (j, b) in bodies.enumerated() {
                if sameChart && j <= i { continue }
                guard let x = p[a]?.longitude, let y = q[b]?.longitude,
                      let found = find(x, y, orbFactor: orbFactor) else { continue }
                out.append(Aspect(a: a, b: b, kind: found.0, exactness: found.1))
            }
        }
        return out.sorted { $0.exactness < $1.exactness }
    }
}
