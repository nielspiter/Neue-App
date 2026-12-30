import Foundation

/// Aktueller Marktpreis einer Karte aus einer frei zugänglichen Karten-Datenbank.
/// Gesendet werden nur Kartenname, Set und Nummer, niemals Fotos oder Nutzerdaten.
struct LiveQuote: Equatable {
    /// Preis genau so, wie die Datenbank ihn nennt.
    var trend: Double
    var currency: String
    /// Herkunft, z. B. „Scryfall“.
    var source: String
    /// Wann die App gefragt hat.
    var fetchedAt: Date
    /// Seite der Karte bei der Quelle, damit man den Preis selbst nachsehen kann (Beleg).
    var link: URL? = nil
    /// Stand des Preises laut Quelle; `nil`, wenn die Quelle keinen nennt.
    var asOf: Date? = nil
    /// Niedrigster und höchster Durchschnitt derselben Quelle; `nil`, wenn sie nur einen Wert nennt.
    var low: Double? = nil
    var high: Double? = nil

    /// Spanne zum Anzeigen, nur wenn sie von der Quelle stammt und wirklich etwas auseinanderliegt.
    var range: ClosedRange<Double>? {
        guard let low, let high, low > 0, high > low, high < 10 || low.rounded() < high.rounded(),
              high - low >= 0.01 else { return nil }
        return low...high
    }

    /// „TCGdex, Stand 24.12.2026“ oder, ohne Stand der Quelle, „Scryfall, abgerufen am 24.12.2026“.
    var stamp: String {
        if let asOf { return T("quote.asOf", source, dateText(asOf)) }
        return T("quote.fetched", source, dateText(fetchedAt))
    }
}

/// Ergebnis einer Abfrage. „Nichts gefunden“ heißt, dass die Datenbank geantwortet hat; ohne Antwort wurde nicht gesucht.
enum LiveAnswer: Equatable {
    case found(LiveQuote)
    case nothing
    /// Die Datenbank kennt mehrere Ausgaben dieser Karte, nennt aber nur einen gemeinsamen Preis (YGOPRODeck).
    case shared
    /// Kein Netz, oder die Datenbank antwortet gerade nicht.
    case offline
}

/// Ausführung einer Karte. Jede hat einen eigenen Marktpreis; sie werden nie gegeneinander getauscht.
enum CardFinish: Equatable {
    case normal, foil, reverse, etched

    static func of(_ variant: String) -> CardFinish {
        let text = variant.lowercased()
        if text.contains("reverse") { return .reverse }
        if text.contains("etched") { return .etched }
        let plain = ["non-holo", "non holo", "nonholo", "nonfoil", "non-foil", "non foil", "nicht holo", "kein holo", "ohne holo", "no holo", "sans holo", "senza holo"]
        if plain.contains(where: { text.contains($0) }) { return .normal }
        return ["holo", "foil", "glitzer", "glanzkarte"].contains { text.contains($0) } ? .foil : .normal
    }

    /// Ein bloßes „Holo“ in Alltagssprache („Glanzkarte“); genauere Angaben bleiben, wie sie auf der Karte stehen. Nur zum Anzeigen.
    static func shown(_ variant: String) -> String {
        variant.trimmingCharacters(in: .whitespaces).lowercased() == "holo" ? T("finish.holo") : variant
    }
}

/// Fragt Marktpreise ab: Magic über Scryfall, Pokémon über TCGdex, Yu-Gi-Oh! über YGOPRODeck (alle in Euro).
/// Grundregel: lieber kein Preis als der Preis einer anderen Ausgabe. Name, Set, Nummer und Ausführung müssen passen.
enum LivePrices {
    /// Frühestens nach einem Tag wieder fragen: Die Preise ändern sich höchstens täglich, und die Datenbanken bitten darum.
    static let minimumAge: TimeInterval = 86_400

    static func isSupported(_ card: CardFacts, currency: String) -> Bool {
        guard currency == "EUR", !card.lookupName.isEmpty else { return false }
        switch card.gameKind {
        case .magic: return true
        // Asiatische Ausgaben haben eigene Sets und Nummern; dafür gibt es hier keinen passenden Preis.
        case .pokemon, .yugioh: return !card.isAsianPrint
        default: return false
        }
    }

