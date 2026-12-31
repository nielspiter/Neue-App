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
    /// Kennung → wie viele Stücke betroffen sind, wenn es nicht alle sind („2 von 4 Stühlen“). Ältere Akten haben das Feld nicht: alle.
    var counts: [String: Int]? = nil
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

    /// Betroffene Anzahl einer Sache.
    func portion(of item: Item) -> Portion {
        guard let count = counts?[item.id.uuidString], count < item.count else { return Portion(item) }
        return Portion(item, count: count)
    }

    /// Nur ein Teil ist betroffen; die volle Anzahl braucht keinen Eintrag und zieht mit, wenn die Liste berichtigt wird.
    mutating func setCount(_ count: Int, of item: Item) {
        let key = item.id.uuidString
        guard affected[key] != nil else { return }
        var all = counts ?? [:]
        all[key] = count < item.count ? max(count, 1) : nil
        counts = all.isEmpty ? nil : all
    }

    /// Was nicht mehr markiert ist, hat auch keine Anzahl.
    private mutating func dropCounts() {
        let left = (counts ?? [:]).filter { affected[$0.key] != nil }
        counts = left.isEmpty ? nil : left
    }

    /// Betroffene Einträge mit ihrer Anzahl; Summe, PDF und Liste für die Polizei rechnen damit.
    func portions(in rooms: [Room]) -> [Portion] { items(in: rooms).map { portion(of: $0) } }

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
        dropCounts()
    }

    /// Ganzer Raum: ist schon etwas markiert, wird alles frei; sonst sind alle Stücke betroffen.
    mutating func toggleRoom(_ items: [Item]) {
        if extent(of: items) == .none {
            for item in items { affected[item.id.uuidString] = cause?.usualDamage ?? .damaged }
        } else {
            for item in items { affected[item.id.uuidString] = nil }
        }
        dropCounts()
    }

    /// Schalter „Ganzer Raum“: Schon Markiertes behält seine Angabe.
    mutating func setRoom(_ items: [Item], affected isOn: Bool) {
        for item in items {
            let key = item.id.uuidString
            if isOn { affected[key] = affected[key] ?? cause?.usualDamage ?? .damaged } else { affected[key] = nil }
        }
        dropCounts()
    }

    /// Der erste offene Schritt und seine Nummer; nil, wenn alles erledigt ist.
    var nextStep: (step: Step, number: Int)? {
        steps.firstIndex { !done.contains($0) }.map { (step: steps[$0], number: $0 + 1) }
    }

    /// Nach einem Einbruch sind Sachen weg, sonst betroffen.
    var isGone: Bool { cause == .burglary }

    /// Zeile unter einem Raum: „Fernseher weg“, „3 von 7 weg“, „2 von 7 betroffen“.
    func caption(for room: Room) -> String {
        if room.items.isEmpty { return T("claim.notlisted") }
        let hit = room.items.filter { affected[$0.id.uuidString] != nil }
        guard let first = hit.first else { return PlanRoom.valueText(room) }
        if hit.count == 1 {
            let part = portion(of: first)
            let name = part.isPart ? part.title(first.shortName) : first.shortName
            return T(isGone ? "claim.gone.one" : "claim.hit.one", name)
        }
        return T(isGone ? "claim.gone.count" : "claim.hit.count", "\(hit.count)", "\(room.items.count)")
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
    /// Eine Akte, die sich nicht lesen ließ, liegt hier beiseite, statt von der nächsten überschrieben zu werden.
    nonisolated static let brokenKey = "habgut.claim.broken"
    private(set) var draft: ClaimDraft?

    init() { draft = Self.load() }

    func set(_ new: ClaimDraft?) {
        let next = new?.isEmpty == true ? nil : new
        // Die Akte gehört zur Sicherung: Eine Änderung zählt wie eine an der Liste.
        if next != draft { ChangeLog.note() }
        draft = next
        Self.store(new)
    }

    func reload() { draft = Self.load() }

    nonisolated static func load(_ defaults: UserDefaults = .standard) -> ClaimDraft? {
        guard let data = defaults.data(forKey: key) else { return nil }
        if let draft = try? JSONDecoder().decode(ClaimDraft.self, from: data) { return draft }
        defaults.set(data, forKey: brokenKey)
        return nil
    }

    nonisolated static func store(_ draft: ClaimDraft?, _ defaults: UserDefaults = .standard) {
        // Eine leere Akte ist keine Akte.
        guard let draft, !draft.isEmpty else {
            defaults.removeObject(forKey: key)
            return
        }
        // Lässt sie sich nicht schreiben, bleibt der letzte gute Stand.
        if let data = try? JSONEncoder().encode(draft) { defaults.set(data, forKey: key) }
    }
}
