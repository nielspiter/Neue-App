import Foundation

/// WW-0208 (Liste fehlender Logik Nr. 2): Durchläufe „Anzeigen prüfen“ und „Übergeben“ als Warteschlangen über alle
/// Sachen × Börsen. Reihenfolge: Sachen wie übergeben (z. B. Anzeige-Reihenfolge), je Sache die Börsen in fester
/// Reihenfolge. „Prüfen“ nimmt vorbereitete Anzeigen, die nicht (mehr) geprüft sind; „Übergeben“ nur geprüfte, noch nicht
/// übergebene. Fortschritt „k von n“ wie bei der Tafel. Die heutige Tafel-Warteschlange (`BoerseBoard.queue`) bleibt, bis
/// die neue Ansicht steht.
enum AdQueue {
    enum Kind: Equatable { case check, handOver }

    /// `isChecked(item, boerse)` sagt, ob die Anzeige mit den aktuellen Werten geprüft ist (siehe `BoerseHelperPlan`).
    static func make(_ kind: Kind, items: [ClosetItem], isChecked: (ClosetItem, Boerse.ID) -> Bool) -> [BoardCell] {
        items.filter { !$0.stage.isSold }.flatMap { item in
            Boerse.ID.allCases.compactMap { id -> BoardCell? in
                guard let listing = item.listing(on: id), listing.status == .prepared, listing.draft != nil else { return nil }
                let checked = isChecked(item, id)
                switch kind {
                case .check: return checked ? nil : BoardCell(itemID: item.id, boerse: id)
                case .handOver: return checked ? BoardCell(itemID: item.id, boerse: id) : nil
                }
            }
        }
    }

    /// Fortschritt als Text („Anzeige 2 von 6“ für Prüfen, „Inserat 2 von 6“ für Übergeben).
    static func progress(_ kind: Kind, position: Int, total: Int) -> String {
        kind == .check ? T("queue.check.progress", position + 1, total) : BoerseBoard.progressText(position: position, total: total)
    }

    /// WW-0241: „Geprüft“ mit den aktuellen Werten, wie überall in der Vorschau „Anzeige je Börse“ (eine Regel).
    static func checkedNow(showPrice: Bool) -> (ClosetItem, Boerse.ID) -> Bool {
        let setup = BoerseSetup.load()
        return { item, id in item.adIsChecked(boerse: Boerse.find(id), setup: setup, showPrice: showPrice) }
    }

    /// WW-0254: Satz am Ende des Durchlaufs „Übergeben“, nur so viel „geschafft“, wie wirklich übergeben wurde
    /// (eine Anzeige zählt, sobald sie nicht mehr „vorbereitet“ ist).
    static func handOverEnd(queue: [BoardCell], items: [ClosetItem]) -> String {
        let done = queue.filter { cell in
            guard let item = items.first(where: { $0.id == cell.itemID }), let listing = item.listing(on: cell.boerse) else { return false }
            return listing.status != .prepared && listing.status != .removed
        }.count
        if done == 0 { return T("handover.queue.finishedNone") }
        if done == queue.count { return T("handover.queue.finished") }
        return T("handover.queue.finishedSome", done, queue.count)
    }

    /// Nach einem Schritt: nächste Stelle oder `nil` am Ende.
    static func next(after position: Int, total: Int) -> Int? { position + 1 < total ? position + 1 : nil }
}

extension ClosetItem {
    /// WW-0208: Ist die Anzeige bei dieser Börse mit den aktuellen Werten geprüft?
    func adIsChecked(boerse: Boerse, setup: BoerseSetup, showPrice: Bool, defaults: UserDefaults = .standard,
                     newSurface: Bool = NewSurface.isOn) -> Bool {
        if case .ready = helperPlan(boerse: boerse, setup: setup, showPrice: showPrice, defaults: defaults, newSurface: newSurface) {
            return true
        }
        return false
    }
}
