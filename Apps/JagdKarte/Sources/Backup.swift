import CoreTransferable
import Foundation
import SwiftData
import UniformTypeIdentifiers

/// Sicherung als lesbare JSON-Datei, zum Ablegen in „Dateien“. Ohne Fotos (steht auch in der App).
enum Backup {
    struct Payload: Codable {
        /// 2 (22.12.): letzte Kontrolle, Wind beim Abschuss, Revier je Eintrag. 3 (24.12.): eigene Kennung je Abschuss und Sichtung.
        /// 4 (25.12.): Ansitze, seit 27.12. auch der laufende (ohne Ende). Ältere Fassungen laden weiter.
        var version = 4
        var reviere: [R]
        var facilities: [F]
        var harvests: [H]
        var sightings: [S]
        var sittings: [Sitting]?
    }
    struct R: Codable { var id: UUID; var name: String; var boundary: [Coord]; var created: Date?; var sharedAt: Date? }
    struct F: Codable {
        var id: UUID; var name: String; var kind: String; var lat: Double; var lon: Double; var goodWinds: String; var note: String
        var revierID: UUID?; var lastCheck: Date?; var created: Date?; var sharedAt: Date?
    }
    struct H: Codable {
        var id: UUID?
        var species: String; var sex: String; var age: String; var weightKg: Double?; var date: Date; var lat: Double; var lon: Double
        var facilityID: UUID?; var hunt: String; var note: String; var wind: String?; var revierID: UUID?
    }
    struct S: Codable {
        var id: UUID?
        var species: String; var count: Int; var date: Date; var lat: Double; var lon: Double; var facilityID: UUID?; var note: String; var revierID: UUID?
    }

    static func json(reviere: [Revier], facilities: [Facility], harvests: [Harvest], sightings: [Sighting], sittings: [Sitting] = []) -> String {
        let r: [R] = reviere.map { R(id: $0.id, name: $0.name, boundary: $0.boundary, created: $0.created, sharedAt: $0.sharedAt) }
        let f: [F] = facilities.map {
            F(id: $0.id, name: $0.name, kind: $0.kindRaw, lat: $0.lat, lon: $0.lon, goodWinds: $0.goodWindsRaw, note: $0.note,
              revierID: $0.revierID, lastCheck: $0.lastCheck, created: $0.created, sharedAt: $0.sharedAt)
        }
        let h: [H] = harvests.map {
            H(id: $0.id, species: $0.speciesRaw, sex: $0.sexRaw, age: $0.ageRaw, weightKg: $0.weightKg, date: $0.date, lat: $0.lat, lon: $0.lon,
              facilityID: $0.facilityID, hunt: $0.huntRaw, note: $0.note, wind: $0.windRaw, revierID: $0.revierID)
        }
        let s: [S] = sightings.map {
            S(id: $0.id, species: $0.speciesRaw, count: $0.count, date: $0.date, lat: $0.lat, lon: $0.lon, facilityID: $0.facilityID,
              note: $0.note, revierID: $0.revierID)
        }
        let enc = JSONEncoder()
        enc.outputFormatting = [.prettyPrinted, .sortedKeys]
        enc.dateEncodingStrategy = .iso8601
        return (try? enc.encode(Payload(reviere: r, facilities: f, harvests: h, sightings: s, sittings: sittings))).flatMap { String(data: $0, encoding: .utf8) } ?? "{}"
    }

    /// Welche Einträge einer Sicherung sind neu? Gleiche Kennung = schon da. Fehlt die Kennung (ältere Fassung, oder der Bestand wurde aus einer
    /// älteren Fassung eingelesen), zählt gleiche Wildart, Zeit und Stelle – aber jeder vorhandene Eintrag deckt nur einen ab:
    /// zwei Frischlinge aus derselben Minute bleiben zwei.
    static func newItems<Item>(_ items: [Item], id: (Item) -> UUID?, key: (Item) -> String, existing: [(id: UUID, key: String)]) -> [Item] {
        let incoming = Set(items.compactMap(id))
        let present = Set(existing.map(\.id))
        // Vorhandene, die über ihre Kennung schon zugeordnet sind, decken keinen zweiten Eintrag ab.
        var open: [String: Int] = [:]
        for e in existing where !incoming.contains(e.id) { open[e.key, default: 0] += 1 }
        return items.filter { item in
            if let i = id(item), present.contains(i) { return false }
            let k = key(item)
            if let left = open[k], left > 0 { open[k] = left - 1; return false }
            return true
        }
    }

