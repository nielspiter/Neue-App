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
        return stored.isEmpty || stored == Selling.safeTitle(analysis) ? nil : stored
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
