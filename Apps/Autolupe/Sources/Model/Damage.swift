import Foundation

/// Derselbe Schaden, von zwei Stationen aus fotografiert, zählt einmal. Reine Rechnung (getestet).
enum Damage {
    enum Relation: Equatable, Sendable {
        case different
        /// Kann derselbe Schaden sein: Die App fragt und zählt ihn bis zur Antwort einmal.
        case unsure
        case same
    }

    /// Zwei Funde, die derselbe Schaden sind oder sein können.
    struct Link: Identifiable, Equatable, Sendable {
        let first: Finding
        let second: Finding
        let relation: Relation
        /// Antwort des Nutzers: derselbe (`true`), zwei verschiedene (`false`), noch keine (`nil`).
        let answer: Bool?
        /// Beide stecken gerade in einem Betrag.
        let isMerged: Bool
        var id: String { Damage.key(first.id, second.id) }
        var asks: Bool { relation == .unsure && answer == nil }

        var text: String {
            if asks { return T("same.ask", first.title, first.station.number, second.title, second.station.number) }
            return T(isMerged ? "same.once" : "same.two", first.title, first.station.number, second.title, second.station.number)
        }
    }

    static func key(_ a: UUID, _ b: UUID) -> String { [a.uuidString, b.uuidString].sorted().joined(separator: "|") }

    static func isMoreImportant(_ a: Finding, _ b: Finding) -> Bool {
        if a.isFlag != b.isFlag { return a.isFlag }
        if a.severity.rank != b.severity.rank { return a.severity.rank > b.severity.rank }
        return a.discountHigh > b.discountHigh
    }

    static func relation(_ a: Finding, _ b: Finding) -> Relation {
        guard a.station != b.station, isRelated(a.kind, b.kind) else { return .different }
        let sideA = side(a), sideB = side(b)
        if let sideA, let sideB, sideA != sideB, sideA != "center", sideB != "center" { return .different }
        guard let partA = CarPart.of(a), let partB = CarPart.of(b) else {
            // Ein Bauteil fehlt: möglich nur, wenn beide Stationen dieselbe Ecke zeigen.
            return isNeighbour(a.station, b.station) ? .unsure : .different
        }
        guard partA == partB else { return .different }
        return a.kind == b.kind && sideA != nil && sideA == sideB ? .same : .unsure
    }

    /// Seite am Auto. Wer links am Auto steht, fotografiert links; widerspricht die KI dem, ist die Seite unklar.
    private static func side(_ finding: Finding) -> String? {
        let named = finding.side.flatMap { ["left", "right", "center"].contains($0) ? $0 : nil }
        guard let station = finding.station.side?.rawValue, let named, named != "center" else { return named ?? finding.station.side?.rawValue }
        return named == station ? named : nil
    }

    private static let bodyKinds: Set<String> = ["paint", "panel_gap", "dent", "scratch", "crack", "rust", "structure"]

    /// Dieselbe Stelle heißt nicht jedes Mal gleich („Riss“ und „Kratzer“ am selben Stoßfänger).
    private static func isRelated(_ a: String, _ b: String) -> Bool {
        if a == b || a == "other" || b == "other" || bodyKinds.isSuperset(of: [a, b]) { return true }
        return Set([a, b]).isSubset(of: ["crack", "glass"]) || Set([a, b]).isSubset(of: ["crack", "light"])
    }

    private static func isNeighbour(_ a: StationID, _ b: StationID) -> Bool {
        let ring: [StationID] = [.front, .fenderFR, .sideR, .rearR, .rear, .rearL, .sideL, .fenderFL]
        if let i = ring.firstIndex(of: a), let j = ring.firstIndex(of: b) { return abs(i - j) == 1 || abs(i - j) == ring.count - 1 }
        let pair: Set<StationID> = [a, b]
        // Räder sind an den vier Ecken und an der Seite mit im Bild, die Klappe beim Kofferraum.
        if pair.contains(.tires) { return !pair.isDisjoint(with: [.fenderFR, .fenderFL, .rearR, .rearL, .sideR, .sideL]) }
        if pair.contains(.trunk) { return !pair.isDisjoint(with: [.rear, .rearR, .rearL]) }
        return false
    }

