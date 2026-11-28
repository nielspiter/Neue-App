import Foundation
import SwiftData
import PhotoCore

/// Antwort der KI (Format im Proxy unter recipes/listing.ts).
struct ListingAnalysis: Codable, Equatable {
    var isSellable: Bool
    var item: ItemInfo
    var price: PriceEstimate
    var askingPrice: Double
    var minPrice: Double
    var markets: [MarketQuote]
    var bestMarket: String
    var listings: [PlatformListing]
    var shipping: ShippingInfo
    var photoCheck: PhotoCheck
    var buyerFaq: [BuyerQuestion]
    var searchQuery: String
    /// Angaben, die der Verkäufer vor dem Einstellen prüfen und ergänzen sollte (ältere Antworten: fehlt).
    var missingInfo: [String]?
    /// Hinweis, wenn der Privatverkauf dieser Art von Gegenstand eingeschränkt oder heikel ist.
    var saleWarning: String?
    var note: String

    enum CodingKeys: String, CodingKey {
        case isSellable = "is_sellable", item, price, askingPrice = "asking_price", minPrice = "min_price", markets
        case bestMarket = "best_market", listings, shipping, photoCheck = "photo_check", buyerFaq = "buyer_faq"
        case searchQuery = "search_query", missingInfo = "missing_info", saleWarning = "sale_warning", note
    }

    var toComplete: [String] { (missingInfo ?? []).filter { !$0.isEmpty } }
    var warning: String? {
        let text = (saleWarning ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        return text.isEmpty ? nil : text
    }

    /// Brauchbar heißt: verkaufbarer Gegenstand, ein Preis und mindestens ein Inserat.
    var isUsable: Bool { isSellable && !price.isZero && !listings.isEmpty }

    func listing(for platform: String) -> PlatformListing? {
        listings.first { $0.marketplace == platform }
    }

    func quote(for platform: String) -> MarketQuote? {
        markets.first { $0.marketplace == platform }
    }

    var currency: String { price.normalized.currency }
}

struct ItemInfo: Codable, Equatable {
    var title: String
    var brand: String
    var model: String
    var kind: String
    var condition: String
    var conditionNote: String
    var details: [ItemDetail]
    var flaws: [String]
    var included: [String]

    enum CodingKeys: String, CodingKey {
        case title, brand, model, kind, condition, conditionNote = "condition_note", details, flaws, included
    }

    static let conditions = ["new", "like_new", "very_good", "good", "acceptable", "defective"]

    var conditionTitle: String { T("condition.\(Self.conditions.contains(condition) ? condition : "good")") }

    /// Symbol passend zur Art des Gegenstands (für Vorschaubilder ohne Foto).
    var symbol: String { Platforms.symbol(forKind: kind) }
}

struct ItemDetail: Codable, Equatable, Hashable {
    var label: String
    var value: String
}

/// Ein Inserat für genau eine Plattform.
struct PlatformListing: Codable, Equatable, Identifiable {
    var marketplace: String
    var fit: String
    var title: String
    var description: String
    var category: String
    var conditionLabel: String
    var keywords: [String]

    var id: String { marketplace }

    enum CodingKeys: String, CodingKey {
        case marketplace, fit, title, description, category, conditionLabel = "condition_label", keywords
    }
}

struct ShippingInfo: Codable, Equatable {
    var method: String
    var weightKg: Double
    var packingTip: String

    enum CodingKeys: String, CodingKey {
        case method, weightKg = "weight_kg", packingTip = "packing_tip"
    }

    var isPickupOnly: Bool { method == "pickup_only" }

    var title: String {
        let known = ["letter", "small_parcel", "parcel", "large_parcel", "pickup_only"]
        return T("ship.method.\(known.contains(method) ? method : "parcel")")
    }

    var symbol: String {
        switch method {
        case "letter": return "envelope.fill"
        case "small_parcel": return "shippingbox"
        case "large_parcel": return "shippingbox.and.arrow.backward.fill"
        case "pickup_only": return "figure.walk"
        default: return "shippingbox.fill"
        }
    }
}

struct PhotoCheck: Codable, Equatable {
    var score: Int
    var good: [String]
    var missing: [String]

