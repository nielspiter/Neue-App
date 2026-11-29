import Foundation
import SwiftData

/// Antwort der KI (Format im Proxy unter recipes/fridge.ts).
struct FridgeAnalysis: Codable, Equatable {
    var isFoodScene: Bool
    var ingredients: [Ingredient]
    var recipes: [RecipeIdea]
    var tip: String

    enum CodingKeys: String, CodingKey {
        case isFoodScene = "is_food_scene", ingredients, recipes, tip
    }
}

struct Ingredient: Codable, Equatable, Hashable {
    var name: String
    var amount: String
    /// produce, dairy, meat_fish, grains, other
    var category: String
    /// Geschätzte Tage, bis es gegessen sein sollte (KI-Schätzung).
    var useWithinDays: Int
    /// Grober Einkaufswert in Landeswährung (KI-Schätzung, 0 = unbekannt).
    var estValue: Double
    /// Wie sicher die Zutat erkannt wurde: "high", "medium", "low". Selbst ergänzte Zutaten gelten als sicher.
    var confidence: String

    enum CodingKeys: String, CodingKey {
        case name, amount, category, useWithinDays = "use_within_days", estValue = "est_value", confidence
    }

    init(name: String, amount: String, category: String = "other", useWithinDays: Int = 5, estValue: Double = 0, confidence: String = "high") {
        self.name = name
        self.amount = amount
        self.category = category
        self.useWithinDays = useWithinDays
        self.estValue = estValue
        self.confidence = confidence
    }

    /// Nur geraten (verdeckt, geschlossene Dose): in der Liste mit Fragezeichen, bitte prüfen.
    var isUnsure: Bool { confidence == "low" }

    // Ältere Antworten ohne die neuen Felder bleiben lesbar.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name = try c.decode(String.self, forKey: .name)
        amount = (try? c.decode(String.self, forKey: .amount)) ?? ""
        category = (try? c.decode(String.self, forKey: .category)) ?? "other"
        useWithinDays = max(0, (try? c.decode(Int.self, forKey: .useWithinDays)) ?? 5)
        estValue = max(0, (try? c.decode(Double.self, forKey: .estValue)) ?? 0)
        confidence = (try? c.decode(String.self, forKey: .confidence)) ?? "medium"
    }
}

struct RecipeIdea: Codable, Equatable, Hashable, Identifiable {
    var id: String { title }
    var title: String
    var minutes: Int
    var difficulty: String
    var servings: Int
    var uses: [String]
    var missing: [String]
    var steps: [String]
    var kcalPerServing: Int

    enum CodingKeys: String, CodingKey {
        case title, minutes, difficulty, servings, uses, missing, steps, kcalPerServing = "kcal_per_serving"
    }

    /// Kalorien je Portion als Spanne: Ein Rezept-Vorschlag kennt weder genaue Mengen noch das Öl in der Pfanne
    /// (Messlatte A7, B1.1, B1.2). Rund ±20 %, auf 10 kcal gerundet.
    var kcalRange: (low: Int, high: Int) {
        let value = Double(max(kcalPerServing, 0))
        let low = Int((value * 0.8 / 10).rounded(.down) * 10)
        let high = Int((value * 1.2 / 10).rounded(.up) * 10)
        return (low, max(low, high))
    }

    var kcalText: String {
        let r = kcalRange
        return r.high <= 0 ? T("recipe.kcal.unknown") : T("recipe.kcal.range", r.low, r.high)
    }
}

/// Gespeichertes oder gekochtes Rezept. Liegt nur auf dem iPhone.
@Model
final class SavedRecipe {
    var title: String = ""
    var savedAt: Date = Date()
    var cookedAt: Date?
    var ideaData: Data?
    @Attribute(.externalStorage) var photo: Data?

    init(idea: RecipeIdea, photo: Data?) {
        self.title = idea.title
        self.ideaData = try? JSONEncoder().encode(idea)
        self.photo = photo
    }

    var idea: RecipeIdea? {
        ideaData.flatMap { try? JSONDecoder().decode(RecipeIdea.self, from: $0) }
    }
}

/// Etwas, das gerade im Kühlschrank oder Vorrat liegt. Kommt aus einem Foto oder wird von Hand ergänzt.
@Model
final class PantryItem {
    var name: String = ""
    var amount: String = ""
    var category: String = "other"
    var addedAt: Date = Date()
    var useBy: Date = Date()
    var estValue: Double = 0
    /// Verbraucht (gekocht oder gegessen).
    var usedAt: Date?
    /// Weggeworfen. Zählt ehrlich in der Bilanz mit.
    var discardedAt: Date?

    init(name: String, amount: String, category: String, useBy: Date, estValue: Double, addedAt: Date = .now) {
        self.name = name
        self.amount = amount
        self.category = category
        self.useBy = useBy
        self.estValue = estValue
        self.addedAt = addedAt
    }

    var isOpen: Bool { usedAt == nil && discardedAt == nil }

    /// Ganze Tage bis zum Verbrauchsdatum (negativ = drüber).
    func daysLeft(now: Date = .now, calendar: Calendar = .current) -> Int {
        calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: useBy)).day ?? 0
    }
}

