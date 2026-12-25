import Foundation

/// Aktueller Marktpreis einer Karte aus einer frei zugänglichen Karten-Datenbank.
/// Gesendet wird nur der Kartenname, Set und Nummer, niemals Fotos oder Nutzerdaten.
struct LiveQuote: Equatable {
    /// Trendpreis für ein Exemplar in sehr gutem Zustand (Near Mint).
    var trend: Double
    var currency: String
    /// Herkunft, z. B. "Cardmarket über Scryfall".
    var source: String
    var fetchedAt: Date
    /// Seite der Karte bei der Quelle, damit man den Preis selbst nachsehen kann (Beleg).
    var link: URL? = nil
}

/// Fragt Marktpreise ab: Magic über Scryfall, Pokémon über TCGdex, Yu-Gi-Oh! über YGOPRODeck.
/// Alle drei sind kostenlos und ohne Schlüssel nutzbar; die Preise stammen von Cardmarket (Euro).
/// Schlägt etwas fehl, gibt es einfach keinen Live-Preis und die App zeigt die KI-Schätzung.
enum LivePrices {
    /// Live-Preise gibt es vorerst nur in Euro (Cardmarket).
    static func isSupported(_ card: CardFacts, currency: String) -> Bool {
        guard currency == "EUR", !card.lookupName.isEmpty else { return false }
        return [.magic, .pokemon, .yugioh].contains(card.gameKind)
    }

    static func fetch(for card: CardFacts, currency: String, session: URLSession = .shared) async -> LiveQuote? {
        guard isSupported(card, currency: currency) else { return nil }
        let found: (value: Double, link: URL?)?
        let source: String
        switch card.gameKind {
        case .magic:
            found = await magic(card, session: session)
            source = "Scryfall"
        case .pokemon:
            found = await pokemon(card, session: session)
            source = "TCGdex"
        case .yugioh:
            found = await yugioh(card, session: session)
            source = "YGOPRODeck"
        default:
            return nil
        }
        guard let found, found.value > 0 else { return nil }
        return LiveQuote(trend: found.value, currency: "EUR", source: source, fetchedAt: .now, link: found.link)
    }

    // MARK: Abfragen

    private static func get(_ url: URL?, session: URLSession) async -> Data? {
        guard let url else { return nil }
        var request = URLRequest(url: url, timeoutInterval: 8)
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("Kartenwert/1.0", forHTTPHeaderField: "User-Agent")
        guard let result = try? await session.data(for: request),
              (result.1 as? HTTPURLResponse)?.statusCode == 200 else { return nil }
        return result.0
    }

    private static func magic(_ card: CardFacts, session: URLSession) async -> (value: Double, link: URL?)? {
        let set = card.setCode.lowercased().trimmingCharacters(in: .whitespaces)
        let number = collectorNumber(card.number)
        if !set.isEmpty, !number.isEmpty,
           let data = await get(URL(string: "https://api.scryfall.com/cards/\(encode(set))/\(encode(number))"), session: session),
           let value = parseScryfall(data, foil: card.isFoil) {
            return (value, scryfallLink(data))
        }
        var components = URLComponents(string: "https://api.scryfall.com/cards/named")
        components?.queryItems = [URLQueryItem(name: "fuzzy", value: card.lookupName)] + (set.isEmpty ? [] : [URLQueryItem(name: "set", value: set)])
        guard let data = await get(components?.url, session: session),
              let value = parseScryfall(data, foil: card.isFoil) else { return nil }
        return (value, scryfallLink(data))
    }

    private static func pokemon(_ card: CardFacts, session: URLSession) async -> (value: Double, link: URL?)? {
        var components = URLComponents(string: "https://api.tcgdex.net/v2/en/cards")
        components?.queryItems = [URLQueryItem(name: "name", value: "eq:\(card.lookupName)")]
        guard let list = await get(components?.url, session: session),
              let id = pickTCGdexCard(list, number: card.number),
              let detail = await get(URL(string: "https://api.tcgdex.net/v2/en/cards/\(encode(id))"), session: session),
              let value = parseTCGdex(detail, foil: card.isFoil) else { return nil }
        return (value, tcgdexLink(id: id))
    }

