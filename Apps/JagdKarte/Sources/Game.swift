import Foundation
import CoreLocation

/// Punkt auf der Karte, speicherbar (CLLocationCoordinate2D ist weder Codable noch Equatable).
struct Coord: Codable, Hashable, Sendable {
    var lat: Double
    var lon: Double

    init(lat: Double, lon: Double) {
        self.lat = lat
        self.lon = lon
    }

    init(_ c: CLLocationCoordinate2D) {
        self.lat = c.latitude
        self.lon = c.longitude
    }

    var clCoordinate: CLLocationCoordinate2D { CLLocationCoordinate2D(latitude: lat, longitude: lon) }

    /// Abstand in Metern (Kugel, für Reviergrößen genau genug).
    func distance(to other: Coord) -> Double {
        let r = 6_371_000.0
        let dLat = (other.lat - lat) * .pi / 180
        let dLon = (other.lon - lon) * .pi / 180
        let a = sin(dLat / 2) * sin(dLat / 2)
            + cos(lat * .pi / 180) * cos(other.lat * .pi / 180) * sin(dLon / 2) * sin(dLon / 2)
        return 2 * r * atan2(sqrt(a), sqrt(1 - a))
    }
}

enum Geo {
    /// Fläche eines Vielecks in Hektar (flache Näherung um den Schwerpunkt; für Reviere bis einige km² genau genug).
    static func hectares(_ points: [Coord]) -> Double {
        guard points.count >= 3 else { return 0 }
        let lat0 = points.map(\.lat).reduce(0, +) / Double(points.count) * .pi / 180
        let mPerDegLat = 111_320.0
        let mPerDegLon = 111_320.0 * cos(lat0)
        let xy = points.map { ($0.lon * mPerDegLon, $0.lat * mPerDegLat) }
        var sum = 0.0
        for i in xy.indices {
            let j = (i + 1) % xy.count
            sum += xy[i].0 * xy[j].1 - xy[j].0 * xy[i].1
        }
        return abs(sum) / 2 / 10_000
    }

    /// Punkt in `meters` Entfernung Richtung `bearing` (0° = Norden, im Uhrzeigersinn).
    static func offset(_ c: Coord, bearing: Double, meters: Double) -> Coord {
        let b = bearing * .pi / 180
        return Coord(lat: c.lat + meters * cos(b) / 111_320,
                     lon: c.lon + meters * sin(b) / (111_320 * cos(c.lat * .pi / 180)))
    }

    /// Kreisbogen um `c`, `spread` Grad breit, in der Mitte Richtung `bearing`.
    static func arc(_ c: Coord, bearing: Double, spread: Double, meters: Double, steps: Int = 10) -> [Coord] {
        (0...steps).map { offset(c, bearing: bearing - spread / 2 + spread * Double($0) / Double(steps), meters: meters) }
    }

    /// Geruchsfahne: Keil vom Sitz in Richtung der Witterung.
    static func wedge(_ c: Coord, bearing: Double, spread: Double = 40, meters: Double) -> [Coord] {
        [c] + arc(c, bearing: bearing, spread: spread, meters: meters)
    }

    /// Abstand in Metern vom Punkt zur nächsten Stelle der Grenze.
    static func distance(toBoundary polygon: [Coord], _ p: Coord) -> Double {
        guard !polygon.isEmpty else { return .infinity }
        let kLat = 111_320.0, kLon = 111_320.0 * cos(p.lat * .pi / 180)
        let xy = polygon.map { (x: ($0.lon - p.lon) * kLon, y: ($0.lat - p.lat) * kLat) }
        return xy.indices.map { i in
            let a = xy[i], b = xy[(i + 1) % xy.count]
            let dx = b.x - a.x, dy = b.y - a.y, len = dx * dx + dy * dy
            let t = len == 0 ? 0 : min(max(-(a.x * dx + a.y * dy) / len, 0), 1)
            return hypot(a.x + t * dx, a.y + t * dy)
        }.min() ?? .infinity
    }

    /// Liegt der Punkt im Vieleck? (Strahl-Verfahren)
    static func contains(_ polygon: [Coord], _ p: Coord) -> Bool {
        guard polygon.count >= 3 else { return false }
        var inside = false
        var j = polygon.count - 1
        for i in polygon.indices {
            let a = polygon[i], b = polygon[j]
            if (a.lat > p.lat) != (b.lat > p.lat),
               p.lon < (b.lon - a.lon) * (p.lat - a.lat) / (b.lat - a.lat) + a.lon {
                inside.toggle()
            }
            j = i
        }
        return inside
    }
}

/// Heimische Wildarten (Auswahl wie in den Streckenlisten der Länder; „Sonstige“ für alles andere).
enum Species: String, CaseIterable, Identifiable, Codable, Sendable {
    case reh, schwarzwild, rotwild, damwild, sikawild, muffelwild, gamswild
    case fuchs, dachs, waschbaer, marderhund, steinmarder, iltis, nutria
    case feldhase, kaninchen, fasan, rebhuhn, stockente, wildgans, ringeltaube, waldschnepfe
    case sonstige