/// Einkaufsliste. Fehlende Zutaten aus Rezepten landen hier.
@Model
final class ShoppingItem {
    var name: String = ""
    var addedAt: Date = Date()
    var done: Bool = false
    var fromRecipe: String?

    init(name: String, fromRecipe: String? = nil) {
        self.name = name
        self.fromRecipe = fromRecipe
    }
}

/// Reine Logik rund um den Vorrat, ohne Ansichten. Wird getestet.
enum Pantry {
    enum Urgency: Equatable { case expired, today, soon, fine }

    static func urgency(daysLeft: Int) -> Urgency {
        if daysLeft < 0 { return .expired }
        if daysLeft == 0 { return .today }
        if daysLeft <= 2 { return .soon }
        return .fine
    }

    static func normalized(_ name: String) -> String {
        name.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Passt ein Rezept-Eintrag ("Eier") zu einem Vorrat ("Eier, Größe M")?
    static func matches(_ use: String, _ item: String) -> Bool {
        let a = normalized(use), b = normalized(item)
        guard !a.isEmpty, !b.isEmpty else { return false }
        return a == b || a.contains(b) || b.contains(a)
    }

    /// Vorrat aus einem Foto übernehmen. Gleiche, noch offene Dinge werden nicht doppelt angelegt, sondern aufgefrischt.
    static func merge(_ ingredients: [Ingredient], into open: [PantryItem], now: Date = .now, calendar: Calendar = .current)
        -> (new: [PantryItem], refreshed: Int)
    {
        var created: [PantryItem] = []
        var refreshed = 0
        for ingredient in ingredients {
            let useBy = calendar.date(byAdding: .day, value: ingredient.useWithinDays, to: now) ?? now
            if let existing = open.first(where: { normalized($0.name) == normalized(ingredient.name) }) {
                existing.useBy = min(existing.useBy, useBy)
                if !ingredient.amount.isEmpty { existing.amount = ingredient.amount }
                refreshed += 1
            } else {
                created.append(PantryItem(name: ingredient.name, amount: ingredient.amount, category: ingredient.category,
                                          useBy: useBy, estValue: ingredient.estValue, addedAt: now))
            }
        }
        return (created, refreshed)
    }

    /// Bilanz: gerettet (verbraucht) und weggeworfen, jeweils Anzahl und geschätzter Wert.
    struct Balance: Equatable {
        var usedCount = 0, usedValue = 0.0, wastedCount = 0, wastedValue = 0.0
        /// Anteil gerettet von allem, was nicht mehr offen ist (0...1).
        var rescueRate: Double {
            let total = usedCount + wastedCount
            return total == 0 ? 0 : Double(usedCount) / Double(total)
        }
    }

    static func balance(_ items: [PantryItem]) -> Balance {
        var b = Balance()
        for item in items {
            if item.usedAt != nil { b.usedCount += 1; b.usedValue += item.estValue }
            else if item.discardedAt != nil { b.wastedCount += 1; b.wastedValue += item.estValue }
        }
        return b
    }

    /// Minuten aus einem Kochschritt lesen ("8 Minuten braten" → 8), für den Timer.
    static func timerMinutes(in step: String) -> Int? {
        let pattern = #"(\d{1,3})\s*(?:-\s*\d{1,3}\s*)?(?:Min|min)"#
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let match = regex.firstMatch(in: step, range: NSRange(step.startIndex..., in: step)),
              let range = Range(match.range(at: 1), in: step),
              let value = Int(step[range]), value > 0, value <= 240 else { return nil }
        return value
    }

    /// Geschätzter Wert dessen, was diese Woche verbraucht statt weggeworfen wurde.
    static func valueUsedThisWeek(_ items: [PantryItem], now: Date = .now, calendar: Calendar = .current) -> Double {
        items.reduce(0) { sum, item in
            guard let used = item.usedAt, calendar.isDate(used, equalTo: now, toGranularity: .weekOfYear) else { return sum }
            return sum + item.estValue
        }
    }

    static func symbol(for category: String) -> String {
        switch category {
        case "produce": return "carrot.fill"
        case "dairy": return "cup.and.saucer.fill"
        case "meat_fish": return "fish.fill"
        case "grains": return "bag.fill"
        default: return "basket.fill"
        }
    }
}

/// Prüfung auf dem Gerät: Enthält ein Rezept etwas, das der Nutzer nicht verträgt?
/// Ergänzt die Anweisung an die KI, ersetzt aber nicht das eigene Prüfen der Packung.
enum AllergyCheck {
    /// Suchwörter je Allergie (Deutsch und Englisch), bewusst eher zu viele als zu wenige.
    static let keywords: [String: [String]] = [
        "gluten": ["weizen", "mehl", "nudel", "pasta", "spaghetti", "brot", "brötchen", "toast", "couscous", "bulgur",
                   "dinkel", "roggen", "gerste", "paniermehl", "semmel", "pizza", "teig", "sojasauce", "seitan",
                   "wheat", "flour", "noodle", "bread", "barley", "rye", "spelt", "breadcrumb", "soy sauce", "dough"],
        "lactose": ["milch", "sahne", "käse", "feta", "mozzarella", "parmesan", "joghurt", "quark", "butter", "schmand",
                    "frischkäse", "ricotta", "milk", "cream", "cheese", "yogurt", "yoghurt"],
        "nuts": ["nuss", "nüsse", "mandel", "haselnuss", "walnuss", "cashew", "pistazie", "pekan", "erdnuss", "pesto",
                 "nut", "almond", "hazelnut", "walnut", "pistachio", "pecan", "peanut"],
        "eggs": ["ei", "eier", "eigelb", "eiweiß", "mayonnaise", "mayo", "egg", "eggs"],
        "fish": ["fisch", "lachs", "thunfisch", "garnele", "shrimp", "krabbe", "muschel", "sardine", "hering", "forelle",
                 "kabeljau", "sardelle", "fish", "salmon", "tuna", "prawn", "crab", "mussel", "anchovy", "cod", "trout"]
    ]

