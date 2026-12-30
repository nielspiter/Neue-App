import Foundation
import SwiftData
import PhotoCore

/// Was gerade bestimmt wird: Sammelkarte oder Münze (Umschalter in der Kamera).
enum ItemKind: String, CaseIterable, Identifiable {
    case card, coin
    var id: String { rawValue }

    /// Zuletzt in der Kamera gewählt.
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
    /// Der Nutzer hat die Münze bestätigt, gewählt oder selbst eingetragen (fehlt bei Antworten der Auswertung).
    var confirmedByUser: Bool?

    enum CodingKeys: String, CodingKey {
        case confirmedByUser = "confirmed_by_user"
        case isCoin = "is_coin", coin, identificationConfidence = "identification_confidence", alternatives, rarity, condition, price
        case gradePrices = "grade_prices", authenticity, searchQuery = "search_query", note
    }

    var isUsable: Bool { isCoin && !coin.name.trimmingCharacters(in: .whitespaces).isEmpty }

    /// Steht die Münze fest? Wie bei Karten nur bei „high“ ohne Nachfrage.
    var isSure: Bool { confirmedByUser == true || Confidence(identificationConfidence) == .high }

    func confirmed() -> CoinAnalysis {
        var copy = self
        copy.confirmedByUser = true
        return copy
    }

    var bestSearchQuery: String {
        let query = searchQuery.trimmingCharacters(in: .whitespaces)
        return query.isEmpty ? [coin.country, coin.denomination, coin.year, coin.mintMark].filter { !$0.isEmpty }.joined(separator: " ") : query
    }

    /// Von Hand geänderte Angaben; die Suche richtet sich danach neu.
    func with(coin new: CoinFacts, grade: String? = nil) -> CoinAnalysis {
        var copy = self
        copy.coin = new
        if new != coin {
            copy.searchQuery = ""
            copy.price = PriceEstimate(low: 0, typical: 0, high: 0, currency: price.normalized.currency)
            copy.gradePrices = []
            copy.confirmedByUser = true
        }
        copy.alternatives = []
        if let grade, CoinCondition.grades.contains(grade) { copy.condition.grade = grade }
        return copy
    }

    func choosing(_ candidate: CoinCandidate) -> CoinAnalysis {
        var facts = coin
        if !candidate.name.trimmingCharacters(in: .whitespaces).isEmpty { facts.name = candidate.name }
        facts.year = candidate.year
        facts.mintMark = candidate.mintMark
        facts.variant = candidate.variant
        return with(coin: facts).confirmed()
    }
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

    /// „Deutschland, 1972, Prägezeichen D“.
    var issueLine: String {
        // Geschütztes Leerzeichen: „Prägezeichen A“ bricht nicht um, das „A“ steht nie allein (Blindtest 2 Nr. 4).
        [country, year, mintMark.isEmpty ? "" : T("coin.mintMark", mintMark).replacingOccurrences(of: " ", with: "\u{00A0}")]
            .filter { !$0.isEmpty }.joined(separator: ", ")
    }

    /// „Silber, 900/1000, 11,2 g“ oder leer.
    var metalLine: String {
        guard metal != "unknown", !metal.isEmpty else { return "" }
        let weight = weightGrams > 0 ? T("coin.grams", weightGrams.oneDecimal) : ""
        let known = ["gold", "silver", "platinum", "copper", "nickel", "base_alloy"].contains(metal)
        return [known ? T("metal.\(metal)") : "", fineness, weight].filter { !$0.isEmpty }.joined(separator: ", ")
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
        [name, year, mintMark, variant].map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }.joined(separator: ", ")
    }
}

/// Zustand in einfachen Worten (Abnutzung, Kratzer, Belag), Stufe immer „nach Foto geschätzt“.
struct CoinCondition: Codable, Equatable {
    var grade: String
    var wear: String
    var scratches: String
    var toning: String
    var summary: String

    static let grades = ["poor", "good", "fine", "very_fine", "extremely_fine", "uncirculated"]
    var title: String { Self.grades.contains(grade) ? T("coin.grade.\(grade)") : "" }
}

struct CoinGradePrice: Codable, Equatable, Hashable {
    var grade: String
    var low: Double
    var high: Double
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
    var currencyCode: String = "EUR"
    /// Selbst eingetragener Preis je Stück (0 = keiner), mit Datum. Einen Marktpreis für Münzen gibt es nicht.
    var ownPrice: Double = 0
    var ownPriceAt: Date?
    /// Für welche Ausgabe und welchen Zustand der eigene Preis gilt (JSON aus `UserPrice.Memory`).
    var ownPriceMemory: Data?
    /// Tag, an dem der Besitzer die Münze nach eigener Angabe hat prüfen lassen.
    var checkedAt: Date?

