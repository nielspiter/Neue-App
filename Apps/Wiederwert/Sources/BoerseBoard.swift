import Foundation

// Paket WW-0082 (Niels' Video 7.12., 07:28–11:14; Soll Fassung 3 „Stapel“ und „Häkchen-Tafel“, nur mit `NewSurface.isOn`).
// Konzept: (1) im Stapel mehrere Teile wählen, (2) Tafel Teile × gewählte Börsen mit Häkchen, vorausgewählt ist jede Börse,
// bei der das Teil noch nicht eingestellt ist, (3) „Inserate erstellen“ geht die angehakten Paare nacheinander durch, je Paar
// der bestmögliche heutige Weg (Einstell-Assistent der Börse: Fotos ablegen, Felder kopieren, Börse öffnen, Häkchen
// „eingestellt“). Sobald eBay direkt verbunden ist (WW-0081), hängt sich dieser Weg für eBay-Paare ein. Gleiche Qualität wie
// bei einem Teil, weil derselbe Assistent mit denselben Angaben arbeitet. Reine Regeln hier, ohne Oberfläche.

/// Ein Kästchen der Tafel: Teil × Börse.
struct BoardCell: Hashable {
    let itemID: UUID
    let boerse: Boerse.ID
}

enum BoerseBoard {
    /// WW-0168 (Masterplan Nr. 1, Kaskade: „Stapel ab 2 Artikeln, Häkchen-Tafel ab 2 Börsen“): Menüpunkt zeigen, sobald
    /// mindestens zwei Teile auf die Tafel dürfen und mindestens zwei Börsen gewählt sind – auch vor der Einrichtung
    /// (dann die Vorauswahl des Landes, `BoerseSetup.load`).
    static func menuShown(eligibleCount: Int, boersenCount: Int, surfaceOn: Bool = NewSurface.isOn) -> Bool {
        surfaceOn && eligibleCount >= 2 && boersenCount >= 2
    }

    /// Teile, die auf die Tafel dürfen: nicht verkauft, mit brauchbarer Auswertung; älteste zuerst.
    static func eligible(_ items: [ClosetItem]) -> [ClosetItem] {
        items.filter { isEligible(sold: $0.stage.isSold, usable: $0.analysis?.isUsable ?? false) }.sorted { $0.createdAt < $1.createdAt }
    }

    /// WW-0175: Vorauswahl im Schritt „Teile wählen“: jedes tafelfähige Teil, das bei mindestens einer gewählten Börse
    /// noch nicht als eingestellt abgehakt ist. Ohne gewählte Börsen: keines.
    static func prepicked(_ eligible: [ClosetItem], boersen: [Boerse.ID]) -> Set<UUID> {
        guard !boersen.isEmpty else { return [] }
        return Set(eligible.filter { item in boersen.contains { !item.isAlreadyOn($0) } }.map(\.id))
    }

    /// WW-0180: „Inserat 2 von 5“ – sichtbar und angesagt derselbe Satz (Position zählt ab 0).
    static func progressText(position: Int, total: Int) -> String { T("board.progress", position + 1, total) }

    /// Eine Regel für Tafel und Menü-Schwelle (WW-0174): nicht verkauft und mit brauchbarer Auswertung.
    static func isEligible(sold: Bool, usable: Bool) -> Bool { !sold && usable }

    /// Vorauswahl: jede gewählte Börse, bei der das Teil noch nicht als eingestellt abgehakt ist und auch nicht vielleicht schon steht
    /// (`Video12Offer.mayBeOnline`, H1): Übergebenes stellt der Nutzer nur bewusst noch einmal ein, nach der Warnung.
    static func preselected(items: [ClosetItem], boersen: [Boerse.ID]) -> Set<BoardCell> {
        var cells = Set<BoardCell>()
        for item in items {
            for id in boersen where !item.isAlreadyOn(id) && !Video12Offer.mayBeOnline(item, on: id) { cells.insert(BoardCell(itemID: item.id, boerse: id)) }
        }
        return cells
    }

    static func toggled(_ cells: Set<BoardCell>, _ cell: BoardCell) -> Set<BoardCell> {
        var copy = cells
        if copy.contains(cell) { copy.remove(cell) } else { copy.insert(cell) }
        return copy
    }

