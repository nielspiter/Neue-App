import Foundation
import SwiftData
import CoreLocation
import PhotoCore

/// Revier mit Grenze. Die Grenze liegt als JSON in `boundaryData` (robuster als Listen eigener Typen in SwiftData).
@Model
final class Revier {
    var id: UUID = UUID()
    var name: String = ""
    var boundaryData: Data = Data()
    var created: Date = Date()
    /// Gesetzt: aus der Datei eines Mitjägers. Zählt nicht zum Gratis-Umfang.
    var sharedAt: Date?

    init(name: String, boundary: [Coord] = []) {
        self.id = UUID()
        self.name = name
        self.created = Date()
        self.boundaryData = (try? JSONEncoder().encode(boundary)) ?? Data()
    }

    var boundary: [Coord] {
        get { (try? JSONDecoder().decode([Coord].self, from: boundaryData)) ?? [] }
        set { boundaryData = (try? JSONEncoder().encode(newValue)) ?? Data() }
    }

    var hectares: Double { Geo.hectares(boundary) }

    /// „Etwa 312 ha“; `nil` ohne gezeichnete Grenze.
    var sizeText: String? { boundary.count >= 3 ? T("draw.name.message", hectares.whole) : nil }

    /// Zeile unter dem Namen: „Etwa 312 ha, Einrichtungen: 6“.
    func summary(_ facilities: [Facility], known: [Revier]) -> String {
        let count = facilities.filter { $0.belongs(to: self, known: known) }.count
        return [sizeText, T("me.facilities", count)].compactMap { $0 }.joined(separator: ", ")
    }

    var center: Coord? {
        let b = boundary
        guard !b.isEmpty else { return nil }
        return Coord(lat: b.map(\.lat).reduce(0, +) / Double(b.count), lon: b.map(\.lon).reduce(0, +) / Double(b.count))
    }
}

/// Einrichtung: Hochsitz, Kanzel, Kirrung, Wildkamera …
@Model
final class Facility {
    var id: UUID = UUID()
    var name: String = ""
    var kindRaw: String = FacilityKind.highSeat.rawValue
    var lat: Double = 0
    var lon: Double = 0
    /// Gute Windrichtungen (Herkunft des Windes), z. B. „sw,w“.
    var goodWindsRaw: String = ""
    var note: String = ""
    var lastCheck: Date?
    var revierID: UUID?
    var created: Date = Date()
    /// Gesetzt: aus der Datei eines Mitjägers (siehe `GuestGate`).
    var sharedAt: Date?

    init(name: String, kind: FacilityKind, at coord: Coord, goodWinds: [WindDir] = [], revierID: UUID? = nil) {
        self.id = UUID()
        self.name = name
        self.kindRaw = kind.rawValue
        self.lat = coord.lat
        self.lon = coord.lon
        self.goodWindsRaw = WindDir.encode(goodWinds)
        self.revierID = revierID
        self.created = Date()
    }

    var kind: FacilityKind {
        get { FacilityKind(rawValue: kindRaw) ?? .highSeat }
        set { kindRaw = newValue.rawValue }
    }

    var goodWinds: [WindDir] {
        get { WindDir.decode(goodWindsRaw) }
        set { goodWindsRaw = WindDir.encode(newValue) }
    }

    var coord: Coord {
        get { Coord(lat: lat, lon: lon) }
        set { lat = newValue.lat; lon = newValue.lon }
    }

    /// Gehört die Einrichtung zum gewählten Revier? Ohne Zuordnung (oder wenn ihr Revier gelöscht ist) zählt sie immer mit, damit kein Sitz verschwindet.
    func belongs(to revier: Revier?, known: [Revier]) -> Bool {
        guard let revier, let revierID, known.contains(where: { $0.id == revierID }) else { return true }
        return revierID == revier.id
    }

    func fit(_ wind: WindDir?) -> WindFit { WindFit.rate(wind: wind, good: goodWinds) }
}

