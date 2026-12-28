import Foundation

/// Einheit der Menge laut Packung. Getränke stehen in Open Food Facts je 100 ml; ohne Angabe der Dichte gilt 1 ml = 1 g,
/// die Rechnung bleibt also dieselbe, nur die Einheit im Text ist richtig.
enum FoodUnit: String, Equatable, Hashable {
    case grams = "g", milliliters = "ml"
    var symbol: String { rawValue }
}

/// Verpacktes Lebensmittel aus Open Food Facts (offene Datenbank, Lizenz ODbL), Werte je 100 g.
/// Reine Daten und Rechnung ohne Ansicht, damit der Baustein später in die Familie „Essen“ wandern kann (APP.md).
struct FoodProduct: Identifiable, Equatable, Hashable {
    let id: String          // Strichcode
    let name: String
    let brand: String
    let kcal100: Double
    let protein100: Double
    let carbs100: Double
    let fat100: Double
    /// Portion laut Packung in Gramm (oder ml), falls angegeben.
    let servingGrams: Double?
    /// Gramm oder Milliliter (Getränke). Die Nährwerte gelten je 100 dieser Einheit.
    var unit: FoodUnit = .grams
    /// Weitere Nährwerte, die Open Food Facts für genau dieses Produkt hat (Ballaststoffe, Zucker, Salz, Vitamine …),
    /// je 100 g. Nur Werte aus der Datenbank; was fehlt, fehlt und wird nie geschätzt.
    var extras: [FoodNutrient] = []
    /// Werte der Datenbank [kcal, Eiweiß, Kohlenhydrate, Fett] je 100, wenn der Nutzer sie auf diesem iPhone berichtigt
    /// hat (`ProductCorrections`); sonst nil.
    var databaseValues: [Double]? = nil
    /// Paket P2: Nutri-Score laut Open Food Facts („A“ bis „E“), nur wenn die Datenbank ihn nennt; sonst nil.
    var nutriScore: String? = nil
    /// D46: Kennzeichen laut Open Food Facts (z. B. „en:vegan“), nur zum Ordnen der Treffer.
    var labels: [String] = []
    /// Nachprüfung 28.12. (K4): Nährwerte, die die Datenbank oder das Etikett nicht nennt. Der Zahlenwert ist dann 0.
    var missing: Set<SurfaceMacro> = []
    /// Dasselbe vor einer eigenen Berichtigung (`databaseValues`).
    var databaseMissing: Set<SurfaceMacro> = []

    /// Werte „von dir berichtigt“ (nur auf diesem iPhone gespeichert).
    var isUserCorrected: Bool { databaseValues != nil }

    struct Amount: Equatable {
        let kcal: Double
        let protein: Double
        let carbs: Double
        let fat: Double
    }

    /// Nährwerte für eine Menge in Gramm: kcal auf 5, Makros auf 1 g gerundet.
    func amount(grams: Double) -> Amount {
        let f = max(grams, 0) / 100
        func r(_ v: Double, _ step: Double) -> Double { (v * f / step).rounded() * step }
        return Amount(kcal: r(kcal100, 5), protein: r(protein100, 1), carbs: r(carbs100, 1), fat: r(fat100, 1))
    }

    /// Vorschlag für die Menge: Portion laut Packung, sonst 100 g.
    var defaultGrams: Double { servingGrams ?? 100 }

    var displayName: String { brand.isEmpty ? name : "\(name) · \(brand)" }

    /// „250 g“ oder „330 ml“.
    func amountText(_ amount: Double) -> String {
        "\(amount.formatted(.number.precision(.fractionLength(0...1)))) \(unit.symbol)"
    }

    /// Knöpfe der Mengen-Auswahl: Portion, 2 Portionen (falls die Packung eine nennt) und 100.
    var presetAmounts: [Double] {
        if let serving = servingGrams { return [serving, serving * 2, 100] }
        return [100]
    }