    var id: String { rawValue }
    var title: String { T("species.\(rawValue)") }

    /// Schalenwild: Geschlecht und Altersklasse sind Pflicht in den Streckenlisten.
    var isHoofed: Bool {
        switch self {
        case .reh, .schwarzwild, .rotwild, .damwild, .sikawild, .muffelwild, .gamswild: return true
        default: return false
        }
    }

    /// Kurze Auswahl ganz oben im Formular.
    static let quick: [Species] = [.reh, .schwarzwild, .fuchs, .rotwild, .damwild, .feldhase]
}

enum Sex: String, CaseIterable, Identifiable, Codable, Sendable {
    case male, female, unknown
    var id: String { rawValue }
    var title: String { T("sex.\(rawValue)") }
}

enum AgeClass: String, CaseIterable, Identifiable, Codable, Sendable {
    case young, yearling, adult, unknown
    var id: String { rawValue }

    /// Bezeichnung je Wildart, z. B. Reh: Kitz, Jährling, mehrjährig; Schwarzwild: Frischling, Überläufer, mehrjährig.
    func title(for species: Species) -> String {
        switch (species, self) {
        case (.reh, .young), (.rotwild, .young), (.damwild, .young), (.sikawild, .young): return T("age.kid")
        case (.schwarzwild, .young): return T("age.piglet")
        case (.schwarzwild, .yearling): return T("age.yearlingBoar")
        case (.muffelwild, .young), (.gamswild, .young): return T("age.lamb")
        default: return T("age.\(rawValue)")
        }
    }
}

/// Weidmännischer Name aus Wildart, Geschlecht und Alter (Rehbock, Ricke, Keiler, Bache …); sonst die Wildart.
enum GameName {
    static func name(_ species: Species, _ sex: Sex, _ age: AgeClass) -> String {
        switch species {
        case .reh:
            if age == .young { return T("name.rehkitz") }
            if sex == .male { return T("name.rehbock") }
            if sex == .female { return age == .yearling ? T("name.schmalreh") : T("name.ricke") }
        case .schwarzwild:
            if age == .young { return T("name.frischling") }
            if age == .yearling { return T("name.ueberlaeufer") }
            if sex == .male { return T("name.keiler") }
            if sex == .female { return T("name.bache") }
        case .rotwild, .damwild, .sikawild:
            if age == .young { return T("name.kalb", species.title) }
            if sex == .male { return T("name.hirsch", species.title) }
            if sex == .female { return T("name.tier", species.title) }
        default:
            break
        }
        return species.title
    }

    /// Wahlfelder „Stück“ für das Abschuss-Formular (Runde 4): Geschlecht und Alter in EINEM Schritt, beschriftet mit dem weidmännischen Namen.
    /// Gleiche Namen über Geschlechter (Kitz) werden zusammengelegt (Geschlecht offen); gleiche Namen über Alter bekommen die Altersklasse dazu.
    struct Choice: Identifiable, Hashable {
        let sex: Sex
        let age: AgeClass
        let title: String
        var id: String { "\(sex.rawValue)-\(age.rawValue)" }
    }

    static func choices(for species: Species) -> [Choice] {
        guard species.isHoofed else {
            return Sex.allCases.map { Choice(sex: $0, age: .unknown, title: $0 == .unknown ? T("sex.dontKnow") : $0.title) }
        }
        var raw: [(Sex, AgeClass, String)] = []
        for age in [AgeClass.young, .yearling, .adult] {
            for sex in [Sex.male, .female] {
                let n = name(species, sex, age)
                if let i = raw.firstIndex(where: { $0.1 == age && $0.2 == n }) { raw[i].0 = .unknown } else { raw.append((sex, age, n)) }
            }
        }
        return raw.map { sex, age, n in
            let clash = raw.contains { $0.2 == n && $0.1 != age }
            return Choice(sex: sex, age: age, title: clash ? "\(n), \(age.title(for: species))" : n)
        }
    }
}

enum HuntType: String, CaseIterable, Identifiable, Codable, Sendable {
    case stand, stalk, drive, other
    var id: String { rawValue }
    var title: String { T("hunt.\(rawValue)") }
}

/// Einrichtungen im Revier.
enum FacilityKind: String, CaseIterable, Identifiable, Codable, Sendable {
    case highSeat, pulpit, driveStand, groundBlind, bait, feeder, saltLick, camera, trap, foodPlot, water, parking, rescue

    var id: String { rawValue }
    var title: String { T("facility.\(rawValue)") }

    /// Ansitz-Einrichtungen bekommen Windrichtungen und den Witterungspfeil.
    var isSeat: Bool { [.highSeat, .pulpit, .driveStand, .groundBlind].contains(self) }

