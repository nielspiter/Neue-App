import Foundation

/// WW-0206 (Inhaber-Video 9.12.2026, C; Entwurf „Nachher“): fertiges Ansichts-Modell „je Börse: Stand, Herkunft, was zu
/// tun ist“ aus `BoerseStand` (WW-0194), `HandoverKnowledge` (WW-0202) und `BoerseChanges` (WW-0197). Ohne Schnittstelle
/// heißt der Knopf „Änderung übernehmen“ (Einstell-Hilfe mit den geänderten Feldern), nie „aktualisiert“. „Bei eBay
/// aktualisieren“ nur, wenn eBay verbunden ist und die Anzeige von eBay selbst stammt (heute nicht aktiv). Die Ansicht
/// folgt nach der Wahl des Inhabers.
struct AfterEditRow: Equatable, Identifiable {
    enum Action: Equatable {
        /// Noch nicht übergeben: „Übergeben“.
        case handOver
        /// Bei der Börse weicht etwas ab (oder ist unbekannt): „Änderung übernehmen“ (Einstell-Hilfe, nur betroffene Felder).
        case applyChange
        /// Über die Schnittstelle der Börse (nur eBay, verbunden).
        case updateViaBoerse
        /// Nichts zu tun.
        case none
    }

    let boerse: Boerse.ID
    let name: String
    /// z. B. „Online – von dir bestätigt“.
    let standText: String
    /// z. B. „Unverändert seit der Übergabe“, „Geändert: Preis“, „Stand bei der Börse unbekannt“; leer = nichts zu sagen.
    let detail: String
    let action: Action
    /// Felder für „Änderung übernehmen“ (leer = alle, weil unbekannt).
    let fields: [BoerseField]

    var id: String { boerse.rawValue }

    var actionTitle: String? {
        switch action {
        case .handOver: return T("after.action.handOver")
        case .applyChange: return T("after.action.apply")
        case .updateViaBoerse: return T("after.action.update", name)
        case .none: return nil
        }
    }
}

enum AfterEditList {
    /// Zeilen je gewählter bzw. schon genutzter Börse. `steps` liefert die aktuellen Felder je Börse (mit eigenen Werten).
    static func rows(for item: ClosetItem, boersen: [Boerse.ID], ebayConnected: Bool = false, photos: String? = nil,
                     steps: (Boerse.ID) -> [BoerseStep]) -> [AfterEditRow] {
        let used = Boerse.ID.allCases.filter { id in boersen.contains(id) || item.listing(on: id) != nil }
        return used.compactMap { id -> AfterEditRow? in
            let boerse = Boerse.find(id)
            let stand = item.stand(on: id)
            if stand.kind == .removed { return nil }
            let current = steps(id)
            let knowledge = item.handoverKnowledge(current, on: id, photos: photos)
            let detail: String
            let action: AfterEditRow.Action
            var fields: [BoerseField] = []
            switch knowledge {
            case .notHandedOver:
                detail = ""
                action = stand.kind == .sold ? .none : .handOver
            case .unknown:
                detail = T("after.detail.unknown")
                action = .applyChange
            case .unchanged:
                detail = T("after.detail.unchanged")
                action = .none
            case .changed(let changed, let removed):
                let names = (changed + removed).map(BoerseAssistant.fieldName)
                detail = T("after.detail.changed", names.joined(separator: ", "))
                fields = changed
                action = .applyChange
            }
            let viaBoerse = action == .applyChange && id == .ebay && ebayConnected && stand.source == .boerse
            return AfterEditRow(boerse: id, name: boerse.name, standText: stand.text(boerse: boerse.name), detail: detail,
                                action: viaBoerse ? .updateViaBoerse : action, fields: fields)
        }
    }
}
