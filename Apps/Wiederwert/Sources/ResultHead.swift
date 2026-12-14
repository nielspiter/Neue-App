import Foundation
import PhotoCore

/// Paket WW-0047: Kopf des Ergebnisses und „Ablegen“ oben, nur hinter `NewSurface.isOn`.
/// Hier steht ohne Oberfläche, wann was erscheint; `ItemResultView` ruft nur auf. Ist der Schalter aus, bleibt alles wie bisher.
enum ResultHead {
    /// Kurze Überschrift über der Fotoleiste.
    static let headingKey = "result.head"
    /// Beschriftung des Knopfs oben (kurz) und seine ausführliche Ansage für VoiceOver.
    static let putAwayShortKey = "result.next.short"
    static let putAwayA11yKey = "result.next.top.a11y"
    /// Mehr-Menü (nimmt „Als Karte teilen“ auf) und seine Ansage.
    static let moreKey = "result.more"
    static let moreA11yKey = "result.more.a11y"

    /// „Ablegen“ oben: wie unten nur, solange nicht übergeben ist, und nur bei brauchbarer Auswertung.
    static func showsTopPutAway(surfaceOn: Bool, usable: Bool, handedOver: Bool) -> Bool {
        surfaceOn && usable && !handedOver
    }

    /// Mehr-Menü statt eigenem Knopf für „Als Karte teilen“ (nur neue Oberfläche, nur bei brauchbarer Auswertung).
    static func sharesCardInMenu(surfaceOn: Bool, usable: Bool) -> Bool {
        surfaceOn && usable
    }

    /// Überschrift über der Fotoleiste, nur neue Oberfläche.
    static func showsHeading(surfaceOn: Bool) -> Bool { surfaceOn }

    /// Preis-Etikett unter den Fotos (Design-Abstimmung 14.12.2026, Platz 1 „Etikett oben, Felder als Zeilen“): groß der
    /// gewählte Preis oder, solange keiner gewählt ist, der übliche Wert als „Vorschlag“; darunter ehrlich die Spanne als Schätzung.
    struct PriceTag: Equatable {
        let price: Double
        let chosen: Bool
        let low: Double
        let high: Double
        let currency: String
    }

    static func priceTag(surfaceOn: Bool, ownFonts: Bool, showPrice: Bool, usable: Bool,
                         listingPrice: Double?, estimate: PriceEstimate) -> PriceTag? {
        guard surfaceOn, ownFonts, showPrice, usable else { return nil }
        let range = estimate.normalized
        guard range.high > 0 else { return nil }
        let price = listingPrice ?? range.typical
        guard price > 0 else { return nil }
        return PriceTag(price: price, chosen: listingPrice != nil, low: range.low, high: range.high, currency: range.currency)
    }

    static let tagKeys = ["result.tag.range", "result.tag.suggested", "result.tag.a11y"]

    /// Werte, die `ItemResultView` an die Seite nach der Übergabe (`AfterSharePage`) gibt: Plattform, Lücken, Mängelzeile
    /// und ob es ein Zusatzfoto gibt. Ohne diese Werte blieben die Teile der Seite aus WW-0048 unsichtbar.
    struct AfterShareInput: Equatable {
        let platform: ListingPlatform
        let gaps: [PlatformGap]
        let flawsText: String
        let hasExtraPhoto: Bool
    }

    static func afterShareInput(platform: ListingPlatform, gaps: [PlatformGap], flawsText: String, photoCount: Int) -> AfterShareInput {
        AfterShareInput(platform: platform, gaps: gaps, flawsText: flawsText, hasExtraPhoto: photoCount > 1)
    }
}
