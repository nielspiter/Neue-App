import Foundation
import SwiftData

/// Sportart einer Einheit.
enum Sport: String, Codable, CaseIterable, Identifiable {
    case run, ride, walk
    var id: String { rawValue }

    var title: String { T("sport.\(rawValue)") }
    var symbol: String {
        switch self {
        case .run: return "figure.run"
        case .ride: return "bicycle"
        case .walk: return "figure.walk"
        }
    }
    /// Unter dieser Geschwindigkeit (m/s) pausiert die Aufzeichnung von selbst.
    var autoPauseSpeed: Double {
        switch self {
        case .run: return 0.7
        case .ride: return 1.4
        case .walk: return 0.3
        }
    }
    /// Rad zeigt km/h, Lauf und Gehen min/km.
    var showsSpeed: Bool { self == .ride }
}

/// Woher eine Einheit stammt (Anzeige „Lauf · iPhone“).
enum ActivitySource: String, Codable {
    case iphone
    /// Aus Apple Health übernommen (z. B. Apple Watch).
    case health
    var title: String { T("source.\(rawValue)") }
}

/// Eine aufgezeichnete Einheit. Alles liegt nur auf diesem iPhone (SwiftData).
@Model
final class Activity {
    @Attribute(.unique) var id: UUID
    var start: Date
    var sportRaw: String
    /// Strecke in Metern.
    var distance: Double
    /// Bewegungszeit in Sekunden (ohne Pausen).
    var moving: Double
    /// Anstieg in Metern.
    var ascent: Double
    var sourceRaw: String
    /// Zugeordnete Hausrunde, falls erkannt.
    var routeID: UUID?
    var note: String?
    @Attribute(.externalStorage) var pointsData: Data?
    /// Wie die Einheit zur Referenz ihrer Runde passt (`RouteFit`); nil bei Einheiten aus älteren Fassungen, bis `Library.upgrade` lief.
    var fitRaw: String?
    /// „Das war die ganze Runde“: eigene Angabe, geht der Messung vor und bleibt beim Neumessen. `fitRaw` behält, was gemessen wurde.
    /// false: „Nicht als Bestzeit werten“.
    var ownWhole: Bool?
    /// Kennung des Trainings in Apple Health (geschrieben oder übernommen), sonst `nil`.
    var healthID: UUID?
    /// Fassung, nach der die Spur aus Apple Health gelesen ist (`HealthLink.pauseRule`); nil = noch ohne die Pausen des Trainings.
    var healthRule: Int?
    /// Sekunden Pause, die in `moving` stecken, weil Apple Health nur ihre Dauer nennt und nicht, wo sie war.
    var unknownPause: Double?
    /// Wann die eigene Aufzeichnung aufhörte (mit Pausen, anders als `moving`); nil bei Einheiten aus älteren Fassungen und aus Apple Health.
    var ended: Date?

    init(id: UUID = UUID(), start: Date, sport: Sport, distance: Double, moving: Double, ascent: Double = 0,
         source: ActivitySource = .iphone, routeID: UUID? = nil, points: [GeoPoint] = []) {
        self.id = id
        self.start = start
        self.sportRaw = sport.rawValue
        self.distance = distance
        self.moving = moving
        self.ascent = ascent
        self.sourceRaw = source.rawValue
        self.routeID = routeID
        self.pointsData = try? JSONEncoder().encode(points)
    }

    var sport: Sport { Sport(rawValue: sportRaw) ?? .run }
    var source: ActivitySource { ActivitySource(rawValue: sourceRaw) ?? .iphone }
    var points: [GeoPoint] {
        guard let pointsData else { return [] }
        return (try? JSONDecoder().decode([GeoPoint].self, from: pointsData)) ?? []
    }
}

/// Eine Hausrunde: eine Strecke, die mindestens zweimal gleich gelaufen oder gefahren wurde.
@Model
final class HomeRoute {
    @Attribute(.unique) var id: UUID
    var name: String
    var sportRaw: String
    /// Länge der Referenzstrecke in Metern. Ändert sich nie von selbst (Regel in `RouteFit`).
    var length: Double
    var created: Date
    /// Referenzstrecke (alle 25 m ein Punkt) für Erkennung und Vergleich.
    @Attribute(.externalStorage) var shapeData: Data?
    /// Fassung der Regel, nach der Referenz und Einheiten dieser Runde gemessen sind (`HomeRoute.currentRule`). 1 = feste Referenz, 2 = dazu
    /// Pausen, abgeschnittene Ecken und Bahnrunden, 3 = eine Pause zählt erst ab 30 m, 4 = mehrere kurze Wege in
    /// Pausen zählen zusammen, in Laufrichtung gemessen; nil = Runde aus einer älteren Fassung.
    var rule: Int?
    /// Länge einer mehrfach gleich anders gelaufenen Strecke, für die gerade die Frage „Ist das deine neue Runde?“ offen ist.
    var offer: Double?
    /// Längen, für die schon gefragt wurde („5100,4800“).
    var askedRaw: String?

