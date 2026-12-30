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
    /// Der Nutzer hat die Ausgabe bestätigt, gewählt oder selbst eingetragen (fehlt bei Antworten der Auswertung).
    var confirmedByUser: Bool?

    enum CodingKeys: String, CodingKey {
        case confirmedByUser = "confirmed_by_user"
        case isTradingCard = "is_trading_card", card, identificationConfidence = "identification_confidence", alternatives, otherCards = "other_cards", condition, price
        case markets, bestMarket = "best_market", grading, authenticity, careTips = "care_tips", searchQuery = "search_query", note
    }

    /// Brauchbar heißt: Sammelkarte erkannt und ein Name vorhanden.
    /// Auch Karten im Wert von wenigen Cent sind ein gültiges Ergebnis (wichtig für Sammler).
    var isUsable: Bool { isTradingCard && !card.name.trimmingCharacters(in: .whitespaces).isEmpty }

    /// Steht die Ausgabe fest? Nur bei „high“ ohne Nachfrage; schon „medium“ heißt, dass Set oder Nummer nicht klar lesbar waren.
    var isSure: Bool { confirmedByUser == true || Confidence(identificationConfidence) == .high }

    /// Karte ohne Foto aus „Marktpreis nachsehen“: Die Ausgabe hat der Nutzer bestimmt, über den Zustand ist nichts bekannt.
    static func manual(facts: CardFacts) -> CardAnalysis {
        CardAnalysis(isTradingCard: true, card: facts, identificationConfidence: "high", alternatives: [], otherCards: [],
                     condition: CardCondition(grade: "", centering: 0, corners: 0, edges: 0, surface: 0, flaws: [], summary: ""),
                     price: PriceEstimate(low: 0, typical: 0, high: 0, currency: "EUR"), markets: [], bestMarket: "",
                     grading: GradingGuess(expectedGrade: "", gradedValue: 0, reason: ""),
                     authenticity: Authenticity(concerns: false, note: ""), careTips: [], searchQuery: "", note: "", confirmedByUser: true)
    }

    func confirmed() -> CardAnalysis {
        var copy = self
        copy.confirmedByUser = true
        return copy
    }

    /// Von Hand geänderte Angaben. Wird aus der Karte eine andere Ausgabe, gilt nichts mehr, was zur alten gehörte.
    func with(facts new: CardFacts, grade: String? = nil) -> CardAnalysis {
        var copy = self
        copy.card = new
        if new.name != card.name, new.nameEn == card.nameEn { copy.card.nameEn = "" }
        if new.setName != card.setName || new.game != card.game, new.setCode == card.setCode { copy.card.setCode = "" }
        if new.setName != card.setName || new.number != card.number {
            if new.rarity == card.rarity { copy.card.rarity = "" }
            if new.year == card.year { copy.card.year = "" }
        }
        if copy.card != card {
            copy.price = PriceEstimate(low: 0, typical: 0, high: 0, currency: price.normalized.currency)
            copy.markets = []
            copy.grading.gradedValue = 0
            copy.searchQuery = ""
            copy.confirmedByUser = true
        }
        copy.alternatives = []
        if let grade, CardCondition.grades.contains(grade), condition.isUnknown || grade != condition.safeGrade {
            copy.condition.grade = grade
            copy.condition.isOwn = true
        }
        return copy
    }

    /// Eine der vorgeschlagenen Ausgaben gewählt.
    func choosing(_ candidate: CardCandidate) -> CardAnalysis {
        var facts = card
        if !candidate.name.trimmingCharacters(in: .whitespaces).isEmpty { facts.name = candidate.name }
        facts.setName = candidate.setName
        facts.number = candidate.number
        facts.variant = candidate.variant
        return with(facts: facts).confirmed()
    }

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
        [name, setName, number].map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }.joined(separator: ", ")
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

    /// Kurzer Text, z. B. "Glurak, Basis-Set, 4/102, Holo".
    var label: String {
        [name, setName, number, variant].map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }.joined(separator: ", ")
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

    /// Ausführung (wichtig für den Marktpreis) und ob die Karte glänzt.
    var finish: CardFinish { CardFinish.of(variant) }
    var isFoil: Bool { finish != .normal }

    var isFirstEdition: Bool { EditionQuestion.features(of: variant).contains(.firstEdition) }

    /// Japanische, koreanische, chinesische und thailändische Ausgaben haben eigene Sets und Nummern.
    var isAsianPrint: Bool {
        let text = language.lowercased()
        if ["日本", "中文", "한국", "ไทย", "japan", "japon", "giappon", "korea", "corea", "chin", "cinese", "thai"].contains(where: { text.contains($0) }) { return true }
        return ["jp", "ja", "ko", "kr", "zh", "cn", "th"].contains(text.trimmingCharacters(in: .whitespaces))
    }

    /// Sprache, in der `lookupName` steht: Ist der englische Name bekannt, Englisch, sonst die gedruckte.
    var lookupLanguage: String {
        guard nameEn.trimmingCharacters(in: .whitespaces).isEmpty else { return "en" }
        let code = KWStyle.languageCode(language).lowercased()
        return ["de", "fr", "es", "it", "pt", "nl", "pl"].contains(code) ? code : "en"
    }

    /// Set, Nummer, Variante, Sprache, soweit bekannt.
    var parts: [String] {
        [setName, number, CardFinish.shown(variant), language].map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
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
    /// Die Stufe hat der Nutzer selbst eingestellt (fehlt bei Antworten der Auswertung).
    var isOwn: Bool?

    static let grades = ["mint", "near_mint", "excellent", "good", "light_played", "played", "poor"]

    var safeGrade: String { Self.grades.contains(grade) ? grade : "near_mint" }

    /// Ohne Foto eingetragen und noch nicht angegeben: Dann nennt die App keinen Zustand.
    var isUnknown: Bool { grade.isEmpty }

    /// Es gibt Noten vom Foto. Eine Karte ohne Foto hat keine, auch wenn der Nutzer den Zustand selbst einstellt.
    var hasScores: Bool { [centering, corners, edges, surface].contains { $0 > 0 } }

    /// Ohne sichtbare Spuren; darunter erzielt eine Karte meist weniger als den Marktpreis.
    var isLikeNew: Bool { ["mint", "near_mint"].contains(safeGrade) }

    /// Befunde vom Foto, ohne Beträge.
    var shownFlaws: [String] { flaws.map { Valuation.remark($0) }.filter { !$0.isEmpty } }

    /// Langer Name, z. B. "Near Mint".
    var title: String { isUnknown ? T("grade.unknown.word") : T("grade.\(safeGrade)") }
    /// Ein einfaches Wort, z. B. „fast neu“.
    var word: String { isUnknown ? T("grade.unknown.word") : T("grade.\(safeGrade).word") }
    /// Kürzel wie auf Cardmarket, z. B. "NM"; leer, wenn nichts angegeben ist.
    var short: String { isUnknown ? "" : T("grade.\(safeGrade).short") }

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

/// Selbst eingetragener Preis. Er gilt für die Ausgabe und den Zustand, bei denen er eingetragen wurde. Ändert sich eins davon, bleibt er
/// stehen, bis der Nutzer „Behalten“ oder „Entfernen“ wählt; zurück beim alten Stand gilt wieder der alte Preis.
struct UserPrice: Equatable {
    var value: Double = 0
    var at: Date?
    var memory = Memory()

    struct Memory: Codable, Equatable {
        /// Stände (`state`), für die der Preis gilt; leer, solange nie etwas geändert wurde. Ältere Fassungen merkten sich nur den Zustand.
        var grades: [String] = []
        /// Mit „Entfernen“ gelöschter Preis, falls der Nutzer zum alten Stand zurückkehrt.
        var removed: Double = 0
        var removedAt: Date?

        init() {}
        init(_ data: Data?) { self = data.flatMap { try? JSONDecoder().decode(Memory.self, from: $0) } ?? Memory() }
        var data: Data? { self == Memory() ? nil : try? JSONEncoder().encode(self) }

        /// Ein Eintrag ohne Ausgabe (ältere Fassung) gilt für die Ausgabe, die die Karte seither hat.
        func covers(_ state: String) -> Bool {
            grades.contains { $0 == state || (!$0.contains(UserPrice.mark) && $0 == UserPrice.grade(of: state)) }
        }
    }

    private static let mark = "#"

    /// Zustand und Ausgabe in einem Wort, z. B. „near_mint#magic|Alpha|12||English“.
    static func state(grade: String, edition: [String]) -> String { grade + mark + edition.joined(separator: "|") }

    private static func grade(of state: String) -> String { state.components(separatedBy: mark).first ?? state }

    /// Gilt der Preis auch für diesen Stand? Solange das offen ist, fragt die App.
    func isOpen(for state: String) -> Bool { value > 0 && !memory.grades.isEmpty && !memory.covers(state) }

    mutating func move(from old: String, to new: String) {
        guard old != new else { return }
        // Einträge älterer Fassungen gehören zur bisherigen Ausgabe; ab jetzt steht sie dabei.
        let edition = String(old.dropFirst(Self.grade(of: old).count))
        memory.grades = memory.grades.map { $0.contains(Self.mark) ? $0 : $0 + edition }
        if value > 0 {
            if memory.grades.isEmpty { memory.grades = [old] }
        } else if memory.removed > 0, memory.covers(new) {
            value = memory.removed
            at = memory.removedAt
            memory.removed = 0
            memory.removedAt = nil
        }
    }

    mutating func keep(for state: String) {
        if isOpen(for: state) { memory.grades.append(state) }
    }

    mutating func remove() {
        memory.removed = value
        memory.removedAt = at
        value = 0
        at = nil
    }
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
    /// Währung des Landes, in dem die Karte aufgenommen wurde (für eigene Preise und Summen).
    var currencyCode: String = "EUR"
    /// Zuletzt abgerufener Marktpreis und Zeitpunkt.
    var marketPrice: Double = 0
    var marketCurrency: String = ""
    var marketSource: String = ""
    var marketCheckedAt: Date?
    /// Stand des Preises laut Quelle.
    var marketAsOf: Date?
    /// Letzte Abfrage, auch wenn nichts gefunden wurde: So fragt die App nicht ständig nach Karten ohne Marktpreis.
    var marketTriedAt: Date?
    /// Die Datenbank kennt mehrere Ausgaben, nennt aber nur einen gemeinsamen Preis; `nil` = nein oder nie gefragt.
    var marketIsShared: Bool?
    /// Beleg-Link zum Marktpreis (Kartenseite bei der Quelle).
    var marketLink: String = ""
    /// Niedrigster und höchster Durchschnitt derselben Quelle (0 = die Quelle nennt nur einen Wert).
    var marketLow: Double = 0
    var marketHigh: Double = 0
    /// Ausgeschnittenes Foto in höherer Auflösung für die Nahansicht; `nil`, wenn die Ränder nicht sicher erkannt waren.
    @Attribute(.externalStorage) var largePhoto: Data?
    /// Die vier Ecken nah, mit etwas Tisch ringsum (JSON aus vier JPEG-Bildern).
    @Attribute(.externalStorage) var cornersData: Data?
    /// Selbst gemessene Zentrierung (JSON aus `CenteringGuides`).
    var centeringData: Data?
    /// Zur Verkaufsliste hinzugefügt.
    var forTrade: Bool = false
    /// Erkennung bestätigt. Bei unsicherer Erkennung `false`, bis der Nutzer die Karte bestätigt oder eine andere wählt:
    /// so lange kein Preis und nicht in der Summe (Messlatte Nr. 37).
    var identityConfirmed: Bool = true
    /// Eigener Preis des Nutzers, z. B. aus verkauften Artikeln (0 = keiner), mit Datum.
    var ownPrice: Double = 0
    var ownPriceAt: Date?
    /// Preis mit Grading-Note, den der Nutzer bei verkauften Karten gefunden hat (0 = keiner), mit Datum.
    var gradedPrice: Double = 0
    var gradedPriceAt: Date?
    /// Gespeicherte Marktpreise je Monat (JSON aus `PricePoint`), für den Wertverlauf.
    var priceHistoryData: Data?
    /// Kürzel des Sets und Sprache der Karte für die Ordnerseiten; `nil` bei Karten aus älteren Fassungen (`fillBinderKeys`).
    var printedSetCode: String?
    var printedLanguage: String?
    /// Für welche Ausgabe und welchen Zustand die eigenen Preise gelten (JSON aus `UserPrice.Memory`).
    var ownPriceMemory: Data?
    var gradedPriceMemory: Data?
    /// Tag, an dem der Besitzer die Karte nach eigener Angabe hat prüfen lassen.
    var checkedAt: Date?

    init(analysis: CardAnalysis, photo: Data?) {
        self.name = analysis.card.name
        self.game = analysis.card.game
        self.setName = analysis.card.setName
        self.number = analysis.card.number
        self.currencyCode = analysis.price.normalized.currency
        self.analysisData = try? JSONEncoder().encode(analysis)
        self.photo = photo
        setBinderKeys(analysis.card)
    }

    /// Vollständige Kopie, z. B. für „Rückgängig“ nach dem Entfernen. Jedes neue Feld der Karte gehört auch hierher.
    init(copying other: CollectedCard) {
        id = other.id
        createdAt = other.createdAt
        name = other.name
        game = other.game
        setName = other.setName
        number = other.number
        analysisData = other.analysisData
        photo = other.photo
        quantity = other.quantity
        purchasePrice = other.purchasePrice
        isFavorite = other.isFavorite
        storage = other.storage
        currencyCode = other.currencyCode
        marketPrice = other.marketPrice
        marketCurrency = other.marketCurrency
        marketSource = other.marketSource
        marketCheckedAt = other.marketCheckedAt
        marketAsOf = other.marketAsOf
        marketTriedAt = other.marketTriedAt
        marketIsShared = other.marketIsShared
        marketLink = other.marketLink
        marketLow = other.marketLow
        marketHigh = other.marketHigh
        largePhoto = other.largePhoto
        cornersData = other.cornersData
        centeringData = other.centeringData
        forTrade = other.forTrade
        identityConfirmed = other.identityConfirmed
        ownPrice = other.ownPrice
        ownPriceAt = other.ownPriceAt
        gradedPrice = other.gradedPrice
        gradedPriceAt = other.gradedPriceAt
        priceHistoryData = other.priceHistoryData
        printedSetCode = other.printedSetCode
        printedLanguage = other.printedLanguage
        ownPriceMemory = other.ownPriceMemory
        gradedPriceMemory = other.gradedPriceMemory
        checkedAt = other.checkedAt
    }

    private func setBinderKeys(_ facts: CardFacts) {
        printedSetCode = facts.setCode
        printedLanguage = KWStyle.languageCode(facts.language)
    }

    /// Karten aus älteren Fassungen: Kürzel und Sprache einmal aus der gespeicherten Antwort nachtragen.
    func fillBinderKeys() {
        guard printedSetCode == nil, let analysis else { return }
        setBinderKeys(analysis.card)
        // Früher fragte die App nur bei „low“ nach. Eine solche Karte ohne offene Frage hat der Nutzer also selbst bestätigt.
        if identityConfirmed, analysis.confirmedByUser == nil, Confidence(analysis.identificationConfidence) == .low { confirmIdentity() }
    }

    /// Was die Ordnerseiten von der Karte wissen müssen.
    var binderEntry: BinderEntry {
        BinderEntry(id: id, game: game, set: setName, number: number, code: printedSetCode ?? "", language: printedLanguage ?? "")
    }

    var analysis: CardAnalysis? {
        analysisData.flatMap { try? JSONDecoder().decode(CardAnalysis.self, from: $0) }
    }

    var gameKind: CardGame { CardGame(rawValue: game) ?? .other }

    /// Antwort einer Abfrage übernehmen. Ohne Verbindung wurde nicht gesucht: Dann darf die App gleich wieder fragen.
    func note(_ answer: LiveAnswer, now: Date = .now) {
        switch answer {
        case .found(let quote): apply(quote)
        case .nothing, .shared:
            marketTriedAt = now
            marketIsShared = answer == .shared ? true : nil
        case .offline: break
        }
    }

    func apply(_ quote: LiveQuote) {
        marketPrice = quote.trend
        marketLow = quote.low ?? 0
        marketHigh = quote.high ?? 0
        marketCurrency = quote.currency
        marketSource = quote.source
        marketCheckedAt = quote.fetchedAt
        marketTriedAt = quote.fetchedAt
        marketIsShared = nil
        marketAsOf = quote.asOf
        marketLink = quote.link?.absoluteString ?? ""
        priceHistory = PricePoint.merge(priceHistory, with: quote)
    }

    var centering: CenteringGuides? {
        get { centeringData.flatMap { try? JSONDecoder().decode(CenteringGuides.self, from: $0) } }
        set { centeringData = newValue.flatMap { try? JSONEncoder().encode($0) } }
    }

    /// Oben links, oben rechts, unten links, unten rechts; leer ohne gespeicherte Ecken.
    var cornerPhotos: [Data] {
        get { cornersData.flatMap { try? JSONDecoder().decode([Data].self, from: $0) } ?? [] }
        set { cornersData = newValue.count == 4 ? (try? JSONEncoder().encode(newValue)) : nil }
    }

    /// Marktpreise je Monat (höchstens einer pro Monat, der neueste zählt).
    var priceHistory: [PricePoint] {
        get { priceHistoryData.flatMap { try? JSONDecoder().decode([PricePoint].self, from: $0) } ?? [] }
        set { priceHistoryData = try? JSONEncoder().encode(newValue) }
    }

    /// Andere Ausgabe gewählt oder Angaben korrigiert (ohne neue Auswertung). Ändern sich Spiel, Set, Nummer, Ausführung oder Sprache,
    /// fallen Marktpreis und Verlauf weg. Ändert sich nur der Zustand, bleibt der Marktpreis stehen, denn er hängt nicht vom Zustand ab.
    /// Eigene Preise verschwinden nie still: Die App fragt nach (`UserPrice`), auch wenn nur ein Schreibfehler berichtigt wurde.
    func update(to changed: CardAnalysis) {
        let old = analysis
        analysisData = try? JSONEncoder().encode(identityConfirmed ? changed : changed.confirmed())
        name = changed.card.name
        game = changed.card.game
        setName = changed.card.setName
        number = changed.card.number
        setBinderKeys(changed.card)
        identityConfirmed = true
        let new = changed.card
        let sameEdition = old.map {
            $0.card.game == new.game && $0.card.setName == new.setName && $0.card.number == new.number && $0.card.variant == new.variant
                && $0.card.language == new.language
        } ?? false
        if old?.card.name != new.name || !sameEdition {
            marketPrice = 0
            marketLow = 0
            marketHigh = 0
            marketSource = ""
            marketLink = ""
            marketCheckedAt = nil
            marketAsOf = nil
            marketTriedAt = nil
            marketIsShared = nil
            priceHistoryData = nil
        }
        if let old {
            own.move(from: Self.priceState(old), to: Self.priceState(changed))
            graded.move(from: Self.priceState(old), to: Self.priceState(changed))
        }
    }

    var own: UserPrice {
        get { UserPrice(value: ownPrice, at: ownPriceAt, memory: UserPrice.Memory(ownPriceMemory)) }
        set {
            ownPrice = newValue.value
            ownPriceAt = newValue.at
            ownPriceMemory = newValue.memory.data
        }
    }

    /// Preis mit Note.
    var graded: UserPrice {
        get { UserPrice(value: gradedPrice, at: gradedPriceAt, memory: UserPrice.Memory(gradedPriceMemory)) }
        set {
            gradedPrice = newValue.value
            gradedPriceAt = newValue.at
            gradedPriceMemory = newValue.memory.data
        }
    }

    /// Ausgabe und Zustand, nach denen sich die Frage „Gilt dein Preis noch?“ richtet.
    var priceState: String { analysis.map(Self.priceState) ?? "" }

    private static func priceState(_ analysis: CardAnalysis) -> String {
        let card = analysis.card
        return UserPrice.state(grade: analysis.condition.safeGrade, edition: [card.game, card.setName, card.number, card.variant, card.language])
    }

    /// Die erkannte Ausgabe stimmt. Preise bleiben, wie sie sind.
    func confirmIdentity() {
        if let analysis { analysisData = try? JSONEncoder().encode(analysis.confirmed()) }
        identityConfirmed = true
    }

    func choose(_ candidate: CardCandidate) {
        guard let analysis else { return }
        update(to: analysis.choosing(candidate))
    }

    /// Preis eintragen; 0 löscht ihn. Dasselbe noch einmal ändert das Datum nicht.
    func setOwnPrice(_ value: Double, now: Date = .now) {
        guard abs(value - ownPrice) > 0.001 else { return }
        own = UserPrice(value: max(value, 0), at: value > 0 ? now : nil)
    }

    func setGradedPrice(_ value: Double, now: Date = .now) {
        guard abs(value - gradedPrice) > 0.001 else { return }
        graded = UserPrice(value: max(value, 0), at: value > 0 ? now : nil)
    }

    var liveQuote: LiveQuote? {
        guard marketPrice > 0, let marketCheckedAt else { return nil }
        return LiveQuote(trend: marketPrice, currency: marketCurrency, source: marketSource, fetchedAt: marketCheckedAt,
                         link: LivePrices.safeLink(marketLink), asOf: marketAsOf,
                         low: marketLow > 0 ? marketLow : nil, high: marketHigh > 0 ? marketHigh : nil)
    }
}

/// Ein gespeicherter Marktpreis eines Monats, mit Quelle. Grundlage für den Wertverlauf.
struct PricePoint: Codable, Equatable {
    /// Monat als "2026-11".
    var month: String
    var trend: Double
    var currency: String
    var source: String

    static func monthKey(_ date: Date) -> String {
        let parts = Calendar(identifier: .gregorian).dateComponents([.year, .month], from: date)
        return String(format: "%04d-%02d", parts.year ?? 0, parts.month ?? 0)
    }

    /// Fügt den neuen Preis ein; im selben Monat ersetzt er den alten. Höchstens 36 Monate.
    static func merge(_ points: [PricePoint], with quote: LiveQuote) -> [PricePoint] {
        let point = PricePoint(month: monthKey(quote.fetchedAt), trend: quote.trend, currency: quote.currency, source: quote.source)
        var result = points.filter { $0.month != point.month }
        result.append(point)
        result.sort { $0.month < $1.month }
        return Array(result.suffix(36))
    }
}
