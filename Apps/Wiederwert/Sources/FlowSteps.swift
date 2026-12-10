import Foundation

/// WW-0199 (Inhaber-Video 9.12.2026, A4/B; Entscheidung Wiederwert-Strang 22:14): Schrittliste auf dem Startbildschirm –
/// welcher Schritt ist dran? Nur aus vorhandenen Daten. „Fotos“ zählt gewählte, noch nicht ausgewertete Fotos aus
/// „Fotos sortieren“ (keine Zahl aus der Mediathek, die kennt die App nicht). Die Ansicht folgt nach der Wahl des Inhabers.
enum FlowStep: Int, CaseIterable {
    /// Fotos machen bzw. auswählen.
    case photos = 1
    /// Sachen sammeln: gewählte Fotos auswerten, bis sie als Sachen im Bestand liegen.
    case collect
    /// Börsen wählen: welche Sache auf welche Börse.
    case assign
    /// Anzeigen prüfen: je Börse ansehen und als geprüft vermerken.
    case check
    /// Übergeben: geprüfte Anzeigen an die Börse geben.
    case handOver
}

struct FlowCounts: Equatable {
    /// Gewählte, noch nicht ausgewertete Fotos bzw. Sachen in „Fotos sortieren“.
    var pendingPhotos = 0
    /// Sachen im Bestand, nicht verkauft.
    var items = 0
    /// Davon ohne jede Börse (weder gewählt noch vorbereitet noch übergeben); WW-0241: nur Sachen, die „Börsen wählen“ zeigt.
    var unassigned = 0
    /// Anzeigen (Sache × Börse), vorbereitet und noch nicht geprüft.
    var toCheck = 0
    /// Anzeigen, geprüft und noch nicht übergeben.
    var toHandOver = 0
    /// WW-0246: Sachen ohne brauchbare Auswertung (nicht verkauft); genau die Liste `FlowSteps.withoutAnalysis`.
    var withoutAnalysis = 0
}

enum FlowSteps {
    /// Der früheste Schritt mit offener Arbeit. Ohne Sachen und ohne Fotos: „Fotos machen“. Ist alles erledigt: `nil`.
    static func current(_ counts: FlowCounts) -> FlowStep? {
        if counts.pendingPhotos > 0 { return .collect }
        if counts.items == 0 { return .photos }
        if counts.unassigned > 0 { return .assign }
        if counts.toCheck > 0 { return .check }
        if counts.toHandOver > 0 { return .handOver }
        return nil
    }

    /// Zählt aus dem Bestand (`pendingPhotos` aus „Fotos sortieren“). Geprüft heißt ohne `isChecked`: einmal als geprüft
    /// vermerkt. WW-0218: Mit `isChecked` (Vorschau „Anzeige je Börse“) dieselbe Regel wie der Durchlauf „Übergeben“
    /// (mit den aktuellen Werten geprüft), damit „Bereit zum Übergeben: N“ und der Durchlauf übereinstimmen.
    static func counts(items: [ClosetItem], pendingPhotos: Int,
                       isChecked: ((ClosetItem, Boerse.ID) -> Bool)? = nil) -> FlowCounts {
        // WW-0241: Eine Quelle je Zahl. „Ohne Börse“ zählt nur Sachen, die „Börsen wählen“ zeigt (`BoerseBoard.eligible`);
        // „Zu prüfen“ und „Bereit zum Übergeben“ sind die Längen der Durchläufe (`AdQueue`), also genau, was die Liste zeigt.
        var result = FlowCounts(pendingPhotos: max(pendingPhotos, 0))
        result.items = items.filter { !$0.stage.isSold }.count
        result.unassigned = BoerseBoard.eligible(items).filter { item in
            let open = item.listings.filter { $0.status != .removed }
            let legacyOnline = open.isEmpty && item.stage >= .listed
            return open.isEmpty && !legacyOnline
        }.count
        let checked = isChecked ?? { item, id in item.draft(on: id)?.checkedValues != nil }
        result.toCheck = AdQueue.make(.check, items: items, isChecked: checked).count
        result.toHandOver = AdQueue.make(.handOver, items: items, isChecked: checked).count
        result.withoutAnalysis = withoutAnalysis(items).count
        return result
    }

    /// WW-0246: Sachen, die „Börsen wählen“ nicht zeigt, weil die Auswertung fehlt oder nicht brauchbar ist (nicht verkauft).
    /// Eine Quelle für die Zeile auf der Startseite und die Liste dahinter.
    static func withoutAnalysis(_ items: [ClosetItem]) -> [ClosetItem] {
        items.filter { item in
            !item.stage.isSold && !BoerseBoard.isEligible(sold: false, usable: item.analysis?.isUsable ?? false)
        }.sorted { $0.createdAt < $1.createdAt }
    }
}
