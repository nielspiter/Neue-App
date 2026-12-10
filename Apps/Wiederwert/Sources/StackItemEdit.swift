import Foundation

/// Paket WW-0041 (nur mit `NewSurface.isOn`): Teil aus dem Stapel nachträglich ändern, ohne neue Auswertung.
/// Titel und Preisart werden hier am Teil gespeichert; Preis und Kategorie gab es schon (Preis: `StackItemView.setPrice`,
/// Kategorie: `PlatformCategory`, gespeichert in `confirmedFacts`). Nichts hier fasst die Auswertung (`analysisData`) an
/// und nichts verlässt das Gerät: reine Änderungen am gespeicherten Teil, ohne Netzweg.
enum StackItemEdit {
    /// Längster Titel, den das Feld annimmt (die Plattform kürzt beim Inserat ohnehin auf ihre Grenze).
    static let maxTitleLength = 120

    private static func trimmed(_ text: String) -> String {
        text.split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    /// Vom Verkäufer geänderter Titel; `nil`, solange der Vorschlag der App gilt (leer, gleich dem Vorschlag, keine Auswertung).
    static func customTitle(of item: ClosetItem) -> String? {
        guard let analysis = item.analysis else { return nil }
        let stored = trimmed(item.title)
        // WW-0276: auch der frühere Vorschlag mit „funktioniert“ zählt als Vorschlag, nicht als eigener Titel.
        return stored.isEmpty || Selling.isSuggestedTitle(stored, analysis: analysis) ? nil : stored
    }

    /// Titel ändern. Leer oder gleich dem Vorschlag der App heißt: Vorschlag gilt wieder.
    static func applyTitle(_ text: String, to item: ClosetItem) {
        let value = String(trimmed(text).prefix(maxTitleLength))
        if let analysis = item.analysis {
            let suggestion = Selling.safeTitle(analysis)
            item.title = value.isEmpty ? suggestion : value
        } else if !value.isEmpty {
            item.title = value
        }
    }

    /// Preisart gibt es nur zu einem vom Verkäufer bestätigten Preis, nur bei eingeschalteter Preisanzeige und solange
    /// das Inserat nicht online ist (wie die Preiskarte).
    static func canChooseKind(_ item: ClosetItem, showPrice: Bool) -> Bool {
        showPrice && item.stage < .listed && item.askingPrice > 0 && item.origin != .none && item.origin.isConfirmed
    }

    /// Festpreis, VB oder keine Art wählen. Betrag und Herkunft bleiben; ohne bestätigten Preis ändert sich nichts.
    static func applyKind(_ kind: PriceKind?, to item: ClosetItem) {
        let decision = PriceDecision(askingPrice: item.askingPrice, origin: item.origin, kind: item.priceKind)
        guard decision.hasPrice else { return }
        PriceStep.apply(PriceStep.withKind(decision, kind), to: item)
    }
}

/// DA-Z2-0011 (nur mit `NewSurface.isOn`): Einkaufspreis je Teil, freiwillig und nur lokal am Teil gespeichert.
/// Er geht nie in eine Anfrage an den Vermittler, nie in ein Inserat und nicht in die CSV; er dient allein dem Gewinn unter Einnahmen.
extension StackItemEdit {
    /// Obergrenze, damit ein Tippfehler keine absurde Summe macht.
    static let maxPurchasePrice: Double = 100_000

    /// Eingetippter Einkaufspreis als Zahl (auf Cent gerundet). `nil` bei Text ohne Zahl, null oder zu groß.
    static func parsePurchase(_ text: String) -> Double? {
        guard let value = Selling.parsePrice(text), value <= maxPurchasePrice else { return nil }
        return (value * 100).rounded() / 100
    }

    /// Einkaufspreis setzen. Leerer Text entfernt ihn. Unlesbare Eingabe ändert nichts (Rückgabe `false`).
    @discardableResult
    static func applyPurchase(_ text: String, to item: ClosetItem) -> Bool {
        if text.trimmingCharacters(in: .whitespaces).isEmpty {
            item.purchasePrice = 0
            return true
        }
        guard let value = parsePurchase(text) else { return false }
        item.purchasePrice = value
        return true
    }

    /// Text fürs Eingabefeld: ohne Tausenderpunkt (sonst läse `parsePrice` „1.250“ als 1,25).
    static func purchaseText(of item: ClosetItem, locale: Locale = .current) -> String {
        guard item.purchasePrice > 0 else { return "" }
        return item.purchasePrice.formatted(.number.precision(.fractionLength(0...2)).grouping(.never).locale(locale))
    }

    /// WW-0258 (N-2, nur Vorschau „Nach dem Übergeben“): Anteil eines Stücks am Einkaufspreis, auf Cent gerundet.
    static func purchaseShare(_ total: Double, units: Int) -> Double {
        guard total > 0, units > 0 else { return 0 }
        return (total / Double(units) * 100).rounded() / 100
    }

    /// WW-0258 (N-2): Ein Stück von mehreren verkauft (`ItemQuantity.splitSold`): Das verkaufte Stück bekommt seinen Anteil
    /// am Einkaufspreis, der Rest bleibt am Original. So zählt der Gewinn je Stück und nichts doppelt. Bleibt lokal.
    static func splitPurchase(from item: ClosetItem, to sold: ClosetItem, units: Int) {
        guard item.purchasePrice > 0 else { return }
        let share = purchaseShare(item.purchasePrice, units: units)
        sold.purchasePrice = share
        item.purchasePrice = max(((item.purchasePrice - share) * 100).rounded() / 100, 0)
    }
}
