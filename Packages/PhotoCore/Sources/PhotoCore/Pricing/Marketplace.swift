import SwiftUI

/// Gebühren, die der Verkäufer an einen Marktplatz zahlt.
public struct SellerFee: Equatable, Sendable {
    /// Anteil vom Verkaufspreis, z. B. 0.05 für 5 %.
    public var percent: Double
    /// Fester Betrag pro Verkauf.
    public var fixed: Double

    public init(percent: Double = 0, fixed: Double = 0) {
        self.percent = percent
        self.fixed = fixed
    }

    public static let none = SellerFee()

    public func amount(for price: Double) -> Double {
        guard price > 0 else { return 0 }
        return price * percent + fixed
    }

    public var isFree: Bool { percent == 0 && fixed == 0 }
}

/// Ein Marktplatz mit Gebühren für private Verkäufer und Such-Link zum Preisvergleich.
/// Die Gebühren sind Richtwerte (siehe `Marketplaces.feesAsOf`) und müssen vor jeder
/// Veröffentlichung geprüft werden; in der App immer mit dem Hinweis "ohne Gewähr" zeigen.
public struct Marketplace: Identifiable, Sendable {
    public let id: String
    public let name: String
    public let systemImage: String
    public let tint: Color
    public let fee: SellerFee
    /// Bezahlt beim üblichen Versand der Käufer das Porto?
    public let buyerPaysShipping: Bool
    /// Baut den Such-Link für einen Suchbegriff.
    public let searchURLTemplate: String
    /// Seite, auf der man ein neues Inserat aufgibt (falls bekannt).
    public let sellURL: URL?

    public init(
        id: String, name: String, systemImage: String, tint: Color, fee: SellerFee, buyerPaysShipping: Bool,
        searchURLTemplate: String, sellURL: URL? = nil
    ) {
        self.id = id
        self.name = name
        self.systemImage = systemImage
        self.tint = tint
        self.fee = fee
        self.buyerPaysShipping = buyerPaysShipping
        self.searchURLTemplate = searchURLTemplate
        self.sellURL = sellURL
    }

    /// Link zu aktuellen Angeboten bzw. verkauften Artikeln für den Suchbegriff (zum Selbst-Prüfen der Preise).
    public func searchURL(for query: String) -> URL? {
        let cleaned = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else { return nil }
        let allowed = CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_.~")
        guard let encoded = cleaned.addingPercentEncoding(withAllowedCharacters: allowed) else { return nil }
        let dashed = cleaned.lowercased()
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }
            .joined(separator: "-")
        let dashedEncoded = dashed.addingPercentEncoding(withAllowedCharacters: allowed) ?? encoded
        return URL(string: searchURLTemplate
            .replacingOccurrences(of: "{q}", with: encoded)
            .replacingOccurrences(of: "{q-dashed}", with: dashedEncoded))
    }

    /// Was nach Gebühren (und Porto, falls der Verkäufer es zahlt) übrig bleibt.
    public func payout(price: Double, shippingPaidBySeller: Double = 0) -> Double {
        max(price - fee.amount(for: price) - shippingPaidBySeller, 0)
    }
}

/// Bekannte Marktplätze. Neue Marktplätze hier ergänzen (nur hinzufügen, nichts umbenennen).
public enum Marketplaces {
    /// Stand der hinterlegten Gebühren (Monat/Jahr), für den Hinweis in der App.
    public static let feesAsOf = "11/2026"

    public static let vinted = Marketplace(
        id: "vinted", name: "Vinted", systemImage: "tshirt.fill", tint: Color(hex: 0x007782),
        fee: .none, buyerPaysShipping: true,
        searchURLTemplate: "https://www.vinted.de/catalog?search_text={q}",
        sellURL: URL(string: "https://www.vinted.de/items/new")
    )
    public static let kleinanzeigen = Marketplace(
        id: "kleinanzeigen", name: "Kleinanzeigen", systemImage: "mappin.and.ellipse", tint: Color(hex: 0x4B8B1D),
        fee: .none, buyerPaysShipping: true,
        searchURLTemplate: "https://www.kleinanzeigen.de/s-{q-dashed}/k0",
        sellURL: URL(string: "https://www.kleinanzeigen.de/p-anzeige-aufgeben.html")
    )
    public static let ebay = Marketplace(
        id: "ebay", name: "eBay", systemImage: "hammer.fill", tint: Color(hex: 0x0064D2),
        fee: .none, buyerPaysShipping: true,
        searchURLTemplate: "https://www.ebay.de/sch/i.html?_nkw={q}&LH_Sold=1&LH_Complete=1",
        sellURL: URL(string: "https://www.ebay.de/sl/sell")
    )
    public static let cardmarket = Marketplace(
        id: "cardmarket", name: "Cardmarket", systemImage: "rectangle.portrait.on.rectangle.portrait.fill", tint: Color(hex: 0x1B4F9C),
        fee: SellerFee(percent: 0.05), buyerPaysShipping: true,
        searchURLTemplate: "https://www.cardmarket.com/de/Search?searchString={q}"
    )

    public static let all: [Marketplace] = [vinted, kleinanzeigen, ebay, cardmarket]

    public static func find(_ id: String) -> Marketplace? {
        all.first { $0.id == id.lowercased() }
    }
}
