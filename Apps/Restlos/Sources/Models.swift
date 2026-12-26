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
    /// Menge je Eintrag in `uses`, gleiche Reihenfolge ("2", "1 Stück"). Fehlt bei älteren Antworten.
    var usesAmounts: [String]? = nil

    enum CodingKeys: String, CodingKey {
        case title, minutes, difficulty, servings, uses, missing, steps, kcalPerServing = "kcal_per_serving", usesAmounts = "uses_amounts"
    }

    /// Menge, die das Rezept von einer Zutat braucht: aus der Antwort, sonst aus den Schritten („2 Eier verquirlen“).
    func amount(ofUse index: Int) -> String? {
        if let usesAmounts, usesAmounts.count == uses.count, uses.indices.contains(index) {
            let text = usesAmounts[index].trimmingCharacters(in: .whitespacesAndNewlines)
            if !text.isEmpty { return text }
        }
        guard uses.indices.contains(index) else { return nil }
        return Leftover.count(of: uses[index], in: steps).map(String.init)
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
    /// Das Datum ist nur aus dem Foto geschätzt. `false`, sobald der Nutzer es selbst gesetzt hat.
    var isEstimate: Bool = true

    init(name: String, amount: String, category: String, useBy: Date, estValue: Double, addedAt: Date = .now, isEstimate: Bool = true) {
        self.name = name
        self.amount = amount
        self.category = category
        self.useBy = useBy
        self.estValue = estValue
        self.addedAt = addedAt
        self.isEstimate = isEstimate
    }

    var isOpen: Bool { usedAt == nil && discardedAt == nil }

    /// Ganze Tage bis zum Verbrauchsdatum (negativ = drüber).
    func daysLeft(now: Date = .now, calendar: Calendar = .current) -> Int {
        calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: useBy)).day ?? 0
    }

    /// Fleisch, Fisch und Ähnliches über dem Datum: nicht mehr essen, also auch in keinem Rezept mehr vorschlagen.
    func isUnsafe(now: Date = .now, calendar: Calendar = .current) -> Bool {
        category == "meat_fish" && daysLeft(now: now, calendar: calendar) < 0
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
    /// Kurze Wörter zählen nur als ganzes Wort, sonst steckte „Ei“ in „Reis“ und der Reis gälte als verbraucht.
    static func matches(_ use: String, _ item: String) -> Bool {
        let a = normalized(use), b = normalized(item)
        guard !a.isEmpty, !b.isEmpty else { return false }
        if a == b { return true }
        let (short, long) = a.count <= b.count ? (a, b) : (b, a)
        guard short.count <= 3 else { return long.contains(short) }
        let words = long.split { !$0.isLetter && !$0.isNumber }.map(String.init)
        return words.contains { word in word == short || ["er", "e", "n", "s"].contains { word == short + $0 } }
    }

    /// Kategorie für von Hand Eingetragenes: Fleisch und Fisch bekommen den Hinweis „zu verbrauchen bis“ auch ohne Foto.
    static func category(forName name: String) -> String {
        let text = normalized(name)
        if DietCheck.plantMarkers.contains(where: { text.contains(normalized($0)) }) { return "other" }
        return DietCheck.meatFish.contains { AllergyCheck.containsWord(text, normalized($0)) } ? "meat_fish" : "other"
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
                // Ein selbst gesetztes Datum (von der Packung) schlägt die Schätzung.
                if existing.isEstimate { existing.useBy = min(existing.useBy, useBy) }
                if !ingredient.amount.isEmpty { existing.amount = ingredient.amount }
                refreshed += 1
            } else {
                created.append(PantryItem(name: ingredient.name, amount: ingredient.amount, category: ingredient.category,
                                          useBy: useBy, estValue: ingredient.estValue, addedAt: now))
            }
        }
        return (created, refreshed)
    }

    /// Namen für den Hinweis „zuerst verwenden“ an die KI: höchstens sechs, fällig in zwei Tagen, nie verdorbenes Fleisch.
    static func useFirst(_ open: [PantryItem], now: Date = .now, calendar: Calendar = .current) -> [String] {
        return open.filter { $0.daysLeft(now: now, calendar: calendar) <= 2 && !$0.isUnsafe(now: now, calendar: calendar) }.prefix(6).map(\.name)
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

    /// Bilanz nur der laufenden Woche, mit derselben Wochengrenze wie `valueUsedThisWeek`.
    static func balanceThisWeek(_ items: [PantryItem], now: Date = .now, calendar: Calendar = .current) -> Balance {
        balance(items.filter { item in
            guard let day = item.usedAt ?? item.discardedAt else { return false }
            return calendar.isDate(day, equalTo: now, toGranularity: .weekOfYear)
        })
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
}

/// Was nach dem Kochen von einer Zutat übrig ist.
enum Leftover: Equatable {
    case gone
    /// Neue Menge, z. B. "2" oder "2 Stück".
    case rest(String)
    /// Vermutlich noch etwas da, die Menge lässt sich nicht ausrechnen (z. B. "200 ml" von "1 l").
    case some

    /// `have` = Menge im Kühlschrank ("4"), `used` = Menge im Rezept ("2"). Ohne Angaben gilt alles als verbraucht;
    /// der Nutzer stellt es danach auf der Seite „Restlos gegessen“ richtig.
    static func after(have: String, used: String?) -> Leftover {
        guard let used, let a = leadingNumber(have), let b = leadingNumber(used) else { return .gone }
        let unitA = Pantry.normalized(a.unit), unitB = Pantry.normalized(b.unit)
        guard unitA == unitB || unitA.isEmpty || unitB.isEmpty else { return .some }
        let left = a.number - b.number
        if left == 0 { return .gone }
        // Mehr gebraucht als da war („2 Eier“ von „1 Packung“): Die Angaben zählen Verschiedenes.
        guard left > 0 else { return .some }
        return .rest(a.unit.isEmpty ? "\(left)" : "\(left) \(a.unit)")
    }

    /// Ganze Zahl am Anfang und der Rest als Einheit. Brüche und Kommazahlen („1/2“, „1,5 l“) werden nicht gerechnet.
    private static func leadingNumber(_ text: String) -> (number: Int, unit: String)? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let digits = trimmed.prefix { $0.isASCII && $0.isNumber }
        guard let number = Int(digits), number > 0 else { return nil }
        let rest = trimmed.dropFirst(digits.count)
        if let next = rest.first, "/.,½¼¾-–".contains(next) { return nil }
        return (number, rest.trimmingCharacters(in: .whitespaces))
    }

    /// Größte Stückzahl direkt vor der Zutat in den Schritten („2 Eier“ → 2).
    static func count(of use: String, in steps: [String]) -> Int? {
        var best: Int?
        for step in steps {
            let words = step.split { !$0.isLetter && !$0.isNumber }.map(String.init)
            for (number, word) in zip(words, words.dropFirst()) {
                guard let value = Int(number), value > 0, value < 100, word.count > 1, sameThing(word, use) else { continue }
                best = max(best ?? 0, value)
            }
        }
        return best
    }

    private static func sameThing(_ word: String, _ use: String) -> Bool {
        let a = Pantry.normalized(word), b = Pantry.normalized(use)
        return a.hasPrefix(b) || b.hasPrefix(a)
    }
}

