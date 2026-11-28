import Foundation
import SwiftData
import PhotoCore

/// Antwort der KI (Format im Proxy unter recipes/bargain.ts).
struct BargainAnalysis: Codable, Equatable {
    var isItem: Bool
    var item: OfferItem
    var identificationConfidence: String
    var condition: OfferCondition
    var seenPrice: SeenPrice
    var market: PriceEstimate
    var priceReason: String
    var newPrice: Double
    var resale: [MarketQuote]
    var bestResaleMarket: String
    var hagglePoints: [String]
    var checks: [String]
    var redFlags: [String]
    var listingText: String
    var searchQuery: String
    var note: String

    enum CodingKeys: String, CodingKey {
        case isItem = "is_item", item, identificationConfidence = "identification_confidence", condition
        case seenPrice = "seen_price", market, priceReason = "price_reason", newPrice = "new_price", resale, bestResaleMarket = "best_resale_market"
        case hagglePoints = "haggle_points", checks, redFlags = "red_flags", listingText = "listing_text", searchQuery = "search_query", note
    }

    /// Brauchbar heißt: Gegenstand erkannt und ein Marktwert größer null.
    var isUsable: Bool { isItem && !market.isZero }

    var currency: String { market.normalized.currency }

    /// Sicherheit der Erkennung in Worten: "high", "medium" oder "low".
    var confidenceTitle: String {
        T("confidence.\(["high", "medium", "low"].contains(identificationConfidence) ? identificationConfidence : "medium")")
    }

    /// Spanne über alle Marktplätze, falls man es später wieder verkauft (Schätzung).
    var resaleRange: PriceEstimate? {
        let quotes = resale.map { $0.estimate(currency: currency) }.filter { !$0.isZero }
        guard let low = quotes.map(\.low).min(), let high = quotes.map(\.high).max() else { return nil }
        let typical = quotes.map(\.typical).reduce(0, +) / Double(quotes.count)
        return PriceEstimate(low: low, typical: typical, high: high, currency: currency)
    }

    /// Suchbegriff für die Links zum Nachprüfen.
    var query: String { searchQuery.isEmpty ? item.title : searchQuery }
}

struct OfferItem: Codable, Equatable {
    var title: String
    var brand: String
    var model: String
    var category: String
}

struct OfferCondition: Codable, Equatable {
    var grade: String
    var visibleIssues: [String]

    enum CodingKeys: String, CodingKey {
        case grade, visibleIssues = "visible_issues"
    }

    static let grades = ["new", "like_new", "good", "fair", "poor"]

    var title: String { T("condition.\(Self.grades.contains(grade) ? grade : "good")") }
}

struct SeenPrice: Codable, Equatable {
    var amount: Double
    var currency: String
    /// "price_tag", "listing", "description" oder "none".
    var source: String

    var isKnown: Bool { amount > 0 && source != "none" }
}

/// Wie weit ein Fund ist.
enum FindStatus: Int, CaseIterable {
    /// Geprüft und gemerkt.
    case watching = 0
    /// Nachricht kopiert bzw. im Gespräch.
    case negotiating = 1
    /// Gekauft, noch offen, ob behalten oder weiterverkauft.
    case bought = 2
    /// Gekauft und behalten: abgeschlossen.
    case kept = 3
    /// Gekauft und weiterverkauft: abgeschlossen.
    case resold = 4
    /// Nicht gekauft.
    case passed = 9

    var isBought: Bool { self == .bought || self == .kept || self == .resold }
    var isOpen: Bool { self == .watching || self == .negotiating }
    var isFinished: Bool { self == .kept || self == .resold || self == .passed }
}

/// Ein geprüftes Angebot. Liegt nur auf dem iPhone.
@Model
final class Find {
    var id: UUID = UUID()
    var createdAt: Date = Date()
    var title: String = ""
    var analysisData: Data?
    @Attribute(.externalStorage) var photo: Data?
    /// Verlangter Preis des Verkäufers.
    var askingPrice: Double = 0
    /// Eigenes Angebot (aus dem Vorschlag).
    var offerPrice: Double = 0
    var paidPrice: Double = 0
    var soldPrice: Double = 0
    var statusRaw: Int = 0
    var boughtAt: Date?
    var soldAt: Date?

    init(analysis: BargainAnalysis, photo: Data?, askingPrice: Double, offerPrice: Double) {
        self.title = analysis.item.title
        self.analysisData = try? JSONEncoder().encode(analysis)
        self.photo = photo
        self.askingPrice = askingPrice
        self.offerPrice = offerPrice
    }

    var analysis: BargainAnalysis? {
        analysisData.flatMap { try? JSONDecoder().decode(BargainAnalysis.self, from: $0) }
    }

    var status: FindStatus {
        get { FindStatus(rawValue: statusRaw) ?? .watching }
        set { statusRaw = newValue.rawValue }
    }

    var currency: String { analysis?.currency ?? "EUR" }

    /// Urteil zum verlangten Preis (bei Käufen zum bezahlten Preis).
    var verdict: Verdict {
        guard let analysis else { return .unknown }
        return Deal.verdict(asking: status.isBought && paidPrice > 0 ? paidPrice : askingPrice, market: analysis.market,
                            confidence: analysis.identificationConfidence)
    }
}
