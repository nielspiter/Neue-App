import Foundation

/// WW-0205 (Inhaber-Video 9.12.2026, B3/B4; Wiederwert-Strang 23:00): Zuordnung „welche Sache auf welche Börse“ – entweder
/// „Alle auf alle Börsen“ oder je Sache einzeln – mit einem klaren Abschluss „OK“. Börsen, bei denen eine Sache schon ist
/// (`isAlreadyOn`), zählen nie mit. „OK“ geht erst, wenn jede gewählte Sache mindestens eine Börse hat; danach entsteht je
/// Sache und Börse eine vorbereitete Anzeige (WW-0198), die im Schritt „Anzeigen prüfen“ wartet. Reine Logik; die Ansicht
/// folgt nach der Wahl des Inhabers (die Häkchen-Tafel von heute bleibt bis dahin).
struct BoerseAssignment: Equatable {
    enum Mode: Equatable { case allOnAll, individual }

    var mode: Mode
    /// Gewählte Sachen, in Anzeige-Reihenfolge.
    var items: [UUID]
    /// Gewählte Börsen, in der Reihenfolge von `Boerse.ID.allCases`.
    var boersen: [Boerse.ID]
    /// Felder beim Einzeln-Wählen.
    var cells: Set<BoardCell> = []
    /// Sache → Börsen, bei denen sie schon ist (nie neu zuordnen).
    var alreadyOn: [UUID: Set<Boerse.ID>] = [:]

    /// Was am Ende gilt: bei „Alle auf alle“ jede Sache auf jede gewählte Börse, sonst die gewählten Felder.
    var effectiveCells: Set<BoardCell> {
        let all: Set<BoardCell> = mode == .allOnAll
            ? Set(items.flatMap { id in boersen.map { BoardCell(itemID: id, boerse: $0) } })
            : cells.filter { items.contains($0.itemID) && boersen.contains($0.boerse) }
        return all.filter { !(alreadyOn[$0.itemID]?.contains($0.boerse) ?? false) }
    }

    func boersen(for item: UUID) -> [Boerse.ID] {
        let chosen = effectiveCells.filter { $0.itemID == item }.map(\.boerse)
        return Boerse.ID.allCases.filter { chosen.contains($0) }
    }

    /// Sachen ohne jede (neue) Börse – solange es welche gibt, ist „OK“ gesperrt.
    var incompleteItems: [UUID] { items.filter { boersen(for: $0).isEmpty } }

    var canConfirm: Bool { !items.isEmpty && incompleteItems.isEmpty }

    /// Zahl der Anzeigen, die „OK“ anlegt.
    var adCount: Int { effectiveCells.count }

    /// Beim Wechsel zu „Einzeln“ übernimmt die Tafel den bisherigen Stand (nichts geht verloren).
    mutating func switchTo(_ newMode: Mode) {
        if newMode == .individual, mode == .allOnAll { cells = effectiveCells }
        mode = newMode
    }

    mutating func toggle(_ cell: BoardCell) {
        if mode == .allOnAll { switchTo(.individual) }
        if cells.contains(cell) { cells.remove(cell) } else { cells.insert(cell) }
    }

    static func make(items: [ClosetItem], boersen: [Boerse.ID]) -> BoerseAssignment {
        BoerseAssignment(mode: .allOnAll, items: items.map(\.id), boersen: Boerse.ID.allCases.filter { boersen.contains($0) },
                         alreadyOn: Dictionary(uniqueKeysWithValues: items.map { item in
                             (item.id, Set(Boerse.ID.allCases.filter { item.isAlreadyOn($0) }))
                         }))
    }

    /// „OK“: je Sache und Börse eine vorbereitete Anzeige anlegen (vorhandene Einträge bleiben, wie sie sind).
    /// Gibt die Zahl der neu angelegten zurück; ohne `canConfirm` nichts.
    @discardableResult
    func confirm(on items: [ClosetItem], now: Date) -> Int {
        guard canConfirm else { return 0 }
        var created = 0
        for item in items {
            for id in boersen(for: item.id) where item.listing(on: id) == nil {
                item.setDraft(BoerseDraft(), on: id, now: now)
                created += 1
            }
        }
        return created
    }
}