    /// Zutat für ein eigenes Gericht oder den Eintrag: gegessene Menge mal Wert je 100 (G-13).
    func item(amount: Double) -> MealItem {
        let a = self.amount(grams: amount)
        let extra = micros(amount: amount)
        return MealItem(name: displayName, grams: amount, kcal: a.kcal, protein: a.protein, carbs: a.carbs, fat: a.fat,
                        micros: extra.isEmpty ? nil : extra,
                        missing: missing.isEmpty ? nil : missing.map(\.rawValue).sorted())
    }

    /// Tagebuch-Eintrag für die gegessene Menge: Name mit Menge und Einheit, gebuchte Werte = Menge / 100 × Wert je 100.
    /// Werte von der Packung oder vom Etikett: „high“, nicht geschätzt.
    func diaryMeal(amount: Double, date: Date = .now) -> Meal {
        let a = self.amount(grams: amount)
        let meal = Meal(date: date, name: "\(name) (\(amountText(amount)))", kcal: a.kcal, protein: a.protein,
                        carbs: a.carbs, fat: a.fat, confidence: "high", items: [item(amount: amount)],
                        origin: isFromLabel ? .label : (isBasicFood ? .list : .package))
        // Weitere Nährwerte aus der Datenbank, auf die gegessene Menge umgerechnet (Nährstoff-Übersicht).
        meal.micros = micros(amount: amount)
        return meal
    }
}

enum OpenFoodFacts {
    static let fields = "code,product_name,product_name_de,product_name_en,brands,nutriments,serving_size,serving_quantity,quantity,nutriscore_grade,labels_tags"
    /// Open Food Facts bittet um eine eigene Kennung je App (ohne persönliche Angaben).
    static let userAgent = "GainPlate/1.0 (iOS)"

    static func productURL(code: String) -> URL? {
        guard isValidBarcode(code) else { return nil }
        return URL(string: "https://world.openfoodfacts.org/api/v2/product/\(code).json?fields=\(fields)")
    }

    /// Land als Open-Food-Facts-Schlagwort (z. B. „en:germany“), damit zuerst Produkte aus dem eigenen Land kommen.
    static func countryTag(region: String?) -> String? {
        let map = ["DE": "germany", "AT": "austria", "CH": "switzerland", "FR": "france", "IT": "italy", "ES": "spain",
                   "NL": "netherlands", "BE": "belgium", "PL": "poland", "GB": "united-kingdom", "US": "united-states",
                   "CA": "canada", "AU": "australia", "MX": "mexico", "BR": "brazil", "IN": "india", "JP": "japan"]
        return map[(region ?? "").uppercased()].map { "en:\($0)" }
    }

    /// Volltextsuche, beliebte Produkte zuerst (meist gescannt); mit Land nur Produkte, die dort verkauft werden.
    static func searchURL(query: String, region: String? = nil) -> URL? {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard q.count >= 2 else { return nil }
        var c = URLComponents(string: "https://world.openfoodfacts.org/cgi/search.pl")
        var items: [URLQueryItem] = [
            .init(name: "search_terms", value: q), .init(name: "search_simple", value: "1"),
            .init(name: "action", value: "process"), .init(name: "json", value: "1"),
            .init(name: "sort_by", value: "unique_scans_n"),
            .init(name: "page_size", value: "25"), .init(name: "fields", value: fields)
        ]
        if let tag = countryTag(region: region) {
            items += [.init(name: "tagtype_0", value: "countries"), .init(name: "tag_contains_0", value: "contains"),
                      .init(name: "tag_0", value: tag)]
        }
        c?.queryItems = items
        return c?.url
    }

    /// Treffer, deren Name das Suchwort enthält, kommen nach vorn (Reihenfolge sonst wie geliefert).
    static func rank(_ products: [FoodProduct], query: String) -> [FoodProduct] {
        let words = query.lowercased().split(separator: " ").map(String.init)
        func hits(_ p: FoodProduct) -> Bool { words.allSatisfy { p.name.lowercased().contains($0) || p.brand.lowercased().contains($0) } }
        return products.filter(hits) + products.filter { !hits($0) }
    }