    var symbol: String {
        switch self {
        case .highSeat: return "chair.lounge"
        case .pulpit: return "house.lodge"
        case .driveStand: return "chair"
        case .groundBlind: return "tent"
        case .bait: return "circle.grid.cross"
        case .feeder: return "basket"
        case .saltLick: return "cube"
        case .camera: return "video"
        case .trap: return "square.split.diagonal"
        case .foodPlot: return "leaf"
        case .water: return "drop"
        case .parking: return "parkingsign"
        case .rescue: return "cross.case"
        }
    }
}

/// Acht Windrichtungen. `degrees` ist die Richtung, AUS der der Wind kommt (Meteorologie).
enum WindDir: String, CaseIterable, Identifiable, Codable, Sendable {
    case n, ne, e, se, s, sw, w, nw
    var id: String { rawValue }
    var title: String { T("wind.\(rawValue)") }
    var degrees: Double { Double(Self.allCases.firstIndex(of: self) ?? 0) * 45 }

    /// Witterung zieht dorthin: genau gegenüber der Herkunft.
    var scentDegrees: Double { (degrees + 180).truncatingRemainder(dividingBy: 360) }

    /// Nächste der acht Richtungen zu einer Gradzahl.
    static func nearest(_ deg: Double) -> WindDir {
        let norm = (deg.truncatingRemainder(dividingBy: 360) + 360).truncatingRemainder(dividingBy: 360)
        return allCases[Int((norm / 45).rounded()) % 8]
    }

    /// Schritte zwischen zwei Richtungen (0 bis 4).
    func steps(to other: WindDir) -> Int {
        let a = Self.allCases.firstIndex(of: self) ?? 0
        let b = Self.allCases.firstIndex(of: other) ?? 0
        let d = abs(a - b) % 8
        return min(d, 8 - d)
    }

    /// Mehrfachauswahl als Text speichern („n,ne“).
    static func decode(_ raw: String) -> [WindDir] { raw.split(separator: ",").compactMap { WindDir(rawValue: String($0)) } }
    static func encode(_ dirs: [WindDir]) -> String { allCases.filter(dirs.contains).map(\.rawValue).joined(separator: ",") }
}

/// Passt der Wind heute zu einem Sitz?
enum WindFit: Int, Comparable, Sendable {
    case good = 0, borderline = 1, bad = 2, unknown = 3

    static func < (lhs: WindFit, rhs: WindFit) -> Bool { lhs.rawValue < rhs.rawValue }

    /// Gut: Wind kommt aus einer der guten Richtungen. Knapp: eine Richtung daneben (45°). Sonst schlecht.
    static func rate(wind: WindDir?, good: [WindDir]) -> WindFit {
        guard let wind, !good.isEmpty else { return .unknown }
        let best = good.map { $0.steps(to: wind) }.min() ?? 4
        switch best {
        case 0: return .good
        case 1: return .borderline
        default: return .bad
        }
    }

    var title: String {
        switch self {
        case .good: return T("fit.good")
        case .borderline: return T("fit.borderline")
        case .bad: return T("fit.bad")
        case .unknown: return T("fit.unknown")
        }
    }
}

/// Tageszeit einer Sichtung nach der Uhr: morgens 4–9, tagsüber 9–16, abends 16–22, sonst nachts.
enum DayPart: String, CaseIterable, Identifiable {
    case morning, day, evening, night
    var id: String { rawValue }
    var title: String { T("part.\(rawValue)") }

    static func of(_ date: Date, calendar: Calendar = .current) -> DayPart {
        switch calendar.component(.hour, from: date) {
        case 4..<9: return .morning
        case 9..<16: return .day
        case 16..<22: return .evening
        default: return .night
        }
    }

    /// Stück je Tageszeit, immer alle vier.
    static func counts(_ items: [(date: Date, count: Int)], calendar: Calendar = .current) -> [DayPart: Int] {
        items.reduce(into: Dictionary(uniqueKeysWithValues: allCases.map { ($0, 0) })) { $0[of($1.date, calendar: calendar), default: 0] += $1.count }
    }
}

/// Jagdjahr: 1. April bis 31. März (deutsches Recht, § 11 Abs. 4 BJagdG).
enum HuntingYear {
    /// Startjahr des Jagdjahres, in dem `date` liegt (Dezember 2026 → 2026, Februar 2027 → 2026).
    static func startYear(of date: Date, calendar: Calendar = .current) -> Int {
        let c = calendar.dateComponents([.year, .month], from: date)
        let y = c.year ?? 2026
        return (c.month ?? 1) >= 4 ? y : y - 1
    }

    static func range(startYear: Int, calendar: Calendar = .current) -> Range<Date> {
        let from = calendar.date(from: DateComponents(year: startYear, month: 4, day: 1)) ?? .distantPast
        let to = calendar.date(from: DateComponents(year: startYear + 1, month: 4, day: 1)) ?? .distantFuture
        return from..<to
    }

    /// „2026/27“
    static func title(startYear: Int) -> String {
        "\(startYear)/\(String(format: "%02d", (startYear + 1) % 100))"
    }
}
