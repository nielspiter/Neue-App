import Foundation
import PhotoCore

/// Ergebnis der einen bewussten Preiswahl im Ergebnis (Astra 4, E5): Betrag und Herkunft.
/// `nil` (keine `PriceDecision`) heißt: noch nicht gewählt. Betrag 0 mit Herkunft `.none` heißt: bewusst ohne Preis.
struct PriceDecision: Equatable {
    var askingPrice: Double
    var origin: PriceOrigin
    /// WW-0005: Preisart (Festpreis, VB, zu verschenken). `nil` = keine gewählt, Text wie bisher.
    var kind: PriceKind? = nil

    /// Ein Preis steht fest und ist vom Verkäufer bestätigt: nur dann Einzelpreis im Inserat und „Dir bleiben“.
    var hasPrice: Bool { askingPrice > 0 && origin != .none && origin.isConfirmed }
}

/// Eine Zeile „Dir bleiben“ für eine Plattform, immer mit demselben eigenen Preis gerechnet.
struct KeepLine: Equatable, Identifiable {
    let platform: ListingPlatform
    let text: String
    /// Porto steht noch nicht fest (keine Paketgröße gewählt): Betrag gilt „vor Versandkosten“.
    let beforeShipping: Bool
    var id: String { platform.rawValue }
}

/// Reine Regeln für den Preis-Schritt und die Reihenfolge im Ergebnis. Ohne Oberfläche, damit sie testbar sind.
enum PriceStep {
    // MARK: Die vier Möglichkeiten

    /// „<Mitte> € als meinen Preis setzen“: Mitte der groben Orientierung, bewusst gewählt (zählt als bestätigt).
    static func chooseOrientation(_ analysis: ResaleAnalysis) -> PriceDecision? {
        guard let mid = Selling.orientationPrice(analysis), mid > 0 else { return nil }
        return PriceDecision(askingPrice: mid, origin: .chosen)
    }

    /// „Eigener Preis“: eingetippter Betrag. `nil`, wenn die Eingabe kein Preis größer null ist.
    static func ownPrice(_ text: String) -> PriceDecision? {
        guard let value = Selling.parsePrice(text) else { return nil }
        return PriceDecision(askingPrice: value, origin: .own)
    }

    /// „Wie mein letzter Verkauf“: eigener früherer Erlös eines ähnlichen Teils.
    static func lastSale(_ price: Double) -> PriceDecision? {
        guard price > 0 else { return nil }
        return PriceDecision(askingPrice: price, origin: .lastSale)
    }

    /// „Ohne Preis weiter“: bewusst kein Preis im Inserat. Das Teil hängt damit nicht in „zu prüfen“.
    static func withoutPrice() -> PriceDecision {
        PriceDecision(askingPrice: 0, origin: .none)
    }

    // MARK: Zustand

    /// Der Preis-Schritt ist offen, solange nichts gewählt ist oder nur ein alter, ungeprüft übernommener
    /// Orientierungspreis vorliegt (Messlatte Nr. 37: offen bleibt offen, ohne zweites Fenster).
    static func isOpen(_ decision: PriceDecision?) -> Bool {
        guard let decision else { return true }
        return !decision.origin.isConfirmed
    }

    /// Einzelpreis fürs Inserat: nur nach einer Wahl mit Preis. Vorher und bei „ohne Preis“ steht keiner im Entwurf.
    static func listingPrice(_ decision: PriceDecision?, showPrice: Bool = true) -> Double? {
        guard showPrice, let decision, decision.hasPrice else { return nil }
        return decision.askingPrice
    }

    /// Graue Hilfszeile vor der Wahl: nur die grobe Spanne mit „etwa“ und dem ehrlichen Satz (Messlatte Nr. 38).
    static func helperLine(_ analysis: ResaleAnalysis) -> String {
        [Selling.orientationRangeText(analysis), T("result.orientation.honest")].compactMap { $0 }.joined(separator: " · ")
    }