    /// Was eingelesen wurde und was nicht. Nichts fällt still weg.
    struct Report: Equatable {
        /// Neu angelegte Einträge, Ansitze mitgezählt.
        var added = 0
        /// Einträge ohne gültigen Ort oder mit unmöglichen Zeiten.
        var unreadable = 0
        /// Läuft jetzt hier weiter.
        var resumed: Sitting?
        /// Laufende Ansitze, die nicht übernommen wurden, weil hier schon einer läuft.
        var left: [Sitting] = []

        /// Die Meldung nach dem Einlesen. „Alles schon da“ nur, wenn wirklich nichts ausgelassen wurde.
        var text: String {
            var parts: [String]
            switch added {
            case 0: parts = [T(left.isEmpty && unreadable == 0 ? "me.import.nothing" : "me.import.none")]
            case 1: parts = [T("me.import.one")]
            default: parts = [T("me.import.ok", added)]
            }
            if let resumed { parts.append(T("me.import.resumed", resumed.seatName, resumed.startText())) }
            parts += left.map { T("me.import.left", $0.seatName, $0.startText()) }
            if unreadable > 0 { parts.append(T("me.import.bad", unreadable)) }
            return parts.joined(separator: " ")
        }
    }

    /// Warum nichts eingelesen wurde: die falsche Datei oder kein Platz zum Ablegen.
    static func failure(_ error: Error) -> String { T(error is DecodingError ? "me.import.fail" : "me.import.notSaved") }

    /// Liest eine Sicherung ein; schon Vorhandenes wird übersprungen.
    @MainActor
    static func restore(_ data: Data, into context: ModelContext, log: SittingLog? = nil, defaults: UserDefaults = .standard) throws -> Report {
        let dec = JSONDecoder()
        dec.dateDecodingStrategy = .iso8601
        let p = try dec.decode(Payload.self, from: data)
        let reviere = Set(try context.fetch(FetchDescriptor<Revier>()).map(\.id))
        let facilities = Set(try context.fetch(FetchDescriptor<Facility>()).map(\.id))
        let harvests = try context.fetch(FetchDescriptor<Harvest>()).map { (id: $0.id, key: key($0.speciesRaw, $0.date, $0.lat, $0.lon)) }
        let sightings = try context.fetch(FetchDescriptor<Sighting>()).map { (id: $0.id, key: key($0.speciesRaw, $0.date, $0.lat, $0.lon)) }
        var added = 0
        var unreadable = p.facilities.filter { !Coord(lat: $0.lat, lon: $0.lon).isValid }.count
        var newKinds: [FacilityKind] = []
        for r in p.reviere where !reviere.contains(r.id) {
            let n = Revier(name: r.name, boundary: r.boundary.filter(\.isValid))
            n.id = r.id
            n.sharedAt = r.sharedAt
            if let c = r.created { n.created = c }  // Reihenfolge der Reviere bleibt (erstes Revier = Ort für Wind und Licht)
            context.insert(n); added += 1
        }
        for f in p.facilities where !facilities.contains(f.id) && Coord(lat: f.lat, lon: f.lon).isValid {
            let n = Facility(name: f.name, kind: FacilityKind(rawValue: f.kind) ?? .highSeat, at: Coord(lat: f.lat, lon: f.lon), revierID: f.revierID)
            n.id = f.id
            n.sharedAt = f.sharedAt
            n.goodWindsRaw = f.goodWinds
            n.note = f.note
            n.lastCheck = f.lastCheck
            if let c = f.created { n.created = c }
            context.insert(n); added += 1
            newKinds.append(n.kind)
        }
        let validHarvests = p.harvests.filter { Coord(lat: $0.lat, lon: $0.lon).isValid }
        unreadable += p.harvests.count - validHarvests.count
        for h in newItems(validHarvests, id: { $0.id }, key: { key($0.species, $0.date, $0.lat, $0.lon) }, existing: harvests) {
            let n = Harvest(species: Species(rawValue: h.species) ?? .sonstige, sex: Sex(rawValue: h.sex) ?? .unknown,
                            age: AgeClass(rawValue: h.age) ?? .unknown, date: h.date, at: Coord(lat: h.lat, lon: h.lon))
            if let id = h.id { n.id = id }
            n.weightKg = h.weightKg
            n.facilityID = h.facilityID
            n.huntRaw = h.hunt
            n.note = h.note
            n.windRaw = h.wind
            n.revierID = h.revierID
            context.insert(n); added += 1
        }
        let validSightings = p.sightings.filter { Coord(lat: $0.lat, lon: $0.lon).isValid }
        unreadable += p.sightings.count - validSightings.count
        for s in newItems(validSightings, id: { $0.id }, key: { key($0.species, $0.date, $0.lat, $0.lon) }, existing: sightings) {
            let n = Sighting(species: Species(rawValue: s.species) ?? .sonstige, count: min(max(s.count, 1), 99), date: s.date, at: Coord(lat: s.lat, lon: s.lon))
            if let id = s.id { n.id = id }
            n.facilityID = s.facilityID
            n.note = s.note
            n.revierID = s.revierID
            context.insert(n); added += 1
        }
        try context.save()
        newKinds.forEach { OthersLayer.reveal($0, defaults: defaults) }
        let sat = log?.merge(p.sittings ?? []) ?? SittingLog.Merge()
        return Report(added: added + sat.added, unreadable: unreadable + sat.unreadable, resumed: sat.resumed, left: sat.left)
    }