    static func fetch(for card: CardFacts, currency: String, session: URLSession = .shared) async -> LiveAnswer {
        guard isSupported(card, currency: currency) else { return .nothing }
        let found: Found?
        let source: String
        do {
            switch card.gameKind {
            case .magic:
                found = try await magic(card, session: session)
                source = "Scryfall"
            case .pokemon:
                found = try await pokemon(card, session: session)
                source = "TCGdex"
            case .yugioh:
                let data = try await yugioh(card, session: session)
                if let data, yugiohIsShared(data) { return .shared }
                found = data.flatMap { yugiohPrice($0, number: card.number) }
                source = "YGOPRODeck"
            default:
                return .nothing
            }
        } catch {
            return .offline
        }
        return quote(found, source: source).map { LiveAnswer.found($0) } ?? .nothing
    }

    private static func quote(_ found: Found?, source: String) -> LiveQuote? {
        guard let found, found.value > 0 else { return nil }
        return LiveQuote(trend: found.value, currency: "EUR", source: source, fetchedAt: .now, link: found.link, asOf: found.asOf,
                         low: found.low, high: found.high)
    }

    struct Found: Equatable {
        var value: Double
        var link: URL?
        var asOf: Date?
        var low: Double?
        var high: Double?
    }

    // MARK: Abfragen

    /// Antwort der Datenbank; `nil`, wenn sie die Karte nicht kennt (404, bei YGOPRODeck 400). Alles andere ist keine Auskunft und wirft.
    private static func get(_ url: URL?, session: URLSession) async throws -> Data? {
        guard let url else { return nil }
        var request = URLRequest(url: url, timeoutInterval: 8)
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("Valtago/1.0", forHTTPHeaderField: "User-Agent")
        let (data, response) = try await session.data(for: request)
        switch (response as? HTTPURLResponse)?.statusCode {
        // Auch die Anmeldeseite eines WLANs meldet 200; sie ist kein JSON.
        case 200 where (try? JSONSerialization.jsonObject(with: data)) != nil: return data
        case 400, 404: return nil
        default: throw URLError(.badServerResponse)
        }
    }

    /// Set und Nummer bekannt: genau diese Karte, und der Name muss stimmen. Sonst Suche über alle Drucke; nur ein
    /// einziger Treffer zählt.
    private static func magic(_ card: CardFacts, session: URLSession) async throws -> Found? {
        try await magicCard(card, session: session).flatMap { magicPrice($0, name: card.lookupName, finish: card.finish) }
    }

    private static func magicCard(_ card: CardFacts, session: URLSession) async throws -> [String: Any]? {
        let set = card.setCode.lowercased().trimmingCharacters(in: .whitespaces)
        let number = collectorNumber(card.number)
        if !set.isEmpty, !number.isEmpty {
            return try await get(URL(string: "https://api.scryfall.com/cards/\(encode(set))/\(encode(number))"), session: session).flatMap { object($0) }
        }
        var components = URLComponents(string: "https://api.scryfall.com/cards/search")
        components?.queryItems = [URLQueryItem(name: "q", value: magicQuery(name: card.lookupName, set: set, number: number)),
                                  URLQueryItem(name: "unique", value: "prints")]
        guard let data = try await get(components?.url, session: session), let json = object(data),
              let hits = json["data"] as? [[String: Any]], hits.count == 1 else { return nil }
        return hits[0]
    }

    private static func pokemon(_ card: CardFacts, session: URLSession) async throws -> Found? {
        let language = card.lookupLanguage
        guard let list = try await pokemonList(card.lookupName, language: language, session: session) else { return nil }
        let ids = tcgdexCandidates(list, number: card.number)
        guard !ids.isEmpty, ids.count <= 6 else { return nil }
        let total = printedTotal(card.number)
        // Mehrere Sets mit derselben Nummer: Die gedruckte Set-Größe („/197“) entscheidet, sonst gibt es keinen Preis.
        guard ids.count == 1 || total != nil else { return nil }
        var matches: [(id: String, json: [String: Any])] = []
        for id in ids {
            guard let json = try await pokemonCard(id, language: language, session: session) else { return nil }
            if tcgdexSetFits(json, total: total) { matches.append((id, json)) }
        }
        guard matches.count == 1 else { return nil }
        return tcgdexPrice(matches[0].json, finish: card.finish, isFirstEdition: card.isFirstEdition, link: tcgdexLink(id: matches[0].id))
    }