    /// GTIN-8, UPC-A (12), EAN-13 und GTIN-14 mit gültiger Prüfziffer.
    static func isValidBarcode(_ code: String) -> Bool {
        let digits = code.compactMap(\.wholeNumberValue)
        guard digits.count == code.count, [8, 12, 13, 14].contains(digits.count) else { return false }
        let body = digits.dropLast()
        let sum = body.reversed().enumerated().reduce(0) { $0 + $1.element * ($1.offset % 2 == 0 ? 3 : 1) }
        return (10 - sum % 10) % 10 == digits.last
    }

    /// „30 g“, „250 ml“, „1 Riegel (45 g)“ → Gramm. Ohne g/ml-Angabe nil.
    static func servingGrams(_ text: String?, quantity: Double? = nil) -> Double? {
        if let quantity, quantity > 0, quantity < 2000 { return quantity }
        guard let text = text?.lowercased() else { return nil }
        let pattern = #"(\d+(?:[.,]\d+)?)\s*(g|ml)\b"#
        guard let re = try? NSRegularExpression(pattern: pattern),
              let m = re.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
              let r = Range(m.range(at: 1), in: text),
              let v = Double(text[r].replacingOccurrences(of: ",", with: ".")), v > 0, v < 2000 else { return nil }
        return v
    }