/// Erlegtes Stück.
@Model
final class Harvest {
    var id: UUID = UUID()
    var speciesRaw: String = Species.reh.rawValue
    var sexRaw: String = Sex.unknown.rawValue
    var ageRaw: String = AgeClass.unknown.rawValue
    var weightKg: Double?
    var date: Date = Date()
    var lat: Double = 0
    var lon: Double = 0
    var facilityID: UUID?
    var revierID: UUID?
    var huntRaw: String = HuntType.stand.rawValue
    var windRaw: String?
    var note: String = ""
    @Attribute(.externalStorage) var photo: Data?

    init(species: Species, sex: Sex, age: AgeClass, date: Date, at coord: Coord) {
        self.id = UUID()
        self.speciesRaw = species.rawValue
        self.sexRaw = sex.rawValue
        self.ageRaw = age.rawValue
        self.date = date
        self.lat = coord.lat
        self.lon = coord.lon
    }

    var species: Species { get { Species(rawValue: speciesRaw) ?? .sonstige } set { speciesRaw = newValue.rawValue } }
    var sex: Sex { get { Sex(rawValue: sexRaw) ?? .unknown } set { sexRaw = newValue.rawValue } }
    var age: AgeClass { get { AgeClass(rawValue: ageRaw) ?? .unknown } set { ageRaw = newValue.rawValue } }
    var hunt: HuntType { get { HuntType(rawValue: huntRaw) ?? .other } set { huntRaw = newValue.rawValue } }
    var wind: WindDir? { get { windRaw.flatMap(WindDir.init(rawValue:)) } set { windRaw = newValue?.rawValue } }
    var coord: Coord { get { Coord(lat: lat, lon: lon) } set { lat = newValue.lat; lon = newValue.lon } }
    var displayName: String { GameName.name(species, sex, age) }

    /// Derselbe Eintrag noch einmal, samt Kennung und Foto, noch nicht in der Datenbank: für „Rückgängig“ nach dem Löschen.
    func copy() -> Harvest {
        let n = Harvest(species: species, sex: sex, age: age, date: date, at: coord)
        n.id = id
        n.speciesRaw = speciesRaw
        n.sexRaw = sexRaw
        n.ageRaw = ageRaw
        n.weightKg = weightKg
        n.facilityID = facilityID
        n.revierID = revierID
        n.huntRaw = huntRaw
        n.windRaw = windRaw
        n.note = note
        n.photo = photo
        return n
    }

    /// Für Listen: Sagt der Name das Geschlecht nicht, steht es dabei („Überläufer, weiblich“).
    var entryTitle: String { species.isHoofed && sex != .unknown && GameName.hidesSex(species, age) ? displayName + ", " + sex.title : displayName }
}

/// Wild gesehen.
@Model
final class Sighting {
    var id: UUID = UUID()
    var speciesRaw: String = Species.reh.rawValue
    var count: Int = 1
    var date: Date = Date()
    var lat: Double = 0
    var lon: Double = 0
    var facilityID: UUID?
    var revierID: UUID?
    var note: String = ""

    init(species: Species, count: Int, date: Date, at coord: Coord) {
        self.id = UUID()
        self.speciesRaw = species.rawValue
        self.count = count
        self.date = date
        self.lat = coord.lat
        self.lon = coord.lon
    }

    /// Derselbe Eintrag noch einmal, samt Kennung, noch nicht in der Datenbank: für „Rückgängig“ nach dem Löschen.
    func copy() -> Sighting {
        let n = Sighting(species: species, count: count, date: date, at: coord)
        n.id = id
        n.speciesRaw = speciesRaw
        n.facilityID = facilityID
        n.revierID = revierID
        n.note = note
        return n
    }

    var species: Species { get { Species(rawValue: speciesRaw) ?? .sonstige } set { speciesRaw = newValue.rawValue } }
    var coord: Coord { get { Coord(lat: lat, lon: lon) } set { lat = newValue.lat; lon = newValue.lon } }
}

/// Kirrung, Suhle, Kamera und Co. sind in der Übersicht anfangs ausgeblendet. Wer eine setzt, umwandelt oder einliest, will sie sehen.
enum OthersLayer {
    static let key = "map.others.on"

