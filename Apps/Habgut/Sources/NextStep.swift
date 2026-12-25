import Foundation

/// Genau ein nächster Schritt, aus dem Stand der Liste auf dem Gerät berechnet.
enum NextStep: Equatable {
    /// Ein Raum ohne Einträge.
    case scanRoom(UUID, String)
    /// Teure Stücke ohne Beleg (höchstens drei Namen).
    case addReceipts([String])
    /// Noch keine oder eine alte Sicherung.
    case backup
    /// Versicherungssumme eintragen oder prüfen.
    case check
    /// Alles erledigt.
    case done

    static let backupAfterDays = 30

    static func compute(rooms: [Room], lastBackup: Date?, insuredSum: Double, now: Date = .now) -> NextStep {
        let ordered = rooms.sorted { $0.createdAt < $1.createdAt }
        let items = rooms.flatMap(\.items)
        // Nach dem ersten erfassten Raum zuerst eine Sicherung: Die Liste soll nie nur auf dem iPhone liegen.
        if !items.isEmpty, lastBackup == nil { return .backup }
        if let empty = ordered.first(where: { $0.items.isEmpty }) {
            return .scanRoom(empty.id, empty.name)
        }
        let missing = items
            .filter { !$0.hasReceipt && $0.unitRange.high >= Valuables.receiptWorthFrom }
            .sorted { $0.totalRange.high > $1.totalRange.high }
            .prefix(3)
            .map(\.name)
        if !missing.isEmpty { return .addReceipts(Array(missing)) }
        if !items.isEmpty {
            let stale = lastBackup.map { now.timeIntervalSince($0) > Double(backupAfterDays) * 86_400 } ?? true
            if stale { return .backup }
        }
        if insuredSum <= 0 { return .check }
        return .done
    }
}