    /// Getränk oder fest: zuerst die Portion („250 ml“), sonst die Packungsgröße („1 l“, „33 cl“). Ohne Angabe Gramm.
    static func unit(servingSize: String?, quantity: String?) -> FoodUnit {
        func find(_ text: String?) -> FoodUnit? {
            guard let text = text?.lowercased() else { return nil }
            func has(_ pattern: String) -> Bool { text.range(of: pattern, options: .regularExpression) != nil }
            if has(#"\d\s*(ml|cl|dl|l)\b"#) { return .milliliters }
            if has(#"\d\s*(g|kg)\b"#) { return .grams }
            return nil
        }
        return find(servingSize) ?? find(quantity) ?? .grams
    }

    static func parseProductResponse(_ data: Data, language: String = "de") -> FoodProduct? {
        guard let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              (obj["status"] as? Int ?? (obj["status"] as? NSNumber)?.intValue ?? 0) == 1,
              let p = obj["product"] as? [String: Any] else { return nil }
        let code = (obj["code"] as? String) ?? (p["code"] as? String) ?? ""
        return product(from: p, code: code, language: language)
    }

    static func parseSearchResponse(_ data: Data, language: String = "de") -> [FoodProduct] {
        guard let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let list = obj["products"] as? [[String: Any]] else { return [] }
        var seen = Set<String>()
        return list.compactMap { p in
            guard let item = product(from: p, code: (p["code"] as? String) ?? "", language: language),
                  seen.insert(item.id).inserted else { return nil }
            return item
        }
    }

    /// GP-0220: Eiweiß, Kohlenhydrate und Fett je 100 g nur, wenn der Wert endlich ist und zwischen 0 und 100 g liegt
    /// (Tippfehler in der offenen Datenbank, z. B. Wert je kg statt je 100 g, negative Zahl, „nan“). Sonst 0 = unbekannt,
    /// wie bei den Zusatz-Nährwerten (`extraNutrients`). Nichts wird geschätzt oder ergänzt.
    static func macro(_ value: Double?) -> Double {
        guard let value, value.isFinite, value >= 0, value <= 100 else { return 0 }
        return value
    }

    /// Ein Eintrag ohne Namen oder ohne Kalorien ist für das Tagebuch wertlos und fällt weg.
    static func product(from p: [String: Any], code: String, language: String) -> FoodProduct? {
        let names = ["product_name_\(language)", "product_name", "product_name_en"]
        guard let name = names.lazy.compactMap({ (p[$0] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) })
            .first(where: { !$0.isEmpty }) else { return nil }
        let n = p["nutriments"] as? [String: Any] ?? [:]
        func num(_ key: String) -> Double? {
            if let d = n[key] as? Double { return d }
            if let i = n[key] as? Int { return Double(i) }
            if let s = n[key] as? String { return Double(s.replacingOccurrences(of: ",", with: ".")) }
            return nil
        }
        // kcal direkt, sonst aus Kilojoule (1 kcal = 4,184 kJ).
        guard let kcal = num("energy-kcal_100g") ?? num("energy_100g").map({ $0 / 4.184 }), kcal >= 0, kcal <= 950 else { return nil }
        let brand = (p["brands"] as? String)?.split(separator: ",").first.map { $0.trimmingCharacters(in: .whitespaces) } ?? ""
        let quantity = (p["serving_quantity"] as? Double) ?? (p["serving_quantity"] as? String).flatMap(Double.init)
        return FoodProduct(
            id: code, name: name, brand: brand,
            kcal100: kcal.rounded(), protein100: macro(num("proteins_100g")),
            carbs100: macro(num("carbohydrates_100g")), fat100: macro(num("fat_100g")),
            servingGrams: servingGrams(p["serving_size"] as? String, quantity: quantity),
            unit: unit(servingSize: p["serving_size"] as? String, quantity: p["quantity"] as? String),
            extras: extraNutrients(n),
            nutriScore: nutriScore(p["nutriscore_grade"]),
            labels: (p["labels_tags"] as? [String]) ?? [],
            missing: MissingMacros.from(protein: num("proteins_100g"), carbs: num("carbohydrates_100g"), fat: num("fat_100g"))
        )
    }

    enum LookupError: Error { case notFound, offline }

    static func fetch(_ url: URL) async throws -> Data {
        var request = URLRequest(url: url, timeoutInterval: 15)
        request.setValue(userAgent, forHTTPHeaderField: "User-Agent")
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            if let http = response as? HTTPURLResponse, http.statusCode == 404 { throw LookupError.notFound }
            return data
        } catch let error as LookupError {
            throw error
        } catch {
            throw LookupError.offline
        }
    }

    /// Antwort ohne Trefferliste (Fehlerseite, überlastet) heißt „gerade nicht erreichbar“, nicht „nichts gefunden“.
    static func searchData(_ url: URL) async throws -> Data {
        let data = try await fetch(url)
        guard isSearchResponse(data) else { throw LookupError.offline }
        return data
    }

    static func isDatabaseAnswer(_ data: Data) -> Bool {
        ((try? JSONSerialization.jsonObject(with: data)) as? [String: Any])?["status"] != nil
    }

    static func isSearchResponse(_ data: Data) -> Bool {
        ((try? JSONSerialization.jsonObject(with: data)) as? [String: Any])?["products"] is [Any]
    }

    static func product(code: String, language: String) async throws -> FoodProduct {
        guard let url = productURL(code: code) else { throw LookupError.notFound }
        let data = try await fetch(url)
        // Nur eine echte Antwort der Datenbank darf „nicht gefunden“ heißen; eine Fehlerseite heißt „nicht erreichbar“.
        guard isDatabaseAnswer(data) else { throw LookupError.offline }
        guard let product = parseProductResponse(data, language: language) else { throw LookupError.notFound }
        return product
    }

    // MARK: Neue Suche (search.openfoodfacts.org, „search-a-licious“)

    /// Neue, schnellere Volltextsuche von Open Food Facts (Inhaber 5.12.2026: „sehr schmalspurige Liste“). Mit Land
    /// zuerst Produkte, die dort verkauft werden. Gleiche Felder wie die alte Suche.
    static func fastSearchURL(query: String, region: String? = nil, language: String = "de", pageSize: Int = 40) -> URL? {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard q.count >= 2 else { return nil }
        var text = q
        if let tag = countryTag(region: region) { text += " countries_tags:\"\(tag)\"" }
        var c = URLComponents(string: "https://search.openfoodfacts.org/search")
        c?.queryItems = [
            .init(name: "q", value: text), .init(name: "langs", value: language == "en" ? "en" : "\(language),en"),
            .init(name: "page_size", value: String(pageSize)), .init(name: "fields", value: fields)
        ]
        return c?.url
    }

    /// Ein Feld der neuen Suche kann Text, Liste oder Sprachen-Wörterbuch sein („main“, „de“ …): als Text lesen.
    static func flatText(_ value: Any?, language: String) -> String? {
        if let s = value as? String { return s }
        if let list = value as? [Any] { return list.compactMap { flatText($0, language: language) }.joined(separator: ", ") }
        if let dict = value as? [String: Any] {
            return [language, "main", "en"].lazy.compactMap { flatText(dict[$0], language: language) }
                .first(where: { !$0.isEmpty }) ?? dict.values.lazy.compactMap { flatText($0, language: language) }.first
        }
        return nil
    }

    /// Treffer der neuen Suche in die Form der alten Antwort bringen, dann wie gewohnt auslesen.
    static func parseFastSearchResponse(_ data: Data, language: String = "de") -> [FoodProduct]? {
        guard let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let hits = obj["hits"] as? [[String: Any]] else { return nil }
        var seen = Set<String>()
        return hits.compactMap { hit in
            var p: [String: Any] = [:]
            for key in ["product_name", "product_name_\(language)", "product_name_en", "brands", "serving_size", "quantity",
                        "nutriscore_grade"] {
                if let text = flatText(hit[key], language: language) { p[key] = text }
            }
            if let names = hit["product_name"] as? [String: Any], let local = flatText(names[language], language: language) {
                p["product_name_\(language)"] = local
            }
            p["nutriments"] = hit["nutriments"]
            p["labels_tags"] = hit["labels_tags"]
            p["serving_quantity"] = hit["serving_quantity"]
            let code = flatText(hit["code"], language: language) ?? ""
            guard let item = product(from: p, code: code, language: language), seen.insert(item.id).inserted else { return nil }
            return item
        }
    }

    /// D46: Produkte mit passendem Kennzeichen (vegan, vegetarisch) zuerst; ohne Kennzeichen unverändert, nichts fällt weg.
    static func dietOrdered(_ products: [FoodProduct], diet: String?) -> [FoodProduct] {
        let wanted: Set<String>
        switch diet {
        case "vegan": wanted = ["en:vegan"]
        case "vegetarian", "pescetarian": wanted = ["en:vegetarian", "en:vegan"]
        default: return products
        }
        let hit: (FoodProduct) -> Bool = { !wanted.isDisjoint(with: $0.labels) }
        return products.filter(hit) + products.filter { !hit($0) }
    }

    /// Erst die neue Suche (eigenes Land, dann weltweit); antwortet sie nicht oder findet nichts, die bisherige.
    static func search(_ query: String, language: String, region: String?) async throws -> [FoodProduct] {
        if let fast = try? await fastSearch(query, language: language, region: region), !fast.isEmpty {
            return rank(fast, query: query)
        }
        return try await classicSearch(query, language: language, region: region)
    }

    static func fastSearch(_ query: String, language: String, region: String?) async throws -> [FoodProduct] {
        guard let url = fastSearchURL(query: query, region: region, language: language) else { return [] }
        guard var found = parseFastSearchResponse(try await fetch(url), language: language) else { throw LookupError.offline }
        if found.count < 10, region != nil, let world = fastSearchURL(query: query, region: nil, language: language),
           let more = parseFastSearchResponse(try await fetch(world), language: language) {
            let known = Set(found.map(\.id))
            found += more.filter { !known.contains($0.id) }
        }
        return found
    }

    static func classicSearch(_ query: String, language: String, region: String?) async throws -> [FoodProduct] {
        guard let url = searchURL(query: query, region: region) else { return [] }
        var found = parseSearchResponse(try await searchData(url), language: language)
        // Im eigenen Land nichts? Dann weltweit, besser als „nichts gefunden“.
        if found.isEmpty, region != nil, let world = searchURL(query: query, region: nil) {
            found = parseSearchResponse(try await searchData(world), language: language)
        }
        return rank(found, query: query)
    }
}