    /// `was`: Art vor dem Ändern. War sie schon kein Sitz, bleibt der Schalter, wie der Nutzer ihn gestellt hat.
    static func reveal(_ kind: FacilityKind, was old: FacilityKind? = nil, defaults: UserDefaults = .standard) {
        if !kind.isSeat, old?.isSeat ?? true { defaults.set(true, forKey: key) }
    }
}

/// Ordnet Einrichtungen und Einträge nach dem Zeichnen einer Grenze dem Revier zu, in dem sie liegen.
enum RevierAssign {
    /// Alles innerhalb der Grenze gehört zu `revier`, außer es liegt schon in einem anderen bestehenden Revier.
    static func apply(_ revier: Revier, known: [Revier], facilities: [Facility], harvests: [Harvest], sightings: [Sighting]) {
        let boundary = revier.boundary
        let others = Set(known.map(\.id)).subtracting([revier.id])
        func isFree(_ id: UUID?) -> Bool { id.map { !others.contains($0) } ?? true }
        for f in facilities where isFree(f.revierID) && Geo.contains(boundary, f.coord) { f.revierID = revier.id }
        for h in harvests where isFree(h.revierID) && Geo.contains(boundary, h.coord) { h.revierID = revier.id }
        for s in sightings where isFree(s.revierID) && Geo.contains(boundary, s.coord) { s.revierID = revier.id }
    }

    /// Übernimmt eine neu gezeichnete Grenze und gibt die neue Größe zurück.
    static func redraw(_ revier: Revier, to boundary: [Coord], known: [Revier], facilities: [Facility], harvests: [Harvest], sightings: [Sighting]) -> String? {
        revier.boundary = boundary
        apply(revier, known: known, facilities: facilities, harvests: harvests, sightings: sightings)
        return revier.sizeText
    }

    /// Stand vor dem Neuzeichnen, damit sich die alte Grenze zurückholen lässt.
    struct Before {
        let revier: Revier
        let boundary: [Coord]
        let facilities: [(item: Facility, revierID: UUID?)]
        let harvests: [(item: Harvest, revierID: UUID?)]
        let sightings: [(item: Sighting, revierID: UUID?)]

        init(_ revier: Revier, facilities: [Facility], harvests: [Harvest], sightings: [Sighting]) {
            self.revier = revier
            boundary = revier.boundary
            self.facilities = facilities.map { (item: $0, revierID: $0.revierID) }
            self.harvests = harvests.map { (item: $0, revierID: $0.revierID) }
            self.sightings = sightings.map { (item: $0, revierID: $0.revierID) }
        }

        func restore() {
            revier.boundary = boundary
            for f in facilities { f.item.revierID = f.revierID }
            for h in harvests { h.item.revierID = h.revierID }
            for s in sightings { s.item.revierID = s.revierID }
        }
    }
}

/// Eingabe des Gewichts: Komma oder Punkt, höchstens 400 kg. Leer oder unlesbar = kein Gewicht.
enum WeightInput {
    static func parse(_ text: String) -> Double? {
        let cleaned = text.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: ".")
        guard let value = Double(cleaned), value.isFinite, value > 0, value <= 400 else { return nil }
        return (value * 10).rounded() / 10
    }

    /// Ein Kilogramm mehr oder weniger, zwischen 1 und 400. Steht noch nichts da, beginnt „mehr“ bei 1; Unlesbares bleibt, wie es ist.
    static func step(_ text: String, by delta: Double) -> String {
        guard !text.trimmingCharacters(in: .whitespaces).isEmpty else { return delta > 0 ? self.text(1) : text }
        guard let value = parse(text) else { return text }
        return self.text(min(max(value + delta, 1), 400))
    }

    static func text(_ value: Double?) -> String {
        guard let value else { return "" }
        return value.formatted(.number.precision(.fractionLength(0...1)).grouping(.never).locale(LanguageChoice.locale))
    }
}

/// An so vielen Tagen gab es an einem Sitz Erfolg bei Wind aus dieser Richtung.
struct WindWin: Equatable {
    var wind: WindDir
    var days: Int
}

/// Auswertungen ohne Datenbank (testbar).
enum Tally {
    struct Line: Identifiable, Equatable {
        var species: Species
        var sex: Sex
        var age: AgeClass
        var count: Int
        var id: String { "\(species.rawValue)-\(sex.rawValue)-\(age.rawValue)" }
    }

