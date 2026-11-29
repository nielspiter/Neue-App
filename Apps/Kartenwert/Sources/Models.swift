import Foundation
import SwiftData
import PhotoCore

/// Antwort der KI (Format im Proxy unter recipes/cards.ts).
struct CardAnalysis: Codable, Equatable {
    var isTradingCard: Bool
    var card: CardFacts
    var identificationConfidence: String
    /// Andere Ausgaben, die es sein könnten (nur bei unsicherer Erkennung; ältere Antworten: fehlt).
    var alternatives: [CardCandidate]?
    /// Weitere Karten auf demselben Foto (Album-Seite, Stapel), grob geschätzt (ältere Antworten: fehlt).
    var otherCards: [OtherCard]?
    var condition: CardCondition
    var price: PriceEstimate
    var markets: [MarketQuote]
    var bestMarket: String
    var grading: GradingGuess
    var authenticity: Authenticity
    var careTips: [String]
    var searchQuery: String
    var note: String

    enum CodingKeys: String, CodingKey {
        case isTradingCard = "is_trading_card", card, identificationConfidence = "identification_confidence", alternatives, otherCards = "other_cards", condition, price
        case markets, bestMarket = "best_market", grading, authenticity, careTips = "care_tips", searchQuery = "search_query", note
    }

    /// Brauchbar heißt: Sammelkarte erkannt und ein Name vorhanden.
    /// Auch Karten im Wert von wenigen Cent sind ein gültiges Ergebnis (wichtig für Sammler).
    var isUsable: Bool { isTradingCard && !card.name.trimmingCharacters(in: .whitespaces).isEmpty }

    /// Suchbegriff für Marktplatz-Links.
    var bestSearchQuery: String {
        let query = searchQuery.trimmingCharacters(in: .whitespaces)
        return query.isEmpty ? [card.name, card.setName, card.number].filter { !$0.isEmpty }.joined(separator: " ") : query
    }
}

/// Eine weitere Karte auf dem Foto, nur grob erkannt und geschätzt (Soll: Album-Seite).
struct OtherCard: Codable, Equatable, Hashable {
    var name: String
    var setName: String
    var number: String
    /// Grober Einzelwert in der Währung der Auswertung, 0 = unbekannt.
    var typical: Double

    enum CodingKeys: String, CodingKey {
        case name, setName = "set_name", number, typical
    }

    var label: String {
        [name, setName, number].map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }.joined(separator: " · ")
    }
}

/// Eine andere mögliche Ausgabe der Karte, zum Antippen.
struct CardCandidate: Codable, Equatable, Hashable {
    var name: String
    var setName: String
    var number: String
    var variant: String

    enum CodingKeys: String, CodingKey {
        case name, setName = "set_name", number, variant
    }

    /// Kurzer Text, z. B. "Glurak · Basis-Set · 4/102 · Holo".
    var label: String {
        [name, setName, number, variant].map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }.joined(separator: " · ")
    }
}

struct CardFacts: Codable, Equatable {
    var name: String
    /// Offizieller englischer Name (für die Marktpreis-Abfrage).
    var nameEn: String
    var game: String
    var setName: String
    var setCode: String
    var number: String
    var rarity: String
    var variant: String
    var language: String
    var year: String

    enum CodingKeys: String, CodingKey {
        case name, nameEn = "name_en", game, setName = "set_name", setCode = "set_code", number, rarity, variant, language, year
    }

    var gameKind: CardGame { CardGame(rawValue: game) ?? .other }

    /// Name für Datenbanken (englisch, sonst wie gedruckt).
    var lookupName: String {
        let english = nameEn.trimmingCharacters(in: .whitespaces)
        return english.isEmpty ? name : english
    }

    /// Englische Ausgabe? (Live-Preise der Datenbanken gelten für englische Karten.)
    var isEnglishPrint: Bool {
        let lowered = language.lowercased().trimmingCharacters(in: .whitespaces)
        return lowered.isEmpty || ["english", "englisch", "en", "eng"].contains(lowered)
    }

    /// Glänzende Ausführung (wichtig für den Marktpreis).
    var isFoil: Bool {
        let lowered = variant.lowercased()
        return ["holo", "foil", "glitzer"].contains { lowered.contains($0) }
    }
}

/// Spiel bzw. Art der Karte.
enum CardGame: String, CaseIterable, Identifiable {
    case pokemon, magic, yugioh, lorcana, onePiece = "one_piece", sports, other
    var id: String { rawValue }

