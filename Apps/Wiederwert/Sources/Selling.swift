import Foundation
import PhotoCore

/// Rechenlogik rund um den Verkauf (ohne Oberfläche, damit sie sich gut testen lässt).
enum Selling {
    /// Preis-Schätzung für den gewählten Marktplatz; ohne passenden Eintrag die allgemeine Schätzung.
    static func estimate(for analysis: ResaleAnalysis, marketplace: String) -> PriceEstimate {
        let currency = analysis.price.normalized.currency
        if let quote = analysis.markets.first(where: { $0.marketplace == marketplace }) {
            let estimate = quote.estimate(currency: currency)
            if !estimate.isZero { return estimate }
        }
        return analysis.price.normalized
    }

    /// Marktplätze in sinnvoller Reihenfolge: der empfohlene zuerst, dann nach Preis.
    static func orderedMarkets(_ analysis: ResaleAnalysis) -> [MarketQuote] {
        analysis.markets.sorted { lhs, rhs in
            let lhsBest = lhs.marketplace == analysis.bestMarket, rhsBest = rhs.marketplace == analysis.bestMarket
            if lhsBest != rhsBest { return lhsBest }
            return lhs.typical > rhs.typical
        }
    }

    /// Kennzahlen für Start und Einnahmen.
    struct Summary: Equatable {
        /// Realistischer Wert aller noch nicht verkauften Teile.
        var openValue: Double = 0
        var openCount: Int = 0
        var earned: Double = 0
        var soldCount: Int = 0
        var listedCount: Int = 0

        var averageSale: Double { soldCount > 0 ? earned / Double(soldCount) : 0 }
    }

    static func summary(of items: [ClosetItem]) -> Summary {
        var result = Summary()
        for item in items {
            if item.stage.isSold {
                result.soldCount += 1
                result.earned += item.soldPrice
            } else {
                result.openCount += 1
                if item.stage == .listed { result.listedCount += 1 }
                if item.askingPrice > 0 {
                    result.openValue += item.askingPrice
                } else if let analysis = item.analysis {
                    result.openValue += estimate(for: analysis, marketplace: item.marketplace).typical
                }
            }
        }
        return result
    }

    /// Das Teil, bei dem als Nächstes etwas zu tun ist: am weitesten fortgeschritten, bei Gleichstand das neueste.
    static func nextUp(_ items: [ClosetItem]) -> ClosetItem? {
        items.filter { $0.stage != .done }.max { lhs, rhs in
            if lhs.stage != rhs.stage { return lhs.stage < rhs.stage }
            return lhs.createdAt < rhs.createdAt
        }
    }

    /// Währungszeichen für die Eingabe, z. B. "€".
    static func symbol(for currency: String) -> String {
        switch currency {
        case "EUR": return "€"
        case "USD", "CAD", "AUD": return "$"
        case "GBP": return "£"
        default: return currency
        }
    }

    /// Adresse zum Einstellen eines Inserats beim Marktplatz.
    static func sellURL(for marketplace: String) -> URL? {
        switch marketplace {
        case "vinted": return URL(string: "https://www.vinted.de/items/new")
        case "kleinanzeigen": return URL(string: "https://www.kleinanzeigen.de")
        case "ebay": return URL(string: "https://www.ebay.de/sl/sell")
        default: return nil
        }
    }
}

/// Klares Urteil, ob sich das Einstellen lohnt (Soll V3).
enum SellVerdict: String, Equatable {
    /// Lohnt sich: einzeln einstellen.
    case worthIt
    /// Kleiner Betrag: lieber mit anderen Teilen als Paket.
    case bundle
    /// Kaum Erlös: spenden, verschenken oder ins große Paket.
    case donate

    /// Ab welchem realistischen Preis (in Euro bzw. Landeswährung) sich ein Teil einzeln lohnt.
    static let singleThreshold: Double = 12
    static let bundleThreshold: Double = 5

    static func judge(_ analysis: ResaleAnalysis) -> SellVerdict {
        let typical = analysis.price.normalized.typical
        if typical >= singleThreshold { return .worthIt }
        if typical >= bundleThreshold { return .bundle }
        return .donate
    }

    var title: String { T("verdict.\(rawValue)") }
    var detail: String { T("verdict.\(rawValue).d") }
    var systemImage: String {
        switch self {
        case .worthIt: return "checkmark.seal.fill"
        case .bundle: return "shippingbox.fill"
        case .donate: return "heart.fill"
        }
    }
}

extension Selling {
    /// Marken, die auf Second-Hand-Plattformen häufig gefälscht angeboten werden (Soll V4).
    /// Bei diesen Marken zeigt die App immer einen festen Hinweis, denn Echtheit lässt sich per Foto nicht prüfen.
    static let oftenFaked: [String] = [
        "louis vuitton", "gucci", "chanel", "prada", "hermès", "hermes", "dior", "balenciaga", "fendi",
        "saint laurent", "ysl", "burberry", "moncler", "canada goose", "stone island", "off-white",
        "supreme", "bape", "rolex", "cartier", "goyard", "bottega veneta", "celine", "versace",
        "golden goose", "air jordan", "jordan", "yeezy", "arc'teryx", "the north face"
    ]

    static func isOftenFaked(brand: String, title: String = "") -> Bool {
        let haystack = (brand + " " + title).lowercased()
        return oftenFaked.contains { haystack.contains($0) }
    }

    /// Wie sicher ist die Schätzung insgesamt? Marke unsicher oder Zustand nicht gut beurteilbar → niedriger.
    static func confidence(of analysis: ResaleAnalysis) -> Confidence {
        var level = Confidence(analysis.brandConfidence).level
        if analysis.item.brand.isEmpty { level = min(level, 2) }
        if !analysis.note.isEmpty { level -= 1 }
        switch max(level, 1) {
        case 3...: return .high
        case 2: return .medium
        default: return .low
        }
    }

    /// Kurzer Grund für die Sicherheitsstufe, in Worten.
    static func confidenceReason(of analysis: ResaleAnalysis) -> String {
        if analysis.brandConfidence == "high" && !analysis.item.brand.isEmpty { return T("confidence.reason.label") }
        if analysis.item.brand.isEmpty { return T("confidence.reason.nobrand") }
        return T("confidence.reason.brandunsure")
    }
}

extension Selling {
    /// "weil"-Zeile zum Preis: woraus die Schätzung entsteht (Soll A8).
    static func priceReason(of analysis: ResaleAnalysis) -> String {
        var parts: [String] = []
        parts.append(analysis.item.brand.isEmpty ? T("reason.nobrand") : T("reason.brand", analysis.item.brand))
        parts.append(T("reason.condition", analysis.condition.title))
        let flaws = analysis.condition.flaws.count
        parts.append(flaws == 0 ? T("reason.noflaws") : T("reason.flaws", flaws))
        return parts.joined(separator: ", ")
    }
}