    /// Alle Karten mit genau diesem Namen in einer Sprache (nur Kennung, Nummer und Name).
    private static func pokemonList(_ name: String, language: String, session: URLSession) async throws -> Data? {
        var components = URLComponents(string: "https://api.tcgdex.net/v2/\(language)/cards")
        components?.queryItems = [URLQueryItem(name: "name", value: "eq:\(name)")]
        return try await get(components?.url, session: session)
    }

    private static func pokemonCard(_ id: String, language: String, session: URLSession) async throws -> [String: Any]? {
        try await get(URL(string: "https://api.tcgdex.net/v2/\(language)/cards/\(encode(id))"), session: session).flatMap { object($0) }
    }

    private static func yugioh(_ card: CardFacts, session: URLSession) async throws -> Data? {
        var components = URLComponents(string: "https://db.ygoprodeck.com/api/v7/cardinfo.php")
        components?.queryItems = [URLQueryItem(name: "name", value: card.lookupName)]
        return try await get(components?.url, session: session)
    }

    // MARK: Auswerten (ohne Netz, damit es sich testen lässt)

    private static func object(_ data: Data) -> [String: Any]? {
        (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
    }

    /// "125/197" → "125", "007" → "7", "LOB-EN005" bleibt.
    static func collectorNumber(_ printed: String) -> String {
        let first = printed.split(separator: "/").first.map(String.init) ?? ""
        let trimmed = first.trimmingCharacters(in: CharacterSet.whitespaces.union(CharacterSet(charactersIn: "#")))
        guard !trimmed.isEmpty, trimmed.allSatisfy(\.isNumber) else { return trimmed }
        let stripped = trimmed.drop(while: { $0 == "0" })
        return stripped.isEmpty ? "0" : String(stripped)
    }

    /// Set-Größe hinter dem Strich: "125/197" → 197.
    static func printedTotal(_ printed: String) -> Int? {
        let parts = printed.split(separator: "/")
        guard parts.count == 2 else { return nil }
        return Int(parts[1].trimmingCharacters(in: .whitespaces))
    }

    /// Namen vergleichen ohne Groß/klein, Akzente und Satzzeichen.
    static func plainName(_ name: String) -> String {
        name.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "en_US_POSIX"))
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .joined()
    }

    /// Doppelseitige Karten heißen „Vorn // Hinten“; die Vorderseite reicht.
    static func namesMatch(_ found: String, _ wanted: String) -> Bool {
        let target = plainName(wanted)
        guard !target.isEmpty else { return false }
        return ([found] + found.components(separatedBy: "//")).contains { plainName($0) == target }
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

    /// Suche nach genau diesem Namen, wenn bekannt mit Set und Nummer.
    static func magicQuery(name: String, set: String, number: String) -> String {
        var query = "!\"\(name.replacingOccurrences(of: "\"", with: ""))\""
        if !set.isEmpty { query += " set:\(set)" }
        if !number.isEmpty { query += " cn:\(number)" }
        return query
    }

    /// Preis der gefragten Ausführung. Nur wenn es die Karte in einer einzigen Ausführung gibt, gilt deren Preis immer.
    static func magicPrice(_ json: [String: Any], name: String, finish: CardFinish) -> Found? {
        guard let found = json["name"] as? String, namesMatch(found, name),
              let prices = json["prices"] as? [String: Any] else { return nil }
        let fields = ["nonfoil": "eur", "foil": "eur_foil", "etched": "eur_etched"]
        let finishes = (json["finishes"] as? [String]) ?? []
        let wanted: String
        if finishes.count == 1 {
            wanted = finishes[0]
        } else {
            switch finish {
            case .normal: wanted = "nonfoil"
            case .foil, .reverse: wanted = "foil"
            case .etched: wanted = "etched"
            }
        }
        guard let field = fields[wanted], let value = number(prices[field]) else { return nil }
        return Found(value: value, link: safeLink(json["scryfall_uri"] as? String) ?? magicProofLink(json), asOf: nil)
    }

    static func parseMagic(_ data: Data, name: String, finish: CardFinish) -> Found? {
        object(data).flatMap { magicPrice($0, name: name, finish: finish) }
    }

    /// Kennungen der Karten mit passender Nummer; ohne Nummer nur, wenn es den Namen genau einmal gibt.
    static func tcgdexCandidates(_ data: Data, number printed: String) -> [String] {
        let all = tcgdexMatches(data, number: printed)
        return collectorNumber(printed).isEmpty && all.count != 1 ? [] : all
    }

    /// Kennungen aller Karten mit passender Nummer, ohne Nummer alle dieses Namens.
    static func tcgdexMatches(_ data: Data, number printed: String) -> [String] {
        guard let list = (try? JSONSerialization.jsonObject(with: data)) as? [[String: Any]] else { return [] }
        let candidates = list.compactMap { entry -> (id: String, local: String)? in
            guard let id = entry["id"] as? String else { return nil }
            let local = (entry["localId"] as? String) ?? (entry["localId"] as? Int).map { String($0) } ?? ""
            return (id, collectorNumber(local))
        }
        let wanted = collectorNumber(printed)
        guard !wanted.isEmpty else { return candidates.map(\.id) }
        return candidates.filter { $0.local.caseInsensitiveCompare(wanted) == .orderedSame }.map(\.id)
    }

    /// Passt die gedruckte Set-Größe zum Set der Datenbank? Fehlt eine der beiden Angaben, spricht nichts dagegen.
    static func tcgdexSetFits(_ json: [String: Any], total: Int?) -> Bool {
        guard let total, let set = json["set"] as? [String: Any], let count = set["cardCount"] as? [String: Any],
              let official = count["official"] as? Int else { return true }
        return official == total
    }

    /// Die Datenbank nennt einen Preis für die Karte und einen zweiten („-holo“). Nur wenn klar ist, welcher zur Ausführung
    /// gehört, gibt es einen Preis. Erstauflagen trennt sie gar nicht: dann keiner.
    static func tcgdexPrice(_ json: [String: Any], finish: CardFinish, isFirstEdition: Bool, link: URL?) -> Found? {
        guard !isFirstEdition, let pricing = json["pricing"] as? [String: Any],
              let market = pricing["cardmarket"] as? [String: Any] else { return nil }
        if let unit = market["unit"] as? String, unit != "EUR" { return nil }
        let variants = json["variants"] as? [String: Any] ?? [:]
        func has(_ key: String) -> Bool { variants[key] as? Bool ?? false }
        if has("firstEdition") { return nil }
        let main = number(market["trend"]), second = number(market["trend-holo"])
        let value: Double?
        var suffix = ""
        switch finish {
        case .normal:
            value = main
        case .foil, .etched:
            // Gibt es die Karte nur glänzend, ist der Hauptpreis der richtige. Gibt es beides, bleibt es offen.
            value = has("holo") && !has("normal") ? main : nil
        case .reverse:
            value = has("reverse") && !(has("holo") && has("normal")) ? second : nil
            suffix = "-holo"
        }
        guard let value else { return nil }
        // Die Spanne kommt ganz aus der Datenbank: Durchschnitt von gestern, der letzten 7 und der letzten 30 Tage.
        let averages = ["avg1", "avg7", "avg30"].compactMap { number(market[$0 + suffix]) }
        let all = averages.count >= 2 ? averages + [value] : []
        return Found(value: value, link: link, asOf: isoDate(market["updated"] as? String), low: all.min(), high: all.max())
    }

    static func parseTCGdex(_ data: Data, finish: CardFinish, isFirstEdition: Bool = false) -> Found? {
        object(data).flatMap { tcgdexPrice($0, finish: finish, isFirstEdition: isFirstEdition, link: nil) }
    }

    static func isoDate(_ text: String?) -> Date? {
        guard let text else { return nil }
        let withFraction = ISO8601DateFormatter()
        withFraction.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return withFraction.date(from: text) ?? ISO8601DateFormatter().date(from: text)
    }

    /// Die Datenbank nennt nur einen Preis je Kartenname. Er gilt nur, wenn es die Karte in genau einer Ausgabe gibt und
    /// diese zur gedruckten Nummer passt; sonst gehört er womöglich zu einer anderen.
    static func yugiohPrice(_ data: Data, number printed: String) -> Found? {
        guard let json = object(data), let cards = json["data"] as? [[String: Any]], cards.count == 1,
              let prints = cards[0]["card_sets"] as? [[String: Any]], prints.count == 1,
              let prices = (cards[0]["card_prices"] as? [[String: Any]])?.first,
              let value = number(prices["cardmarket_price"]) else { return nil }
        let code = yugiohCode(prints[0]["set_code"] as? String ?? ""), wanted = yugiohCode(printed)
        if !wanted.isEmpty, code != wanted { return nil }
        return Found(value: value, link: safeLink(cards[0]["ygoprodeck_url"] as? String) ?? yugiohProofLink(cards[0]["name"] as? String), asOf: nil)
    }

    /// Mehrere Ausgaben, aber nur ein Preis: Dann sagt die App genau das statt „nicht gefunden“.
    static func yugiohIsShared(_ data: Data) -> Bool {
        guard let json = object(data), let cards = json["data"] as? [[String: Any]], cards.count == 1,
              let prints = cards[0]["card_sets"] as? [[String: Any]],
              let prices = (cards[0]["card_prices"] as? [[String: Any]])?.first,
              let value = number(prices["cardmarket_price"]) else { return false }
        return prints.count > 1 && value > 0
    }

    /// „LOB-DE005“ und „LOB-EN005“ sind dieselbe Nummer in zwei Sprachen: „LOB-005“.
    static func yugiohCode(_ code: String) -> String {
        let parts = code.uppercased().trimmingCharacters(in: .whitespaces).split(separator: "-")
        guard parts.count == 2 else { return code.uppercased().trimmingCharacters(in: .whitespaces) }
        return "\(parts[0])-\(parts[1].drop(while: { !$0.isNumber }))"
    }

    // MARK: Beleg-Links

    /// Datensatz der Karte bei TCGdex (dort steht der Preis mit Datum).
    static func tcgdexLink(id: String) -> URL? {
        guard !id.isEmpty else { return nil }
        return URL(string: "https://api.tcgdex.net/v2/en/cards/\(encode(id))")
    }

    /// Nennt die Datenbank keine Seite zur Karte, ist der Datensatz selbst der Beleg.
    static func magicProofLink(_ json: [String: Any]) -> URL? {
        guard let set = json["set"] as? String, let number = json["collector_number"] as? String,
              !set.isEmpty, !number.isEmpty else { return nil }
        return URL(string: "https://api.scryfall.com/cards/\(encode(set))/\(encode(number))")
    }

    static func yugiohProofLink(_ name: String?) -> URL? {
        guard let name, !name.isEmpty else { return nil }
        return URL(string: "https://db.ygoprodeck.com/api/v7/cardinfo.php?name=\(encode(name))")
    }

    /// Nur https-Adressen werden als Beleg gezeigt.
    static func safeLink(_ value: String?) -> URL? {
        guard let value, let url = URL(string: value), url.scheme == "https", url.host != nil else { return nil }
        return url
    }
}