    /// Name der Karten-Art. Spielnamen sind hier reine Sachangaben im Ergebnis.
    var title: String {
        switch self {
        case .pokemon: return "Pokémon"
        case .magic: return "Magic"
        case .yugioh: return "Yu-Gi-Oh!"
        case .lorcana: return "Lorcana"
        case .onePiece: return "One Piece"
        case .sports: return T("game.sports")
        case .other: return T("game.other")
        }
    }

    var systemImage: String {
        switch self {
        case .sports: return "sportscourt.fill"
        default: return "sparkles"
        }
    }
}

/// Zustand nach den in Europa üblichen Stufen (Cardmarket) mit vier Teilnoten.
struct CardCondition: Codable, Equatable {
    var grade: String
    var centering: Int
    var corners: Int
    var edges: Int
    var surface: Int
    var flaws: [String]
    var summary: String

    static let grades = ["mint", "near_mint", "excellent", "good", "light_played", "played", "poor"]

    var safeGrade: String { Self.grades.contains(grade) ? grade : "near_mint" }

    /// Langer Name, z. B. "Near Mint".
    var title: String { T("grade.\(safeGrade)") }
    /// Kürzel wie auf Cardmarket, z. B. "NM".
    var short: String { T("grade.\(safeGrade).short") }

    struct Part: Identifiable, Equatable {
        var key: String
        var value: Int
        var id: String { key }
    }

    /// Teilnoten auf 1 bis 10 begrenzt.
    var parts: [Part] {
        [("centering", centering), ("corners", corners), ("edges", edges), ("surface", surface)]
            .map { Part(key: $0.0, value: min(max($0.1, 1), 10)) }
    }

    /// Durchschnitt der Teilnoten (1 bis 10).
    var average: Double { Double(parts.map(\.value).reduce(0, +)) / Double(parts.count) }
}

struct GradingGuess: Codable, Equatable {
    var expectedGrade: String
    var gradedValue: Double
    var reason: String

    enum CodingKeys: String, CodingKey {
        case expectedGrade = "expected_grade", gradedValue = "graded_value", reason
    }
}

struct Authenticity: Codable, Equatable {
    var concerns: Bool
    var note: String
}

/// Eine Karte in der Sammlung. Liegt nur auf dem iPhone.
@Model
final class CollectedCard {
    var id: UUID = UUID()
    var createdAt: Date = Date()
    var name: String = ""
    var game: String = "other"
    var setName: String = ""
    var number: String = ""
    var analysisData: Data?
    @Attribute(.externalStorage) var photo: Data?
    /// Anzahl gleicher Exemplare.
    var quantity: Int = 1
    /// Bezahlter Preis pro Karte (0 = nicht angegeben).
    var purchasePrice: Double = 0
    var isFavorite: Bool = false
    /// Wie die Karte aufbewahrt wird ("binder", "sleeve", "toploader", "graded").
    var storage: String = "binder"
    /// Zuletzt abgerufener Marktpreis (Trend, Near Mint) und Zeitpunkt.
    var marketPrice: Double = 0
    var marketCurrency: String = ""
    var marketSource: String = ""
    var marketCheckedAt: Date?
    /// Beleg-Link zum Marktpreis (Kartenseite bei der Quelle).
    var marketLink: String = ""
    /// Zur Verkaufsliste hinzugefügt.
    var forTrade: Bool = false

    init(analysis: CardAnalysis, photo: Data?) {
        self.name = analysis.card.name
        self.game = analysis.card.game
        self.setName = analysis.card.setName
        self.number = analysis.card.number
        self.analysisData = try? JSONEncoder().encode(analysis)
        self.photo = photo
    }

    var analysis: CardAnalysis? {
        analysisData.flatMap { try? JSONDecoder().decode(CardAnalysis.self, from: $0) }
    }

    var gameKind: CardGame { CardGame(rawValue: game) ?? .other }

    func apply(_ quote: LiveQuote) {
        marketPrice = quote.trend
        marketCurrency = quote.currency
        marketSource = quote.source
        marketCheckedAt = quote.fetchedAt
        marketLink = quote.link?.absoluteString ?? ""
    }

    var liveQuote: LiveQuote? {
        guard marketPrice > 0, let marketCheckedAt else { return nil }
        return LiveQuote(trend: marketPrice, currency: marketCurrency, source: marketSource, fetchedAt: marketCheckedAt,
                  link: LivePrices.safeLink(marketLink))
    }
}
