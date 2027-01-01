import Foundation

/// Liest den Preis aus einer Produktseite (SOLL.md 4): nur aus den Strukturdaten, die Shops für Suchmaschinen
/// mitliefern (schema.org „Offer“ in JSON-LD, Open-Graph-/Produkt-Meta, `itemprop="price"`). Kein Server dazwischen.
enum PriceParser {
    struct Found: Equatable, Sendable {
        var price: Double
        var currency: String?
        var title: String?
        /// Versandkosten aus schema.org `shippingDetails.shippingRate`, falls der Shop sie mitliefert.
        var shipping: Double? = nil
        /// schema.org `availability`; `nil` = keine Angabe.
        var inStock: Bool? = nil
        /// Die Seite nennt nur einen „ab“-Preis über mehrere Ausführungen.
        var isFromPrice = false
        /// Artikelnummer der gelesenen Ausführung (leer, wenn es nur eine gibt).
        var variantKey = ""
        /// Mehrere Ausführungen mit verschiedenen Preisen und keine passt eindeutig zum Link: Der Nutzer muss wählen.
        var variants: [Variant] = []

        var needsChoice: Bool { !variants.isEmpty }
    }

    /// Eine Ausführung (Farbe, Größe …) auf einer Produktseite.
    struct Variant: Equatable, Identifiable, Sendable {
        var key: String
        var name: String
        var price: Double
        var currency: String?
        var shipping: Double?
        var inStock: Bool?
        var id: String { key }
        var anzeige: String { name.isEmpty ? key : name }
    }