// MARK: - Preis nachsehen ohne Foto

/// Eine Karte aus der Datenbank, mit den Angaben von dort. Ohne `quote` kennt die Datenbank sie, nennt aber keinen passenden Preis.
struct LookupHit: Identifiable, Equatable {
    var id: String
    var facts: CardFacts
    var quote: LiveQuote?
}

enum LookupAnswer: Equatable {
    case found(LookupHit)
    /// Mehrere Karten passen: Der Nutzer wählt, die App nimmt nie von selbst die erste.
    case several([LookupHit])
    /// Zu viele zum Auswählen: Es fehlt die Nummer.
    case tooMany
    case nothing
    case shared
    case offline
}

extension LivePrices {
    /// So viele Karten stehen höchstens zur Auswahl, solange die Set-Größe fehlt. Für jede fragt die App einmal nach Set und Preis.
    static let mostChoices = 8

    /// Sprachen, in denen ein Pokémon-Name gesucht wird: die der App und Englisch. Zur Datenbank gehen nur Name und Sprache des Namens.
    static func nameLanguages(_ app: String = AppLang.current()) -> [String] { app == "en" ? ["en"] : [app, "en"] }

    /// Reicht die aufgedruckte Nummer allein? Magic braucht das Set-Kürzel dazu, Pokémon die ganze Nummer („4/102“),
    /// Yu-Gi-Oh! den ganzen Code („LOB-EN005“).
    static func canSearchByNumber(_ card: CardFacts) -> Bool {
        let number = collectorNumber(card.number)
        guard !number.isEmpty else { return false }
        switch card.gameKind {
        case .magic: return !card.setCode.trimmingCharacters(in: .whitespaces).isEmpty
        case .pokemon: return (printedTotal(card.number) ?? 0) > 0
        case .yugioh: return number.contains("-") && number.contains(where: \.isNumber)
        default: return false
        }
    }

