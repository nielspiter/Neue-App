import Foundation
import CoreGraphics

/// Seite des Körpers, freiwillig angegeben.
enum BodySide: String, CaseIterable, Identifiable {
    case left, right
    var id: String { rawValue }
    var title: String { T("side.\(rawValue)") }
}

/// Alles, was eine Stelle am Tier ausmacht. Der Punkt liegt im Feld der Körperlinie (320 x 230).
struct SpotKey: Equatable {
    var id: UUID
    var followUpOf: UUID?
    var area: BodyArea
    var side: BodySide?
    var point: CGPoint?
}

/// Wo etwas am Tier sitzt: Punkte auf der Körperlinie, Namen der Gegend, Zusammenfassen gleicher Stellen.
enum Spots {
    /// Fester Punkt je Bereich; bei Haut, Fell und „etwas anderes“ nur der Vorschlag, bis jemand auf die Linie tippt.
    static func anchor(_ area: BodyArea, _ species: Species) -> CGPoint {
        let line = BodyLine.of(species)
        switch (area, species) {
        case (.eye, _): return line.eye ?? CGPoint(x: 160, y: 128)
        case (_, .other): return CGPoint(x: 160, y: 160)
        case (.ear, .dog): return CGPoint(x: 98, y: 64)
        case (.ear, .cat): return CGPoint(x: 78, y: 54)
        case (.ear, .rabbit): return CGPoint(x: 101, y: 48)
        case (.ear, .small_pet): return CGPoint(x: 104, y: 125)
        case (.ear, .bird): return CGPoint(x: 97, y: 70)
        case (.mouth, .dog): return CGPoint(x: 38, y: 90)
        case (.mouth, .cat): return CGPoint(x: 38, y: 96)
        case (.mouth, .rabbit): return CGPoint(x: 53, y: 142)
        case (.mouth, .small_pet): return CGPoint(x: 44, y: 173)
        case (.mouth, .bird): return CGPoint(x: 44, y: 84)
        case (.paw, .dog): return CGPoint(x: 126, y: 211)
        case (.paw, .cat): return CGPoint(x: 118, y: 211)
        case (.paw, .rabbit): return CGPoint(x: 107, y: 212)
        case (.paw, .small_pet): return CGPoint(x: 104, y: 212)
        case (.paw, .bird): return CGPoint(x: 157, y: 217)
        case (.coat, .rabbit): return CGPoint(x: 206, y: 112)
        case (.coat, .small_pet): return CGPoint(x: 176, y: 108)
        case (.coat, .bird): return CGPoint(x: 176, y: 128)
        case (.coat, _): return CGPoint(x: 172, y: 92)
        case (.figure, _): return CGPoint(x: 190, y: 140)
        case (.skin, .bird), (.other, .bird): return CGPoint(x: 118, y: 158)
        case (.skin, .rabbit), (.other, .rabbit): return CGPoint(x: 158, y: 146)
        case (.skin, .small_pet), (.other, .small_pet): return CGPoint(x: 160, y: 150)
        case (.skin, _), (.other, _): return CGPoint(x: 206, y: 118)
        }
    }

    /// Bei diesen Bereichen zählt, wohin getippt wurde.
    static func isFree(_ area: BodyArea) -> Bool { area == .skin || area == .coat || area == .other }
    static func hasSide(_ area: BodyArea) -> Bool { area != .figure && area != .mouth && area != .coat }

    /// Bereich und Punkt zu einem Fingertipp auf die Körperlinie. Ein schon gewählter freier Bereich bleibt.
    static func hit(_ point: CGPoint, species: Species, current: BodyArea) -> (area: BodyArea, point: CGPoint) {
        let clamped = CGPoint(x: min(max(point.x, 12), 308), y: min(max(point.y, 14), 218))
        if species != .other {
            let near = [BodyArea.eye, .ear, .mouth, .paw]
                .map { (area: $0, distance: distance(anchor($0, species), clamped)) }
                .min { $0.distance < $1.distance }
            if let near, near.distance <= 17 { return (near.area, anchor(near.area, species)) }
        }
        return (isFree(current) ? current : .skin, clamped)
    }