    /// WW-0147 (Messlatte A7): Zur Zahl aus der Orientierung gehören Spanne und Sicherheitsstufe mit Grund,
    /// z. B. „Spanne etwa 20–35 € · Sicherheit: mittel, Marke nicht sicher erkannt“.
    /// Nur für Preise aus der Orientierung (vorgewählt oder mit einem Tipp übernommen), nicht für eigene Preise.
    static func rangeLine(_ analysis: ResaleAnalysis, origin: PriceOrigin, preselected: Bool) -> String? {
        guard preselected || origin == .chosen || origin == .orientation,
              let range = Selling.orientationRangeText(analysis) else { return nil }
        let (confidence, reason) = Selling.priceConfidence(of: analysis)
        return T("price.range.line", range, confidence.title, reason)
    }

    /// WW-0144 (Messlatte A13): Quelle und Stand der Orientierung, getrennt von belegten Werten.
    /// „geschätzt“ = KI aus Foto und Angaben; belegt sind nur eigene Verkäufe aus dem Stapel (`ownSales` > 0).
    /// WW-0156: Tabellen-Preise heißen „aus einer festen Preistabelle“, nicht „von der KI“; beide nennen den Stand der
    /// Richtwerte und getrennt das Datum der Auswertung (vorher widersprachen sich zwei „Stand“-Angaben).
    static func sourceLine(date: Date, ownSales: Int, fromTable: Bool = false,
                           locale: Locale = AppLanguage.locale, timeZone: TimeZone = .current) -> String {
        let style = Date.FormatStyle(date: .abbreviated, time: .omitted, locale: locale, calendar: .app, timeZone: timeZone)
        let estimate = T(fromTable ? "price.source.table" : "price.source.estimate", date.formatted(style))
        return ownSales > 0 ? estimate + " " + T("price.source.own", ownSales) : estimate
    }

    // MARK: „Dir bleiben“

    /// Fehlt das Porto? Auf Vinted zahlt immer der Käufer an die Plattform; sonst steht es erst mit der Paketgröße fest.
    static func isBeforeShipping(platform: ListingPlatform, selection: ShippingSelection, proceeds: Proceeds) -> Bool {
        proceeds.isShippingOpen || (selection.size == .unset && platform.sellerMayIncludeShipping)
    }

    /// „Dir bleiben 30 €“ oder, ohne gewählte Paketgröße, „Dir bleiben 30 € vor Versandkosten“.
    /// `nil` vor der Preiswahl, bei „ohne Preis“ und bei unbestätigtem Preis: dann gibt es keinen Nettoerlös.
    static func keepText(_ decision: PriceDecision?, platform: ListingPlatform, selection: ShippingSelection,
                         currency: String = "EUR", on date: Date = .now) -> String? {
        keepLine(decision, platform: platform, selection: selection, currency: currency, on: date)?.text
    }

    static func keepLine(_ decision: PriceDecision?, platform: ListingPlatform, selection: ShippingSelection,
                         currency: String = "EUR", on date: Date = .now) -> KeepLine? {
        guard let decision, decision.hasPrice else { return nil }
        let proceeds = Selling.proceeds(price: decision.askingPrice, platform: platform, selection: selection, on: date)
        let before = isBeforeShipping(platform: platform, selection: selection, proceeds: proceeds)
        let amount = Selling.exactMoney(proceeds.net, currency: currency)
        return KeepLine(platform: platform, text: T(before ? "proceeds.keep.beforeShipping" : "proceeds.keep", amount), beforeShipping: before)
    }

    /// Alle Plattformen mit demselben eigenen Preis (Astra 4, E8). Leer, solange kein Preis gewählt ist.
    static func keepLines(_ decision: PriceDecision?, selection: ShippingSelection, currency: String = "EUR", on date: Date = .now) -> [KeepLine] {
        ListingPlatform.allCases.compactMap { keepLine(decision, platform: $0, selection: selection, currency: currency, on: date) }
    }

    /// Rechnung zur gewählten Plattform; `nil`, solange das Porto fehlt (dann wäre die Summe nur scheinbar fertig).
    static func calculation(_ decision: PriceDecision?, platform: ListingPlatform, selection: ShippingSelection,
                            currency: String = "EUR", on date: Date = .now) -> String? {
        guard let decision, decision.hasPrice else { return nil }
        let proceeds = Selling.proceeds(price: decision.askingPrice, platform: platform, selection: selection, on: date)
        guard !isBeforeShipping(platform: platform, selection: selection, proceeds: proceeds) else { return nil }
        return Selling.proceedsCalculation(proceeds, platform: platform.name, currency: currency)
    }

    // MARK: Ablegen