    /// Von Hand eingegebene Angaben nachschlagen. Magic und Yu-Gi-Oh! wie bei `fetch`: Nur ein eindeutiger Treffer mit Preis zählt.
    static func lookup(_ card: CardFacts, languages: [String] = nameLanguages(), isGerman: Bool = false,
                       session: URLSession = .shared) async -> LookupAnswer {
        let hasName = !card.lookupName.isEmpty
        guard hasName ? isSupported(card, currency: "EUR") : canSearchByNumber(card) else { return .nothing }
        do {
            if !hasName { return try await numberLookup(card, isGerman: isGerman, session: session) }
            switch card.gameKind {
            case .magic:
                guard let json = try await magicCard(card, session: session),
                      let price = quote(magicPrice(json, name: card.lookupName, finish: card.finish), source: "Scryfall") else { return .nothing }
                return .found(magicHit(json, asked: card, quote: price))
            case .pokemon:
                return try await pokemonLookup(card, languages: languages, isGerman: isGerman, session: session)
            case .yugioh:
                return try await yugiohLookup(card, session: session)
            default:
                return .nothing
            }
        } catch {
            return .offline
        }
    }

    private static func yugiohLookup(_ card: CardFacts, session: URLSession) async throws -> LookupAnswer {
        guard let data = try await yugioh(card, session: session) else { return .nothing }
        if yugiohIsShared(data) { return .shared }
        guard let price = quote(yugiohPrice(data, number: card.number), source: "YGOPRODeck") else { return .nothing }
        return .found(yugiohHit(data, asked: card, quote: price))
    }