    init(analysis: CoinAnalysis, photo: Data?) {
        self.name = analysis.coin.name
        self.country = analysis.coin.country
        self.year = analysis.coin.year
        self.analysisData = try? JSONEncoder().encode(analysis)
        self.photo = photo
        self.currencyCode = analysis.price.normalized.currency
    }

    /// Vollständige Kopie, z. B. für „Rückgängig“ nach dem Entfernen. Jedes neue Feld der Münze gehört auch hierher.
    init(copying other: CollectedCoin) {
        id = other.id
        createdAt = other.createdAt
        name = other.name
        country = other.country
        year = other.year
        analysisData = other.analysisData
        photo = other.photo
        quantity = other.quantity
        identityConfirmed = other.identityConfirmed
        currencyCode = other.currencyCode
        ownPrice = other.ownPrice
        ownPriceAt = other.ownPriceAt
        ownPriceMemory = other.ownPriceMemory
        checkedAt = other.checkedAt
    }

    var analysis: CoinAnalysis? {
        analysisData.flatMap { try? JSONDecoder().decode(CoinAnalysis.self, from: $0) }
    }

    /// Angaben korrigiert oder andere Münze gewählt. Ändern sich Ausgabe oder Zustand, fragt die App, ob der eingetragene Preis noch gilt
    /// (`UserPrice`).
    func update(to changed: CoinAnalysis) {
        let old = analysis
        analysisData = try? JSONEncoder().encode(identityConfirmed ? changed : changed.confirmed())
        name = changed.coin.name
        country = changed.coin.country
        year = changed.coin.year
        identityConfirmed = true
        if let old { own.move(from: Self.priceState(old), to: Self.priceState(changed)) }
    }

    var own: UserPrice {
        get { UserPrice(value: ownPrice, at: ownPriceAt, memory: UserPrice.Memory(ownPriceMemory)) }
        set {
            ownPrice = newValue.value
            ownPriceAt = newValue.at
            ownPriceMemory = newValue.memory.data
        }
    }

    /// Ausgabe und Zustand, nach denen sich die Frage „Gilt dein Preis noch?“ richtet.
    var priceState: String { analysis.map(Self.priceState) ?? "" }

    private static func priceState(_ analysis: CoinAnalysis) -> String {
        let coin = analysis.coin
        return UserPrice.state(grade: analysis.condition.grade, edition: [coin.year, coin.mintMark, coin.country, coin.variant])
    }

    /// Münzen aus älteren Fassungen: Damals fragte die App nur bei „low“ nach. Ohne offene Frage hat der Nutzer sie also selbst bestätigt.
    func adoptOldConfirmation() {
        guard identityConfirmed, let analysis, analysis.confirmedByUser == nil, Confidence(analysis.identificationConfidence) == .low else { return }
        confirmIdentity()
    }

    /// Die erkannte Münze stimmt.
    func confirmIdentity() {
        if let analysis { analysisData = try? JSONEncoder().encode(analysis.confirmed()) }
        identityConfirmed = true
    }

    func setOwnPrice(_ value: Double, now: Date = .now) {
        guard abs(value - ownPrice) > 0.001 else { return }
        own = UserPrice(value: max(value, 0), at: value > 0 ? now : nil)
    }
}

extension CollectedCoin: Priced {
    var pieces: Int { max(quantity, 1) }
    var priceBasis: Valuation.PriceBasis {
        Valuation.basis(live: nil, currency: currencyCode, ownPrice: ownPrice, ownPriceAt: ownPriceAt, confirmed: identityConfirmed)
    }
    var paidPerPiece: Double { 0 }
    var isOffered: Bool { false }
    var hasDoubt: Bool { checkedAt == nil && analysis?.authenticity.concerns == true }
}

enum CoinValuation {
    static func count(of coins: [CollectedCoin]) -> Int { coins.reduce(0) { $0 + $1.pieces } }

    /// Suche nach verkauften Münzen (eBay, abgeschlossene Verkäufe).
    static func soldItemsURL(_ analysis: CoinAnalysis) -> URL? {
        Shops.ebay().searchURL(for: analysis.bestSearchQuery)
    }

    /// Lohnt ein Blick auf echte Verkäufe? (Hinweis in Worten, nie ein Betrag.)
    static func deservesLook(_ analysis: CoinAnalysis?) -> Bool {
        (analysis?.price.normalized.typical ?? 0) >= Valuation.valuableFrom
    }

    /// Seltenheit als Wort, aus der Einschätzung der KI (0 bis 10).
    static func rarityWord(_ rarity: Double) -> String {
        switch rarity {
        case ..<2: return T("rarity.word.1")
        case ..<4: return T("rarity.word.2")
        case ..<6: return T("rarity.word.3")
        case ..<8: return T("rarity.word.4")
        default: return T("rarity.word.5")
        }
    }
}