    /// Wahl am gespeicherten Teil merken. „Ohne Preis“ setzt Betrag 0 und Herkunft „none“.
    static func apply(_ decision: PriceDecision, to item: ClosetItem) {
        item.askingPrice = max(decision.askingPrice, 0)
        item.priceOrigin = decision.origin.rawValue
        item.priceKind = decision.kind
        if decision.askingPrice > 0 {
            if item.stage < .priced { item.stage = .priced }
        } else if item.stage == .priced {
            item.stage = .valued
        }
    }

    // MARK: Fester Knopf und Bestätigungszeile

    /// Beschriftung des festen Knopfs: nennt, was wirklich folgt (Teilen-Menü, mit oder ohne Preis).
    static func handoverTitle(hasPrice: Bool, needsConfirm: Bool, surfaceOn: Bool = false) -> String {
        // WW-0079 (Video 05:16, Nachtrag 17:05): ein Name für den Knopf, der immer sichtbar weiterführt.
        if surfaceOn { return T("result.cta.passOn") }
        if !hasPrice { return T("result.cta.noPrice") }
        return T(needsConfirm ? "result.cta.confirmShare" : "result.cta.share")
    }

    /// WW-0046 (nur neue Oberfläche): Führt der feste Knopf „Inserat ohne Preis teilen“ erst zum Preis-Schritt?
    /// Ja, wenn die Oberfläche an ist, der Preis-Schritt gezeigt wird, noch kein Preis im Inserat steht, nichts Bewusstes
    /// gewählt ist (weder „ohne Preis“ noch „zu verschenken“) und der Preis-Schritt noch nicht gesehen wurde.
    /// Der Weg ohne Preis bleibt offen: Nach dem Hinführen (oder dem Sehen) teilt der nächste Tipp wie bisher.
    static func leadsToPriceFirst(surfaceOn: Bool, showPrice: Bool, decision: PriceDecision?, listingPrice: Double?, seen: Bool) -> Bool {
        guard surfaceOn, showPrice, !seen, listingPrice == nil else { return false }
        if decision?.kind == .giveaway || decision?.origin == PriceOrigin.none { return false }
        return true
    }

    /// Zeile über dem Knopf: was der Tipp bestätigt. Der Zustand steht mit seinen Mängeln da, nicht nur „Sehr gut“.
    static func confirmSummary(_ analysis: ResaleAnalysis) -> String {
        // Eine Quelle für die Zeile: dieselbe wie über dem Sammel-Knopf, mit dem Mangel.
        Selling.bulkSummary(analysis)
    }

    // MARK: Eine Rückfrage: Größe (Astra 4, E6)

    /// Fehlt bei Kleidung oder Schuhen die Größe? Taschen und kleines Zubehör haben keine.
    static func needsSizeQuestion(_ analysis: ResaleAnalysis) -> Bool {
        guard analysis.item.size.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return false }
        if let group = analysis.itemGroup, !group.isEmpty {
            return !["bag", "small_accessory", "other"].contains(group)
        }
        // Ohne Gruppe (ältere Antwort, Beispiel): nach dem Wortende, damit „Schalkragen“ oder „Stiefel“ nicht fälschlich passen.
        let words = (analysis.item.category + " " + analysis.item.title).lowercased()
            .components(separatedBy: CharacterSet.letters.inverted).filter { !$0.isEmpty }
        let sizeless = ["tasche", "handbag", "rucksack", "backpack", "schal", "scarf", "tuch", "krawatte", "schmuck", "kette", "armband"]
        return !words.contains { word in sizeless.contains { word.hasSuffix($0) } }
    }

    /// Getippte Größe lokal in die Angaben übernehmen: alle Entwürfe nennen sie, ohne neue Auswertung.
    /// Als Fundstelle steht „von dir eingetragen“, damit die Angabe als Ergänzung des Verkäufers erkennbar bleibt.
    static func withSize(_ analysis: ResaleAnalysis, size: String) -> ResaleAnalysis {
        let value = size.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty else { return analysis }
        var copy = analysis
        copy.item.size = value
        var evidence = copy.evidence ?? FactEvidence(kind: nil, brand: nil, size: nil, material: nil, model: nil)
        evidence.size = T("evidence.user")
        copy.evidence = evidence
        return copy
    }
}