    /// Vergleichsschlüssel: Sekunden genau (ISO-Datum verliert Bruchteile), Stelle auf etwa 1 m.
    static func key(_ species: String, _ date: Date, _ lat: Double, _ lon: Double) -> String {
        "\(species)|\(Int(date.timeIntervalSince1970))|\(Int((lat * 1e5).rounded()))|\(Int((lon * 1e5).rounded()))"
    }
}

/// „Alle Daten löschen“: Einträge samt Fotos und die Einstellungen dieser App. Das Abo liegt bei Apple und bleibt.
enum Wipe {
    /// Eigene Einstellungen der App (Wind räumt `WindStore.reset` selbst auf).
    static let settingKeys = ["map.kind", "map.facilities", OthersLayer.key, GuestGate.key, "map.harvests.on", "map.sightings.on", "map.revier", "map.rings", LanguageChoice.storageKey, DuskMode.storageKey,
                              LookVariant.storageKey]

    @MainActor
    static func entries(in context: ModelContext) throws {
        // Einzeln statt als Sammelbefehl: so verschwinden auch die ausgelagerten Fotodateien und offene Listen bekommen es mit.
        for h in try context.fetch(FetchDescriptor<Harvest>()) { context.delete(h) }
        for s in try context.fetch(FetchDescriptor<Sighting>()) { context.delete(s) }
        for f in try context.fetch(FetchDescriptor<Facility>()) { context.delete(f) }
        for r in try context.fetch(FetchDescriptor<Revier>()) { context.delete(r) }
        try context.save()
    }

    static func settings(_ defaults: UserDefaults = .standard) {
        settingKeys.forEach { defaults.removeObject(forKey: $0) }
    }
}

/// Sicherung als echte Datei beim Teilen („In Dateien sichern“).
struct BackupFile: Transferable {
    let text: String
    let name: String

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .json) { file in Data(file.text.utf8) }
            .suggestedFileName { file in file.name }
    }
}

/// Streckenliste als Tabelle: CSV mit Kennung für UTF-8, damit Excel Umlaute richtig zeigt.
struct CSVFile: Transferable {
    let text: String
    let name: String

    static func data(_ text: String) -> Data { Data([0xEF, 0xBB, 0xBF]) + Data(text.utf8) }

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .commaSeparatedText) { file in CSVFile.data(TableRegion.adapted(file.text)) }
            .suggestedFileName { file in file.name }
    }
}