    /// - Parameters:
    ///   - url: Adresse der Seite; damit wird die Ausführung getroffen, die der Link meint.
    ///   - variantKey: früher gewählte Ausführung. Steht sie nicht mehr auf der Seite, gilt kein anderer Preis: Der Nutzer wählt neu.
    static func extract(html: String, url: URL? = nil, variantKey: String = "") -> Found? {
        let title = jsonLDName(html) ?? meta(html, "og:title")
        if var f = jsonLD(html, url: url, variantKey: variantKey) {
            if f.title == nil { f.title = title }
            return f
        }
        let stock = stockValue(meta(html, "product:availability") ?? meta(html, "og:availability")
            ?? firstMatch(html, #"itemprop=["']availability["'][^>]*(?:href|content)=["']([^"']+)["']"#))
        for key in ["product:price:amount", "og:price:amount"] {
            if let raw = meta(html, key), let p = machineNumber(raw) {
                let cur = meta(html, "product:price:currency") ?? meta(html, "og:price:currency")
                let f = Found(price: p, currency: cur, title: title, inStock: stock)
                return variantKey.isEmpty ? f : asking(f, url: url)
            }
        }
        if let raw = firstMatch(html, #"itemprop=["']price["'][^>]*content=["']([^"']+)["']"#)
            ?? firstMatch(html, #"content=["']([^"']+)["'][^>]*itemprop=["']price["']"#),
           let p = machineNumber(raw) {
            let cur = firstMatch(html, #"itemprop=["']priceCurrency["'][^>]*content=["']([A-Za-z]{3})["']"#)
            let f = Found(price: p, currency: cur, title: title, inStock: stock)
            return variantKey.isEmpty ? f : asking(f, url: url)
        }
        return nil
    }

    /// Die Seite nennt einen Preis, aber nicht mehr, zu welcher Ausführung er gehört: als einzige Möglichkeit zur Wahl stellen.
    /// Der leere Schlüssel heißt: Ab dann gilt der eine Preis der Seite.
    private static func asking(_ found: Found, url: URL?) -> Found {
        let name: String = found.title ?? url?.host() ?? ""
        var f = found
        f.variants = [Variant(key: "", name: name, price: found.price, currency: found.currency, shipping: found.shipping, inStock: found.inStock)]
        return f
    }

    /// Schlüssel ohne Groß- und Kleinschreibung und Trennzeichen: „H-256“ und „h256“ sind dieselbe Ausführung.
    private static func plainKey(_ key: String) -> String { key.lowercased().filter { $0.isLetter || $0.isNumber } }

    // MARK: JSON-LD

    private static func jsonLDBlocks(_ html: String) -> [Any] {
        let pattern = #"<script[^>]*type=["']application/ld\+json["'][^>]*>(.*?)</script>"#
        guard let re = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive, .dotMatchesLineSeparators]) else { return [] }
        let ns = html as NSString
        return re.matches(in: html, range: NSRange(location: 0, length: ns.length)).compactMap { m in
            // Zeilenumbrüche mitten in Texten sind in JSON verboten, kommen in Shop-Seiten aber vor.
            let body = ns.substring(with: m.range(at: 1)).components(separatedBy: .controlCharacters).joined(separator: " ")
                .replacingOccurrences(of: "<!--", with: "").replacingOccurrences(of: "-->", with: "")
                .trimmingCharacters(in: .whitespacesAndNewlines)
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

    /// Ein Angebot der Seite, mit allem, was die Ausführung erkennbar macht.
    private struct Offer {
        var price: Double
        var currency: String?
        var shipping: Double?
        var inStock: Bool?
        var url: String
        var sku: String
        var name: String
        /// Woran zwei Ausführungen unterschieden werden. Gleicher Schlüssel = gleiche Ware (auch bei mehreren Händlern).
        var key: String
        var isFrom = false
    }

    private static func text(_ any: Any?) -> String {
        if let s = any as? String { return s.trimmingCharacters(in: .whitespacesAndNewlines) }
        if let n = any as? NSNumber { return n.stringValue }
        return ""
    }

    private static func amount(_ any: Any?) -> Double? {
        if let n = any as? NSNumber { return n.doubleValue > 0 ? n.doubleValue : nil }
        if let s = any as? String { return machineNumber(s) }
        return nil
    }

    /// „https://schema.org/InStock“, „in stock“, „OutOfStock“ … → lieferbar ja/nein; Unbekanntes = `nil`.
    static func stockValue(_ value: Any?) -> Bool? {
        guard let raw = (value as? String) ?? ((value as? [Any])?.first as? String) else { return nil }
        let word = (raw.split(separator: "/").last.map(String.init) ?? raw).lowercased().filter(\.isLetter)
        if ["outofstock", "soldout", "discontinued", "oos", "unavailable"].contains(word) { return false }
        if ["instock", "limitedavailability", "onlineonly", "instoreonly", "preorder", "presale", "backorder", "madetoorder", "available"]
            .contains(word) { return true }
        return nil
    }

    /// Alle Angebote eines `offers`-Blocks. Adresse, Artikelnummer und Name kommen vom umgebenden Produkt;
    /// `variant` ist gesetzt, wenn der Block schon zu genau einer Ausführung gehört.
    private static func offers(_ any: Any?, url: String, sku: String, name: String, variant: String = "") -> [Offer] {
        if let arr = any as? [Any] { return arr.flatMap { offers($0, url: url, sku: sku, name: name, variant: variant) } }
        guard let o = any as? [String: Any] else { return [] }
        let item = o["itemOffered"] as? [String: Any]
        func first(_ values: String...) -> String { values.first { !$0.isEmpty } ?? "" }
        let ownURL = first(text(o["url"]), text(item?["url"]), url)
        let itemSKU = first(text(o["sku"]), text(item?["sku"]))
        let ownSKU = first(itemSKU, sku)
        let itemName = first(text(o["name"]), text(item?["name"]))
        let ownName = first(itemName, name)
        let key: String
        if !variant.isEmpty { key = variant }
        else if !itemSKU.isEmpty { key = itemSKU }
        else if o["seller"] == nil, ownURL != url { key = ownURL }
        else if !itemName.isEmpty, itemName != name { key = itemName }
        else { key = first(sku, url, name) }
        if let nested = o["offers"] {
            let list = offers(nested, url: ownURL, sku: ownSKU, name: ownName, variant: variant)
            if !list.isEmpty { return list }
        }
        let spec = (o["priceSpecification"] as? [Any])?.first as? [String: Any] ?? o["priceSpecification"] as? [String: Any]
        let currency = [text(o["priceCurrency"]), text(spec?["priceCurrency"])].first { !$0.isEmpty }
        let stock = stockValue(o["availability"])
        if let p = amount(o["price"]) ?? amount(spec?["price"]) {
            return [Offer(price: p, currency: currency, shipping: offerShipping(o), inStock: stock, url: ownURL, sku: ownSKU, name: ownName, key: key)]
        }
        if let low = amount(o["lowPrice"]) {
            let high = amount(o["highPrice"]) ?? low
            return [Offer(price: low, currency: currency, shipping: offerShipping(o), inStock: stock, url: ownURL, sku: ownSKU, name: ownName, key: key,
                          isFrom: high > low + 0.004)]
        }
        return []
    }

    private static func offers(ofProduct p: [String: Any]) -> [Offer] {
        let url = text(p["url"]), sku = text(p["sku"]), name = text(p["name"])
        var out: [Offer] = []
        for case let v as [String: Any] in (p["hasVariant"] as? [Any]) ?? [] {
            let parts = [text(v["sku"]), text(v["url"]), text(v["name"])]
            out += offers(v["offers"], url: parts[1], sku: parts[0], name: parts[2].isEmpty ? name : parts[2],
                          variant: parts.first { !$0.isEmpty } ?? "")
        }
        return out.isEmpty ? offers(p["offers"], url: url, sku: sku, name: name) : out
    }

    /// Günstigster Versand aus `offers[].shippingDetails[].shippingRate.value` (0 = versandkostenfrei).
    private static func offerShipping(_ o: [String: Any]) -> Double? {
        let details = o["shippingDetails"]
        let list: [Any] = (details as? [Any]) ?? (details.map { [$0] } ?? [])
        let rates: [Double] = list.compactMap { d in
            guard let rate = (d as? [String: Any])?["shippingRate"] as? [String: Any] else { return nil }
            if let v = rate["value"] as? NSNumber { return v.doubleValue }
            if let s = rate["value"] as? String {
                let t = s.trimmingCharacters(in: .whitespaces)
                return t == "0" || t == "0.00" || t == "0,00" ? 0 : machineNumber(t)
            }
            return nil
        }
        return rates.min()
    }

    /// Passt die Adresse des Angebots zur Seite? 2 = gleiche Seite und gleiche Ausführung in der Adresse, 1 = gleiche Seite, 0 = nein.
    static func urlMatch(_ offer: String, page: URL) -> Int {
        guard !offer.isEmpty, let o = URL(string: offer, relativeTo: page)?.absoluteURL,
              let a = URLComponents(url: o, resolvingAgainstBaseURL: true), let b = URLComponents(url: page, resolvingAgainstBaseURL: true) else { return 0 }
        func path(_ c: URLComponents) -> String { c.path.hasSuffix("/") ? String(c.path.dropLast()) : c.path }
        guard path(a).lowercased() == path(b).lowercased() else { return 0 }
        let wanted = a.queryItems ?? []
        if wanted.isEmpty { return 1 }
        let have = b.queryItems ?? []
        return wanted.allSatisfy { w in have.contains { $0.name == w.name && $0.value == w.value } } ? 2 : 0
    }

    /// Steht die Artikelnummer als eigenes Stück in der Adresse (…/p/12345 oder ?sku=12345)?
    static func skuInURL(_ sku: String, page: URL) -> Bool {
        guard sku.count >= 4 else { return false }
        let parts = page.absoluteString.lowercased().components(separatedBy: CharacterSet.alphanumerics.inverted)
        return parts.contains(sku.lowercased())
    }

    private static func jsonLD(_ html: String, url: URL?, variantKey: String) -> Found? {
        let groups = jsonLDBlocks(html).flatMap(products).map(offers(ofProduct:)).filter { !$0.isEmpty }
        guard let main = groups.first else { return nil }
        let all = groups.flatMap { $0 }
        if !variantKey.isEmpty {
            let chosen = all.filter { $0.key == variantKey }
            if let best = cheapest(chosen) { return found(best, key: variantKey) }
            // Nur anders geschrieben und eindeutig: weiter dieselbe Ausführung, ab jetzt mit dem neuen Schlüssel.
            let plain = plainKey(variantKey)
            let similar = plain.isEmpty ? [] : all.filter { plainKey($0.key) == plain }
            if Set(similar.map(\.key)).count == 1, let best = cheapest(similar) { return found(best, key: best.key) }
        }
        var pool = main
        if let url {
            let scored = all.map { ($0, urlMatch($0.url, page: url)) }
            let exact = scored.filter { $0.1 == 2 }.map(\.0)
            let bySKU = all.filter { skuInURL($0.sku, page: url) }
            let samePage = scored.filter { $0.1 == 1 }.map(\.0)
            if !exact.isEmpty { pool = exact } else if !bySKU.isEmpty { pool = bySKU } else if !samePage.isEmpty { pool = samePage }
        }
        // Gleiche Ware bei mehreren Händlern: je Ausführung das günstigste lieferbare Angebot.
        var order: [String] = []
        for o in pool where !order.contains(o.key) { order.append(o.key) }
        let perVariant = order.compactMap { k in cheapest(pool.filter { $0.key == k }) }
        guard let best = cheapest(perVariant) else { return nil }
        let prices = Set(perVariant.map { Int(($0.price * 100).rounded()) })
        // Die gewählte Ausführung fehlt: fragen, auch wenn nur noch eine andere übrig ist. Ihr Preis wäre der einer fremden Ware.
        let chosenIsGone = !variantKey.isEmpty
        if chosenIsGone || (perVariant.count > 1 && prices.count > 1) {
            let variants = perVariant.map { o -> Variant in
                var name: String = o.name.isEmpty ? o.sku : decodeEntities(o.name)
                if name.isEmpty, o.key.isEmpty { name = url?.host() ?? "" }
                return Variant(key: o.key, name: name, price: o.price, currency: o.currency, shipping: o.shipping, inStock: o.inStock)
            }
            var f = found(best, key: "")
            f.variants = variants
            return f
        }
        return found(best, key: "")
    }

    private static func found(_ o: Offer, key: String) -> Found {
        Found(price: o.price, currency: o.currency, title: o.name.isEmpty ? nil : o.name, shipping: o.shipping, inStock: o.inStock,
              isFromPrice: o.isFrom, variantKey: key)
    }

    /// Günstigstes Angebot; nicht lieferbare nur, wenn es kein anderes gibt.
    private static func cheapest(_ list: [Offer]) -> Offer? {
        let available = list.filter { $0.inStock != false }
        return (available.isEmpty ? list : available).min { $0.price + ($0.shipping ?? 0) < $1.price + ($1.shipping ?? 0) }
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

    /// Preis aus maschinenlesbaren Shop-Daten: Steht nur ein Punkt darin, ist er immer das Dezimalzeichen („1299.000“ = 1.299).
    static func machineNumber(_ raw: String) -> Double? {
        let s = raw.filter { "0123456789.,".contains($0) }
        guard !s.contains(","), s.filter({ $0 == "." }).count == 1 else { return number(raw) }
        guard let v = Double(s), v > 0, v < 10_000_000 else { return nil }
        return v
    }

    /// Eingabe eines Menschen: „1.299,00 €“, „1,299.00“, „1299“, „19.9“, „0,587“ → Zahl.
    static func number(_ raw: String) -> Double? {
        let s = raw.filter { "0123456789.,".contains($0) }
        guard !s.isEmpty else { return nil }
        /// Nur ein Zeichen kommt vor. Ohne genau drei Ziffern dahinter trennt es die Nachkommastellen („19,99“). Mit dreien trennt es
        /// Tausender, in jeder Region: Kein Shop nennt drei Nachkommastellen. Außer davor kann kein Tausender stehen („0,587“, „1299,000“).
        func groups(_ mark: Character) -> Bool {
            let parts = s.split(separator: mark, omittingEmptySubsequences: false)
            guard let head = parts.first, parts.last?.count == 3 else { return false }
            if parts.count > 2 { return true }
            return !head.isEmpty && head.first != "0" && head.count <= 3
        }
        let lastDot = s.lastIndex(of: "."), lastComma = s.lastIndex(of: ",")
        let normalized: String
        switch (lastDot, lastComma) {
        case let (d?, c?):
            normalized = d > c ? s.replacingOccurrences(of: ",", with: "")
                               : s.replacingOccurrences(of: ".", with: "").replacingOccurrences(of: ",", with: ".")
        case (nil, _?):
            normalized = s.replacingOccurrences(of: ",", with: groups(",") ? "" : ".")
        case (_?, nil):
            normalized = groups(".") ? s.replacingOccurrences(of: ".", with: "") : s
        default:
            normalized = s
        }
        guard let v = Double(normalized), v > 0, v < 10_000_000 else { return nil }
        return v
    }
}

/// Ruft eine Produktseite ab, so wie Safari sie laden würde, und gibt den Preis zurück.
struct PriceFetcher: Sendable {
    enum Failure: Error, Equatable {
        case badURL, network, noPrice, blocked, variants, cancelled

        /// So steht der Grund in `ShopLink.error`.
        var code: String {
            switch self {
            case .noPrice: return "noPrice"
            case .blocked: return "blocked"
            case .variants: return "variants"
            case .badURL, .network, .cancelled: return "network"
            }
        }
    }

    typealias Loader = @Sendable (URLRequest) async throws -> (Data, URLResponse)

    let load: Loader

    /// Höchstens 8 Sekunden je Seite, damit im kurzen Hintergrund-Zeitfenster viele Wachen drankommen.
    private static let session: URLSession = {
        let c = URLSessionConfiguration.default
        c.timeoutIntervalForRequest = 8
        c.timeoutIntervalForResource = 8
        return URLSession(configuration: c)
    }()

    init(load: Loader? = nil) {
        self.load = load ?? { try await PriceFetcher.session.data(for: $0) }
    }

    func fetch(_ url: URL, variantKey: String = "") async throws -> PriceParser.Found {
        var request = URLRequest(url: url, timeoutInterval: 8)
        request.setValue("text/html,application/xhtml+xml", forHTTPHeaderField: "Accept")
        request.setValue(Locale.preferredLanguages.prefix(2).joined(separator: ","), forHTTPHeaderField: "Accept-Language")
        let data: Data, response: URLResponse
        do { (data, response) = try await load(request) } catch {
            // Vom System abgebrochen (Hintergrundzeit vorbei): kein Fehler des Shops.
            if Task.isCancelled || error is CancellationError || (error as? URLError)?.code == .cancelled { throw Failure.cancelled }
            throw Failure.network
        }
        if let http = response as? HTTPURLResponse, [401, 403, 429, 503].contains(http.statusCode) { throw Failure.blocked }
        let html = Self.text(Data(data.prefix(3_000_000)), charset: response.textEncodingName)
        guard let found = PriceParser.extract(html: html, url: url, variantKey: variantKey) else { throw Failure.noPrice }
        return found
    }

    /// Seite als Text. Ältere Shops liefern ISO-8859-1: Dann gilt die Kodierung, die der Shop nennt, sonst stünde „K\u{FFFD}hlschrank“ da.
    static func text(_ data: Data, charset: String?) -> String {
        if let text = String(data: data, encoding: .utf8) { return text }
        let rough = String(decoding: data, as: UTF8.self)
        guard let name = charset ?? metaCharset(rough) else { return rough }
        let encoding = CFStringConvertIANACharSetNameToEncoding(name as CFString)
        guard encoding != kCFStringEncodingInvalidId else { return rough }
        let raw: UInt = CFStringConvertEncodingToNSStringEncoding(encoding)
        return String(data: data, encoding: String.Encoding(rawValue: raw)) ?? rough
    }

    /// `<meta charset="iso-8859-1">` oder `content="text/html; charset=…"` am Anfang der Seite.
    private static func metaCharset(_ html: String) -> String? {
        let head = String(html.prefix(4096))
        guard let hit = head.range(of: "charset=[\"']?[A-Za-z0-9_-]+", options: [.regularExpression, .caseInsensitive]) else { return nil }
        let value = head[hit].dropFirst("charset=".count)
        return value.trimmingCharacters(in: CharacterSet(charactersIn: "\"'"))
    }

    /// Wie `fetch`, mit Ergebnis statt Fehler (für mehrere Seiten gleichzeitig).
    func result(_ url: URL, variantKey: String) async -> Result<PriceParser.Found, Failure> {
        do { return .success(try await fetch(url, variantKey: variantKey)) } catch { return .failure((error as? Failure) ?? .network) }
    }
}