    /// Ganze Zeile (ein Teil) an oder aus; schon eingestellte Börsen bleiben unberührt.
    static func toggledRow(_ cells: Set<BoardCell>, item: ClosetItem, boersen: [Boerse.ID]) -> Set<BoardCell> {
        let row = boersen.filter { !item.isAlreadyOn($0) && !Video12Offer.mayBeOnline(item, on: $0) }.map { BoardCell(itemID: item.id, boerse: $0) }
        let allOn = row.allSatisfy(cells.contains)
        var copy = cells
        for cell in row { if allOn { copy.remove(cell) } else { copy.insert(cell) } }
        return copy
    }

    /// Reihenfolge der Arbeit: Teil für Teil (wie auf der Tafel), je Teil die Börsen in der Reihenfolge der Einrichtung.
    /// Schon eingestellte Paare fallen weg (kein Teil doppelt bei derselben Börse).
    static func queue(_ cells: Set<BoardCell>, items: [ClosetItem], boersen: [Boerse.ID]) -> [BoardCell] {
        items.flatMap { item in
            boersen.compactMap { id in
                let cell = BoardCell(itemID: item.id, boerse: id)
                return cells.contains(cell) && !item.isAlreadyOn(id) ? cell : nil
            }
        }
    }

    /// Vor dem Veröffentlichen: je Paar ein Inserat, wo noch keines ist (vorhandene behalten ihre eigenen Werte und ihren Stand), und der
    /// angezeigte Preis gilt, wie beim Knopf „Inserat erstellen“.
    static func prepare(_ queue: [BoardCell], items: [ClosetItem], showPrice: Bool, now: Date) {
        for item in items {
            let boersen = queue.filter { $0.itemID == item.id }.map(\.boerse)
            guard !boersen.isEmpty else { continue }
            Video12Offer.takeSuggestedPrice(item, showPrice: showPrice)
            Video12Offer.create(on: item, boersen: boersen, now: now)
        }
    }

    /// Wie viele Paare je Börse angehakt sind (Kopf der Tafel).
    static func counts(_ cells: Set<BoardCell>, boersen: [Boerse.ID]) -> [Boerse.ID: Int] {
        Dictionary(uniqueKeysWithValues: boersen.map { id in (id, cells.filter { $0.boerse == id }.count) })
    }
}

extension ClosetItem {
    /// WW-0177/0178: Ist das Teil bei dieser Börse schon da? Ja, wenn es im Assistenten als „eingestellt“ abgehakt ist
    /// oder dort eine Anzeige eingestellt oder verkauft ist. „Ist online? Ja“ hält seit WW-0178 selbst eine Anzeige bei
    /// genau dieser Plattform fest (`markOnline(_:on:context:)`).
    /// Nur für Teile ohne jeden Börsen-Vermerk (älterer Bestand) zählt noch „online“ zusammen mit der Plattform des Teils.
    /// Vorher galt das immer, und weil `marketplace` nie leer ist (ab Werk die Empfehlung der KI) und das erste
    /// Häkchen bei irgendeiner Börse das Teil auf „online“ setzt, meldete die Tafel z. B. nach Kleinanzeigen fälschlich
    /// „Vinted: schon eingestellt“ (Bewertung 04:45, neuer Fehler).
    func isAlreadyOn(_ id: Boerse.ID) -> Bool {
        if isListed(on: id) { return true }
        if let status = listing(on: id)?.status, status == .listed || status == .sold { return true }
        let noRecord = listedBoersen.isEmpty && listings.isEmpty
        return noRecord && stage >= .listed && marketplace == id.rawValue
    }

    /// Eigener Preis im Inserat dieser Börse, wenn er vom Preis des Teils abweicht (steht auf der Tafel im Knopf der Börse).
    func ownPrice(on id: Boerse.ID) -> Double? {
        guard let text = draft(on: id)?.overrides[BoerseField.price.rawValue], let price = Selling.parsePrice(text),
              price != askingPrice || Selling.priceUnconfirmed(self) else { return nil }
        return price
    }
}

