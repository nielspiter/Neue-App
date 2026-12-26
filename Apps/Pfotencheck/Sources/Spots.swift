import Foundation
import CoreGraphics

/// Seite des Körpers, freiwillig angegeben.
enum BodySide: String, CaseIterable, Identifiable {
    case left, right
    var id: String { rawValue }
    var title: String { T("side.\(rawValue)") }
}

/// Alles, was eine Stelle am Tier ausmacht. `point` liegt im Feld 320 x 230 der früheren Körperlinie und steht für eine Gegend,
/// `photo` auf dem eigenen Foto des Tiers.
struct SpotKey: Equatable {
    var id: UUID
    var followUpOf: UUID?
    var area: BodyArea
    var side: BodySide?
    var point: CGPoint?
    var photo: PhotoSpot?
}

/// Wo etwas am Tier sitzt: Namen der Gegend, Antippen auf dem Foto, Zusammenfassen gleicher Stellen.
enum Spots {
    /// Gegenden, die man ohne Foto als Wort wählen kann.
    static func regions(_ species: Species) -> [String] {
        switch species {
        case .dog, .cat: return ["head", "neck", "back", "chest", "flank", "belly", "leg", "hind", "tail"]
        case .rabbit: return ["head", "back", "chest", "flank", "belly", "leg", "hind", "tail"]
        case .small_pet: return ["head", "back", "flank", "belly", "leg", "hind"]
        case .bird: return ["head", "wing", "chest", "belly", "leg", "tail"]
        case .other: return []
        }
    }

    /// Mitte einer Gegend im Feld 320 x 230 (gleiches Format wie die Punkte älterer Checks).
    static func regionPoint(_ region: String, species: Species) -> CGPoint? {
        switch (region, species) {
        case ("head", .dog), ("head", .cat): return CGPoint(x: 70, y: 70)
        case ("neck", .dog), ("neck", .cat): return CGPoint(x: 126, y: 90)
        case ("chest", .dog), ("chest", .cat): return CGPoint(x: 120, y: 140)
        case ("back", .dog), ("back", .cat): return CGPoint(x: 190, y: 88)
        case ("flank", .dog), ("flank", .cat): return CGPoint(x: 190, y: 118)
        case ("belly", .dog), ("belly", .cat): return CGPoint(x: 190, y: 152)
        case ("leg", .dog), ("leg", .cat): return CGPoint(x: 130, y: 190)
        case ("hind", .dog), ("hind", .cat): return CGPoint(x: 246, y: 130)
        case ("tail", .dog), ("tail", .cat): return CGPoint(x: 285, y: 80)
        case ("head", .rabbit): return CGPoint(x: 80, y: 130)
        case ("back", .rabbit): return CGPoint(x: 190, y: 100)
        case ("chest", .rabbit): return CGPoint(x: 120, y: 175)
        case ("flank", .rabbit): return CGPoint(x: 180, y: 146)
        case ("belly", .rabbit): return CGPoint(x: 180, y: 190)
        case ("leg", .rabbit): return CGPoint(x: 160, y: 210)
        case ("hind", .rabbit): return CGPoint(x: 245, y: 150)
        case ("tail", .rabbit): return CGPoint(x: 285, y: 170)
        case ("head", .small_pet): return CGPoint(x: 70, y: 160)
        case ("back", .small_pet): return CGPoint(x: 170, y: 100)
        case ("flank", .small_pet): return CGPoint(x: 160, y: 150)
        case ("belly", .small_pet): return CGPoint(x: 160, y: 196)
        case ("leg", .small_pet): return CGPoint(x: 150, y: 212)
        case ("hind", .small_pet): return CGPoint(x: 250, y: 150)
        case ("head", .bird): return CGPoint(x: 90, y: 70)
        case ("wing", .bird): return CGPoint(x: 180, y: 130)
        case ("chest", .bird): return CGPoint(x: 110, y: 150)
        case ("belly", .bird): return CGPoint(x: 150, y: 180)
        case ("leg", .bird): return CGPoint(x: 160, y: 205)
        case ("tail", .bird): return CGPoint(x: 260, y: 170)
        default: return nil
        }
    }

    /// Bei diesen Bereichen zählt, wohin getippt wurde.
    static func isFree(_ area: BodyArea) -> Bool { area == .skin || area == .coat || area == .other }
    static func hasSide(_ area: BodyArea) -> Bool { area != .figure && area != .mouth && area != .coat }

