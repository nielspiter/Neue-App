import Foundation
import SwiftData
import PhotoCore

/// Was gerade bestimmt wird: Sammelkarte oder Münze (Umschalter auf der Startseite).
enum ItemKind: String, CaseIterable, Identifiable {
    case card, coin
    var id: String { rawValue }

    var title: String { T("kind.\(rawValue)") }
    var systemImage: String { self == .card ? "rectangle.portrait.fill" : "circle.circle.fill" }

    /// Gespeicherte Wahl (Startseite).
    static let storageKey = "kartenwert.kind"
}

/// Antwort der KI für Münzen (Format im Proxy unter recipes/coins.ts).
struct CoinAnalysis: Codable, Equatable {
    var isCoin: Bool
    var coin: CoinFacts
    var identificationConfidence: String
    var alternatives: [CoinCandidate]?
    /// Seltenheit 0 (sehr häufig) bis 10 (sehr selten).
    var rarity: Double
    var condition: CoinCondition
    var price: PriceEstimate
    /// Wert je Erhaltungsgrad, von schlecht nach gut (leer: nur Nennwert).
    var gradePrices: [CoinGradePrice]?
    var authenticity: Authenticity
    var searchQuery: String
    var note: String

    enum CodingKeys: String, CodingKey {
        case isCoin = "is_coin", coin, identificationConfidence = "identification_confidence", alternatives, rarity, condition, price
        case gradePrices = "grade_prices", authenticity, searchQuery = "search_query", note
    }

    var isUsable: Bool { isCoin && !coin.name.trimmingCharacters(in: .whitespaces).isEmpty }

    var bestSearchQuery: String {
        let query = searchQuery.trimmingCharacters(in: .whitespaces)
        return query.isEmpty ? [coin.country, coin.denomination, coin.year, coin.mintMark].filter { !$0.isEmpty }.joined(separator: " ") : query
    }

    /// Seltenheit auf 0…1 begrenzt (für den Regler).
    var rarityFraction: Double { min(max(rarity, 0), 10) / 10 }
}

struct CoinFacts: Codable, Equatable {
    var name: String
    var country: String
    var year: String
    var mintMark: String
    var denomination: String
    var series: String
    var variant: String
    var metal: String
    var fineness: String
    var weightGrams: Double

    enum CodingKeys: String, CodingKey {
        case name, country, year, mintMark = "mint_mark", denomination, series, variant, metal, fineness, weightGrams = "weight_grams"
    }

    /// „Deutschland · 1972 · Prägezeichen D“.
    var issueLine: String {
        // Geschütztes Leerzeichen: „Prägezeichen A“ bricht nicht um, das „A“ steht nie allein (Blindtest 2 Nr. 4).
        [country, year, mintMark.isEmpty ? "" : T("coin.mintMark", mintMark).replacingOccurrences(of: " ", with: "\u{00A0}")]
            .filter { !$0.isEmpty }.joined(separator: " · ")
    }

    /// Edelmetall? (Nur Metall und Gewicht, kein Schmelzwert in Euro, siehe LEITBILD.md Abschnitt 3.)
    var isPrecious: Bool { ["gold", "silver", "platinum"].contains(metal) }

    /// „Silber · 900/1000 · 11,2 g“ oder leer.
    var metalLine: String {
        guard metal != "unknown", !metal.isEmpty else { return "" }
        let weight = weightGrams > 0 ? T("coin.grams", weightGrams.oneDecimal) : ""
        return [T("metal.\(metal)"), fineness, weight].filter { !$0.isEmpty }.joined(separator: " · ")
    }
}

struct CoinCandidate: Codable, Equatable, Hashable {
    var name: String
    var year: String
    var mintMark: String
    var variant: String

    enum CodingKeys: String, CodingKey {
        case name, year, mintMark = "mint_mark", variant
    }

    var label: String {
        [name, year, mintMark, variant].map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }.joined(separator: " · ")
    }
}

/// Zustand in einfachen Worten (Abnutzung, Kratzer, Belag), Stufe immer „nach Foto geschätzt“.
struct CoinCondition: Codable, Equatable {
    var grade: String
    var wear: String
    var scratches: String
    var toning: String
    var summary: String

    var title: String { T("coin.grade.\(grade)") }
}

struct CoinGradePrice: Codable, Equatable, Hashable {
    var grade: String
    var low: Double
    var high: Double

    var title: String { T("coin.grade.\(grade)") }
}

/// Eine Münze in der Sammlung (nur auf dem Gerät).
@Model
final class CollectedCoin {
    var id: UUID = UUID()
    var createdAt: Date = Date()
    var name: String = ""
    var country: String = ""
    var year: String = ""
    var analysisData: Data?
    @Attribute(.externalStorage) var photo: Data?
    var quantity: Int = 1
    /// Erkennung bestätigt; unbestätigte Münzen stehen nicht in der Summe.
    var identityConfirmed: Bool = true

    init(analysis: CoinAnalysis, photo: Data?) {
        self.name = analysis.coin.name
        self.country = analysis.coin.country
        self.year = analysis.coin.year
        self.analysisData = try? JSONEncoder().encode(analysis)
        self.photo = photo
    }

    var analysis: CoinAnalysis? {
        analysisData.flatMap { try? JSONDecoder().decode(CoinAnalysis.self, from: $0) }
    }
}

/// Wert-Regeln für Münzen: immer Schätzung, also Spanne (Messlatte Nr. 38), nie eine einzelne Zahl.
enum CoinValuation {
    /// Summe der Spannen bestätigter Münzen.
    static func range(of coins: [CollectedCoin]) -> (low: Double, high: Double) {
        coins.filter(\.identityConfirmed).reduce((0, 0)) { sum, coin in
            guard let price = coin.analysis?.price.normalized else { return sum }
            let count = Double(max(coin.quantity, 1))
            return (sum.0 + price.low * count, sum.1 + price.high * count)
        }
    }

    static func count(of coins: [CollectedCoin]) -> Int {
        coins.reduce(0) { $0 + max($1.quantity, 1) }
    }

    /// Laien-Urteil wie bei Karten, aus der Mitte der Spanne.
    static func tier(of analysis: CoinAnalysis) -> Valuation.Tier {
        let price = analysis.price.normalized
        return Valuation.tier((price.low + price.high) / 2)
    }

    /// Suche nach verkauften Münzen (eBay, abgeschlossene Verkäufe); öffnet nur den Browser, die App sendet nichts.
    static func soldItemsURL(_ analysis: CoinAnalysis) -> URL? {
        Marketplaces.ebay.searchURL(for: analysis.bestSearchQuery)
    }
}
