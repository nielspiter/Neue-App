import Foundation
import PhotoCore

/// Paket WW-0005 (Bauplan WW-4): Preisart neben dem eigenen Preis. Nur mit `NewSurface.isOn` wählbar.
/// Keine Preisart (`nil`) heißt: Text wie bisher, nur „Preis: 30 €“. Die App schlägt nie selbst einen Preis vor.
enum PriceKind: String, CaseIterable, Identifiable {
    /// Festpreis: „Preis: 30 € Festpreis“.
    case fixed
    /// Verhandlungsbasis: „Preis: 30 € VB“.
    case negotiable
    /// Zu verschenken: kein Betrag, eine Zeile „Zu verschenken“ (passt zum Urteil „spenden“).
    case giveaway

    var id: String { rawValue }
    var label: String { T("price.kind.\(rawValue)") }
    /// Wort auf der Oberfläche: „Verhandelbar“ statt „VB“; „VB“ steht nur noch im erzeugten Text und im Formular der Börse.
    var shownLabel: String { NewSurface.isOn && self == .negotiable ? T("show.price.negotiable") : label }

    /// Arten mit Betrag, zur Wahl neben einem gesetzten eigenen Preis.
    static let withAmount: [PriceKind] = [.fixed, .negotiable]

    /// Steht die Preisart im Text dieser Plattform? Belegt ist eine Entsprechung nur bei Kleinanzeigen
    /// (Bauplan, Offene Punkte Nr. 3: ob Vinted und eBay „VB“ kennen, ist nicht belegt; im Gerätetest W-12 abfragen).
    /// Bei Vinted und eBay bleibt der Text darum wie bisher.
    static func showsInText(on platform: ListingPlatform) -> Bool { platform == .kleinanzeigen }

    /// „Zu verschenken“ ersetzt bei Kleinanzeigen die Pflichtangabe Preis; bei Vinted und eBay nicht (dort fehlt der Preis weiter).
    static func coversPrice(_ kind: PriceKind?, on platform: ListingPlatform) -> Bool {
        kind == .giveaway && showsInText(on: platform)
    }

    /// Preiszeile im Inseratstext. `nil`: keine Zeile (kein Preis und nicht verschenkt, oder verschenkt auf Vinted/eBay).
    /// Ohne Preisart oder auf Vinted/eBay genau wie bisher „Preis: 30 €“.
    static func listingLine(price: Double?, kind: PriceKind?, platform: ListingPlatform, currency: String) -> String? {
        let shown = showsInText(on: platform) ? kind : nil
        if kind == .giveaway {
            return shown == .giveaway ? T("listing.f.giveaway") : nil
        }
        guard let price, price > 0 else { return nil }
        // P1: derselbe Betrag wie im Preisfeld, mit Cent.
        let amount = Money.exact(price, currency: currency)
        switch shown {
        case .fixed?: return T("listing.f.price.fixed", amount)
        case .negotiable?: return T("listing.f.price.negotiable", amount)
        default: return T("listing.f.price", amount)
        }
    }
}

extension PriceStep {
    /// „Zu verschenken“: bewusst ohne Betrag, wie „ohne Preis“, aber mit Preisart. Das Teil hängt nicht in „zu prüfen“.
    static func giveaway() -> PriceDecision {
        PriceDecision(askingPrice: 0, origin: .none, kind: .giveaway)
    }

    /// Festpreis oder VB (oder keine Art, `nil`) zu einem gesetzten Preis wählen; Betrag und Herkunft bleiben.
    /// Ohne Betrag gibt es keine solche Art, und „zu verschenken“ geht nur über `giveaway()`: dann bleibt alles, wie es war.
    static func withKind(_ decision: PriceDecision, _ kind: PriceKind?) -> PriceDecision {
        guard decision.hasPrice, kind != .giveaway else { return decision }
        var copy = decision
        copy.kind = kind
        return copy
    }

    /// Preisart fürs Inserat: nur mit eingeschaltetem Schalter und eingeschalteter Preisanzeige; sonst `nil` (Text wie bisher).
    /// Mit Betrag zählen nur Festpreis und VB; „zu verschenken“ nur ohne Betrag als bewusste Wahl (Herkunft „none“).
    /// Setzt der Verkäufer später doch einen Preis (z. B. im Stapel), gilt ein altes „zu verschenken“ nicht mehr.
    static func listingKind(_ decision: PriceDecision?, showPrice: Bool = true, enabled: Bool = NewSurface.isOn) -> PriceKind? {
        guard enabled, showPrice, let decision else { return nil }
        if decision.hasPrice { return decision.kind == .giveaway ? nil : decision.kind }
        return decision.kind == .giveaway && decision.origin == .none ? .giveaway : nil
    }

    /// Wird ohne Preis übergeben, gilt das als „ohne Preis“; „zu verschenken“ bleibt dabei erhalten.
    static func handoverDecision(_ decision: PriceDecision?, listingPrice: Double?) -> PriceDecision? {
        guard listingPrice == nil, decision?.kind != .giveaway else { return decision }
        return withoutPrice()
    }
}

extension ClosetItem {
    /// Gespeicherte Preisart (`priceKindRaw`); leer oder unbekannt = keine.
    var priceKind: PriceKind? {
        get { PriceKind(rawValue: priceKindRaw) }
        set { priceKindRaw = newValue?.rawValue ?? "" }
    }
}
