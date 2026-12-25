import SwiftUI
import Observation

/// Schadensakte: was passiert ist, was betroffen ist und was schon erledigt wurde. Bleibt offen, bis der Nutzer sie abschließt.
struct ClaimDraft: Codable, Equatable {
    enum Cause: String, Codable, CaseIterable, Identifiable {
        case burglary, water, fire, storm, other
        var id: String { rawValue }
        var title: String { T("claim.cause.\(rawValue)") }
        /// Was mit einem Stück bei dieser Ursache meistens passiert ist (änderbar).
        var usualDamage: Damage { self == .burglary ? .stolen : .damaged }
    }

    enum Damage: String, Codable, CaseIterable, Identifiable {
        case stolen, damaged, destroyed
        var id: String { rawValue }
        var title: String { T("claim.damage.\(rawValue)") }
    }

    /// Schritte, in der Reihenfolge, in der sie anstehen. Quellen: Verbraucherzentrale (Einbruch), Finanztip (Schadensfall).
    enum Step: String, Codable, CaseIterable, Identifiable {
        case limit, police, cards, insurer, photos, keep, list
        var id: String { rawValue }
        var title: String { T("claim.step.\(rawValue)") }
        var detail: String { T("claim.step.\(rawValue).d") }
    }

    var date: Date = .now
    var cause: Cause?
    /// Kennung des Eintrags (Text) → was damit passiert ist.
    var affected: [String: Damage] = [:]
    var policeReference = ""
    var claimNumber = ""
    var done: Set<Step> = []

    static func steps(for cause: Cause?) -> [Step] {
        switch cause {
        case .burglary: return [.police, .cards, .insurer, .photos, .list]
        case .water, .fire, .storm: return [.limit, .insurer, .photos, .keep, .list]
        case .other, nil: return [.insurer, .photos, .keep, .list]
        }
    }

    var steps: [Step] { Self.steps(for: cause) }
    var openSteps: Int { steps.filter { !done.contains($0) }.count }

    func damage(of id: UUID) -> Damage? { affected[id.uuidString] }
    var selectedIDs: Set<UUID> { Set(affected.keys.compactMap(UUID.init(uuidString:))) }

    /// Betroffene Einträge, die es noch gibt (Gelöschtes zählt nicht mehr mit).
    func items(in rooms: [Room]) -> [Item] {
        rooms.flatMap(\.items).filter { affected[$0.id.uuidString] != nil }
    }

    enum Extent { case none, some, all }

    func extent(of items: [Item]) -> Extent {
        let hit = items.filter { affected[$0.id.uuidString] != nil }.count
        if hit == 0 { return .none }
        return hit == items.count ? .all : .some
    }

    mutating func toggle(_ id: UUID) {
        let key = id.uuidString
        if affected[key] == nil { affected[key] = cause?.usualDamage ?? .damaged } else { affected[key] = nil }
    }

    /// Ganzer Raum: ist schon etwas markiert, wird alles frei; sonst sind alle Stücke betroffen.
    mutating func toggleRoom(_ items: [Item]) {
        if extent(of: items) == .none {
            for item in items { affected[item.id.uuidString] = cause?.usualDamage ?? .damaged }
        } else {
            for item in items { affected[item.id.uuidString] = nil }
        }
    }

    /// Andere Ursache: Vorgaben ziehen mit, von Hand Geändertes bleibt.
    mutating func setCause(_ new: Cause?) {
        let before = cause?.usualDamage ?? .damaged
        let after = new?.usualDamage ?? .damaged
        cause = new
        for (key, value) in affected where value == before { affected[key] = after }
    }

    var isEmpty: Bool { cause == nil && affected.isEmpty && policeReference.isEmpty && claimNumber.isEmpty && done.isEmpty }
}

/// Die eine offene Schadensakte, gespeichert nur auf dem iPhone (und in der Sicherungsdatei).
@MainActor
@Observable
final class ClaimBook {
    nonisolated static let key = "habgut.claim"
    private(set) var draft: ClaimDraft?

    init() { draft = Self.load() }

    func set(_ new: ClaimDraft?) {
        draft = new?.isEmpty == true ? nil : new
        Self.store(new)
    }

    func reload() { draft = Self.load() }

    nonisolated static func load(_ defaults: UserDefaults = .standard) -> ClaimDraft? {
        defaults.data(forKey: key).flatMap { try? JSONDecoder().decode(ClaimDraft.self, from: $0) }
    }

    nonisolated static func store(_ draft: ClaimDraft?, _ defaults: UserDefaults = .standard) {
        // Eine leere Akte ist keine Akte.
        if let draft, !draft.isEmpty, let data = try? JSONEncoder().encode(draft) {
            defaults.set(data, forKey: key)
        } else {
            defaults.removeObject(forKey: key)
        }
    }
}