    // MARK: Nur mit der Nummer

    private static func numberLookup(_ card: CardFacts, isGerman: Bool, session: URLSession) async throws -> LookupAnswer {
        switch card.gameKind {
        case .magic:
            guard let json = try await magicCard(card, session: session), !text(json["name"]).isEmpty else { return .nothing }
            var facts = card
            facts.name = text(json["name"])
            facts.nameEn = facts.name
            guard let price = quote(magicPrice(json, name: facts.name, finish: card.finish), source: "Scryfall") else { return .nothing }
            return .found(magicHit(json, asked: facts, quote: price))
        case .pokemon:
            return try await pokemonNumberLookup(card, isGerman: isGerman, session: session)
        case .yugioh:
            // Erst der Name zum Code (die Datenbank kennt den englischen), dann wie bei der Suche mit Namen.
            var components = URLComponents(string: "https://db.ygoprodeck.com/api/v7/cardsetsinfo.php")
            components?.queryItems = [URLQueryItem(name: "setcode", value: yugiohEnglishCode(card.number))]
            guard let data = try await get(components?.url, session: session), let json = object(data),
                  !text(json["name"]).isEmpty else { return .nothing }
            var facts = card
            facts.name = text(json["name"])
            facts.nameEn = facts.name
            return try await yugiohLookup(facts, session: session)
        default:
            return .nothing
        }
    }

