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
    /// Fotos zählen hier nicht (sie stehen nur als Fingerabdruck in der Übergabe, WW-0225).
    static func removed(_ steps: [BoerseStep], since snapshot: [String: String]?) -> [BoerseField] {
        guard let snapshot else { return [] }
        let now = Set(steps.map { $0.field.rawValue })
        return BoerseField.allCases.filter { $0 != .photos && snapshot[$0.rawValue] != nil && !now.contains($0.rawValue) }
    }

    /// WW-0225: Fingerabdruck der Fotos in der gemerkten Übergabe (nur Größen, kein Bildinhalt; bleibt auf dem Gerät).
    static let photosKey = BoerseField.photos.rawValue

    /// WW-0225: Fotos seit der Übergabe geändert? Ohne gemerkten Fingerabdruck (ältere Übergabe) unbekannt = nein.
    static func photosChanged(since snapshot: [String: String]?, now fingerprint: String?) -> Bool {
        guard let before = snapshot?[photosKey], let fingerprint else { return false }
        return before != fingerprint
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

    static func of(_ listing: BoerseListing?, steps: [BoerseStep], photos: String? = nil) -> HandoverKnowledge {
        guard let listing, [.handedOver, .listed].contains(listing.status) else { return .notHandedOver }
        guard let snapshot = listing.handedOverValues else { return .unknown }
        var changed = BoerseChanges.changed(steps, since: snapshot)
        if BoerseChanges.photosChanged(since: snapshot, now: photos) { changed.insert(.photos, at: 0) }
        let removed = BoerseChanges.removed(steps, since: snapshot)
        return changed.isEmpty && removed.isEmpty ? .unchanged : .changed(changed: changed, removed: removed)
    }
}

extension ClosetItem {
    /// WW-0202: Wissen über den Stand bei dieser Börse (für „Änderung übernehmen“ und die Liste je Börse).
    func handoverKnowledge(_ steps: [BoerseStep], on id: Boerse.ID, photos: String? = nil) -> HandoverKnowledge {
        HandoverKnowledge.of(listing(on: id), steps: steps, photos: photos)
    }

    /// WW-0225: Fingerabdruck der Übergabe-Fotos (Zahl und Größe; ändert sich, wenn Fotos dazukommen, wegfallen oder
    /// ersetzt werden). Nur zum Vergleichen auf dem Gerät.
    var photoFingerprint: String {
        "\(handoverPhoto?.count ?? 0)-\(scanPhotosData?.count ?? 0)"
    }

    /// WW-0225: Fotos seit der letzten Übergabe an diese Börse geändert?
    func photosChangedSinceHandover(on id: Boerse.ID) -> Bool {
        BoerseChanges.photosChanged(since: listing(on: id)?.handedOverValues, now: photoFingerprint)
    }

    /// WW-0197: geänderte Felder seit der letzten Übergabe an diese Börse.
    func changedFields(_ steps: [BoerseStep], on id: Boerse.ID) -> [BoerseField] {
        BoerseChanges.changed(steps, since: listing(on: id)?.handedOverValues)
    }
}
