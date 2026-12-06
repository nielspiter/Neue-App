import Foundation

// Paket P2 (Nr. 11, 12, 13): kleine Symbole je Lebensmittel in Listen, Nutri-Score aus Open Food Facts und der Weg zur
// Produktseite bei Open Food Facts. Reine Daten und Regeln ohne Ansicht, damit `P2FoodDataTests` sie prüfen.

extension FoodGroup {
    /// SF Symbol der Gruppe (ohne Emoji, ohne Farbe): ruhig und in jeder Sprache gleich.
    var symbol: String {
        switch self {
        case .fruit: return "basket"
        case .veg: return "carrot"
        case .sides: return "fork.knife"
        case .grain: return "square.grid.3x3"
        case .dairy: return "cup.and.saucer"
        case .cheese: return "triangle"
        case .egg: return "oval.portrait"
        case .meat: return "flame"
        case .poultry: return "bird"
        case .fish: return "fish"
        case .legume: return "leaf"
        case .nuts: return "tree"
        case .fat: return "drop"
        case .sweet: return "birthday.cake"
        case .sauce: return "takeoutbag.and.cup.and.straw"
        case .drink: return "mug"
        }
    }

    /// Name der Gruppe für VoiceOver.
    var title: String {
        switch self {
        case .fruit: return T("p2.group.fruit")
        case .veg: return T("p2.group.veg")
        case .sides: return T("p2.group.sides")
        case .grain: return T("p2.group.grain")
        case .dairy: return T("p2.group.dairy")
        case .cheese: return T("p2.group.cheese")
        case .egg: return T("p2.group.egg")
        case .meat: return T("p2.group.meat")
        case .poultry: return T("p2.group.poultry")
        case .fish: return T("p2.group.fish")
        case .legume: return T("p2.group.legume")
        case .nuts: return T("p2.group.nuts")
        case .fat: return T("p2.group.fat")
        case .sweet: return T("p2.group.sweet")
        case .sauce: return T("p2.group.sauce")
        case .drink: return T("p2.group.drink")
        }
    }

    /// Wörter im Namen eines Produkts, an denen die Gruppe zu erkennen ist (Deutsch und Englisch, ohne Umlaut-Punkte,
    /// wie `BasicFoods.normalized`). Reihenfolge zählt: zuerst die eindeutigen Gruppen (Käse vor Milch, Getränk vor Obst).
    /// Ein Hinweis mit Leerzeichen am Ende muss ein ganzes Wort sein („ei “ trifft „Ei“, nicht „Glutenfrei“), sonst
    /// genügt ein Teil des Namens („milch“ trifft „Vollmilch“).
    static let nameHints: [(FoodGroup, [String])] = [
        (.cheese, ["kase", "cheese", "gouda", "cheddar", "mozzarella", "parmesan", "feta", "camembert", "brie", "emmentaler"]),
        (.drink, ["saft", "juice", "cola ", "coca", "limo", "wasser", "water", "kaffee", "coffee", "tee", "tea ", "bier", "beer ", "wein ", "rotwein", "weisswein", "wine", "smoothie", "drink"]),
        (.sweet, ["schoko", "choco", "keks", "cookie", "kuchen", "cake", "riegel", "bar ", "gummi", "bonbon", "candy", "eis ", "ice cream", "chips", "zucker", "sugar", "honig", "honey", "marmelade", "konfiture", "jam"]),
        (.dairy, ["milch", "milk", "joghurt", "jogurt", "yogurt", "yoghurt", "skyr", "quark", "sahne", "cream", "kefir", "buttermilch"]),
        (.egg, ["ei ", "eier", "egg"]),
        (.poultry, ["hahnchen", "huhn", "chicken", "pute", "turkey", "ente", "duck", "geflugel", "poultry"]),
        (.fish, ["fisch", "fish", "lachs", "salmon", "thunfisch", "tuna", "hering", "herring", "garnele", "shrimp", "forelle", "makrele"]),
        (.meat, ["rind", "beef", "schwein", "pork", "wurst", "sausage", "schinken", "ham ", "salami", "speck", "bacon", "hack", "steak", "lamm", "lamb"]),
        (.legume, ["linse", "lentil", "bohne", "bean", "kichererbse", "chickpea", "tofu", "hummus", "soja", "soy", "erbse"]),
        (.nuts, ["nuss", "nusse", "nut", "mandel", "almond", "erdnuss", "peanut", "cashew", "samen", "seed", "kerne"]),
        (.fat, ["ol ", "olivenol", "rapsol", "sonnenblumenol", "oil", "butter", "margarine", "schmalz", "mayonnaise"]),
        (.sauce, ["sosse", "sauce", "ketchup", "senf", "mustard", "dressing", "pesto", "bruhe"]),
        (.grain, ["brot", "bread", "brotchen", "toast", "musli", "muesli", "granola", "flocken", "flakes", "oats", "hafer", "mehl", "flour", "cracker", "knacke", "zwieback"]),
        (.sides, ["nudel", "pasta", "spaghetti", "reis", "rice", "kartoffel", "potato", "couscous", "quinoa", "bulgur", "gnocchi"]),
        (.fruit, ["apfel", "apple", "banane", "banana", "beere", "berry", "obst", "fruit", "frucht", "orange", "mango", "traube", "grape"]),
        (.veg, ["gemuse", "vegetable", "salat", "salad", "tomate", "tomato", "gurke", "paprika", "karotte", "mohre", "carrot", "spinat", "brokkoli", "zwiebel", "pilz", "mais", "corn"]),
    ]