    /// „4/102“: erst die Sets mit 102 Karten, darin die Nummer 4. Gesucht wird im englischen Verzeichnis, denn die Nummer sagt
    /// nichts über die Sprache der Karte; sie bleibt offen.
    private static func pokemonNumberLookup(_ card: CardFacts, isGerman: Bool, session: URLSession) async throws -> LookupAnswer {
        let language = "en"
        guard let total = printedTotal(card.number),
              let list = try await get(URL(string: "https://api.tcgdex.net/v2/\(language)/sets"), session: session) else { return .nothing }
        let sets = tcgdexSets(list, official: total)
        guard !sets.isEmpty else { return .nothing }
        guard sets.count <= mostChoices else { return .tooMany }
        var hits: [LookupHit] = []
        var isComplete = true
        for set in sets {
            let url = URL(string: "https://api.tcgdex.net/v2/\(language)/sets/\(encode(set))")
            guard let data = try await get(url, session: session) else {
                isComplete = false
                continue
            }
            for id in tcgdexCardIDs(inSet: data, number: card.number) {
                guard let json = try await pokemonCard(id, language: language, session: session) else {
                    isComplete = false
                    continue
                }
                var hit = tcgdexHit(json, id: id, asked: card, nameLanguage: language)
                if isGerman { hit = try await germanHit(hit, id: id, asked: card, session: session) }
                hits.append(hit)
            }
        }
        guard !hits.isEmpty else { return .nothing }
        return hits.count == 1 && isComplete ? .found(hits[0]) : .several(hits)
    }

    /// Die deutsche Ausgabe derselben Kennung: deutscher Name und Set. Führt das deutsche Verzeichnis sie nicht, bleiben Name und
    /// Set englisch; die Karte heißt trotzdem deutsch, denn das hat der Nutzer angegeben. Nennt nur der englische Eintrag einen
    /// Preis, gilt dieser, und die App sagt dazu, dass er nicht eigens für die deutsche Ausgabe ist.
    private static func germanHit(_ english: LookupHit, id: String, asked: CardFacts, session: URLSession) async throws -> LookupHit {
        guard let json = try await pokemonCard(id, language: "de", session: session) else {
            var hit = english
            hit.facts.language = AppLang.names["de"] ?? ""
            return hit
        }
        var hit = tcgdexHit(json, id: id, asked: asked, nameLanguage: "de")
        hit.facts.nameEn = english.facts.name
        hit.quote = hit.quote ?? english.quote
        return hit
    }

    /// Kennungen der Sets mit genau dieser gedruckten Größe.
    static func tcgdexSets(_ data: Data, official total: Int) -> [String] {
        guard let list = (try? JSONSerialization.jsonObject(with: data)) as? [[String: Any]] else { return [] }
        return list.compactMap { entry -> String? in
            guard let count = entry["cardCount"] as? [String: Any], count["official"] as? Int == total else { return nil }
            return entry["id"] as? String
        }
    }

    /// Karten eines Sets mit dieser Nummer.
    static func tcgdexCardIDs(inSet data: Data, number printed: String) -> [String] {
        guard !collectorNumber(printed).isEmpty, let cards = object(data)?["cards"] as? [[String: Any]],
              let list = try? JSONSerialization.data(withJSONObject: cards) else { return [] }
        return tcgdexMatches(list, number: printed)
    }

    /// „LOB-DE005“ → „LOB-EN005“; die Datenbank führt nur die englischen Codes.
    static func yugiohEnglishCode(_ printed: String) -> String {
        let code = printed.uppercased().trimmingCharacters(in: .whitespaces)
        let parts = code.split(separator: "-")
        guard parts.count == 2 else { return code }
        let region = parts[1].prefix(while: { !$0.isNumber })
        guard !region.isEmpty else { return code }
        return "\(parts[0])-EN\(parts[1].dropFirst(region.count))"
    }