    /// Welche der Allergien (Schlüssel wie "gluten") könnten im Rezept stecken?
    static func hits(in idea: RecipeIdea, allergies: [String]) -> [String] {
        let words = (idea.uses + idea.missing + [idea.title] + idea.steps)
            .map { Pantry.normalized($0) }
        return allergies.filter { allergy in
            (keywords[allergy] ?? []).contains { key in
                let k = Pantry.normalized(key)
                return words.contains { text in containsWord(text, k) }
            }
        }
    }

    /// Ganzes Wort oder Wortanfang/-ende ("Eier" passt, "Bein" nicht für "ei").
    static func containsWord(_ text: String, _ key: String) -> Bool {
        if key.count <= 3 {
            let tokens = text.split { !$0.isLetter }.map(String.init)
            return tokens.contains { $0 == key || $0 == key + "er" || $0 == key + "s" }
        }
        return text.contains(key)
    }
}

/// Prüft Rezepte auf dem iPhone gegen die Ernährungsweise (vegan, vegetarisch). Die KI hält sich nicht immer
/// daran (Testfoto: Joghurt bei „vegan“), deshalb wird hier doppelt geprüft (Messlatte A12).
enum DietCheck {
    static let meatFish: [String] = [
        "fleisch", "hähnchen", "huhn", "pute", "rind", "schwein", "hackfleisch", "speck", "schinken", "wurst", "salami", "chorizo",
        "lamm", "ente", "hühnerbrühe", "rinderbrühe", "fischfond", "gelatine",
        "meat", "chicken", "turkey", "beef", "pork", "bacon", "ham", "sausage", "lamb", "duck", "gelatin"
    ] + (AllergyCheck.keywords["fish"] ?? [])
    static let animal: [String] = meatFish + (AllergyCheck.keywords["lactose"] ?? []) + (AllergyCheck.keywords["eggs"] ?? [])
        + ["honig", "ghee", "crème fraîche", "creme fraiche", "honey"]
    /// Pflanzliche Varianten zählen nicht als Treffer.
    static let plantMarkers = ["vegan", "pflanz", "hafer", "soja", "mandeldrink", "kokos", "plant", "oat", "soy", "coconut", "erdnussbutter", "peanut butter"]

    /// Zutaten im Rezept, die nicht zur Ernährungsweise passen ("vegan", "vegetarian").
    static func conflicts(in idea: RecipeIdea, diet: String?) -> [String] {
        let words: [String]
        switch diet {
        case "vegan": words = animal
        case "vegetarian": words = meatFish
        default: return []
        }
        let parts = idea.uses + idea.missing
        var found = parts.filter { part in
            let text = Pantry.normalized(part)
            if plantMarkers.contains(where: { text.contains(Pantry.normalized($0)) }) { return false }
            return words.contains { AllergyCheck.containsWord(text, Pantry.normalized($0)) }
        }
        // Auch in den Schritten („mit etwas Butter verfeinern“); dort wird das gefundene Wort genannt.
        for step in idea.steps {
            let text = Pantry.normalized(step)
            if plantMarkers.contains(where: { text.contains(Pantry.normalized($0)) }) { continue }
            if let word = words.first(where: { AllergyCheck.containsWord(text, Pantry.normalized($0)) }), !found.contains(word) {
                found.append(word)
            }
        }
        return found
    }
}

extension Array where Element == RecipeIdea {
    /// Zuerst Rezepte, für die alles da ist; danach nach Anzahl fehlender Zutaten.
    func groupedByMissing() -> (complete: [RecipeIdea], needsShopping: [RecipeIdea]) {
        (filter { $0.missing.isEmpty }, filter { !$0.missing.isEmpty }.sorted { $0.missing.count < $1.missing.count })
    }
}

enum LocalMoney {
    /// Betrag in der Währung des iPhones, ohne Nachkommastellen ("ca. 12 €").
    static func local(_ value: Double) -> String {
        value.formatted(.currency(code: Locale.current.currency?.identifier ?? "EUR").precision(.fractionLength(0)))
    }
}
