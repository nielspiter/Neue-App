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