    /// Gegend am Körper als Text-Schlüssel („back“, „flank“ …); `nil`, wenn keine sinnvoll ist.
    static func region(_ point: CGPoint, species: Species) -> String? {
        let x = point.x, y = point.y
        switch species {
        case .dog, .cat:
            if x < 112 && y < 112 { return "head" }
            if x > 262 && y < 112 { return "tail" }
            if y > 166 { return "leg" }
            if x < 142 { return y < 108 ? "neck" : "chest" }
            if y < 98 { return "back" }
            if x > 234 { return "hind" }
            return y > 138 ? "belly" : "flank"
        case .rabbit:
            if x < 110 && y < 162 { return "head" }
            if x > 270 { return "tail" }
            if y > 200 { return "leg" }
            if y < 112 { return "back" }
            if x < 132 { return "chest" }
            if x > 222 { return "hind" }
            return y > 182 ? "belly" : "flank"
        case .small_pet:
            if x < 100 && y < 190 { return "head" }
            if y > 206 { return "leg" }
            if y < 112 { return "back" }
            if x > 230 { return "hind" }
            return y > 186 ? "belly" : "flank"
        case .bird:
            if x < 122 && y < 96 { return "head" }
            if y > 192 && x < 230 { return "leg" }
            if x > 238 { return "tail" }
            if x > 116 && y < 170 { return "wing" }
            return x < 124 ? "chest" : "belly"
        case .other:
            return nil
        }
    }

    /// Name eines Bereichs, bei Vögeln mit den passenden Wörtern (Gefieder, Schnabel, Fuß).
    static func areaName(_ area: BodyArea, _ species: Species) -> String {
        if species == .bird, area == .coat || area == .mouth || area == .paw { return T("area.\(area.rawValue).bird") }
        return T("area.\(area.rawValue)")
    }

    /// „Haut · Flanke“, „Ohr · rechts“.
    static func name(area: BodyArea, side: BodySide?, point: CGPoint?, species: Species) -> String {
        var parts = [areaName(area, species)]
        if isFree(area), let point, let region = region(point, species: species) { parts.append(T("region.\(region)")) }
        if let side { parts.append(side.title) }
        return parts.joined(separator: " · ")
    }

    static func same(_ a: SpotKey, _ b: SpotKey) -> Bool {
        if a.followUpOf == b.id || b.followUpOf == a.id { return true }
        guard a.area == b.area else { return false }
        if let first = a.side, let second = b.side, first != second { return false }
        guard isFree(a.area) else { return true }
        // Haut und „etwas anderes“ ohne Punkt: nie behaupten, es sei dieselbe Stelle. Beim Fell gilt ohne Punkt der ganze Körper.
        guard let p = a.point, let q = b.point else { return a.area == .coat && a.point == nil && b.point == nil }
        return distance(p, q) <= 36
    }

    /// Fasst Checks derselben Stelle zusammen. Eingabe neueste zuerst; Ausgabe: Stellen und Einträge neueste zuerst.
    static func group(_ keys: [SpotKey]) -> [[UUID]] {
        var groups: [[SpotKey]] = []
        for key in keys.reversed() {
            if let parent = key.followUpOf, let index = groups.firstIndex(where: { $0.contains { $0.id == parent } }) {
                groups[index].append(key)
            } else if let index = groups.lastIndex(where: { group in group.last.map { same($0, key) } ?? false }) {
                groups[index].append(key)
            } else {
                groups.append([key])
            }
        }
        let order = Dictionary(uniqueKeysWithValues: keys.enumerated().map { ($0.element.id, $0.offset) })
        return groups
            .map { $0.map(\.id).reversed() as [UUID] }
            .sorted { (order[$0[0]] ?? 0) < (order[$1[0]] ?? 0) }
    }

    static func distance(_ a: CGPoint, _ b: CGPoint) -> CGFloat { hypot(a.x - b.x, a.y - b.y) }
}

/// Eine Stelle am Tier mit allen Checks, neueste zuerst.
struct SpotGroup: Identifiable {
    let checks: [HealthCheck]
    var latest: HealthCheck { checks[0] }
    var id: UUID { checks[checks.count - 1].id }
    var isOpen: Bool { checks.contains(where: \.isOpen) }
    /// Solange etwas offen ist, zählt die dringendste offene Stufe, sonst die letzte.
    var urgency: Urgency { checks.filter(\.isOpen).map(\.urgency).max() ?? latest.urgency }
    /// Der Check, der gerade etwas verlangt, sonst der neueste.
    var relevant: HealthCheck { checks.filter(\.isOpen).max { $0.urgency < $1.urgency } ?? latest }

    static func make(_ checks: [HealthCheck]) -> [SpotGroup] {
        let byID = Dictionary(checks.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        return Spots.group(byID.count == checks.count ? checks.map(\.spotKey) : [])
            .compactMap { ids in
                let members = ids.compactMap { byID[$0] }
                return members.isEmpty ? nil : SpotGroup(checks: members)
            }
    }
}