    /// Streckenliste: Stück je Wildart, Geschlecht und Altersklasse, Schalenwild zuerst, sonst nach Anzahl.
    static func lines(_ items: [(Species, Sex, AgeClass)]) -> [Line] {
        var counts: [String: Line] = [:]
        for (s, x, a) in items {
            let key = "\(s.rawValue)-\(x.rawValue)-\(a.rawValue)"
            counts[key, default: Line(species: s, sex: x, age: a, count: 0)].count += 1
        }
        let order = Species.allCases
        return counts.values.sorted {
            let i = order.firstIndex(of: $0.species) ?? 0, j = order.firstIndex(of: $1.species) ?? 0
            if i != j { return i < j }
            if $0.sex != $1.sex { return $0.sex.rawValue > $1.sex.rawValue }
            return (AgeClass.allCases.firstIndex(of: $0.age) ?? 0) < (AgeClass.allCases.firstIndex(of: $1.age) ?? 0)
        }
    }

    /// Eigener Text in einer Zelle, hier der Name des Reviers: Ein Semikolon darin teilt die Zeile nicht, und nichts wird als Formel gerechnet.
    private static func field(_ text: String) -> String {
        let isFormula = text.first.map { "=+-@".contains($0) } ?? false
        let safe = isFormula ? "'" + text : text
        guard safe.contains(where: { $0 == ";" || $0 == "\"" || $0.isNewline }) else { return safe }
        return "\"" + safe.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }

    /// Streckenliste als CSV (Semikolon, für Tabellen in deutscher Einstellung). Vorlage für die Meldung, keine Meldung.
    static func csv(title: String, lines: [Line]) -> String {
        var out = [field(title), "\(T("csv.species"));\(T("csv.sex"));\(T("csv.age"));\(T("csv.count"))"]
        for l in lines {
            out.append("\(l.species.title);\(l.sex.title);\(l.age.title(for: l.species));\(l.count)")
        }
        out.append("\(T("csv.total"));;;\(lines.map(\.count).reduce(0, +))")
        return out.joined(separator: "\n")
    }

    /// An wie vielen Tagen es an einem Sitz Erfolg mit Windangabe gab. Ein Tag mit zwei Winden zählt einmal.
    static func winDays(_ entries: [(seat: UUID?, wind: WindDir?, date: Date)], at seat: UUID, calendar: Calendar = TextLanguage.calendar) -> Int {
        Set(entries.filter { $0.seat == seat && $0.wind != nil }.map { calendar.startOfDay(for: $0.date) }).count
    }

    /// Bei welchem Wind es an einem Sitz Erfolg gab, der häufigste zuerst. Gezählt werden Tage, nicht Stück: Kitz und Ricke am selben Abend sind ein Erfolg.
    /// Nur eigene Einträge mit Sitz und Wind; nichts wird geschätzt.
    static func wins(_ entries: [(seat: UUID?, wind: WindDir?, date: Date)], at seat: UUID, calendar: Calendar = TextLanguage.calendar) -> [WindWin] {
        var days: [WindDir: Set<Date>] = [:]
        for entry in entries where entry.seat == seat {
            if let wind = entry.wind { days[wind, default: []].insert(calendar.startOfDay(for: entry.date)) }
        }
        // Reihenfolge der Windrose bei gleicher Zahl.
        let order = WindDir.allCases.compactMap { wind in days[wind].map { WindWin(wind: wind, days: $0.count) } }
        return order.enumerated().sorted { ($1.element.days, $0.offset) < ($0.element.days, $1.offset) }.map(\.element)
    }

    /// Stück je Einrichtung (für die Wärmekarte der Sitze).
    static func perFacility(_ ids: [UUID?]) -> [UUID: Int] {
        ids.compactMap { $0 }.reduce(into: [:]) { $0[$1, default: 0] += 1 }
    }
}

/// Gelöscht? Nach dem Löschen darf niemand mehr Felder lesen oder schreiben (SwiftData stürzt sonst ab).
extension PersistentModel {
    var isGone: Bool { isDeleted || modelContext == nil }
}
