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

extension Coord {
    /// Gültiger Punkt der Erde (eine beschädigte Sicherung darf die Karte nicht zum Absturz bringen).
    var isValid: Bool { lat.isFinite && lon.isFinite && abs(lat) <= 90 && abs(lon) <= 180 }

    /// „50,5031° N · 9,2437° O“ mit den Himmelsrichtungen der App-Sprache.
    var text: String {
        let ns = lat >= 0 ? WindDir.n.title : WindDir.s.title
        let ew = lon >= 0 ? WindDir.e.title : WindDir.w.title
        let style = FloatingPointFormatStyle<Double>(locale: LanguageChoice.locale).precision(.fractionLength(4))
        return "\(abs(lat).formatted(style))° \(ns) · \(abs(lon).formatted(style))° \(ew)"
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

    /// Schnellwahl im Formular: die drei zuletzt eingetragenen Arten, beim ersten Start Rehwild, Schwarzwild und Fuchs.
    /// `recent` ist nach Zeit sortiert, das Neueste zuerst.
    static func quick(recent: [Species]) -> [Species] {
        var result: [Species] = []
        for s in recent + [.reh, .schwarzwild, .fuchs] where !result.contains(s) && result.count < 3 { result.append(s) }
        return result
    }
}

extension Species {
    /// Die drei Kacheln im Formular. Eine Art aus der ganzen Liste nimmt den letzten Platz ein, damit die Wahl immer zu sehen ist.
    static func tiles(quick: [Species], picked: Species?) -> [Species] {
        guard let picked, !quick.contains(picked) else { return quick }
        return Array(quick.prefix(2)) + [picked]
    }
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
            return [Sex.male, .female, .unknown].map { Choice(sex: $0, age: .unknown, title: $0.title) }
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

extension GameName {
    /// Die Wahlfelder in Zweierreihen: je Alter links männlich, rechts weiblich; Felder ohne Geschlecht teilen sich eine Reihe.
    static func rows(for species: Species) -> [[Choice]] {
        var rows: [[Choice]] = []
        for c in choices(for: species) {
            if let last = rows.last, last.count == 1, (last[0].sex == .unknown) == (c.sex == .unknown) { rows[rows.count - 1].append(c) } else { rows.append([c]) }
        }
        return rows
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
}

/// Acht Windrichtungen. `degrees` ist die Richtung, AUS der der Wind kommt (Meteorologie).
enum WindDir: String, CaseIterable, Identifiable, Codable, Sendable {
    case n, ne, e, se, s, sw, w, nw
    var id: String { rawValue }
    var title: String { T("wind.\(rawValue)") }
    /// Ausgeschrieben („Südwest“), für die Vorlesefunktion.
    var longTitle: String { T("windlong.\(rawValue)") }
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

    /// Zeichen für Farbenblinde: Kreis mit Haken, halb gefüllter Kreis, Kreis mit Kreuz.
    var symbol: String? {
        switch self {
        case .good: return "checkmark.circle.fill"
        case .borderline: return "circle.righthalf.filled"
        case .bad: return "xmark.circle.fill"
        case .unknown: return nil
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

/// Geruchsfahne: Keil von 40° in die Richtung, in die die Witterung zieht.
enum ScentFlag {
    static let halfAngle = 20.0

    /// Länge in Metern: je stärker der Wind, desto weiter trägt er den Geruch. Ohne Stärke der mittlere Wert. Ein Bild, keine Messung.
    static func length(_ strength: Int?) -> Double {
        guard let strength else { return 450 }
        return strength <= 2 ? 330 : strength == 3 ? 450 : 570
    }
}

/// Form der Witterungsfahne, für Karte und Zeichnungen dieselbe: x längs in Zugrichtung (0 = Sitz, 1 = Spitze), y quer dazu.
/// Zwei Geraden im Winkel von 20°, vorn mit einem Kreis geschlossen, der beide berührt.
enum ScentPlume {
    static let outline: [CGPoint] = {
        let half = ScentFlag.halfAngle * .pi / 180
        let center = 1 / (1 + sin(half)), radius = center * sin(half)
        let first = Double.pi / 2 + half
        return (0...48).map { i -> CGPoint in
            let a = -first + 2 * first * Double(i) / 48
            return CGPoint(x: center + radius * cos(a), y: radius * sin(a))
        }
    }()

    /// Drei Windfäden in der Fahne, leicht geschwungen.
    static let threads: [[CGPoint]] = [
        thread(lane: -0.5, from: 0.42, to: 0.86), thread(lane: 0, from: 0.34, to: 0.95), thread(lane: 0.5, from: 0.42, to: 0.86)
    ]

    private static func thread(lane: Double, from: Double, to: Double) -> [CGPoint] {
        let slope = tan(ScentFlag.halfAngle * .pi / 180) * lane
        return (0...32).map { i -> CGPoint in
            let x = from + (to - from) * Double(i) / 32
            let y = slope * x + sin((x - from) * 13) * 0.022
            return CGPoint(x: x, y: y)
        }
    }

    /// Deckkraft der Fahne vom Sitz (0) bis zur Spitze (1), dieselbe wie im gezeichneten Verlauf.
    static func density(_ t: Double) -> Double { t < 0.5 ? 0.72 - 0.72 * t : 0.36 - 0.58 * (t - 0.5) }

    /// Auf der Karte gibt es keinen Verlauf: viele dünne Lagen übereinander ergeben das Auslaufen, ohne dass man ihre Ränder sieht.
    static let layers: [(scale: Double, opacity: Double)] = {
        let count = 14
        var below = 0.0
        return (0..<count).map { i -> (scale: Double, opacity: Double) in
            let scale = 1 - Double(i) / Double(count)
            let target = density(scale)
            let opacity = 1 - (1 - target) / (1 - below)
            below = target
            return (scale: scale, opacity: opacity)
        }
    }()

    static func coords(_ shape: [CGPoint], from c: Coord, bearing: Double, meters: Double) -> [Coord] {
        shape.map { p in
            let x = Double(p.x), y = Double(p.y)
            return c.offset(meters: hypot(x, y) * meters, bearing: bearing + atan2(y, x) * 180 / .pi)
        }
    }
}

extension Coord {
    /// Punkt in `meters` Entfernung in Richtung `bearing` (flache Näherung, auf Reviergröße genau genug).
    func offset(meters: Double, bearing: Double) -> Coord {
        let b = bearing * .pi / 180
        let dLat = meters * cos(b) / 111_320
        let dLon = meters * sin(b) / (111_320 * cos(lat * .pi / 180))
        return Coord(lat: lat + dLat, lon: lon + dLon)
    }
}

/// Jagdjahr: 1. April bis 31. März (§ 11 Abs. 4 BJagdG).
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
