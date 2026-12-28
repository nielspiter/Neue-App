import Foundation

/// „Bei anderen Shops suchen“: öffnet die Produktsuche im Browser des Nutzers. Die App ruft dabei selbst nichts ab, und der Link trägt nur den
/// Produktnamen, keine Partner- oder Nutzerkennung. Was der Nutzer danach aus dem Browser an LimitBell teilt, kommt als weiterer Shop zu
/// genau dieser Wache.
enum Nachbarsuche {
    /// So lange gehören geteilte Seiten zur Suche. Danach legt ein geteilter Link wieder eine eigene Wache an.
    static let gilt: TimeInterval = 3600

    /// Ohne echten Produktnamen (die Wache heißt nur wie ihr Shop) gibt es nichts zu suchen.
    static func url(_ watch: Watch) -> URL? {
        let name = watch.title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty, name.caseInsensitiveCompare(watch.displayShop) != .orderedSame else { return nil }
        guard var teile = URLComponents(string: "https://www.google.com/search") else { return nil }
        teile.queryItems = [URLQueryItem(name: "q", value: name)]
        // Ein „+“ im Namen käme sonst als Leerzeichen an.
        let frage = teile.percentEncodedQuery?.replacingOccurrences(of: "+", with: "%2B")
        teile.percentEncodedQuery = frage
        return teile.url
    }

    /// Merkt sich, für welche Wache gerade gesucht wird.
    static func merke(_ watch: UUID, now: Date = Date(), defaults: UserDefaults = .standard) {
        defaults.set(["id": watch.uuidString, "at": String(now.timeIntervalSince1970)], forKey: Prefs.searchKey)
    }

    /// Wache der laufenden Suche; `nil`, wenn keine läuft oder sie zu lange her ist.
    static func ziel(now: Date = Date(), defaults: UserDefaults = .standard) -> UUID? {
        guard let stand = defaults.dictionary(forKey: Prefs.searchKey) as? [String: String], let id = stand["id"].flatMap(UUID.init(uuidString:)),
              let seit = stand["at"].flatMap(Double.init) else { return nil }
        let alter = now.timeIntervalSince1970 - seit
        return alter >= 0 && alter < gilt ? id : nil
    }

    static func vergiss(defaults: UserDefaults = .standard) { defaults.removeObject(forKey: Prefs.searchKey) }
}

/// Eine Fundseite wurde einer Wache zugeordnet. War das falsch, stellt `vorher` die Wache wieder her, und der Link bekommt eine eigene.
struct Fund {
    let watch: Watch
    let name: String
    let vorher: Watch.Stand
    let links: [String]
}

extension Watch {
    /// Alles an einer Wache, was ein weiterer Shop verändern kann.
    struct Stand: Equatable {
        let links: [ShopLink]
        let marks: [PriceMark]
        let urlString: String
        let shop: String
        let title: String
        let currency: String
        let targetPrice: Double?
        let shipping: Double?
        let shippingFromShop: Bool
        let notifiedPrice: Double?
        let lastCheck: Date?
    }

    var jetzigerStand: Stand {
        Stand(links: links, marks: marks, urlString: urlString, shop: shop, title: title, currency: currency, targetPrice: targetPrice,
              shipping: shipping, shippingFromShop: shippingFromShop, notifiedPrice: notifiedPrice, lastCheck: lastCheck)
    }

    func zurueck(auf s: Stand) {
        links = s.links
        marks = s.marks
        urlString = s.urlString
        shop = s.shop
        title = s.title
        currency = s.currency
        targetPrice = s.targetPrice
        shipping = s.shipping
        shippingFromShop = s.shippingFromShop
        notifiedPrice = s.notifiedPrice
        lastCheck = s.lastCheck
    }
}