    private static func pokemonLookup(_ card: CardFacts, languages: [String], isGerman: Bool,
                                      session: URLSession) async throws -> LookupAnswer {
        // Kennungen sind in allen Sprachen gleich. Heißt die Karte in beiden gleich, zählt sie nur einmal.
        var ids: [(id: String, language: String)] = []
        var english: Set<String> = []
        var german: Set<String> = []
        // Bei einer deutschen Karte wird immer auch im deutschen Verzeichnis gesucht, gleich in welcher Sprache die App läuft.
        let searched = isGerman && !languages.contains("de") ? languages + ["de"] : languages
        for language in searched {
            guard let list = try await pokemonList(card.lookupName, language: language, session: session) else { continue }
            for id in tcgdexMatches(list, number: card.number) {
                if language == "en" { english.insert(id) }
                if language == "de" { german.insert(id) }
                if !ids.contains(where: { $0.id == id }) { ids.append((id, language)) }
            }
        }
        guard !ids.isEmpty else { return .nothing }
        let total = printedTotal(card.number)
        // Mit der ganzen Nummer („25/102“) grenzt erst die Set-Größe ein; sie steht nur bei der einzelnen Karte.
        guard total != nil || ids.count <= mostChoices else { return .tooMany }
        var hits: [LookupHit] = []
        var isComplete = true
        for entry in ids {
            let language = isGerman && german.contains(entry.id) ? "de" : entry.language
            guard let json = try await pokemonCard(entry.id, language: language, session: session) else {
                isComplete = false
                continue
            }
            guard tcgdexSetFits(json, total: total) else { continue }
            var hit = tcgdexHit(json, id: entry.id, asked: card, nameLanguage: english.contains(entry.id) ? "en" : language)
            if isGerman { hit.facts.language = AppLang.names["de"] ?? "" }
            hits.append(hit)
        }
        guard !hits.isEmpty else { return .nothing }
        // Fehlt zu einer Karte die Auskunft, könnte sie die richtige sein: Dann entscheidet der Nutzer auch bei nur einem Treffer.
        return hits.count == 1 && isComplete ? .found(hits[0]) : .several(hits)
    }

    // MARK: Angaben aus der Datenbank

    private static func text(_ value: Any?) -> String { (value as? String)?.trimmingCharacters(in: .whitespaces) ?? "" }

    /// `nameLanguage`: Sprache, in der die Datenbank den Namen kennt. Nur wenn es nicht Englisch ist, steht fest, in welcher Sprache
    /// der Name auf der Karte steht; sonst bleibt die Sprache der Karte offen.
    static func tcgdexHit(_ json: [String: Any], id: String, asked: CardFacts, nameLanguage: String) -> LookupHit {
        let set = json["set"] as? [String: Any] ?? [:]
        let official = (set["cardCount"] as? [String: Any])?["official"] as? Int
        let local = text(json["localId"]).isEmpty ? (json["localId"] as? Int).map { String($0) } ?? "" : text(json["localId"])
        var facts = asked
        if !text(json["name"]).isEmpty { facts.name = text(json["name"]) }
        facts.nameEn = nameLanguage == "en" ? facts.name : ""
        facts.language = nameLanguage == "en" ? "" : AppLang.names[nameLanguage] ?? ""
        facts.setName = text(set["name"])
        if !local.isEmpty {
            // Wie gedruckt („4/102“); Nummern mit Buchstaben tragen eine andere Zählung.
            if let official, official > 0, local.allSatisfy(\.isNumber) { facts.number = "\(local)/\(official)" } else { facts.number = local }
        }
        let price = tcgdexPrice(json, finish: asked.finish, isFirstEdition: asked.isFirstEdition, link: tcgdexLink(id: id))
        return LookupHit(id: id, facts: facts, quote: quote(price, source: "TCGdex"))
    }

    static func magicHit(_ json: [String: Any], asked: CardFacts, quote: LiveQuote) -> LookupHit {
        var facts = asked
        if !text(json["name"]).isEmpty { facts.name = text(json["name"]) }
        facts.nameEn = facts.name
        facts.language = ""
        facts.setName = text(json["set_name"])
        if !text(json["set"]).isEmpty { facts.setCode = text(json["set"]).uppercased() }
        if !text(json["collector_number"]).isEmpty { facts.number = text(json["collector_number"]) }
        return LookupHit(id: "\(facts.setCode)-\(facts.number)", facts: facts, quote: quote)
    }

    static func yugiohHit(_ data: Data, asked: CardFacts, quote: LiveQuote) -> LookupHit {
        let card = (object(data)?["data"] as? [[String: Any]])?.first ?? [:]
        let print = (card["card_sets"] as? [[String: Any]])?.first ?? [:]
        let code = text(print["set_code"])
        var facts = asked
        if !text(card["name"]).isEmpty { facts.name = text(card["name"]) }
        facts.nameEn = facts.name
        facts.language = ""
        facts.setName = text(print["set_name"])
        facts.setCode = code.split(separator: "-").first.map(String.init) ?? ""
        // Die eigene Nummer bleibt („LOB-DE005“), die der Datenbank ist die englische.
        if facts.number.isEmpty { facts.number = code }
        return LookupHit(id: code, facts: facts, quote: quote)
    }
}
