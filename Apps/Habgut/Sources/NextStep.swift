import Foundation

/// Genau ein nächster Schritt, aus dem Stand der Liste auf dem Gerät berechnet.
enum NextStep: Equatable {
    /// Ein Raum ohne Einträge.
    case scanRoom(UUID, String)
    /// Teure Stücke ohne Beleg (höchstens drei Namen).
    case addReceipts([String])
    /// Noch keine Sicherung oder seit der letzten hat sich etwas geändert.
    case backup
    /// Versicherungssumme eintragen.
    case check
    /// Einmal im Jahr erinnern lassen (nur ein Angebot, fragt nie von selbst).
    case yearly
    /// Alles erledigt.
    case done

    static let backupAfterDays = 30

    static func compute(rooms: [Room], lastBackup: Date?, insuredSum: Double, lastChange: Date? = nil,
                        yearlyAsked: Bool = true, now: Date = .now) -> NextStep {
        let ordered = rooms.sorted { $0.createdAt < $1.createdAt }
        let items = rooms.flatMap(\.items)
        // Nach dem ersten erfassten Raum zuerst eine Sicherung: Die Liste soll nie nur auf dem iPhone liegen.
        if !items.isEmpty, lastBackup == nil { return .backup }
        if let empty = ordered.first(where: { $0.items.isEmpty }) {
            return .scanRoom(empty.id, empty.name)
        }
        let missing = receiptItems(items)
        if !missing.isEmpty { return .addReceipts(missing.map(\.name)) }
        if let lastBackup, !items.isEmpty {
            let changed = max(lastChange ?? .distantPast, items.map(\.createdAt).max() ?? .distantPast)
            let old = now.timeIntervalSince(lastBackup) > Double(backupAfterDays) * 86_400
            // Nur erinnern, wenn seit der Sicherung wirklich etwas dazukam oder geändert wurde.
            if old, changed > lastBackup { return .backup }
        }
        if insuredSum <= 0 { return .check }
        return yearlyAsked ? .done : .yearly
    }

    /// Die teuersten Stücke, zu denen ein Beleg fehlt; ausgenommen, was der Nutzer als „habe ich nicht mehr“ markiert hat.
    static func receiptItems(_ items: [Item]) -> [Item] {
        let open = items.filter { !$0.hasReceipt && !$0.receiptUnavailable && $0.unitRange.high >= Valuables.receiptWorthFrom }
        return Array(open.sorted { $0.totalRange.high > $1.totalRange.high }.prefix(3))
    }
}

/// Merkt sich, wann zuletzt etwas an der Liste geändert wurde (für den Hinweis auf eine frische Sicherung).
enum ChangeLog {
    static let key = "habgut.changedAt"
    static var last: Date? { UserDefaults.standard.object(forKey: key) as? Date }
    static func note() { UserDefaults.standard.set(Date.now, forKey: key) }
}