/// Eine Zutat mit ihren Tagen, egal ob aus dem Foto oder aus dem Kühlschrank.
struct Faellig: Equatable {
    let name: String
    let days: Int
}

/// „Das rettet deinen“, passend zum Geschlecht des Lebensmittels. Unbekanntes bleibt ohne „dein“: lieber schlicht als falsch.
enum Rettung {
    static let der = ["reis", "feta", "käse", "mozzarella", "parmesan", "joghurt", "quark", "schmand", "schinken", "speck", "lachs", "thunfisch",
                      "fisch", "tofu", "brokkoli", "blumenkohl", "kohl", "spinat", "salat", "lauch", "kürbis", "mais", "rucola", "apfel", "teig"]
    static let die = ["milch", "sahne", "butter", "wurst", "salami", "zucchini", "gurke", "gurken", "möhre", "möhren", "karotte", "karotten",
                      "kartoffel", "kartoffeln", "zwiebel", "zwiebeln", "paprika", "tomate", "tomaten", "aubergine", "auberginen", "banane",
                      "bananen", "äpfel", "birne", "birnen", "beeren", "bohnen", "erbsen", "linsen", "kichererbsen", "pilze", "champignons",
                      "nudeln", "spaghetti", "eier", "suppe", "soße", "sauce", "reste"]
    static let das = ["brot", "fleisch", "filet", "hähnchen", "gemüse", "obst", "pesto", "würstchen", "brötchen"]
    /// So geht es nach dem Hauptwort weiter: „Reis vom Vortag“, „Milch (offen)“.
    private static let danach = ["vom", "von", "aus", "mit", "in", "im"]