    var clampedScore: Int { min(max(score, 0), 100) }
}

struct BuyerQuestion: Codable, Equatable, Hashable {
    var question: String
    var answer: String
}

/// Vom Nutzer geänderter Text für eine Plattform.
struct EditedText: Codable, Equatable {
    var title: String
    var description: String
}

/// Wie weit der Verkauf ist.
enum SaleStage: Int, CaseIterable, Comparable {
    /// Inserat ist fertig geschrieben, aber noch nirgends online.
    case ready = 0
    /// Auf mindestens einer Plattform online.
    case listed = 1
    /// Verkauft, noch nicht verschickt bzw. übergeben.
    case sold = 2
    /// Übergeben: abgeschlossen.
    case done = 3

    static func < (lhs: SaleStage, rhs: SaleStage) -> Bool { lhs.rawValue < rhs.rawValue }
    var isSold: Bool { self >= .sold }
}

/// Ein Gegenstand mit seinen Inseraten. Liegt nur auf dem iPhone (Fotos als Dateien, siehe `PhotoStore`).
@Model
final class SaleItem {
    var id: UUID = UUID()
    var createdAt: Date = Date()
    var title: String = ""
    var analysisData: Data?
    @Attribute(.externalStorage) var thumbnail: Data?
    var photoCount: Int = 0
    var stageRaw: Int = 0
    var askingPrice: Double = 0
    var minPrice: Double = 0
    /// Plattformen, auf denen das Inserat online ist (Komma-Liste, z. B. "vinted,ebay").
    var postedRaw: String = ""
    /// Plattformen, auf denen das Inserat nach dem Verkauf gelöscht wurde.
    var removedRaw: String = ""
    var editsData: Data?
    var listedAt: Date?
    var priceChangedAt: Date?
    var priceDrops: Int = 0
    var soldAt: Date?
    var soldPrice: Double = 0
    var soldOn: String = ""
    var doneAt: Date?

    init(analysis: ListingAnalysis, thumbnail: Data?, photoCount: Int) {
        self.title = analysis.item.title
        self.analysisData = try? JSONEncoder().encode(analysis)
        self.thumbnail = thumbnail
        self.photoCount = photoCount
        self.askingPrice = Planner.initialAskingPrice(analysis)
        self.minPrice = Planner.initialMinPrice(analysis)
    }

    var analysis: ListingAnalysis? {
        analysisData.flatMap { try? JSONDecoder().decode(ListingAnalysis.self, from: $0) }
    }

    var stage: SaleStage {
        get { SaleStage(rawValue: stageRaw) ?? .ready }
        set { stageRaw = newValue.rawValue }
    }

    var posted: [String] {
        get { Platforms.ordered(postedRaw.split(separator: ",").map(String.init)) }
        set { postedRaw = Platforms.ordered(newValue).joined(separator: ",") }
    }

    var removed: [String] {
        get { Platforms.ordered(removedRaw.split(separator: ",").map(String.init)) }
        set { removedRaw = Platforms.ordered(newValue).joined(separator: ",") }
    }

    var edits: [String: EditedText] {
        get { editsData.flatMap { try? JSONDecoder().decode([String: EditedText].self, from: $0) } ?? [:] }
        set { editsData = try? JSONEncoder().encode(newValue) }
    }

    /// Titel und Text für eine Plattform: geändert vom Nutzer, sonst von der KI.
    func text(for platform: String) -> EditedText {
        if let edited = edits[platform] { return edited }
        let listing = analysis?.listing(for: platform)
        return EditedText(title: listing?.title ?? title, description: listing?.description ?? "")
    }

    /// Plattformen, auf denen nach dem Verkauf noch ein Inserat gelöscht werden muss.
    var leftToRemove: [String] {
        posted.filter { $0 != soldOn && !removed.contains($0) }
    }
}
