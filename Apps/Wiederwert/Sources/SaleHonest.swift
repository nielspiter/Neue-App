import Foundation

/// Bündel N „Verkauf ehrlich und vollständig“ (WW-0257 bis WW-0260, Auftrag „Verkauft und danach“ vom 10.12. auf cznay1).
/// Alles nur mit der Vorschau „Nach dem Übergeben“ (`PreviewFlag.after`); die Aufrufer geben den Schalter als `on` mit,
/// damit die Regeln ohne Gerät prüfbar sind. Ab Werk ändert sich nichts.
enum SaleHonest {
    // MARK: WW-0258 (N-2): Verkaufs-Blatt

    /// Warum „Verkauf eintragen“ gesperrt ist. Dieselben Grenzen wie `SellPlanView.parsedSoldPrice`.
    enum PriceProblem: Equatable {
        case empty
        case notNumber
        case tooLarge

        var text: String {
            switch self {
            case .empty: return T("sold.reason.empty")
            case .notNumber: return T("sold.reason.notNumber")
            case .tooLarge: return T("sold.reason.tooLarge")
            }
        }
    }

    static let maxSoldPrice = 100_000.0

    /// `nil` = der Betrag passt (der Knopf ist frei).
    static func soldPriceProblem(_ text: String) -> PriceProblem? {
        let cleaned = text.replacingOccurrences(of: ",", with: ".").trimmingCharacters(in: .whitespaces)
        if cleaned.isEmpty { return .empty }
        guard let value = Double(cleaned), value >= 0 else { return .notNumber }
        return value < maxSoldPrice ? nil : .tooLarge
    }

    /// 0 € eingetragen: verschenkt, nicht „verkauft für 0 €“.
    static func isGiveaway(soldPrice: Double, on: Bool) -> Bool { on && soldPrice == 0 }

    /// Bei einem Stück von mehreren steht die Anzeige für den Rest weiter online: keine Frage „Noch online auf“ (eine
    /// Löschbitte wäre dort falsch; gespeichert wurde die Auswahl in diesem Fall auch bisher nicht).
    static func hidesStillOnline(perPiece: Bool, on: Bool) -> Bool { on && perPiece }

    /// Einkaufspreis bei mehreren Stück: gilt für alle zusammen (so rechnet `StackItemEdit.splitPurchase`); das steht am Feld.
    /// `nil` bei einem Stück oder ohne Schalter.
    static func purchaseTotalNote(units: Int, on: Bool) -> String? {
        guard on, units > 1 else { return nil }
        return T("purchase.forAll", units)
    }

    // MARK: WW-0259 (N-3): Verkauf zurücknehmen

    /// Nur aus „verkauft“ (nicht nach „verschickt“: Entscheidung 4 des Inhabers steht aus) mit Rückfrage und Ansage.
    static func asksBeforeUnsell(stage: SaleStage, on: Bool) -> Bool { on && stage == .sold }

    /// Werte des zurückgenommenen Verkaufs leeren: Börse des Verkaufs und „noch online auf“.
    static func clearSale(_ item: ClosetItem) {
        item.soldPlatformRaw = ""
        item.onlinePlatformsRaw = ""
        // Prüfung N: Eine fest gespeicherte Anzeige „verkauft“ (nach „dort gelöscht“ bei einer anderen Börse) wieder auf
        // „online“, sonst stünde die Börse des Verkaufs nach dem Zurücknehmen weiter als „verkauft“ da.
        if item.listings.contains(where: { $0.status == .sold }) {
            item.listings = item.listings.map { listing in
                var copy = listing
                if copy.status == .sold { copy.status = .listed }
                return copy
            }
        }
    }

    // MARK: WW-0260 (N-4): Antworten an Käufer

    /// „Antworten an Käufer“ („Ja, das Teil ist noch da“) nur, solange die Sache nicht verkauft ist.
    static func showsReplies(stage: SaleStage, on: Bool) -> Bool { !(on && stage.isSold) }

    /// Löschbitte nach dem Verkauf: bei nur übergebenen Anzeigen weiß die App nicht, ob sie dort steht.
    static func deleteText(kind: BoerseStand.Kind, name: String, on: Bool) -> String {
        on && kind == .handedOver ? T("after.sold.deleteIfThere", name) : T("after.sold.delete", name)
    }
}
