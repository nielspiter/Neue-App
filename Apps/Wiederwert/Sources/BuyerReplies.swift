import Foundation
import PhotoCore

/// Paket WW-0012: Antwortvorschläge für Nachrichten von Käufern. Vier feste Textbausteine, ohne KI, nur hinter `NewSurface`.
/// Der Preis kommt ausschließlich aus dem vom Verkäufer gewählten Preis; es gibt keine Zahl, die die App selbst erfindet.
/// Ein Baustein kommt nur vor, wenn das Teil das auch hergibt (Abholung nur ohne gewählten Versand, Versand nicht bei „nur Abholung“).
enum BuyerReply: String, CaseIterable, Identifiable {
    case available
    case price
    case shipping
    case pickup

    var id: String { rawValue }
}

/// Ein fertig gefüllter Baustein: Überschrift auf der Karte und der Text, der kopiert wird.
struct ReplyTemplate: Equatable, Identifiable {
    let reply: BuyerReply
    let title: String
    let text: String
    var id: String { reply.rawValue }
}

enum BuyerReplies {
    /// Alle Bausteine für ein Teil, in fester Reihenfolge (3 oder 4).
    /// - price: gewählter Preis des Verkäufers (`Selling.inseratPrice`); `nil` oder 0 = kein Preis gesetzt.
    /// - kind: Preisart (`Selling.inseratPriceKind`); `.giveaway` = zu verschenken, dann steht kein Betrag im Text.
    static func templates(price: Double?, kind: PriceKind?, shipping: ShippingSelection, platform: ListingPlatform,
                          currency: String = "EUR", locale: Locale = TextLanguage.numbers) -> [ReplyTemplate] {
        var list: [ReplyTemplate] = [
            ReplyTemplate(reply: .available, title: T("reply.available.title"),
                          text: availableText(kind: kind)),
            ReplyTemplate(reply: .price, title: priceTitle(kind: kind),
                          text: priceText(price: price, kind: kind, currency: currency, locale: locale))
        ]
        if shipping.size != .pickup {
            list.append(ReplyTemplate(reply: .shipping, title: T("reply.shipping.title"),
                                      text: shippingText(shipping, platform: platform)))
        }
        // Wer Versand gewählt hat, sagt damit nicht, dass er auch Abholung anbietet: dann kein Abholungs-Baustein.
        if shipping.size == .unset || shipping.size == .pickup {
            list.append(ReplyTemplate(reply: .pickup, title: T("reply.pickup.title"),
                                      text: pickupText(shipping)))
        }
        return list
    }

    static func availableText(kind: PriceKind?) -> String {
        kind == .giveaway ? T("reply.available.giveaway") : T("reply.available.text")
    }

    /// WW-0260 (N-4, `plain` = Vorschau „Nach dem Übergeben“): „Preis“ statt „Letzter Preis“ (es ist der gewählte Preis,
    /// kein letztes Angebot).
    static func priceTitle(kind: PriceKind?, plain: Bool = PreviewFlag.after.isOn) -> String {
        if plain, kind != .giveaway { return T("reply.price.title.plain") }
        return kind == .giveaway ? T("reply.price.title.giveaway") : T("reply.price.title")
    }

    static func priceText(price: Double?, kind: PriceKind?, currency: String, locale: Locale = TextLanguage.numbers) -> String {
        if kind == .giveaway { return T("reply.price.giveaway") }
        guard let price, price > 0 else { return T("reply.price.none") }
        let amount = Money.format(price, currency: currency, cents: Selling.hasCents(price), locale: locale)
        switch kind {
        case .fixed?: return T("reply.price.fixed", amount)
        case .negotiable?: return T("reply.price.negotiable", amount)
        default: return T("reply.price.plain", amount)
        }
    }

    static func shippingText(_ selection: ShippingSelection, platform: ListingPlatform) -> String {
        switch selection.size {
        case .unset:
            return T("reply.shipping.open")
        case .pickup:
            return T("reply.shipping.none")
        default:
            return selection.included && platform.sellerMayIncludeShipping
                ? T("reply.shipping.included") : T("reply.shipping.extra")
        }
    }

    static func pickupText(_ selection: ShippingSelection) -> String {
        selection.size == .pickup ? T("reply.pickup.only") : T("reply.pickup.text")
    }
}
