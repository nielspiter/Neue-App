import Foundation

/// Liest den Preis aus einer Produktseite (SOLL.md 4): nur aus den Strukturdaten, die Shops für Suchmaschinen
/// mitliefern (schema.org „Offer“ in JSON-LD, Open-Graph-/Produkt-Meta, `itemprop="price"`). Kein Server dazwischen.
enum PriceParser {
    struct Found: Equatable {
        var price: Double
        var currency: String?
        var title: String?
        /// Versandkosten aus schema.org `shippingDetails.shippingRate`, falls der Shop sie mitliefert.
        var shipping: Double? = nil
    }

    static func extract(html: String) -> Found? {
        let title = jsonLDName(html) ?? meta(html, "og:title")
        if let f = jsonLD(html) { return Found(price: f.price, currency: f.currency, title: f.title ?? title, shipping: f.shipping) }
        for key in ["product:price:amount", "og:price:amount"] {
            if let raw = meta(html, key), let p = number(raw) {
                let cur = meta(html, "product:price:currency") ?? meta(html, "og:price:currency")
                return Found(price: p, currency: cur, title: title)
            }
        }
        if let raw = firstMatch(html, #"itemprop=["']price["'][^>]*content=["']([^"']+)["']"#)
            ?? firstMatch(html, #"content=["']([^"']+)["'][^>]*itemprop=["']price["']"#),
           let p = number(raw) {
            let cur = firstMatch(html, #"itemprop=["']priceCurrency["'][^>]*content=["']([A-Za-z]{3})["']"#)
            return Found(price: p, currency: cur, title: title)
        }
        return nil
    }

    // MARK: JSON-LD

    private static func jsonLDBlocks(_ html: String) -> [Any] {
        let pattern = #"<script[^>]*type=["']application/ld\+json["'][^>]*>(.*?)</script>"#
        guard let re = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive, .dotMatchesLineSeparators]) else { return [] }
        let ns = html as NSString
        return re.matches(in: html, range: NSRange(location: 0, length: ns.length)).compactMap { m in
            let body = ns.substring(with: m.range(at: 1)).trimmingCharacters(in: .whitespacesAndNewlines)
            guard let data = body.data(using: .utf8) else { return nil }
            return try? JSONSerialization.jsonObject(with: data)
        }
    }

    private static func products(in any: Any) -> [[String: Any]] {
        if let arr = any as? [Any] { return arr.flatMap(products) }
        guard let dict = any as? [String: Any] else { return [] }
        var out: [[String: Any]] = []
        let type = dict["@type"]
        let types = (type as? [String]) ?? [(type as? String) ?? ""]
        if types.contains(where: { $0 == "Product" || $0 == "ProductGroup" }) { out.append(dict) }
        if let graph = dict["@graph"] { out += products(in: graph) }
        if let main = dict["mainEntity"] { out += products(in: main) }
        return out
    }

    private static func offerPrice(_ offers: Any?) -> (Double, String?)? {
        if let arr = offers as? [Any] {
            let all = arr.compactMap { offerPrice($0) }
            return all.min { $0.0 < $1.0 }
        }
        guard let o = offers as? [String: Any] else { return nil }
        let cur = o["priceCurrency"] as? String
        for key in ["price", "lowPrice"] {
            if let p = o[key] as? Double { return (p, cur) }
            if let p = o[key] as? Int { return (Double(p), cur) }
            if let s = o[key] as? String, let p = number(s) { return (p, cur) }
        }
        if let spec = o["priceSpecification"] { return offerPrice(spec) }
        if let nested = o["offers"] { return offerPrice(nested) }
        return nil
    }

    /// Günstigster Versand aus `offers[].shippingDetails[].shippingRate.value` (0 = versandkostenfrei).
    private static func offerShipping(_ offers: Any?) -> Double? {
        if let arr = offers as? [Any] { return arr.compactMap { offerShipping($0) }.min() }
        guard let o = offers as? [String: Any] else { return nil }
        if let nested = o["offers"] { return offerShipping(nested) }
        let details = o["shippingDetails"]
        let list: [Any] = (details as? [Any]) ?? (details.map { [$0] } ?? [])
        let rates: [Double] = list.compactMap { d in
            guard let rate = (d as? [String: Any])?["shippingRate"] as? [String: Any] else { return nil }
            if let v = rate["value"] as? Double { return v }
            if let v = rate["value"] as? Int { return Double(v) }
            if let s = rate["value"] as? String {
                let t = s.trimmingCharacters(in: .whitespaces)
                return t == "0" || t == "0.00" || t == "0,00" ? 0 : number(t)
            }
            return nil
        }
        return rates.min()
    }

    private static func jsonLD(_ html: String) -> Found? {
        for block in jsonLDBlocks(html) {
            for p in products(in: block) {
                let variantOffers = ((p["hasVariant"] as? [Any])?.first as? [String: Any])?["offers"]
                if let hit = offerPrice(p["offers"]) ?? offerPrice(variantOffers), hit.0 > 0 {
                    return Found(price: hit.0, currency: hit.1, title: p["name"] as? String,
                                 shipping: offerShipping(p["offers"]) ?? offerShipping(variantOffers))
                }
            }
        }
        return nil
    }

    private static func jsonLDName(_ html: String) -> String? {
        jsonLDBlocks(html).lazy.flatMap(products).compactMap { $0["name"] as? String }.first
    }

    // MARK: Meta und Zahlen

    private static func meta(_ html: String, _ key: String) -> String? {
        let k = NSRegularExpression.escapedPattern(for: key)
        let raw = firstMatch(html, #"<meta[^>]*(?:property|name)=["']\#(k)["'][^>]*content=["']([^"']*)["']"#)
            ?? firstMatch(html, #"<meta[^>]*content=["']([^"']*)["'][^>]*(?:property|name)=["']\#(k)["']"#)
        return raw.map(decodeEntities)
    }

    private static func firstMatch(_ text: String, _ pattern: String) -> String? {
        guard let re = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else { return nil }
        let ns = text as NSString
        guard let m = re.firstMatch(in: text, range: NSRange(location: 0, length: ns.length)), m.numberOfRanges > 1 else { return nil }
        return ns.substring(with: m.range(at: 1))
    }

    static func decodeEntities(_ s: String) -> String {
        s.replacingOccurrences(of: "&amp;", with: "&").replacingOccurrences(of: "&quot;", with: "\"")
            .replacingOccurrences(of: "&#39;", with: "'").replacingOccurrences(of: "&#x27;", with: "'")
    }

    /// „1.299,00 €“, „1,299.00“, „1299“, „19.9“ → Zahl.
    static func number(_ raw: String) -> Double? {
        let s = raw.filter { "0123456789.,".contains($0) }
        guard !s.isEmpty else { return nil }
        let lastDot = s.lastIndex(of: "."), lastComma = s.lastIndex(of: ",")
        let normalized: String
        switch (lastDot, lastComma) {
        case let (d?, c?):
            normalized = d > c ? s.replacingOccurrences(of: ",", with: "")
                               : s.replacingOccurrences(of: ".", with: "").replacingOccurrences(of: ",", with: ".")
        case (nil, _?):
            // Nur Komma: genau drei Ziffern nach dem letzten Komma = Tausender („1,299“), sonst Dezimalkomma („19,99“).
            normalized = s.split(separator: ",").last?.count == 3 ? s.replacingOccurrences(of: ",", with: "")
                                                                  : s.replacingOccurrences(of: ",", with: ".")
        case (_?, nil):
            // Nur Punkt: genau drei Ziffern nach dem letzten Punkt = Tausender („1.299“), sonst Dezimalpunkt („19.99“).
            normalized = s.split(separator: ".").last?.count == 3 ? s.replacingOccurrences(of: ".", with: "") : s
        default:
            normalized = s
        }
        guard let v = Double(normalized), v > 0, v < 10_000_000 else { return nil }
        return v
    }
}

/// Ruft eine Produktseite ab, so wie Safari sie laden würde, und gibt den Preis zurück.
struct PriceFetcher: Sendable {
    enum Failure: Error, Equatable { case badURL, network, noPrice, blocked }

    var session: URLSession = .shared

    func fetch(_ url: URL) async throws -> PriceParser.Found {
        var request = URLRequest(url: url, timeoutInterval: 20)
        request.setValue("text/html,application/xhtml+xml", forHTTPHeaderField: "Accept")
        request.setValue(Locale.preferredLanguages.prefix(2).joined(separator: ","), forHTTPHeaderField: "Accept-Language")
        let data: Data, response: URLResponse
        do { (data, response) = try await session.data(for: request) } catch { throw Failure.network }
        if let http = response as? HTTPURLResponse, [401, 403, 429, 503].contains(http.statusCode) { throw Failure.blocked }
        let html = String(data: data.prefix(3_000_000), encoding: .utf8) ?? String(decoding: data.prefix(3_000_000), as: UTF8.self)
        guard let found = PriceParser.extract(html: html) else { throw Failure.noPrice }
        return found
    }
}