    private static func isLinked(_ a: Finding, _ b: Finding, _ answers: [String: Bool]) -> Bool {
        guard a.station != b.station else { return false }
        return answers[key(a.id, b.id)] ?? (relation(a, b) != .different)
    }

    /// Zählende Funde nach Schaden geordnet. In einer Gruppe passt jeder zu jedem; die Reihenfolge der Eingabe spielt keine Rolle.
    static func groups(_ findings: [Finding], answers: [String: Bool] = [:]) -> [[Finding]] {
        // Genau verortete Funde zuerst, damit ein ungenauer sich an sie hängt und nicht zwei verschiedene verbindet.
        func rank(_ f: Finding) -> Int { (CarPart.of(f) == nil ? 2 : 0) + (side(f) == nil ? 1 : 0) }
        let sorted = findings.filter(\.counts).sorted {
            if rank($0) != rank($1) { return rank($0) < rank($1) }
            if $0.discountHigh != $1.discountHigh { return $0.discountHigh > $1.discountHigh }
            if $0.station != $1.station { return $0.station.number < $1.station.number }
            return $0.id.uuidString < $1.id.uuidString
        }
        var groups: [[Finding]] = []
        for finding in sorted {
            let place = groups.firstIndex { group in group.contains { answers[key($0.id, finding.id)] == true } && !group.contains { answers[key($0.id, finding.id)] == false } }
                ?? groups.firstIndex { group in group.allSatisfy { isLinked($0, finding, answers) } }
            if let place { groups[place].append(finding) } else { groups.append([finding]) }
        }
        return groups
    }

    /// Betrag eines Schadens: der höchste seiner Funde. `sure` ohne unsichere Funde (für die Untergrenze der Summe).
    static func range(_ group: [Finding]) -> (sure: Double, low: Double, high: Double) {
        func low(_ f: Finding) -> Double { max(0, min(f.discountLow, f.discountHigh)) }
        return (group.filter { $0.confidence != .low }.map(low).max() ?? 0, group.map(low).max() ?? 0,
                group.map { max(0, $0.discountLow, $0.discountHigh) }.max() ?? 0)
    }

    /// Je Schaden ein Fund: der wichtigste, mit dem höchsten Betrag der Gruppe.
    static func merged(_ findings: [Finding], answers: [String: Bool]) -> [Finding] {
        groups(findings, answers: answers).compactMap { group in
            guard var first = group.sorted(by: isMoreImportant).first else { return nil }
            guard group.count > 1 else { return first }
            let amount = range(group)
            if first.discountHigh < amount.high { first.work = group.max { $0.discountHigh < $1.discountHigh }?.work }
            first.discountLow = amount.low
            first.discountHigh = amount.high
            return first
        }
    }

    static func links(_ findings: [Finding], answers: [String: Bool]) -> [Link] {
        let active = findings.filter(\.counts)
        let groups = groups(findings, answers: answers)
        var list: [Link] = []
        for (index, a) in active.enumerated() {
            for b in active.dropFirst(index + 1) {
                let relation = relation(a, b)
                let answer = answers[key(a.id, b.id)]
                guard relation != .different || answer != nil else { continue }
                let isMerged = groups.contains { group in group.contains { $0.id == a.id } && group.contains { $0.id == b.id } }
                let isOrdered = a.station.number < b.station.number
                list.append(Link(first: isOrdered ? a : b, second: isOrdered ? b : a, relation: relation, answer: answer, isMerged: isMerged))
            }
        }
        return list
    }
}

extension Inspection {
    /// Funde, die an mehreren Stationen derselbe Schaden sind oder sein können.
    var damageLinks: [Damage.Link] { Damage.links(findings, answers: sameDamage ?? [:]) }
}
