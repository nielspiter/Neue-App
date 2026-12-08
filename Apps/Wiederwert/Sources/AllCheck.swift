import Foundation

/// Paket WW-0092 (Soll Fassung 3, Kaskade „ab 2 Artikeln: Alle prüfen“, nur mit `NewSurface.isOn`): Teile mit offenen
/// Angaben nacheinander durchgehen. Je Teil nur die noch nicht bestätigten Angaben (`Selling.factsToConfirm`), sichere
/// vorausgewählt, unsichere nur mit eigenem Tipp (wie der Sammel-Knopf `Selling.bulkConfirm`). Keine zweite Wahrheit:
/// bestätigt wird in `ClosetItem.confirmedFacts`. Reine Regeln ohne Oberfläche.
enum AllCheck {
    /// Angaben dieses Teils, die noch offen sind (Hinweise ohne Wert zählen nicht).
    static func openFacts(of item: ClosetItem) -> [CheckedFact] {
        guard let analysis = item.analysis else { return [] }
        let done = item.confirmedFacts
        return Selling.factsToConfirm(analysis).filter { !$0.isInfo && !done.contains($0.id) }
    }

    /// Reihenfolge: nicht verkaufte Teile mit offenen Angaben, älteste zuerst.
    static func queue(_ items: [ClosetItem]) -> [ClosetItem] {
        items.filter { !$0.stage.isSold && !openFacts(of: $0).isEmpty }.sorted { $0.createdAt < $1.createdAt }
    }

    /// Vorauswahl je Teil: sichere Angaben an, unsichere aus (nur mit eigenem Tipp bestätigt).
    static func preselected(_ facts: [CheckedFact]) -> Set<String> {
        Set(facts.filter { !$0.isUnsure }.map(\.id))
    }

    /// Gewählte Angaben am Teil bestätigen.
    static func confirm(_ ids: Set<String>, on item: ClosetItem) {
        item.confirmedFacts = item.confirmedFacts.union(ids)
    }

    /// Gibt es überhaupt etwas zu prüfen? Ab zwei Teilen lohnt der Durchlauf (Kaskade).
    static func offered(_ items: [ClosetItem], surfaceOn: Bool) -> Bool {
        surfaceOn && queue(items).count >= 2
    }

    /// WW-0101: Bedingung für den Menüpunkt, ohne eine Auswertung zu entschlüsseln (läuft bei jedem Neuzeichnen).
    /// Ob es wirklich offene Angaben gibt, zeigt das Blatt selbst (leerer Zustand).
    static func menuShown(itemCount: Int, surfaceOn: Bool) -> Bool {
        surfaceOn && itemCount >= 2
    }

    /// WW-0132: Ansage nach jedem Schritt: nächstes Teil mit Nummer und Namen, am Ende das Ergebnis.
    static func announcement(position: Int, count: Int, checked: Int, title: String?) -> String {
        if position < count, let title {
            return T("allcheck.progress", position + 1, count) + ": " + title
        }
        return checked == 1 ? T("allcheck.done.one") : T("allcheck.done.many", checked)
    }
}
