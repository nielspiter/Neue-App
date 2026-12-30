import Foundation
import SwiftData
import PhotoCore

/// Sitze aus der Datei eines Mitjägers: ansehen immer gratis; das Windurteil dafür ein paar Tage zum Probieren, danach mit Abo.
/// Eigene Sitze und alle Einträge sind davon nie betroffen.
enum GuestGate {
    /// Tag des ersten Einlesens. Löschen und neu einlesen verlängert das Probieren nicht.
    static let key = "share.first"
    /// Der Tag des Einlesens und der folgende, damit man „morgen“ einmal planen kann.
    static let probeDays = 2

    static func locks(_ sharedAt: Date?, hasAccess: Bool, now: Date, calendar: Calendar = TextLanguage.calendar) -> Bool {
        guard !hasAccess, let sharedAt, let end = calendar.date(byAdding: .day, value: probeDays, to: calendar.startOfDay(for: sharedAt)) else { return false }
        return now >= end
    }

    /// Die guten Winde, mit denen geurteilt wird. Leer = kein Urteil.
    static func winds(_ seat: Facility, hasAccess: Bool, now: Date, calendar: Calendar = TextLanguage.calendar) -> [WindDir] {
        locks(seat.sharedAt, hasAccess: hasAccess, now: now, calendar: calendar) ? [] : seat.goodWinds
    }

    static func first(_ defaults: UserDefaults, now: Date) -> Date {
        if let saved = defaults.object(forKey: key) as? Double { return Date(timeIntervalSince1970: saved) }
        defaults.set(now.timeIntervalSince1970, forKey: key)
        return now
    }
}

/// Revier für Mitjäger als Datei: Grenze und Einrichtungen. Nie dabei: Abschüsse, Sichtungen, Ansitze, Fotos, Notizen und Kontrollen.
enum RevierShare {
    /// Weitergabe an Mitjäger ist gebaut, aber abgeschaltet: Leitbild und SOLL.md verlangen dafür das Ja des Inhabers.
    static let isEnabled = false

    static let format = "ventomap.share"
    static let version = 1
    static let maxBytes = 5_000_000

    struct Payload: Codable {
        var format: String
        var version: Int
        var revier: Backup.R
        var facilities: [Backup.F]
    }

    enum Problem: Error, Equatable {
        case notAShare, newer

        var text: String { T(self == .newer ? "share.newer" : "share.bad") }
    }

    /// Was in die Datei kommt: dem Revier zugeordnet oder in seiner Grenze. Lose Punkte anderswo (etwa zu Hause probiert) bleiben hier.
    static func facilities(of revier: Revier, in all: [Facility]) -> [Facility] {
        let boundary = revier.boundary
        return all.filter { $0.revierID == revier.id || ($0.revierID == nil && Geo.contains(boundary, $0.coord)) }
    }

    static func json(_ revier: Revier, facilities all: [Facility]) -> String? {
        let items: [Backup.F] = facilities(of: revier, in: all).map {
            Backup.F(id: $0.id, name: $0.name, kind: $0.kindRaw, lat: $0.lat, lon: $0.lon, goodWinds: $0.goodWindsRaw, note: "",
                     revierID: revier.id, lastCheck: nil, created: $0.created)
        }
        let ground = Backup.R(id: revier.id, name: revier.name, boundary: revier.boundary, created: revier.created)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        let data = try? encoder.encode(Payload(format: format, version: version, revier: ground, facilities: items))
        return data.flatMap { String(data: $0, encoding: .utf8) }
    }

    private struct Head: Decodable {
        var format: String
        var version: Int
    }

    static func isShare(_ data: Data) -> Bool {
        data.count <= maxBytes && (try? JSONDecoder().decode(Head.self, from: data))?.format == format
    }

    static func read(_ data: Data) throws -> Payload {
        guard isShare(data), let head = try? JSONDecoder().decode(Head.self, from: data) else { throw Problem.notAShare }
        guard head.version <= version else { throw Problem.newer }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard var payload = try? decoder.decode(Payload.self, from: data) else { throw Problem.notAShare }
        payload.revier.boundary = payload.revier.boundary.filter(\.isValid)
        payload.facilities = payload.facilities.filter { Coord(lat: $0.lat, lon: $0.lon).isValid }
        return payload
    }

    struct Report: Equatable {
        var revierID: UUID
        var name: String
        var added: Int
        var updated: Int
    }

    /// Legt Neues an und frischt früher Eingelesenes auf. Eigene Einträge bleiben unberührt, gelöscht wird nie etwas.
    @MainActor
    static func take(_ payload: Payload, into context: ModelContext, defaults: UserDefaults = .standard, now: Date = Date()) throws -> Report {
        let reviere = try context.fetch(FetchDescriptor<Revier>())
        let existing = try context.fetch(FetchDescriptor<Facility>())
        let since = GuestGate.first(defaults, now: now)
        let ground = payload.revier
        if let old = reviere.first(where: { $0.id == ground.id }) {
            if old.sharedAt != nil {
                old.name = String(ground.name.prefix(60))
                old.boundary = ground.boundary
            }
        } else {
            let new = Revier(name: String(ground.name.prefix(60)), boundary: ground.boundary)
            new.id = ground.id
            new.sharedAt = since
            context.insert(new)
        }
        var added = 0, updated = 0
        var known: [UUID: Facility] = [:]
        for f in existing { known[f.id] = f }
        var newKinds: [FacilityKind] = []
        for item in payload.facilities {
            let kind = FacilityKind(rawValue: item.kind) ?? .highSeat
            let coord = Coord(lat: item.lat, lon: item.lon)
            if let old = known[item.id] {
                guard old.sharedAt != nil else { continue }
                old.name = String(item.name.prefix(60))
                old.kindRaw = kind.rawValue
                old.coord = coord
                old.goodWindsRaw = item.goodWinds
                updated += 1
            } else {
                let new = Facility(name: String(item.name.prefix(60)), kind: kind, at: coord, revierID: ground.id)
                new.id = item.id
                new.goodWindsRaw = item.goodWinds
                new.sharedAt = since
                context.insert(new)
                known[item.id] = new
                newKinds.append(kind)
                added += 1
            }
        }
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
        newKinds.forEach { OthersLayer.reveal($0, defaults: defaults) }
        return Report(revierID: ground.id, name: ground.name, added: added, updated: updated)
    }

    /// Einlesen mit Meldung in Worten; `revierID` nur, wenn es geklappt hat.
    @MainActor
    static func importText(_ data: Data, into context: ModelContext, defaults: UserDefaults = .standard) -> (text: String, revierID: UUID?) {
        do {
            let report = try take(read(data), into: context, defaults: defaults)
            return (T("share.done", report.name, report.added, report.updated) + " " + T("share.probe"), report.revierID)
        } catch {
            return ((error as? Problem)?.text ?? T("share.failed"), nil)
        }
    }
}
