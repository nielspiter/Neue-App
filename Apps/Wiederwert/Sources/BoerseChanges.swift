import Foundation

/// WW-0197 (Inhaber-Video 9.12.2026, Punkt C3; Abgleich Punkt 3 „Änderung übernehmen“): Welche Felder einer Anzeige haben
/// sich seit der letzten Übergabe an eine Börse geändert? Ohne Schnittstelle kann Wiederwert die Anzeige dort nicht selbst
/// ändern; die Einstell-Hilfe bietet dann nur diese Felder zum Einfügen an und behauptet nicht, die Börse sei schon
/// aktualisiert. Die Ansicht folgt nach der Wahl des Inhabers unter den Entwürfen.
enum BoerseChanges {
    /// Feldwerte, wie sie die Einstell-Hilfe gerade anbietet (Feld → Text).
    static func snapshot(_ steps: [BoerseStep]) -> [String: String] {
        Dictionary(steps.map { ($0.field.rawValue, $0.value) }, uniquingKeysWith: { _, last in last })
    }

    /// Geänderte oder neu hinzugekommene Felder, in der Reihenfolge der Einstell-Hilfe. Ohne gemerkte Übergabe (`nil`)
    /// ist nichts bekannt: leere Liste, die Einstell-Hilfe bleibt wie bisher vollständig.
    static func changed(_ steps: [BoerseStep], since snapshot: [String: String]?) -> [BoerseField] {
        guard let snapshot else { return [] }
        return steps.filter { snapshot[$0.field.rawValue] != $0.value }.map(\.field)
    }

    /// Felder, die bei der Übergabe dabei waren und jetzt fehlen (z. B. Preis entfernt): bei der Börse von Hand löschen.
    static func removed(_ steps: [BoerseStep], since snapshot: [String: String]?) -> [BoerseField] {
        guard let snapshot else { return [] }
        let now = Set(steps.map { $0.field.rawValue })
        return BoerseField.allCases.filter { snapshot[$0.rawValue] != nil && !now.contains($0.rawValue) }
    }
}

/// WW-0202 (Prüfung der Entwürfe 9.12.): Was weiß die App über den Stand bei der Börse? Ältere Anzeigen (übergeben oder
/// online, aber ohne gemerkte Werte) heißen „unbekannt“ – nie „alter Preis“ oder „unverändert“ raten.
enum HandoverKnowledge: Equatable {
    /// Noch nie übergeben: Es gibt nichts zu aktualisieren.
    case notHandedOver
    /// Übergeben, aber ohne gemerkte Werte (vor WW-0197): Was bei der Börse steht, ist unbekannt.
    case unknown
    /// Seit der Übergabe nichts geändert.
    case unchanged
    /// Geänderte bzw. neue und entfernte Felder seit der Übergabe.
    case changed(changed: [BoerseField], removed: [BoerseField])

    static func of(_ listing: BoerseListing?, steps: [BoerseStep]) -> HandoverKnowledge {
        guard let listing, [.handedOver, .listed].contains(listing.status) else { return .notHandedOver }
        guard let snapshot = listing.handedOverValues else { return .unknown }
        let changed = BoerseChanges.changed(steps, since: snapshot)
        let removed = BoerseChanges.removed(steps, since: snapshot)
        return changed.isEmpty && removed.isEmpty ? .unchanged : .changed(changed: changed, removed: removed)
    }
}

extension ClosetItem {
    /// WW-0202: Wissen über den Stand bei dieser Börse (für „Änderung übernehmen“ und die Liste je Börse).
    func handoverKnowledge(_ steps: [BoerseStep], on id: Boerse.ID) -> HandoverKnowledge {
        HandoverKnowledge.of(listing(on: id), steps: steps)
    }

    /// WW-0197: geänderte Felder seit der letzten Übergabe an diese Börse.
    func changedFields(_ steps: [BoerseStep], on id: Boerse.ID) -> [BoerseField] {
        BoerseChanges.changed(steps, since: listing(on: id)?.handedOverValues)
    }
}
