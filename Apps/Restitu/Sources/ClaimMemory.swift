import Foundation

/// Was sich die App zur Liste der Klagen merkt, nur auf diesem iPhone: welche Einträge neu dazukamen und bei welchen Klagen
/// man an die Anmeldung erinnert werden möchte. Gesendet wird davon nichts.
struct ClaimMemory: Codable, Equatable {
    static let key = "restitu.claims"
    /// So lange heißt ein ungeöffneter Eintrag „neu“.
    static let newDays = 30

    struct Watch: Codable, Equatable {
        /// Letzter Abruf der Liste (beim Einschalten: dieser Zeitpunkt).
        var checkedAt: Date
        /// Seit wann die Liste die Anmeldung als offen nennt.
        var openedAt: Date?
    }

    /// Alle Kennungen, die schon einmal in der Liste standen; nil vor dem ersten Mal.
    var known: Set<String>?
    var newSince: [String: Date] = [:]
    var watched: [String: Watch] = [:]

    static func load(_ defaults: UserDefaults) -> ClaimMemory {
        defaults.data(forKey: key).flatMap { try? JSONDecoder().decode(ClaimMemory.self, from: $0) } ?? ClaimMemory()
    }

    /// Eine Liste gilt ab jetzt. Beim ersten Mal ist nichts „neu“, danach jede Kennung, die noch nie dabei war.
    mutating func take(_ list: [Proceeding], now: Date) {
        let ids = Set(list.map(\.id))
        if let known {
            for id in ids.subtracting(known) { newSince[id] = now }
        }
        known = (known ?? []).union(ids)
        for p in list {
            guard var watch = watched[p.id] else { continue }
            watch.openedAt = p.state(now: now) == .open ? watch.openedAt ?? now : nil
            watched[p.id] = watch
        }
    }

    /// Die Liste wurde gerade abgerufen, auch wenn sich nichts geändert hat.
    mutating func checked(_ now: Date) {
        for id in watched.keys { watched[id]?.checkedAt = now }
    }

    mutating func setWatched(_ id: String, _ on: Bool, now: Date) {
        watched[id] = on ? Watch(checkedAt: now) : nil
    }

    /// Der Eintrag wurde geöffnet: nicht mehr neu, und eine gemeldete Öffnung ist gelesen.
    mutating func seen(_ id: String) {
        newSince[id] = nil
        if hasOpened(id) { watched[id] = nil }
    }

    func isNew(_ id: String, now: Date) -> Bool {
        newSince[id].map { now.timeIntervalSince($0) < Double(Self.newDays) * 86_400 } ?? false
    }

    func isWatched(_ id: String) -> Bool { watched[id] != nil }

    /// Vorgemerkt, und die Anmeldung ist inzwischen offen.
    func hasOpened(_ id: String) -> Bool { watched[id]?.openedAt != nil }
}