    /// Satz vor dem Namen, z. B. „Das rettet deinen“ vor „Reis vom Vortag“.
    static func satz(_ name: String) -> String {
        let words = name.lowercased().split(separator: " ").map(String.init)
        // „Gekochter Reis“ müsste gebeugt werden, darum zählt nur ein Hauptwort an erster Stelle.
        guard let noun = words.first, words.count == 1 || danach.contains(words[1]) || words[1].hasPrefix("(") else { return T("result.saves") }
        if der.contains(where: { noun.hasSuffix($0) }) { return T("result.saves.der") }
        if die.contains(where: { noun.hasSuffix($0) }) { return T("result.saves.die") }
        if das.contains(where: { noun.hasSuffix($0) }) { return T("result.saves.das") }
        return T("result.saves")
    }
}

/// Welches Rezept rettet am meisten? Reihenfolge und Unterzeile der Rezepte.
enum RecipeOrder {
    /// Alles, was das Rezept von den vorhandenen Sachen nutzt, das Fälligste zuerst.
    static func used(_ idea: RecipeIdea, _ things: [Faellig]) -> [Faellig] {
        things.filter { thing in idea.uses.contains { Pantry.matches($0, thing.name) } }.sorted { $0.days < $1.days }
    }

    /// Was davon in höchstens zwei Tagen weg muss.
    static func rescued(_ idea: RecipeIdea, _ things: [Faellig]) -> [Faellig] {
        used(idea, things).filter { $0.days <= 2 }
    }

    /// Eine Zutat des Rezepts mit ihrem Platz in `uses` (dort hängt die Menge) und ihren Tagen, falls sie im Kühlschrank ist.
    struct Use: Equatable {
        let index: Int
        let name: String
        let days: Int?
    }

    /// Zutaten eines Rezepts nach Frist, das Fälligste zuerst; ohne Frist zuletzt, sonst wie geliefert.
    static func usesByDays(_ idea: RecipeIdea, _ things: [Faellig]) -> [Use] {
        idea.uses.enumerated().map { index, name in
            Use(index: index, name: name, days: things.filter { Pantry.matches(name, $0.name) }.map(\.days).min())
        }
        .sorted { a, b in
            let daysA = a.days ?? Int.max, daysB = b.days ?? Int.max
            return daysA == daysB ? a.index < b.index : daysA < daysB
        }
    }

    /// Fälligste Zutat zuerst, dann „alles da“ vor „fehlt“, sonst wie geliefert.
    static func sorted(_ ideas: [RecipeIdea], _ things: [Faellig]) -> [RecipeIdea] {
        ideas.enumerated().sorted { a, b in
            let daysA = used(a.element, things).first?.days ?? Int.max, daysB = used(b.element, things).first?.days ?? Int.max
            if daysA != daysB { return daysA < daysB }
            if a.element.missing.count != b.element.missing.count { return a.element.missing.count < b.element.missing.count }
            return a.offset < b.offset
        }
        .map(\.element)
    }

