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

    static func compute(rooms: [Room], lastBackup: Date?, insuredSum: Double, lastChange: Date? = nil,
                        yearlyAsked: Bool = true, now: Date = .now) -> NextStep {
        let ordered = rooms.sorted { $0.createdAt < $1.createdAt }
        let items = rooms.flatMap(\.items)
        // Nach dem ersten erfassten Raum zuerst eine Sicherung: Die Liste soll nie nur auf dem iPhone liegen.
        // Danach geht sie vor, sobald viel Neues oder Älteres nur hier liegt; ein, zwei Änderungen von heute warten.
        let unsaved = BackupNeed(rooms: rooms, lastBackup: lastBackup, lastChange: lastChange, now: now)
        if unsaved.isUrgent { return .backup }
        if let empty = ordered.first(where: { $0.items.isEmpty }) {
            return .scanRoom(empty.id, empty.name)
        }
        let missing = receiptItems(items)
        if !missing.isEmpty { return .addReceipts(missing.map(\.name)) }
        if unsaved.isDue { return .backup }
        if insuredSum <= 0 { return .check }
        return yearlyAsked ? .done : .yearly
    }

    /// Die teuersten Stücke, zu denen ein Beleg fehlt; ausgenommen, was der Nutzer als „habe ich nicht mehr“ markiert hat.
    static func receiptItems(_ items: [Item]) -> [Item] {
        let open = items.filter { !$0.hasReceipt && !$0.receiptUnavailable && $0.unitRange.high >= Valuables.receiptWorthFrom }
        return Array(open.sorted { $0.totalRange.high > $1.totalRange.high }.prefix(3))
    }
}

/// Was nur auf dem iPhone liegt und bei seinem Verlust fehlen würde.
struct BackupNeed: Equatable {
    /// Sachen, die nach der letzten Sicherung dazukamen.
    var newItems = 0
    /// Ein ganzer Raum, der in der Sicherung noch leer war.
    var hasNewRoom = false
    /// Seitdem dazugekommen, geändert oder gelöscht.
    var isChanged = false
    /// Volle Tage seit der letzten Sicherung; nil = nie gesichert.
    var days: Int?

    /// So viele neue Sachen oder ein ganzer Raum gehen allem anderen vor, sofort.
    static let manyItems = 10
    static let roomItems = 3
    /// Nach so vielen Tagen geht auch eine kleine Änderung vor.
    static let oldAfterDays = 7

    init(rooms: [Room], lastBackup: Date?, lastChange: Date?, now: Date = .now) {
        let items = rooms.flatMap(\.items)
        guard let lastBackup else {
            newItems = items.count
            isChanged = !items.isEmpty
            return
        }
        // Leere Liste: Eine Sicherung davon nützt niemandem.
        guard !items.isEmpty else {
            days = Self.fullDays(lastBackup, now)
            return
        }
        newItems = items.filter { $0.createdAt > lastBackup }.count
        hasNewRoom = rooms.contains { room in
            room.items.count >= Self.roomItems && room.items.allSatisfy { $0.createdAt > lastBackup }
        }
        isChanged = newItems > 0 || (lastChange ?? .distantPast) > lastBackup
        days = Self.fullDays(lastBackup, now)
    }

    private static func fullDays(_ from: Date, _ to: Date) -> Int { max(0, Int(to.timeIntervalSince(from) / 86_400)) }

    /// Geht Räumen und Belegen vor.
    var isUrgent: Bool {
        guard isChanged else { return false }
        guard let days else { return true }
        return newItems >= Self.manyItems || hasNewRoom || days >= Self.oldAfterDays
    }

    /// Kleine Änderung vom Vortag: nach Räumen und Belegen.
    var isDue: Bool { isUrgent || (isChanged && (days ?? 0) >= 1) }

    /// Zeile unter „Liste außer Haus sichern“: beim ersten Mal warum, danach was fehlt.
    var detail: String {
        if days == nil { return T("next.backup.d") }
        return newItems > 0 ? T("next.backup.new", newItems) : T("next.backup.changed")
    }
}

/// Merkt sich, wann zuletzt etwas an der Liste geändert wurde (für den Hinweis auf eine frische Sicherung).
enum ChangeLog {
    static let key = "habgut.changedAt"
    static var last: Date? { UserDefaults.standard.object(forKey: key) as? Date }
    static func note() { UserDefaults.standard.set(Date.now, forKey: key) }
}