    private static func yugioh(_ card: CardFacts, session: URLSession) async -> (value: Double, link: URL?)? {
        var components = URLComponents(string: "https://db.ygoprodeck.com/api/v7/cardinfo.php")
        components?.queryItems = [URLQueryItem(name: "name", value: card.lookupName)]
        guard let data = await get(components?.url, session: session),
              let value = parseYGOPRODeck(data) else { return nil }
        return (value, ygoLink(data))
    }

    // MARK: Auswerten (ohne Netz, damit es sich testen lässt)

    /// "125/197" → "125", "007" → "7", "LOB-EN005" bleibt.
    static func collectorNumber(_ printed: String) -> String {
        let first = printed.split(separator: "/").first.map(String.init) ?? ""
        let trimmed = first.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty, trimmed.allSatisfy(\.isNumber) else { return trimmed }
        let stripped = trimmed.drop(while: { $0 == "0" })
        return stripped.isEmpty ? "0" : String(stripped)
    }

    private static func encode(_ value: String) -> String {
        value.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? value
    }

    /// Zahl aus "0.42", 0.42 oder nil.
    static func number(_ value: Any?) -> Double? {
        if let double = value as? Double { return double > 0 ? double : nil }
        if let int = value as? Int { return int > 0 ? Double(int) : nil }
        if let string = value as? String, let double = Double(string) { return double > 0 ? double : nil }
        return nil
    }

    static func parseScryfall(_ data: Data, foil: Bool) -> Double? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let prices = json["prices"] as? [String: Any] else { return nil }
        let normal = number(prices["eur"]), shiny = number(prices["eur_foil"])
        return foil ? (shiny ?? normal) : (normal ?? shiny)
    }

    /// Wählt aus der Namenssuche die Karte mit passender Nummer. Ohne eindeutigen Treffer: nichts (lieber kein Preis als ein falscher).
    static func pickTCGdexCard(_ data: Data, number printed: String) -> String? {
        guard let list = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] else { return nil }
        let wanted = collectorNumber(printed)
        let candidates = list.compactMap { entry -> (id: String, local: String)? in
            guard let id = entry["id"] as? String else { return nil }
            let local = (entry["localId"] as? String) ?? (entry["localId"] as? Int).map { String($0) } ?? ""
            return (id, collectorNumber(local))
        }
        if !wanted.isEmpty {
            let matches = candidates.filter { $0.local.caseInsensitiveCompare(wanted) == .orderedSame }
            return matches.count == 1 ? matches[0].id : nil
        }
        return candidates.count == 1 ? candidates[0].id : nil
    }

    static func parseTCGdex(_ data: Data, foil: Bool) -> Double? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let pricing = json["pricing"] as? [String: Any],
              let market = pricing["cardmarket"] as? [String: Any] else { return nil }
        let normal = number(market["trend"]) ?? number(market["avg30"]) ?? number(market["avg"])
        let shiny = number(market["trend-holo"]) ?? number(market["avg30-holo"]) ?? number(market["avg-holo"])
        return foil ? (shiny ?? normal) : (normal ?? shiny)
    }

    static func parseYGOPRODeck(_ data: Data) -> Double? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let cards = json["data"] as? [[String: Any]], cards.count == 1,
              let prices = (cards[0]["card_prices"] as? [[String: Any]])?.first else { return nil }
        return number(prices["cardmarket_price"])
    }

    // MARK: Beleg-Links (Soll: Beleg je Marktpreis)

    /// Kartenseite bei Scryfall ("scryfall_uri"), nur https.
    static func scryfallLink(_ data: Data) -> URL? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        return safeLink(json["scryfall_uri"] as? String)
    }

    /// Kartenseite bei YGOPRODeck ("ygoprodeck_url"), nur bei genau einem Treffer.
    static func ygoLink(_ data: Data) -> URL? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let cards = json["data"] as? [[String: Any]], cards.count == 1 else { return nil }
        return safeLink(cards[0]["ygoprodeck_url"] as? String)
    }

    /// Datensatz der Karte bei TCGdex (dort steht der Preis mit Datum).
    static func tcgdexLink(id: String) -> URL? {
        guard !id.isEmpty else { return nil }
        return URL(string: "https://api.tcgdex.net/v2/en/cards/\(encode(id))")
    }

    /// Nur https-Adressen werden als Beleg gezeigt.
    static func safeLink(_ value: String?) -> URL? {
        guard let value, let url = URL(string: value), url.scheme == "https", url.host != nil else { return nil }
        return url
    }
}