    /// „20 Min, rettet Reis vom Vortag, Nudeln fehlen“.
    static func line(_ idea: RecipeIdea, _ things: [Faellig], namesRescued: Bool = true) -> String {
        var parts = [T("recipe.minutes", idea.minutes)]
        let names = rescued(idea, things).map(\.name)
        if namesRescued, !names.isEmpty { parts.append(T("recipe.rescues", names.formatted(.list(type: .and)))) }
        if !idea.missing.isEmpty {
            let missing = idea.missing.formatted(.list(type: .and))
            parts.append(T(idea.missing.count == 1 ? "recipe.missing.one" : "recipe.missing", missing))
        } else if parts.count == 1 {
            parts.append(T("recipe.allThere"))
        }
        return parts.joined(separator: ", ")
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

/// Mitgeliefertes Foto zu einer Gerichtsart. Es zeigt nie das eigene Essen und steht in der App immer mit „Beispielbild“.
/// Nur bei klarer Übereinstimmung: Im Zweifel `nil`, dann bleibt das Rezept ohne Bild.
enum Beispielbild {
    static func datei(_ idea: RecipeIdea) -> String? {
        let titel = Pantry.normalized(idea.title)
        let teile = ([idea.title] + idea.uses + idea.missing).map { Pantry.normalized($0) }
        func imTitel(_ words: [String]) -> Bool { words.contains { titel.contains(Pantry.normalized($0)) } }
        func drin(_ words: [String]) -> Bool {
            words.contains { word in teile.contains { AllergyCheck.containsWord($0, Pantry.normalized(word)) } }
        }
        // Die Bilder zeigen echtes Ei, Hackfleisch oder Käse.
        if drin(["vegan", "pflanzlich", "plant-based", "seitan", "tofu"]) { return nil }
        let ei = drin(["ei", "egg"])
        if imTitel(["spaghetti", "bolognese"]) {
            return drin(["hackfleisch", "rinderhack", "hacksoße", "bolognese", "ground meat", "ground beef", "minced meat", "minced beef"])
                ? "beispiel-nudeln" : nil
        }
        // Auf den übrigen Bildern ist weder Fleisch noch Fisch.
        if drin(DietCheck.meatFish) { return nil }
        if imTitel(["gebratener reis", "reispfanne", "fried rice"]) {
            if ei { return "beispiel-reis" }
            // Auf dem Bild ohne Ei liegen Mais, Zucchini, Karotten und Paprika; zwei der ersten drei müssen im Rezept stehen.
            let gemuese: [[String]] = [["mais", "corn"], ["zucchini"], ["möhre", "karotte", "carrot"]]
            return gemuese.filter { drin($0) }.count >= 2 ? "beispiel-reis-gemuese" : nil
        }
        if imTitel(["omelett", "omelet"]) { return drin(["spinat", "spinach"]) && drin(["tomate", "tomato"]) ? "beispiel-omelett" : nil }
        if imTitel(["curry"]) { return drin(["kichererbse", "chickpea"]) ? "beispiel-curry" : nil }
        if imTitel(["salat", "salad"]) { return ei && drin(["grünkohl", "kale"]) ? "beispiel-salat" : nil }
        if titel.hasPrefix("spiegelei") || titel.hasPrefix("fried egg") {
            return idea.uses.count + idea.missing.count <= 2 ? "beispiel-eier" : nil
        }
        return nil
    }
}

enum LocalMoney {
    /// Betrag in der Währung des iPhones, ohne Nachkommastellen ("ca. 12 €").
    static func local(_ value: Double) -> String {
        value.formatted(.currency(code: Locale.current.currency?.identifier ?? "EUR").precision(.fractionLength(0)))
    }
}