    /// So nah (in Höhen des Tiers) gelten zwei Punkte als dieselbe Stelle.
    static let reach = 0.08

    /// Was an einer angetippten Stelle des Fotos liegt.
    struct Hit: Equatable {
        var area: BodyArea
        var side: BodySide?
        /// Der getippte Punkt; `nil` = der erkannte Punkt des Bereichs genügt.
        var point: PhotoPoint?
    }

    /// Bereich und Punkt zu einem Tippen auf das Foto: ein erkannter Punkt in der Nähe gewinnt, sonst ist es eine freie Stelle.
    /// Noch einmal auf den schon gewählten Bereich getippt, rückt der Punkt genau dorthin.
    static func hit(_ tap: PhotoPoint, anchors: PetAnchors, current: BodyArea, side: BodySide?, reach: Double = Spots.reach) -> Hit {
        let clamped = PhotoPoint(x: min(max(tap.x, 0), 1), y: min(max(tap.y, 0), 1))
        let near = anchors.points
            .compactMap { key, point -> (area: BodyArea, side: BodySide?, back: Bool, distance: Double)? in
                let parts = key.split(separator: ".").map(String.init)
                guard let area = BodyArea(rawValue: parts[0]) else { return nil }
                return (area, parts.count > 1 ? BodySide(rawValue: parts[1]) : nil, parts.count > 2, anchors.distance(point, clamped))
            }
            .min { $0.distance < $1.distance }
        if let near, near.distance <= reach {
            let again = near.area == current && (side == nil || side == near.side)
            return Hit(area: near.area, side: near.side, point: again || near.back ? clamped : nil)
        }
        // „Auge“ gewählt, aber auf diesem Foto nicht erkannt: Der Nutzer zeigt selbst, wo es ist.
        if !isFree(current), current != .figure, anchors.point(current, side: side) == nil { return Hit(area: current, side: side, point: clamped) }
        return Hit(area: isFree(current) ? current : .skin, side: isFree(current) ? side : nil, point: clamped)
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

    /// Neben dem Tier ist wenig Platz: „Pfote rechts“ statt „Pfote und Krallen rechts“, sonst liefe die Linie durch den Namen.
    static func shortName(_ check: HealthCheck, species: Species) -> String {
        let full = name(check, species: species)
        guard check.area == .paw else { return full }
        return full.replacingOccurrences(of: areaName(.paw, species), with: T(species == .bird ? "area.paw.bird.short" : "area.paw.short"))
    }

    /// „Haut, Flanke“, „Ohr rechts“.
    static func name(area: BodyArea, side: BodySide?, region: String?, species: Species) -> String {
        var name = areaName(area, species)
        if isFree(area), let region { name += ", " + T("region.\(region)") }
        guard let side else { return name }
        // Im Deutschen und Niederländischen gehört die Seite ohne Komma dazu.
        let glued = !name.contains(",") && ["de", "nl"].contains(AppLang.current)
        return name + (glued ? " " : ", ") + side.title
    }

    static func name(area: BodyArea, side: BodySide?, point: CGPoint?, photo: PhotoSpot?, species: Species) -> String {
        name(area: area, side: side, region: photo?.region ?? point.flatMap { region($0, species: species) }, species: species)
    }

    static func name(_ check: HealthCheck, species: Species) -> String {
        name(area: check.area, side: check.side, point: check.spot, photo: check.photoSpot, species: species)
    }

    static func same(_ a: SpotKey, _ b: SpotKey) -> Bool {
        if a.followUpOf == b.id || b.followUpOf == a.id { return true }
        guard a.area == b.area else { return false }
        if let first = a.side, let second = b.side, first != second { return false }
        guard isFree(a.area) else { return true }
        if let first = a.photo, let second = b.photo { return first.distance(to: second).map { $0 <= reach } ?? false }
        // Haut und „etwas anderes“ ohne Punkt: nie behaupten, es sei dieselbe Stelle. Beim Fell gilt ohne Punkt der ganze Körper.
        guard let p = a.point, let q = b.point else {
            return a.area == .coat && a.point == nil && b.point == nil && a.photo == nil && b.photo == nil
        }
        // Zweimal dieselbe Gegend als Wort gewählt ist noch nicht dieselbe Stelle.
        return p != q && distance(p, q) <= 36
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
