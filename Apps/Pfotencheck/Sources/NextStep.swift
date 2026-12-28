import Foundation

/// Der eine nächste Schritt für ein Tier. Dringendes zuerst, dann der empfohlene Termin, dann fällige Kontrollfotos, sonst ein Bereich zum Ansehen.
enum NextStep: Equatable {
    /// Zum Tierarzt (heute oder sofort) und noch nicht dort gewesen.
    case vet(UUID)
    /// Termin in den nächsten Tagen steht noch aus.
    case appointment(UUID)
    /// Kontrollfoto ist heute oder überfällig.
    case followUp(UUID)
    /// Nichts Dringendes: diesen Bereich als Nächstes ansehen.
    case look(BodyArea)

    static func of(_ checks: [HealthCheck], concerns: [BodyArea], species: Species, now: Date = .now) -> NextStep {
        let open = checks.filter(\.isOpen)
        let urgent = open.filter { $0.urgency >= .today && !$0.vetVisited }.max { $0.urgency < $1.urgency }
        if let urgent { return .vet(urgent.id) }
        // Vorsicht geht vor: Ein Kontrollfoto ersetzt den Anruf nicht. Es steht auf Start klein darunter.
        if let soon = open.first(where: { $0.urgency == .soon && !$0.vetVisited }) { return .appointment(soon.id) }
        if let due = open.first(where: { $0.isFollowUpDue(now: now) }) { return .followUp(due.id) }
        return .look(suggestedArea(checks, concerns: concerns, species: species))
    }

    /// Bereich, der am längsten nicht angesehen wurde; Sorgen-Bereiche aus dem Fragebogen früherer Fassungen zuerst.
    static func suggestedArea(_ checks: [HealthCheck], concerns: [BodyArea], species: Species) -> BodyArea {
        let usual: [BodyArea] = [.eye, .ear, .mouth, .paw, .coat, .skin, .figure]
        let rotation = concerns + usual.filter { !concerns.contains($0) }
        // Ein Vogelohr liegt unter den Federn, das schaut man nicht wöchentlich an.
        let possible = rotation.filter { !(species == .bird && $0 == .ear) }
        var best = possible.first ?? .coat
        var bestDate = Date.distantFuture
        for area in possible {
            let seen = checks.filter { $0.area == area }.map(\.date).max() ?? .distantPast
            if seen < bestDate {
                best = area
                bestDate = seen
            }
        }
        return best
    }
}