    /// Gruppe aus dem Namen eines Produkts erraten (nur für das Symbol, nie für Werte). Ohne Treffer nil.
    static func guess(name: String) -> FoodGroup? {
        let text = BasicFoods.normalized(name)
        let words = Set(BasicFoods.words(name))
        func matches(_ hint: String) -> Bool {
            hint.hasSuffix(" ") ? words.contains(hint.trimmingCharacters(in: .whitespaces)) : text.contains(hint)
        }
        for (group, hints) in nameHints where hints.contains(where: matches) {
            return group
        }
        return nil
    }
}

enum FoodIcons {
    /// Packung ohne erkennbare Gruppe.
    static let packageSymbol = "shippingbox"
    /// Vom Etikett gelesen.
    static let labelSymbol = "text.viewfinder"

    /// Symbol für ein Produkt in Listen: Grundlebensmittel nach Gruppe, Etikett eigenes Zeichen, Packung nach Namen.
    static func symbol(for product: FoodProduct) -> String {
        group(for: product)?.symbol ?? (product.isFromLabel ? labelSymbol : packageSymbol)
    }

    static func group(for product: FoodProduct) -> FoodGroup? {
        if let basic = BasicFoods.food(productID: product.id) { return basic.group }
        if product.isFromLabel { return nil }
        return FoodGroup.guess(name: product.name)
    }

    /// Text für VoiceOver: Gruppe, sonst „Packung“ bzw. „Etikett“.
    static func label(for product: FoodProduct) -> String {
        if let group = group(for: product) { return group.title }
        return product.isFromLabel ? T("p2.group.label") : T("p2.group.package")
    }
}

// MARK: - Nutri-Score und Open Food Facts (Nr. 12, 13)

extension OpenFoodFacts {
    /// Nutri-Score aus dem Feld `nutriscore_grade`: nur „a“ bis „e“ (als Großbuchstabe). „unknown“,
    /// „not-applicable“, leer oder anderes: nil (dann zeigt die App keinen Nutri-Score).
    static func nutriScore(_ raw: Any?) -> String? {
        guard let text = (raw as? String)?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(),
              text.count == 1, ["a", "b", "c", "d", "e"].contains(text) else { return nil }
        return text.uppercased()
    }

    /// Seite des Produkts bei Open Food Facts zum Ergänzen oder Melden (im Browser, mit eigenem Konto dort).
    /// Nur für echte Strichcodes; nie für Etikett, Grundlebensmittel oder eigene Werte. GainPlate sendet dabei nichts:
    /// Safari öffnet die Seite, wenn der Nutzer auf den Knopf tippt.
    static func productPageURL(code: String, language: String = BasicFoods.appLanguage) -> URL? {
        guard isValidBarcode(code) else { return nil }
        let host = language == "de" ? "world-de.openfoodfacts.org" : "world.openfoodfacts.org"
        return URL(string: "https://\(host)/product/\(code)")
    }
}

extension FoodProduct {
    /// Produktseite bei Open Food Facts, nur für Produkte aus der Datenbank (Strichcode).
    var openFoodFactsURL: URL? {
        guard !isFromLabel, !isBasicFood else { return nil }
        return OpenFoodFacts.productPageURL(code: id)
    }
}