    static let currentRule = 4

    init(id: UUID = UUID(), name: String, sport: Sport, length: Double, created: Date = .now, shape: [GeoPoint]) {
        self.id = id
        self.name = name
        self.sportRaw = sport.rawValue
        self.length = length
        self.created = created
        self.shapeData = try? JSONEncoder().encode(shape)
    }

    var sport: Sport { Sport(rawValue: sportRaw) ?? .run }
    var shape: [GeoPoint] {
        guard let shapeData else { return [] }
        return (try? JSONDecoder().decode([GeoPoint].self, from: shapeData)) ?? []
    }

    /// Legt die Referenz fest.
    func setReference(length: Double, shape: [GeoPoint]) {
        self.length = length
        shapeData = try? JSONEncoder().encode(shape)
    }

    var asked: [Double] { (askedRaw ?? "").split(separator: ",").compactMap { Double($0) } }
}

/// Einstellungen (nur lokal).
enum Prefs {
    static let goalKey = "hr.weekGoalKm"
    static let milesKey = "hr.miles"
    static let sportsKey = "hr.sports"

    static var weekGoalKm: Double {
        get { let v = UserDefaults.standard.double(forKey: goalKey); return v > 0 ? v : 20 }
        set { UserDefaults.standard.set(newValue, forKey: goalKey) }
    }
    static var miles: Bool { UserDefaults.standard.bool(forKey: milesKey) }
}

/// Anzeige in km oder Meilen.
enum Units {
    static let meterPerMile = 1609.344
    static var unitMeters: Double { Prefs.miles ? meterPerMile : 1000 }
    static var distanceUnit: String { Prefs.miles ? T("unit.mi") : T("unit.km") }

    /// Strecke mit einer Nachkommastelle („7,4“).
    static func distance(_ meters: Double) -> String {
        (meters / unitMeters).formatted(.number.precision(.fractionLength(1)).locale(LanguageChoice.locale))
    }
    /// Strecke mit zwei Nachkommastellen für die Live-Anzeige („4,62“).
    static func distanceLive(_ meters: Double) -> String {
        (meters / unitMeters).formatted(.number.precision(.fractionLength(2)).locale(LanguageChoice.locale))
    }
    /// Tempo „5:12“ je km/mi.
    static func pace(seconds: TimeInterval, meters: Double) -> String {
        RouteMath.paceText(seconds: seconds, meters: meters, per: unitMeters) ?? "–:––"
    }
    /// Geschwindigkeit „24,8“ km/h oder mph.
    static func speed(seconds: TimeInterval, meters: Double) -> String {
        guard seconds > 0 else { return "–" }
        let v = meters / unitMeters / (seconds / 3600)
        return v.formatted(.number.precision(.fractionLength(1)).locale(LanguageChoice.locale))
    }
    static var paceUnit: String { Prefs.miles ? T("unit.pace.mi") : T("unit.pace.km") }
    /// Unter der Zahl beim Aufzeichnen: „min/km“.
    static var paceUnitLong: String { Prefs.miles ? T("unit.pace.long.mi") : T("unit.pace.long.km") }
    static var speedUnit: String { Prefs.miles ? T("unit.speed.mi") : T("unit.speed.km") }

    /// Dauer einer Pause in Worten: „40 s“, ab einer Minute „2 min“.
    static func pause(_ seconds: TimeInterval) -> String {
        seconds < 60 ? "\(Int(seconds.rounded())) s" : "\(Int((seconds / 60).rounded())) min"
    }

    /// Abstand ohne Vorzeichen für die große Zahl („10 s“, „1:05“); das Wort darunter sagt, ob davor oder dahinter.
    static func gapPlain(_ seconds: TimeInterval) -> String {
        let a = abs(Int(seconds.rounded()))
        return a >= 60 ? String(format: "%d:%02d", a / 60, a % 60) : "\(a) s"
    }

    /// Dieselbe Zahl und ihre Einheit getrennt, weil das „s“ kleiner daneben steht; ab einer Minute ohne Einheit.
    static func gapParts(_ seconds: TimeInterval) -> (value: String, unit: String?) {
        let a = abs(Int(seconds.rounded()))
        return a >= 60 ? (value: gapPlain(seconds), unit: nil) : (value: "\(a)", unit: "s")
    }

    /// Abstand zur Bestzeit mit Vorzeichen („+12 s“, „−8 s“, „+1:05“).
    static func gap(_ seconds: TimeInterval) -> String {
        let s = Int(seconds.rounded())
        let sign = s > 0 ? "+" : (s < 0 ? "−" : "±")
        let a = abs(s)
        return a >= 60 ? String(format: "%@%d:%02d", sign, a / 60, a % 60) : "\(sign)\(a) s"
    }
}

/// Gelöscht? Nach dem Löschen darf niemand mehr Felder lesen oder schreiben (SwiftData stürzt sonst ab).
extension PersistentModel {
    var isGone: Bool { isDeleted || modelContext == nil }
}
