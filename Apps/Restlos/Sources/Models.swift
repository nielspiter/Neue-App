import Foundation
import SwiftData
import UserNotifications
import PhotoCore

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
    /// Tierische Zutaten laut KI (Proxy `animal_products`): zweite Prüfung neben den Suchwörtern (DietCheck).
    var animalProducts: [String] = []
    /// Allergene laut KI (Proxy `allergens`, Werte wie in `AllergyCheck.selectable`): zweites Netz neben den
    /// Suchwörtern, das in jeder Sprache gilt (AllergyCheck).
    var allergens: [String] = []
    /// Stand `allergens` gar nicht in der Antwort (älterer Proxy, gespeicherte alte Rezepte)? Dann heißt eine leere
    /// Liste nicht „keine Allergene“, sondern „nicht gemeldet“ (AllergyCheck.isLimited). Selbst gebaute Rezepte: gemeldet.
    var allergensMissing: Bool = false
    /// Lauf 11 (AA1): Stand `animal_products` gar nicht in der Antwort? Dann prüft nur die Suchwortliste die Ernährung
    /// (DietCheck.isLimited, Hinweis wie bei den Allergien). Selbst gebaute Rezepte: gemeldet.
    var animalProductsMissing: Bool = false

    enum CodingKeys: String, CodingKey {
        case title, minutes, difficulty, servings, uses, missing, steps, kcalPerServing = "kcal_per_serving"
        case animalProducts = "animal_products"
        case allergens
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

extension RecipeIdea {
    /// Eigene Lese-Regel in einer Erweiterung, damit der einfache Aufbau `RecipeIdea(title:…)` erhalten bleibt.
    /// Ältere gespeicherte Rezepte ohne `animal_products` oder `allergens` bleiben lesbar. `allergens` wird tolerant
    /// gelesen: Liste oder ein Text mit Kommas, andere Schreibweisen („milk“) umgedeutet, Unbekanntes weggelassen.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        title = try c.decode(String.self, forKey: .title)
        minutes = (try? c.decode(Int.self, forKey: .minutes)) ?? 0
        difficulty = (try? c.decode(String.self, forKey: .difficulty)) ?? "medium"
        servings = (try? c.decode(Int.self, forKey: .servings)) ?? 2
        uses = (try? c.decode([String].self, forKey: .uses)) ?? []
        missing = (try? c.decode([String].self, forKey: .missing)) ?? []
        steps = (try? c.decode([String].self, forKey: .steps)) ?? []
        kcalPerServing = (try? c.decode(Int.self, forKey: .kcalPerServing)) ?? 0
        if let animal = try? c.decode([String].self, forKey: .animalProducts) {
            animalProducts = animal
            animalProductsMissing = false
        } else {
            animalProducts = []
            animalProductsMissing = true
        }
        var reported: [String] = []
        var readable = false
        if let list = try? c.decode([String].self, forKey: .allergens) {
            reported = list
            readable = true
        } else if let text = try? c.decode(String.self, forKey: .allergens) {
            for piece: Substring in text.split(separator: Character(",")) { reported.append(String(piece)) }
            readable = true
        }
        allergens = AllergyCheck.allergenKeys(reported)
        allergensMissing = !readable
    }

    /// Eigene Schreib-Regel: `allergens` nur, wenn die KI es gemeldet hat. So bleibt „nicht gemeldet“ auch nach dem
    /// Speichern erhalten (sonst stünde eine leere Liste da und das Rezept gälte als geprüft).
    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(title, forKey: .title)
        try c.encode(minutes, forKey: .minutes)
        try c.encode(difficulty, forKey: .difficulty)
        try c.encode(servings, forKey: .servings)
        try c.encode(uses, forKey: .uses)
        try c.encode(missing, forKey: .missing)
        try c.encode(steps, forKey: .steps)
        try c.encode(kcalPerServing, forKey: .kcalPerServing)
        // Lauf 11 (AA1): wie `allergens` nur, wenn die KI es gemeldet hat; sonst gälte das Rezept nach dem Speichern als geprüft.
        if !animalProductsMissing { try c.encode(animalProducts, forKey: .animalProducts) }
        if !allergensMissing { try c.encode(allergens, forKey: .allergens) }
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
    /// Sprache, in der die KI das Rezept geschrieben hat (Sprache des iPhones beim Speichern). Lauf 5, L9: Die Prüfung
    /// gespeicherter Rezepte nutzt die Suchwörter dieser Sprache, auch wenn das iPhone später anders eingestellt ist.
    /// Ältere Einträge ohne Angabe: aktuelle Sprache.
    var language: String? = nil
    /// Lauf 8 (E6-Rest): Wann der Nutzer das Rezept zum ersten Mal geöffnet hat. Gezeigte, nie geöffnete Vorschläge
    /// liegen auch unter „Rezepte“ (`RecipeStore.keep`), liefern aber keine Einkaufs-Vorschläge (`ShoppingSuggestions`).
    var openedAt: Date? = nil
    /// Lauf 8 (E12-Rest): Beim Kochen abgebuchte Vorräte (nach „Rückgängig“ weniger). Ältere Einträge ohne Angabe: Zahl
    /// der Zutaten wie bisher.
    var rescuedCount: Int? = nil

    init(idea: RecipeIdea, photo: Data?, language: String = AppLanguage.current) {
        self.title = idea.title
        self.ideaData = try? JSONEncoder().encode(idea)
        self.photo = photo
        self.language = language
    }

    var idea: RecipeIdea? {
        ideaData.flatMap { try? JSONDecoder().decode(RecipeIdea.self, from: $0) }
    }

    /// Sprache für Prüfung und Abgleich dieses Rezepts.
    var recipeLanguage: String { language ?? AppLanguage.current }

    /// Hinweise mit den heutigen Angaben, in der Sprache des Rezepts (`RecipeSafety.warnings`).
    func warnings(diet: String?, allergies: [String]) -> [String] {
        guard let idea else { return [] }
        return RecipeSafety.warnings(for: idea, diet: diet, allergies: allergies, language: recipeLanguage)
    }

    /// Lauf 13 (AC1): der eine Hinweis auf Karte und Start-Empfehlung (`RecipeSafety.note`), `nil`, wenn alles passt.
    func note(diet: String?, allergies: [String]) -> String? {
        guard let idea else { return nil }
        return RecipeSafety.note(for: idea, diet: diet, allergies: allergies, language: recipeLanguage)
    }

    /// Lauf 6 (Q8): Nach dem Kochen abbuchen, in der Sprache des Rezepts (`Pantry.usedBy`): „Pierś z kurczaka“ bucht den
    /// Vorrat „kurczak“ ab, auch wenn das iPhone inzwischen auf Englisch steht.
    func usedPantry(in open: [PantryItem]) -> [PantryItem] {
        guard let idea else { return [] }
        return Pantry.usedBy(idea, in: open, language: recipeLanguage)
    }

    /// Lauf 6 (Q8): Einkaufsliste ohne Grundvorrat, in der Sprache des Rezepts (`Staples.toBuy`).
    func toBuy(_ missing: [String], staples: [String]) -> [String] {
        Staples.toBuy(missing, staples: staples, language: recipeLanguage)
    }

    /// Lauf 8 (E12-Rest): „3 gerettet“ zählt die abgebuchten Vorräte, nicht die Zutaten des Rezepts. Ungekocht: 0.
    var rescuedItems: Int {
        guard cookedAt != nil else { return 0 }
        return rescuedCount ?? (idea?.uses.count ?? 0)
    }

    /// Summe der Zahlen auf den Rezeptkarten. Lauf 16 (F3): nicht mehr fürs Abzeichen; „gerettet“ auf „Gerettet“ und
    /// im Abzeichen zählt `Pantry.rescuedTotal` (auch von Hand als gegessen Abgehaktes).
    static func rescuedTotal(_ recipes: [SavedRecipe]) -> Int {
        recipes.reduce(0) { $0 + $1.rescuedItems }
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
    func daysLeft(now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Int {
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
        FoodWords.normalized(name)
    }

    /// Füllwörter in Zutatennamen, die beim Abgleich nicht zählen („Reis vom Vortag“ = „Reis“, „rote Zwiebel“ = „Zwiebeln“).
    static let fillerWords: Set<String> = Set([
        "vom", "von", "der", "die", "das", "dem", "den", "des", "ein", "eine", "einer", "eines", "und", "mit", "ohne", "aus", "im", "am",
        "zum", "zur", "für", "oder", "etwas", "rest", "reste", "vortag", "gestern", "frisch", "frische", "frischer", "frisches",
        "gekocht", "gekochte", "gekochter", "gekochtes", "gebraten", "gebratene", "gebratener", "gebratenes", "roh", "rohe", "klein",
        "kleine", "groß", "große", "großer", "halb", "halbe", "rot", "rote", "roter", "rotes", "grün", "grüne", "grüner", "gelb",
        "gelbe", "gelber", "weiß", "weiße", "weißer", "bio", "packung", "stück", "dose", "glas", "bund", "handvoll", "scheibe",
        "scheiben", "becher", "flasche", "beutel", "schale", "prise", "el", "tl", "gramm", "liter", "geöffnet", "offen",
        "angebrochen", "tk", "tiefgekühlt", "gerieben", "geriebener", "gehackt", "gehackte", "gewürfelt", "fein", "grob",
        // „green“ fehlt bewusst: „green onions“ sind Frühlingszwiebeln, „green pepper“ ist kein Pfeffer (otherThingWords).
        "of", "the", "and", "with", "fresh", "cooked", "leftover", "leftovers", "red", "yellow", "white", "small",
        "large", "big", "half", "pack", "can", "jar", "bunch", "slice", "slices", "cup", "cups", "opened", "chopped", "grated",
        "diced", "frozen", "raw", "some",
        // Lauf 5: Größe und Maße („Eier, Größe M“, „200 ml Milch“).
        "größe", "ml", "kg", "cl", "dl", "oz", "lb", "lbs", "tbsp", "tsp",
        // Verbindungswörter (fr, es, it, pt): „choux de Bruxelles“ → choux, bruxelles; was danach steht, prüft `matches`.
        "de", "di", "da", "do", "du", "del", "della",
        // Lauf 7 (S5): „ceci in scatola“, „garbanzos en lata“, „grão em lata“, „kikkererwten uit blik“.
        "in", "en", "em", "uit"
    ].map(FoodWords.normalized))

    /// Alle Wörter eines Namens; Bindestrich-Teile einzeln („Bio-Eier“ → bio, eier; „Feta-Käse“ → feta, kase).
    /// Bewusst als Schleife mit festen Typen: Die frühere Kette `flatMap { $0 }.flatMap { $0.split(separator: "-").map(String.init) }`
    /// wählte in Swift das alte `flatMap` und `String(describing:)`; dann war jeder Abschnitt ein einziges Wort
    /// („["reis", "vom", "vortag"]“), Füllwörter und Mehrzahl zählten nicht mehr (CI 52036221521, 25 rote Prüfungen).
    static func words(_ name: String) -> [String] {
        var result: [String] = []
        for segment: [String] in FoodWords.segments(name) {
            for word: String in segment {
                for piece: Substring in word.split(separator: Character("-")) where !piece.isEmpty {
                    result.append(String(piece))
                }
            }
        }
        return result
    }

    /// Wörter, die einen Namen ausmachen (ohne Füllwörter).
    static func keyWords(_ name: String) -> [String] {
        words(name).filter { $0.count >= 2 && !fillerWords.contains($0) }
    }

    /// „und“ in allen acht Sprachen: Ein Name mit „und“ nennt mehrere Dinge („Salz und Pfeffer“).
    static let conjunctions: Set<String> = ["und", "and", "et", "y", "e", "i", "en", "oraz", "ou", "or", "oder", "o", "u"]

    /// Oberbegriffe, die ein Name zusätzlich tragen darf („Feta-Käse“ = „Feta“, „cheddar cheese“ = „cheese“). Nur hinter
    /// einer Käsesorte: „cream cheese“ ist keine „cream“ (`isCheeseKind`).
    static let genericWords: Set<String> = ["kase", "cheese", "kaas", "fromage", "queso", "formaggio", "queijo", "ser"]

    /// Ist der Name eine Käsesorte („Feta“, „cheddar“)? Dieselben Wörter wie die Käse-Zeichnung (FoodArt, 8 Sprachen).
    static func isCheeseKind(_ words: [String]) -> Bool {
        let art: FoodArt? = FoodArt.match(words.joined(separator: " "))
        return art == .cheese || art == .feta
    }

    /// Beiwörter, die aus einer Zutat etwas anderes machen („Hafer Sahne“, „peanut butter“, „lait de coco“,
    /// „veganer Käse“): die Wortanfänge aus `exempt` und `markers` aller Sprachen, ohne „-frei“-Wörter.
    static let otherKindWords: [String] = {
        guard let data = FoodWordData.bundled else { return [] }
        var result = Set<String>()
        for language in data.lang.values {
            for (name, group) in language.groups where !AllergyCheck.wordOnly.contains(name) {
                for entry in (group.exempt ?? []) + (group.markers ?? []) {
                    let word = FoodWords.key(entry)
                    if word.contains(" ") || word.contains("-") { continue }
                    if ["frei", "free", "vrij"].contains(where: { word.contains($0) }) { continue }
                    if word.count >= 3 && !Pantry.fillerWords.contains(word) { result.insert(word) }
                }
            }
        }
        return result.sorted()
    }()

    static func hasConjunction(_ name: String) -> Bool {
        let all: [String] = words(name)
        return name.contains("&") || name.contains("+") || all.indices.contains { isConjunction(all, at: $0) }
    }

    /// Lauf 7 (S5): „en“ vor einem Zustandswort ist kein „und“ (nl), sondern „in“ (es, fr): „garbanzos en lata“.
    static func isConjunction(_ list: [String], at index: Int) -> Bool {
        guard conjunctions.contains(list[index]) else { return false }
        if index + 1 < list.count && stateWord(list[index + 1]) != nil { return false }
        return true
    }

    /// „Salz und Pfeffer“ → ["salz", "pfeffer"]: die einzelnen Dinge eines Namens (nur an „und“, „&“, „+“ getrennt).
    static func parts(_ name: String) -> [String] {
        var result: [String] = []
        for piece in name.split(whereSeparator: { $0 == "&" || $0 == "+" }) {
            var current: [String] = []
            let pieceWords: [String] = FoodWords.segments(String(piece)).reduce(into: []) { $0.append(contentsOf: $1) }
            for (index, word) in pieceWords.enumerated() {
                if isConjunction(pieceWords, at: index) {
                    if !current.isEmpty { result.append(current.joined(separator: " ")) }
                    current = []
                } else {
                    current.append(word)
                }
            }
            if !current.isEmpty { result.append(current.joined(separator: " ")) }
        }
        let useful = result.filter { !keyWords($0).isEmpty }
        return useful.isEmpty ? [name] : useful
    }

    /// Zusatzwörter, die aus einer Zutat ein anderes Ding machen: „sweet potatoes“ sind keine „potatoes“, „tomato paste“
    /// keine „tomatoes“, „chicken stock“ kein „chicken“, „pommes de terre“ keine „pommes“. Acht Sprachen.
    /// Lauf 6 (Q3): „green“, „doux“ und „semi“ stehen nicht mehr hier: „green apples“ sind Äpfel, „beurre doux“ ist Butter,
    /// „semi-skimmed milk“ ist Milch. Wo sie doch ein anderes Ding machen: `otherThingPairs` („green beans“, „piment doux“)
    /// und `otherThingByLanguage` (it „semi di zucca“). Lauf 6 (Q2): „Milch Schokolade“, „Paprika edelsüß“, „Knoblauch
    /// granuliert“, „passierte Tomaten“ sind etwas anderes.
    static let otherThingWords: Set<String> = Set([
        // Lauf 8 (P1-Rest): „bell“ steht nicht mehr hier: „bell peppers“ sind Paprika wie „red peppers“; das Gewürz „pepper“
        // trennt `isSpiceName`.
        "sweet", "spring", "ice", "sour", "paste", "sauce", "stock", "broth", "powder", "vinegar", "paper",
        "juice", "seed", "seeds", "puree", "extract",
        "süß", "süße", "süßer", "süßes", "sauer", "saure", "saurer", "saures", "brühe", "fond", "pulver", "essig", "soße",
        "mark", "eis", "saft", "kerne", "püree", "schokolade", "edelsüß", "rosenscharf", "granuliert", "granulierter",
        "passiert", "passierte", "passierter", "passiertes", "chocolade",
        "terre", "concentré", "bouillon", "poudre", "vinaigre", "glace", "douce", "jus", "graines", "purée", "coulis",
        "caldo", "salsa", "polvo", "vinagre", "dulce", "dulces", "helado", "concentrado", "zumo", "jugo", "semillas", "puré",
        "brodo", "concentrato", "dado", "polvere", "aceto", "dolce", "dolci", "gelato", "sugo", "passata", "succo",
        "estratto",
        "molho", "pó", "doce", "doces", "sorvete", "extrato", "polpa", "suco", "sumo", "sementes",
        "saus", "poeder", "azijn", "zoete", "zoet", "ijs", "lente", "sap", "pitten", "zaden", "concentraat",
        "koncentrat", "bulion", "sos", "proszek", "ocet", "słodkie", "słodki", "słodka", "lody", "przecier", "sok", "pestki",
        "nasiona", "rosół",
        // Prüfung Lauf 4: „pois chiches“, „chou-fleur“, „choux de Bruxelles“, „bread crumbs“, „potato starch“, „rice wine“,
        // „Sahne-Meerrettich“, „leche condensada“, „onion rings“, „milk chocolate“, „coffee cream“, „pommes frites“.
        "chiches", "fleur", "bruxelles", "crumbs", "starch", "stärke", "wine", "frito", "frita", "condensada", "condensado",
        "condensed", "condensata", "condensato", "rings", "chocolate", "chocolat", "coffee", "frites", "frits", "fries",
        "meerrettich",
        // Lauf 5 (L4): „pasta sfoglia“ (Blätterteig), „panna cotta“, „egg salad“, „potato chips“, „chicken nuggets“,
        // „corn flakes“, „rice pudding“, „lemon curd“, „œufs de lump“, „pain d'épices“, „mleko w proszku“.
        "sfoglia", "cotta", "salad", "chips", "nuggets", "flakes", "pudding", "curd", "lump", "épices", "proszku",
        // „kakao“ ist keine pflanzliche Ausnahme mehr (Kakaomilch ist Milch), „Kakao Milch“ bleibt trotzdem nicht „Milch“.
        "kakao"
    ].map(FoodWords.normalized))

    /// Zusatzwörter, die nur bei einem bestimmten Wort ein anderes Ding machen: „pan rallado“ ist Paniermehl, aber
    /// „queso rallado“ bleibt Käse. Form „kurzes Wort|Zusatzwort“, normalisiert. Lauf 5: „pane grattugiato“ ist
    /// Paniermehl, „parmigiano grattugiato“ bleibt Parmesan; „fruits de mer“ sind keine Früchte, „sel de mer“ bleibt Salz.
    static let otherThingPairs: Set<String> = ["pan|rallado", "pao|ralado", "pain|rape", "pane|grattugiato", "fruit|mer",
                                               "fruits|mer", "frutti|mare", "frutto|mare", "frutos|mar", "fruto|mar",
                                               // Lauf 6 (Q3): „green“ und „doux“ nur noch hier. Lauf 8 (P1-Rest): „green beans“
                                               // sind Bohnen wie deutsch „grüne Bohnen“ („grüne“ ist Füllwort).
                                               "onion|green", "onions|green", "pepper|green", "peppers|green",
                                               "tea|green", "piment|doux"]

    /// Lauf 6 (Q3): Zusatzwörter, die nur bei einem bestimmten Wort beschreiben, obwohl sie sonst ein eigenes Lebensmittel
    /// sind: Getreide beim Mehl („whole wheat flour“, „bread flour“, „harina de trigo“, „farine de blé“, „mąka pszenna“).
    /// Form „kurzes Wort|Zusatzwort“, normalisiert. „rice flour“ bleibt etwas anderes (Reis ist kein Weizen).
    /// Lauf 8 (P1-Rest): „brot|toast“ auch im zusammengesetzten Wort („Toastbrot“, `sharesBaseWord`).
    static let describingPairs: Set<String> = ["flour|wheat", "flour|bread", "harina|trigo", "farinha|trigo", "farine|ble",
                                               "maka|pszenna", "maka|pszenny", "farina|grano", "farina|frumento", "brot|toast"]

    /// Lauf 6 (Q3): Zusatzwörter, die nur in einer Sprache ein anderes Ding machen: it „semi“ sind Samen („semi di zucca“),
    /// en „semi-skimmed milk“ bleibt Milch.
    static let otherThingByLanguage: [String: Set<String>] = ["it": ["semi"]]

    /// Lauf 6 (Q2): Zustand einer Zutat. Getrocknet, aus der Dose, geräuchert und gemahlen ist etwas anderes als frisch:
    /// „dried basil“ bucht kein frisches Basilikum ab, „canned tomatoes“ keine Tomaten, „Ingwer gemahlen“ keinen Ingwer.
    /// Gleich nur bei gleichem Zustand („Dosentomaten“ und „Tomaten (Dose)“). Wörter normalisiert (ohne Akzente, ß als ss).
    /// Gemahlen zählt nicht bei Fleisch und Fisch („ground beef“ ist Hackfleisch vom Rind, `states`).
    static let stateGroups: [(String, [String])] = [
        ("dried", ["dried", "dry", "dehydrated", "trocken", "getrocknet", "getrocknete", "getrockneter", "getrocknetes",
                   "getrockneten", "seche", "sechee", "seches", "sechees", "sec", "secs", "seco", "seca", "secos", "secas",
                   "deshidratado", "deshidratada", "secco", "secca", "secchi", "secche", "essiccato", "essiccata", "essiccati",
                   "essiccate", "desidratado", "desidratada", "gedroogd", "gedroogde", "suszony", "suszona", "suszone",
                   "suszonych"]),
        ("canned", ["canned", "tinned", "can", "cans", "tin", "tins", "dose", "dosen", "konserve", "konserven", "conserve",
                    "conserva", "conservas", "lata", "latas", "enlatado", "enlatada", "enlatados", "enlatadas", "scatola",
                    "blik", "ingeblikt", "ingeblikte", "puszka", "puszki", "puszce", "puszek", "konserwowe", "konserwowy",
                    "konserwowa"]),
        ("smoked", ["smoked", "gerauchert", "geraucherte", "geraucherter", "gerauchertes", "geraucherten",
                    "fume", "fumee", "fumes", "fumees", "ahumado", "ahumada", "ahumados", "ahumadas", "affumicato",
                    "affumicata", "affumicati", "affumicate", "defumado", "defumada", "fumado", "fumada", "gerookt", "gerookte",
                    "wedzony", "wedzona", "wedzone", "wedzonych"]),
        ("ground", ["ground", "gemahlen", "gemahlene", "gemahlener", "gemahlenes", "moulu", "moulue", "moulus", "moulues",
                    "molido", "molida", "molidos", "molidas", "macinato", "macinata", "macinati", "macinate", "moido", "moida",
                    "gemalen", "mielony", "mielona", "mielone", "mielonych"])
    ]

    /// Lauf 6 (Q2): Vorsilben mit Zustand in deutschen und niederländischen Zusammensetzungen („Dosentomaten“,
    /// „Trockenhefe“, „Räucherlachs“). Sie stehen auch in `descriptivePrefixes`: „Dosentomaten“ = „Tomaten (Dose)“.
    static let statePrefixes: [(String, String)] = [("dosen", "canned"), ("trocken", "dried"), ("raucher", "smoked")]

    /// Zustand eines einzelnen Worts aus `stateGroups` (nur ganze Wörter, keine Vorsilben).
    static func stateWord(_ word: String) -> String? {
        for (state, list) in stateGroups where list.contains(word) { return state }
        return nil
    }

    /// Alle Zustände eines Namens („getrocknete Tomaten“ → dried; „Dosentomaten“ → canned). „Gemahlen“ bei Fleisch und
    /// Fisch fällt weg („ground beef“, „carne molida“, „mięso mielone“ sind Hackfleisch, kein Pulver).
    static func states(_ name: String, language: String) -> Set<String> {
        var result = Set<String>()
        for word: String in words(name) {
            if let state = stateWord(word) {
                result.insert(state)
                continue
            }
            guard joinedLanguages.contains(language) else { continue }
            for (prefix, state) in statePrefixes where word.hasPrefix(prefix) && word.count - prefix.count >= 3 {
                result.insert(state)
            }
        }
        if result.contains("ground") {
            let lexicon = FoodLexicon.forLanguage(language)
            let meat: Bool = ["meat", "fish"].contains { group in
                lexicon.scan(name, group: group, allergy: false).contains { !$0.exempted }
            }
            if meat { result.remove("ground") }
        }
        // Lauf 7 (S5): „dry white wine“, „vino blanco seco“, „vin blanc sec“ sind trockener Wein, nicht getrocknet.
        if result.contains("dried") && words(name).contains(where: { dryDrinkWords.contains($0) }) { result.remove("dried") }
        return result
    }

    /// Lauf 7 (S5): Getränke, bei denen „trocken“ (dry, seco, sec, secco) den Geschmack meint.
    static let dryDrinkWords: Set<String> = ["wine", "wein", "weisswein", "rotwein", "vin", "vino", "vinho", "wijn", "wino",
                                             "sherry", "vermouth", "wermut", "cider", "cidre", "sidra", "sekt"]

    /// Lauf 7 (S5, S6): Zustände, die eine Seite ohne Zustand nicht trennen, wenn nichts Gleiches da ist: „Kichererbsen“ und
    /// „Kichererbsen (Dose)“, „Speck“ und „Räucherspeck“, „Zimt“ und „gemahlener Zimt“. „Getrocknet“ trennt weiter
    /// („dried basil“ ist kein frisches Basilikum).
    static let bridgeableStates: Set<String> = ["canned", "smoked", "ground"]

    /// Passen die Zustände zweier Namen? Streng: gleich. Locker (`loose`): auch eine Seite ohne Zustand und die andere nur
    /// mit Zuständen aus `bridgeableStates`. Lauf 8 (U9): `oneWay` nur in eine Richtung: die zweite Seite (Grundvorrat)
    /// ohne Zustand deckt die erste mit Zustand („Pfeffer“ deckt „gemahlener Pfeffer“), nicht umgekehrt („Dosentomaten“
    /// im Grundvorrat streichen keine frischen Tomaten von der Einkaufsliste).
    static func statesFit(_ first: Set<String>, _ second: Set<String>, loose: Bool, oneWay: Bool = false) -> Bool {
        if first == second { return true }
        guard loose else { return false }
        if second.isEmpty { return first.isSubset(of: bridgeableStates) }
        if oneWay { return false }
        if first.isEmpty { return second.isSubset(of: bridgeableStates) }
        return false
    }

    /// Lauf 8 (U10): Gemüse, das gemahlen oder geräuchert ein Gewürz ist („Paprika geräuchert“, „Ingwer gemahlen“,
    /// „Knoblauch gemahlen“). Hier überbrückt `looseState` diese Zustände nicht: „Paprika“ im Rezept bucht nicht das
    /// Gewürz ab. „Zimt“ und „gemahlener Zimt“ bleiben gleich (nur Gewürz).
    static let freshAndSpiceWords: Set<String> = ["paprika", "paprikas", "ingwer", "ginger", "knoblauch", "garlic", "chili",
                                                  "chilis", "chilli", "chillies", "zwiebel", "zwiebeln", "onion", "onions",
                                                  "jengibre", "gengibre", "zenzero", "gember", "imbir", "ail", "ajo", "aglio",
                                                  "alho", "knoflook", "czosnek", "papryka", "pimiento", "peperoncino"]

    /// Sprachen, in denen Zusätze meist angehängt werden („Vollmilch“, „volle melk“ steht selten getrennt). In den
    /// übrigen Sprachen stehen Zusätze als eigenes Wort („egg salad“, „pasta sfoglia“): Dort zählt ein unbekanntes
    /// Zusatzwort als „anderes Ding“, außer es beschreibt nur (Lauf 5, L4).
    static let joinedLanguages: Set<String> = ["de", "nl"]

    /// Beschreibende Zusatzwörter (Farbe, Sorte, Herkunft, Zuschnitt, Zubereitung) in den Sprachen mit getrennten
    /// Wörtern: „olive oil“ ist Öl, „sea salt“ Salz, „chicken breast“ Hähnchen, „pechuga de pollo“ pollo, „lait entier“
    /// Milch, „pierś z kurczaka“ kurczak. Mehrzahl zählt mit („breasts“, `sameBaseWord`). Nicht dabei: „black“
    /// („black pepper“ ist nicht die Paprika „pepper“). Lauf 6 (Q2): Zustandswörter (getrocknet, Dose, gemahlen) stehen
    /// nicht mehr hier, sondern in `stateGroups`. Lauf 6 (Q3): „vegetable oil“, „caster sugar“, „mashed potatoes“,
    /// „beaten egg“, „roast chicken“, „day-old rice“, „stale bread“, „arroz blanco“, „ryż ugotowany“ und Ähnliches.
    static let descriptiveWords: [String] = [
        "whole", "baby", "cherry", "grape", "plum", "roma", "vine", "ripe", "medium", "extra", "virgin", "olive", "sea",
        "kosher", "minced", "sliced", "shredded", "crushed", "peeled", "boneless", "skinless", "breast", "thigh",
        "drumstick", "wing", "fillet", "filet", "loin", "clove", "sprig", "stalk", "leaf", "leaves", "floret", "head", "button",
        "free", "range", "organic", "unsalted", "salted", "plain", "natural", "greek", "firm", "silken", "mature", "aged",
        "light", "low", "fat", "skim", "skimmed", "semi", "full", "heavy", "double", "single", "brown", "long", "grain",
        "basmati", "jasmine", "arborio", "lean", "jumbo", "king", "tiger", "mini", "new",
        "young", "farm", "fried", "scrambled", "boiled", "hard", "poached", "chop", "chops", "belly", "shoulder", "leg", "all",
        "purpose", "dark",
        "vegetable", "sunflower", "rapeseed", "canola", "caster", "granulated", "mashed", "beaten", "whites", "whipping",
        "roast", "roasted", "day", "old", "stale", "sharp", "iceberg", "streaky", "green", "doux", "russet", "rotisserie",
        "buffalo", "self", "raising", "rising", "rasher", "rashers",
        // Lauf 8 (P1-Rest): „bell peppers“, „romaine lettuce“.
        "bell", "romaine",
        // Verneinung und Allergen: „leche sin lactosa“ ist Milch, „pasta senza glutine“ Nudeln.
        "sin", "sans", "senza", "sem", "bez", "without", "lactosa", "lactose", "lattosio", "laktozy", "gluten", "glutine",
        "glutenu",
        "brouillé", "brouillés", "dur", "durs", "poché", "pochés", "liquide", "épaisse", "fleurette", "rassis", "magret",
        "revueltos", "duro", "duros", "escalfado", "molde", "para", "montar", "cocinar",
        "sodo", "sode", "strapazzate", "cucina", "padano", "bollito",
        "mexidos", "estrelado", "francês",
        "twardo", "sadzone", "na", "ze", "włoskie",
        "frais", "fraîche", "entier", "entière", "demi", "écrémé", "rouge", "jaune", "vert", "verte", "blanc", "cerise",
        "paris", "râpé", "râpée", "haché", "hachée", "émincé", "cuit", "cuite", "fermier", "fermière", "plein", "air", "gros",
        "grosse", "petit", "petite", "moyen", "moyenne", "vierge", "mer", "fin", "fine", "nouvelle", "cuisse", "gousse",
        "feuille", "branche", "brin", "tranche", "morceau", "morceaux", "surgelé", "pelée", "nature",
        "grec", "grecque",
        "entera", "desnatada", "semidesnatada", "fresco", "fresca", "rojo", "roja", "verde", "amarillo", "amarilla",
        "rallado", "rallada", "picado", "picada", "troceado", "cocido", "cocida", "pechuga", "muslo", "contramuslo", "filete",
        "diente", "hoja", "rama", "loncha", "rodaja", "trozo", "grande", "pequeño", "pequeña", "mediano", "mediana", "virgen",
        "oliva", "marina", "ecológico", "ecológica", "pera", "maduro", "madura", "griego",
        "pelado", "blanco", "blanca", "morado", "morada", "triturado", "triturada",
        "intero", "intera", "scremato", "parzialmente", "freschi", "fresche", "rosso", "rossa", "rossi", "rosse", "verdi",
        "giallo", "gialla", "gialli", "gialle", "grattugiato", "grattugiata", "tritato", "tritata",
        "cotto", "petto", "coscia", "cosce", "filetto", "filetti", "spicchio", "spicchi", "foglia", "foglie", "rametto", "fetta",
        "fette", "pezzo", "pezzi", "ciliegino", "ciliegini", "pachino", "grandi", "piccolo", "piccola", "medio", "media",
        "vergine", "marino", "biologico", "biologica", "naturale", "greco", "pelati", "maturo", "matura",
        "inteiro", "inteira", "integral", "desnatado", "magro", "vermelho", "vermelha", "amarelo", "amarela", "ralado",
        "ralada", "peito", "coxa", "sobrecoxa", "filé", "dente", "folha", "ramo", "fatia", "pedaço",
        "cereja", "pequeno", "médio", "média", "virgem", "marinho", "cozido", "cozida", "orgânico", "orgânica", "caipira",
        "grego", "forma",
        "pierś", "piersi", "filety", "fileta", "udko", "udka", "udziec", "skrzydełka", "ząbki", "ząbek", "plastry", "kostka",
        "świeży", "świeże", "świeża", "czerwona", "czerwony", "czerwone", "zielona", "zielony", "zielone", "żółta", "żółty",
        "żółte", "tarty", "gotowane", "gotowany", "gotowana", "ugotowany", "ugotowana", "ugotowane", "duże", "duży", "duża",
        "małe", "mały", "mała", "ekologiczne", "wiejskie", "wiejski", "naturalny", "naturalne", "grecki"
    ].map(FoodWords.normalized)

    /// Beschreibt das Zusatzwort nur (`descriptiveWords`, auch in der Mehrzahl)?
    static func isDescriptive(_ word: String) -> Bool {
        descriptiveWords.contains { $0 == word || sameBaseWord($0, word) }
    }

    /// Beschreibende Vor- und Nachsilben in deutschen und niederländischen Zusammensetzungen: „Vollmilch“ ist Milch,
    /// „Knoblauchzehen“ sind Knoblauch, „Babyspinat“ ist Spinat. Nur diese; „Hafermilch“ bleibt etwas anderes.
    /// Lauf 4: „Salatgurke“ ist Gurke, „Hähnchenbrust“ Hähnchen, „Lauchstange“ Lauch, „Paprikaschoten“ Paprika.
    /// Lauf 6 (Q3): „Weizenmehl“ ist Mehl, „Rühreier“ Eier, „Basmatireis“ Reis, „Rinderhackfleisch“ Hackfleisch,
    /// „Pellkartoffeln“ Kartoffeln, „Gemüsezwiebel“ Zwiebel; „Dosentomaten“, „Trockenhefe“, „Räucherlachs“ nur bei gleichem
    /// Zustand (`statePrefixes`). Bewusst eine feste Liste statt „Grundwort am Ende“: „Süßkartoffeln“, „Milchreis“,
    /// „Frühlingszwiebeln“ bleiben etwas anderes. Normalisiert (ohne Umlaute).
    static let descriptivePrefixes = ["voll", "schlag", "baby", "blatt", "natur", "cherry", "salat", "weizen", "ruhr", "basmati",
                                      "jasmin", "rinder", "schweine", "pell", "gemuse", "dosen", "trocken", "raucher"]
    /// Lauf 8 (P1-Rest): „Hähnchenbrustfilet“ ist Hähnchen, „Speckwürfel“ Speck.
    static let descriptiveSuffixes = ["zehen", "zehe", "teentjes", "teentje", "teen", "brust", "filet", "stangen", "stange",
                                      "schoten", "schote", "schenkel", "keule", "koteletts", "kotelett", "brustfilet", "wurfel"]

    /// Paare, die nach den Mehrzahl-Regeln gleich aussähen, aber verschiedene Dinge sind (it „pesca“ Pfirsich, „pesce“ Fisch).
    /// pl „mak“ (Mohn) ist nicht „mąka“ (Mehl, ohne Akzent „maka“), obwohl „-a“ sonst der Wesfall ist („sera“).
    /// Lauf 8: „Eiswürfel“ sind kein „Eis“ (Nachsilbe „würfel“ wie „Speckwürfel“).
    /// Lauf 9 (W5): „Zuckerschoten“ sind Gemüse, kein Zucker („schoten“ beschreibt nur bei Paprika, Chili, Vanille).
    static let notSame: Set<String> = ["pesca|pesce", "pasta|paste", "pasta|pasto", "polpa|polpo", "mak|maka", "eis|eiswurfel",
                                       "zucker|zuckerschote", "zucker|zuckerschoten"]

    /// Lauf 6 (Q4): en „pepper“ allein ist das Gewürz („salt and pepper“, „1 tsp pepper“), „red peppers“ und „bell pepper“
    /// sind Paprika. Ein Name nur aus diesem Wort passt deshalb nur zu einem Namen, der ebenfalls nur so heißt.
    /// „red pepper“/„red peppers“ bleiben gleich (beide keine Gewürz-Namen).
    static let spiceOnlyNames: Set<String> = ["pepper"]

    /// Mengenwörter, die bei `isSpiceName` nicht zählen („1 tsp pepper“, „a pinch of pepper“).
    static let amountWords: Set<String> = ["tsp", "tbsp", "pinch", "of", "a", "some", "to", "taste"]

    /// Lauf 7 (S6): Wörter, die beim Gewürz nur die Sorte nennen („black pepper“, „ground white pepper“, „freshly cracked
    /// pepper“): weiterhin das Gewürz, nicht Paprika. „red“, „green“, „bell“ zählen nicht dazu.
    static let spiceWords: Set<String> = ["black", "white", "cracked", "freshly", "coarsely", "whole"]

    /// Ist der Name nur das Gewürz („pepper“)? Farb- und andere Füllwörter zählen mit: „red pepper“ ist kein Gewürz-Name.
    /// Lauf 7 (S6): Gewürzsorten (`spiceWords`) und Zustände („ground“) zählen nicht: „ground black pepper“ ist das Gewürz.
    static func isSpiceName(_ name: String) -> Bool {
        let all: [String] = words(name).filter { !amountWords.contains($0) && !spiceWords.contains($0) && stateWord($0) == nil }
        return all.count == 1 && spiceOnlyNames.contains(all[0])
    }

    /// Unregelmäßige Mehrzahl, die keine Endungsregel trifft (pl „jajko“/„jaja“). Alphabetisch sortiert, mit „|“.
    static let irregularSame: Set<String> = ["jaja|jajko", "jaja|jajka", "jajek|jajko", "jaj|jajko", "jaj|jajka",
                                             "marchew|marchewka", "marchew|marchewki"]

    /// Mehrzahl, die nur die Endung tauscht: (Endung Einzahl, Endung Mehrzahl, kürzester Wortstamm). Je Sprache, damit
    /// z. B. „pasta“/„paste“ nur im Italienischen gleich sein kann (englisch ist „paste“ etwas anderes).
    static func endingPairs(_ language: String) -> [(String, String, Int)] {
        switch language {
        // „fungo“/„funghi“, „albicocca“/„albicocche“: Mehrzahl mit h nach g und c.
        case "it": return [("o", "i", 3), ("a", "e", 3), ("e", "i", 3), ("o", "a", 3), ("go", "ghi", 2), ("co", "chi", 2),
                           ("ca", "che", 2), ("ga", "ghe", 2)]
        case "es": return [("z", "ces", 2)]
        case "pt": return [("ao", "oes", 1), ("ao", "aes", 1), ("ao", "aos", 1), ("l", "is", 3), ("m", "ns", 2)]
        case "en": return [("y", "ies", 2), ("f", "ves", 2), ("fe", "ves", 2)]
        case "fr": return [("al", "aux", 2)]
        case "pl":
            // Lauf 5 (L7): Wesfall „czosnek“/„czosnku“, „serek“/„serka“ („ząbki czosnku“).
            var pairs: [(String, String, Int)] = [("ek", "ki", 3), ("ek", "ku", 3), ("ek", "ka", 3)]
            let vowels: [String] = ["a", "o", "e", "y", "i"]
            for single: String in vowels {
                for plural: String in vowels where plural != single { pairs.append((single, plural, 3)) }
            }
            return pairs
        default: return []
        }
    }

    /// Mehrzahl-Endungen, die zusätzlich angehängt werden dürfen (nl „ui“/„uien“, „ei“/„eieren“; fr „chou“/„choux“;
    /// pl „pomidor“/„pomidory“). Lauf 5 (L7): pl Wesfall „-a“/„-u“ („z kurczaka“, „ser“/„sera“, „ryż“/„ryżu“).
    static func extraEndings(_ language: String, shortCount: Int) -> [String] {
        switch language {
        case "nl": return shortCount <= 2 ? ["en", "eren"] : ["eren"]
        case "fr": return ["x"]
        case "pl":
            if shortCount >= 4 { return ["y", "i", "e", "a", "u"] }
            return shortCount == 3 ? ["a", "u"] : []
        default: return []
        }
    }

    /// Gleiches Wort nach den Regeln für alle Sprachen: angehängte deutsche oder englische Endung.
    static func sameBaseWord(_ a: String, _ b: String) -> Bool {
        if a == b { return true }
        let (short, long) = a.count <= b.count ? (a, b) : (b, a)
        guard long.hasPrefix(short) else { return false }
        let rest = String(long.dropFirst(short.count))
        let endings = short.count <= 2 ? ["er", "ern"] : ["n", "en", "e", "s", "es", "er", "ern", "nen"]
        return endings.contains(rest)
    }

    static func sharesStem(_ a: String, _ b: String, language: String) -> Bool {
        for (single, plural, minimum) in endingPairs(language) {
            for (p, q) in [(a, b), (b, a)] where p.hasSuffix(single) && q.hasSuffix(plural) {
                let stemP = String(p.dropLast(single.count))
                let stemQ = String(q.dropLast(plural.count))
                if stemP == stemQ && stemP.count >= minimum { return true }
            }
        }
        return false
    }

    /// nl Mehrzahl mit verkürztem Doppellaut: „tomaat“/„tomaten“, „peer“/„peren“, „boon“/„bonen“.
    static func doubledVowelPlural(_ short: String, _ long: String) -> Bool {
        let letters: [Character] = Array(short)
        guard letters.count >= 4 else { return false }
        let last: Character = letters[letters.count - 1]
        let vowel: Character = letters[letters.count - 2]
        let vowels = "aeiouy"
        guard !vowels.contains(last), vowel == letters[letters.count - 3], vowels.contains(vowel) else { return false }
        return long == String(letters.dropLast(2)) + String(last) + "en"
    }

    /// Gleiches Wort, auch in der Mehrzahl („Ei“/„Eier“, „Tomate“/„Tomaten“, it „pomodoro“/„pomodori“, pt „pão“/„pães“),
    /// aber nie ein anderes Wort („Ei“/„Eis“). In de und nl auch mit beschreibender Vor- oder Nachsilbe („Vollmilch“).
    static func sameWord(_ a: String, _ b: String, language: String = "") -> Bool {
        if a == b { return true }
        let pair: String = a < b ? "\(a)|\(b)" : "\(b)|\(a)"
        if notSame.contains(pair) { return false }
        if irregularSame.contains(pair) { return true }
        if sameBaseWord(a, b) { return true }
        let (short, long) = a.count <= b.count ? (a, b) : (b, a)
        if long.hasPrefix(short), extraEndings(language, shortCount: short.count).contains(String(long.dropFirst(short.count))) {
            return true
        }
        if sharesStem(a, b, language: language) { return true }
        if language == "nl" && doubledVowelPlural(short, long) { return true }
        if language == "de" && sharesBaseWord(short, long) { return true }
        if language == "de" || language == "nl" {
            for prefix in descriptivePrefixes where long.hasPrefix(prefix) && long.count - prefix.count >= 3 {
                if sameBaseWord(short, String(long.dropFirst(prefix.count))) { return true }
            }
            for suffix in descriptiveSuffixes where long.hasSuffix(suffix) && long.count - suffix.count >= 3 {
                if sameBaseWord(short, String(long.dropLast(suffix.count))) { return true }
            }
        }
        return false
    }

    /// Lauf 8 (P1-Rest): Grundwörter, die am Ende eines deutschen Worts dasselbe Ding bleiben: „Toastbrot“ ist Brot,
    /// „Olivenöl“ Öl, „Kidneybohnen“ Bohnen, „Rotkohl“ Kohl, „Kochschinken“ Schinken, „Büffelmozzarella“ Mozzarella.
    /// Nur diese Wörter (normalisiert); „Süßkartoffeln“, „Frühlingszwiebeln“, „Milchreis“ bleiben etwas anderes.
    static let baseWords: Set<String> = ["brot", "ol", "bohne", "bohnen", "kohl", "schinken", "mozzarella", "speck", "essig", "zucker",
                                         "salz", "wein", "sahne", "nudel", "nudeln", "pilz", "pilze", "linse", "linsen", "wurst",
                                         "tomate", "tomaten", "mehl"]

    /// Lauf 8 (P1-Rest): Wortanfänge, die vor einem Grundwort ein anderes Ding machen („Blumenkohl“, „Rosenkohl“,
    /// „Grünkohl“, „Kaffeebohnen“, „Paniermehl“, „Johannisbrot“). Pflanzliche Wortanfänge („Kokosöl“, „Sojabohnen“) und
    /// Lebensmittel („Eiernudeln“, „Butterbohnen“) zählen ohnehin nicht (`sharesBaseWord`).
    static let baseWordBlock: [String] = ["kaffee", "kakao", "blumen", "rosen", "grun", "panier", "suss", "fruhling", "kondens",
                                          "kicher", "essig", "gewurz", "lauch", "johannis", "knoblauch", "sellerie", "vanille"]

    /// Lauf 8 (P1-Rest): Endet das längere deutsche Wort mit dem kürzeren als Grundwort („toastbrot“/„brot“)? Der Anfang
    /// hat mindestens drei Buchstaben, ist kein pflanzlicher oder anderer Wortanfang (`otherKindWords`, `baseWordBlock`)
    /// und kein eigenes Lebensmittel, außer er beschreibt nur (`describingPairs`, „brot|toast“).
    static func sharesBaseWord(_ short: String, _ long: String) -> Bool {
        guard long.count > short.count + 2, long.count >= 5 else { return false }
        let letters: [Character] = Array(long)
        for split in 3..<(letters.count - 1) {
            let head: String = String(letters[..<split])
            let tail: String = String(letters[split...])
            guard sameBaseWord(short, tail) else { continue }
            guard baseWords.contains(short) || baseWords.contains(tail) else { continue }
            if otherKindWords.contains(where: { head.hasPrefix($0) }) { continue }
            if baseWordBlock.contains(where: { head.hasPrefix($0) }) { continue }
            if FoodLexicon.forLanguage("de").isFoodWord(head) && !describingPairs.contains("\(short)|\(head)") { continue }
            return true
        }
        return false
    }

    /// Passt ein Rezept-Eintrag ("Eier") zu einem Vorrat ("Eier, Größe M")? Nur ganze Wörter: „Ei“ trifft weder
    /// „Reis“ noch „Weißwein“, „Milch“ nicht „Hafermilch“. Jedes Wort des kürzeren Namens muss im längeren stehen.
    /// Zusätzliche Wörter im längeren Namen dürfen nur beschreiben („Cherry-Tomaten“, „Hackfleisch gemischt“), nicht
    /// ein anderes Ding daraus machen: kein pflanzliches Beiwort („peanut butter“, „Hafer Sahne“, „lait de coco“), kein
    /// zweites Lebensmittel („rice noodles“), kein „und“ („Salz und Pfeffer“ ist nicht „Salz“).
    static func matches(_ use: String, _ item: String, language: String = AppLanguage.current) -> Bool {
        matches(use, item, language: language, looseState: false)
    }

    /// Lauf 7 (S5): `looseState` lässt eine Seite ohne Zustand zu einer mit Dose, geräuchert oder gemahlen passen
    /// (`statesFit`). Nur für das Abbuchen, wenn nichts Gleiches da ist (`usedBy`), und für den Grundvorrat.
    static func matches(_ use: String, _ item: String, language: String, looseState: Bool, oneWay: Bool = false) -> Bool {
        // Lauf 6 (Q2): Nur gleicher Zustand („dried basil“ ≠ „basil“, „Dosentomaten“ = „Tomaten (Dose)“). Die Zustandswörter
        // selbst zählen danach nicht mehr als Zusatzwort.
        let useStates: Set<String> = states(use, language: language)
        let itemStates: Set<String> = states(item, language: language)
        guard statesFit(useStates, itemStates, loose: looseState, oneWay: oneWay) else { return false }
        // Lauf 8 (U10): Gemahlen oder geräuchert macht aus Paprika, Ingwer, Knoblauch ein Gewürz: nicht überbrücken.
        let spiceStates: Set<String> = ["ground", "smoked"]
        if useStates != itemStates && !useStates.symmetricDifference(itemStates).isDisjoint(with: spiceStates) {
            let names: [String] = keyWords(use) + keyWords(item)
            if names.contains(where: { freshAndSpiceWords.contains($0) }) { return false }
        }
        // Lauf 6 (Q4): „pepper“ (Gewürz) nur zu „pepper“, nie zu „red peppers“.
        let useIsSpice: Bool = isSpiceName(use)
        guard useIsSpice == isSpiceName(item) else { return false }
        // Lauf 7 (S6): „pepper“ und „black pepper“ sind dasselbe Gewürz.
        if useIsSpice { return true }
        let a: [String] = keyWords(use).filter { stateWord($0) == nil }
        let b: [String] = keyWords(item).filter { stateWord($0) == nil }
        guard !a.isEmpty, !b.isEmpty else { return false }
        let (short, long) = a.count <= b.count ? (a, b) : (b, a)
        guard short.allSatisfy({ word in long.contains { sameWord(word, $0, language: language) } }) else { return false }
        if hasConjunction(use) || hasConjunction(item) {
            return long.allSatisfy { word in short.contains { sameWord(word, $0, language: language) } }
        }
        let extra = long.filter { word in !short.contains { sameWord($0, word, language: language) } }
        guard !extra.isEmpty else { return true }
        let lexicon = FoodLexicon.forLanguage(language)
        let onlyGeneric = short.allSatisfy { genericWords.contains($0) }
        let separate: Bool = !joinedLanguages.contains(language)
        for word in extra {
            if otherThingWords.contains(word) || otherThingWords.contains(where: { sameBaseWord($0, word) }) { return false }
            if otherThingByLanguage[language]?.contains(word) == true { return false }
            if short.contains(where: { otherThingPairs.contains("\($0)|\(word)") }) { return false }
            if short.contains(where: { describingPairs.contains("\($0)|\(word)") }) { continue }
            if otherKindWords.contains(where: { word.hasPrefix($0) }) { return false }
            // „Käse“ hinter einer Käsesorte beschreibt nur („Feta-Käse“); hinter etwas anderem macht es ein anderes Ding
            // („cream cheese“ ist Frischkäse, keine Sahne).
            if genericWords.contains(word) {
                if !onlyGeneric && !isCheeseKind(short) { return false }
                continue
            }
            if onlyGeneric {
                // „cheese“ und „cheddar cheese“: Die Käsesorte beschreibt. Ein anderes Lebensmittel davor nicht:
                // „cream cheese“ ist Frischkäse (Lauf 5, L4). Andere Wörter („queso de cabra“) nennen die Sorte.
                if lexicon.isFoodWord(word) && !isCheeseKind([word]) { return false }
                continue
            }
            if lexicon.isFoodWord(word) { return false }
            // Getrennte Wörter (en, fr, es, it, pt, pl): Ein unbekanntes Zusatzwort macht meist ein anderes Ding
            // („egg salad“, „pasta sfoglia“, „cebula dymka“), außer es beschreibt nur („olive oil“, „chicken breast“).
            if separate && !isDescriptive(word) { return false }
        }
        return true
    }

    /// „Rückgängig“ nach dem Kochen, einzeln: nur dieses Ding ist wieder offen. Zurück kommt, was weiter verbraucht bleibt.
    static func putBack(_ item: PantryItem, from used: [PantryItem]) -> [PantryItem] {
        item.usedAt = nil
        return used.filter { $0 !== item }
    }

    /// Was ein gekochtes Rezept aus dem Vorrat verbraucht: offene Dinge, die zu einer Zutat des Rezepts passen.
    /// Eine Rezept-Zutat mit „und“ nennt mehrere Dinge: „Erbsen und Möhren“ bucht beide ab, „Salz & Pfeffer“ das Salz.
    /// Lauf 7 (S5): Je Zutat zuerst gleicher Zustand; nur wenn nichts Gleiches offen ist, auch Dose, geräuchert, gemahlen
    /// gegen ohne Zustand („Kichererbsen“ bucht „Kichererbsen (Dose)“, „1 Dose Kichererbsen“ bucht „Kichererbsen“).
    /// [Tomaten, Tomaten (Dose)] und „Tomaten“: nur die frischen. „dried basil“ bucht nie frisches Basilikum.
    static func usedBy(_ idea: RecipeIdea, in open: [PantryItem], language: String = AppLanguage.current) -> [PantryItem] {
        let candidates: [PantryItem] = open.filter { $0.isOpen }
        var used: [PantryItem] = []
        for use: String in idea.uses {
            var found: [PantryItem] = candidates.filter { usesItem(use, $0.name, language: language, looseState: false) }
            if found.isEmpty {
                found = candidates.filter { usesItem(use, $0.name, language: language, looseState: true) }
            }
            for item: PantryItem in found where !used.contains(where: { $0 === item }) { used.append(item) }
        }
        return candidates.filter { item in used.contains { $0 === item } }
    }

    /// Passt eine Rezept-Zutat, auch eines ihrer Teile bei „und“, zu einem Namen im Vorrat?
    static func usesItem(_ use: String, _ item: String, language: String = AppLanguage.current) -> Bool {
        usesItem(use, item, language: language, looseState: false)
    }

    static func usesItem(_ use: String, _ item: String, language: String, looseState: Bool) -> Bool {
        if matches(use, item, language: language, looseState: looseState) { return true }
        guard hasConjunction(use) else { return false }
        return parts(use).contains { part in matches(part, item, language: language, looseState: looseState) }
    }

    /// Gruppe für von Hand ergänzte Dinge, damit z. B. Hähnchen die Warnung „zu verbrauchen bis“ bekommt.
    static func guessCategory(_ name: String, language: String = AppLanguage.current) -> String {
        let lexicon = FoodLexicon.forLanguage(language)
        func has(_ group: String) -> Bool { lexicon.scan(name, group: group, allergy: false).contains { !$0.exempted } }
        if has("meat") || has("fish") { return "meat_fish" }
        if has("lactose") { return "dairy" }
        // Lauf 8 (U3): Pflanzenmilch („Hafermilch“) bleibt „other“, obwohl Hafer jetzt als Gluten zählt.
        if lexicon.scan(name, group: "lactose", allergy: false).contains(where: { $0.exempted }) { return "other" }
        if has("gluten") { return "grains" }
        return "other"
    }

    /// Vorrat aus einem Foto übernehmen. Gleiche, noch offene Dinge werden nicht doppelt angelegt, sondern aufgefrischt.
    /// Lauf 16 (F2): Ist der alte Eintrag schon abgelaufen, gilt das neue Datum (das Foto zeigt frisch Gekauftes; vorher
    /// blieb der Eintrag mit `min` abgelaufen). Sonst bleibt das frühere, vorsichtigere Datum. `refreshed` zählt alle schon
    /// vorhandenen Dinge, `renewed` die davon, die ein neues Datum bekommen haben (für den ehrlichen Kartentext).
    /// Ausnahme Fleisch, Fisch, Geflügel, Hackfleisch (`meat_fish`): Das Foto kann auch das alte Stück zeigen. Es bleibt
    /// abgelaufen und steht in `unconfirmed`, bis der Nutzer „Neu gekauft“ tippt.
    static func merge(_ ingredients: [Ingredient], into open: [PantryItem], now: Date = .now, calendar: Calendar = TextLanguage.calendar)
        -> (new: [PantryItem], refreshed: Int, renewed: Int, unconfirmed: [Unconfirmed])
    {
        var created: [PantryItem] = []
        var refreshed = 0
        var renewed = 0
        var unconfirmed: [Unconfirmed] = []
        for ingredient in ingredients {
            let useBy = calendar.date(byAdding: .day, value: ingredient.useWithinDays, to: now) ?? now
            if let existing = open.first(where: { normalized($0.name) == normalized(ingredient.name) }) {
                if existing.daysLeft(now: now, calendar: calendar) < 0 {
                    let isMeat: Bool = existing.category == "meat_fish" || ingredient.category == "meat_fish"
                    if isMeat {
                        let isListed: Bool = unconfirmed.contains { $0.item === existing }
                        if !isListed { unconfirmed.append(Unconfirmed(item: existing, useBy: useBy)) }
                    } else {
                        existing.useBy = useBy
                        renewed += 1
                    }
                } else {
                    existing.useBy = min(existing.useBy, useBy)
                }
                if !ingredient.amount.isEmpty { existing.amount = ingredient.amount }
                refreshed += 1
            } else {
                created.append(PantryItem(name: ingredient.name, amount: ingredient.amount, category: ingredient.category,
                                          useBy: useBy, estValue: ingredient.estValue, addedAt: now))
            }
        }
        return (created, refreshed, renewed, unconfirmed)
    }

    /// Abgelaufenes Fleisch oder Fisch, das wieder auf einem Foto war. `useBy` gilt erst nach `confirm`.
    struct Unconfirmed: Identifiable {
        let item: PantryItem
        let useBy: Date
        var id: ObjectIdentifier { ObjectIdentifier(item) }

        func confirm() { item.useBy = useBy }
    }

    /// Lauf 16 (F2): Zweite Zeile der Karte nach „In den Vorrat“: ehrlich, was mit schon Vorhandenem passiert ist.
    /// `kept` = schon da, Datum unverändert (das frühere bleibt), `renewed` = war abgelaufen, hat das neue Datum.
    /// Nur Neues: leer (der Titel „3 Sachen im Vorrat“ sagt schon alles).
    static func mergeNote(new: Int, refreshed: Int, renewed: Int) -> String {
        guard refreshed > 0 else { return "" }
        let kept: Int = max(refreshed - renewed, 0)
        var parts: [String] = []
        if new > 0 { parts.append(new == 1 ? T("result.pantry.new.one") : T("result.pantry.new", new)) }
        if renewed > 0 { parts.append(renewed == 1 ? T("result.pantry.renewed.one") : T("result.pantry.renewed", renewed)) }
        if kept > 0 { parts.append(kept == 1 ? T("result.pantry.kept.one") : T("result.pantry.kept", kept)) }
        return parts.joined(separator: " ")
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

    /// Lauf 16 (F3): die eine Zählweise für „gerettet“: jedes verbrauchte Vorrats-Ding, ob beim Kochen abgebucht oder im
    /// Kühlschrank als gegessen abgehakt (passt zu „Lebensmittel gerettet“ und zum leeren Hinweis „Tippe … auf etwas, das
    /// du gegessen hast“). Große Zahl und Kapsel zählen davon den Monat (`RescueGoal.monthItems`), „Insgesamt“ und das
    /// Abzeichen „25 Lebensmittel gerettet“ alles (`Achievements.counts`). Getestet.
    static func isRescued(_ item: PantryItem) -> Bool { item.usedAt != nil }

    static func rescuedTotal(_ items: [PantryItem]) -> Int {
        items.filter(isRescued).count
    }

    static func balance(_ items: [PantryItem]) -> Balance {
        var b = Balance()
        for item in items {
            if isRescued(item) { b.usedCount += 1; b.usedValue += item.estValue }
            else if item.discardedAt != nil { b.wastedCount += 1; b.wastedValue += item.estValue }
        }
        return b
    }

    /// Minuten aus einem Kochschritt lesen ("8 Minuten braten" → 8), für den Timer. Bei einer Spanne der kürzere Wert
    /// („8–10 Min.“ → 8). Stunden zählen mit („1 Stunde 20 Minuten“ → 80). Kein Timer aus Wörtern, die nur so anfangen
    /// („5 minced cloves“, „2 Minzblätter“), und keiner aus Brüchen („1,5 Minuten“).
    static func timerMinutes(in step: String) -> Int? {
        // Zahl oder Spanne; davor keine Ziffer, kein Komma, kein Bruchstrich.
        let span: String = #"(?:\s*(?:-|–|—|bis zu|bis|oder|to|or|à|ou|a|al|o|do|lub|tot|of|até)\s*\d{1,3})?\s*"#
        let minuteWord: String = #"min(?:s|ut\p{L}*)?(?!\p{L})\.?"#
        let hourWord: String = #"(?:stunden?|std|hours?|hrs?|heures?|horas?|or[ae]|uur|uren|godzin\p{L}*|godz|h)(?!\p{L})\.?"#
        let minutes: String = #"(?i)(?<![\d.,/])(\d{1,3})"# + span + minuteWord
        let hours: String = #"(?i)(?<![\d.,/])(\d{1,2})"# + span + hourWord
        let hoursAndMinutes: String = #"(?i)(?<![\d.,/])(\d{1,2})\s*"# + hourWord + #"\s*(?:(?:und|and|et|y|e|en|i)\s+)?(\d{1,2})\s*"# + minuteWord
        let shortHours: String = #"(?i)(?<![\d.,/])(\d{1,2})\s*h\s*(\d{2})(?!\d)"#
        // Reihenfolge zählt bei gleichem Anfang: erst die genaueren Muster.
        let rules: [(pattern: String, factor: Int)] = [(hoursAndMinutes, 60), (shortHours, 60), (hours, 60), (minutes, 1)]
        var best: (start: Int, value: Int)?
        for rule in rules {
            guard let regex = try? NSRegularExpression(pattern: rule.pattern) else { continue }
            for match in regex.matches(in: step, range: NSRange(step.startIndex..., in: step)) {
                guard let range = Range(match.range(at: 1), in: step), let first = Int(step[range]) else { continue }
                var value: Int = first * rule.factor
                if match.numberOfRanges > 2, let extra = Range(match.range(at: 2), in: step) { value += Int(step[extra]) ?? 0 }
                guard value > 0, value <= 240 else { continue }
                if let current = best, match.range.location >= current.start { break }
                best = (start: match.range.location, value: value)
                break
            }
        }
        return best?.value
    }

    /// Geschätzter Wert dessen, was diese Woche verbraucht statt weggeworfen wurde.
    static func valueUsedThisWeek(_ items: [PantryItem], now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Double {
        items.reduce(0) { sum, item in
            guard let used = item.usedAt, calendar.isDate(used, equalTo: now, toGranularity: .weekOfYear) else { return sum }
            return sum + item.estValue
        }
    }

    /// Zeichen je Gruppe auf der Kiste (`GroupCrate`). Bewusst kein einzelnes Lebensmittel: Champignons sind keine Karotte.
    static func symbol(for category: String) -> String {
        switch category {
        case "produce": return "leaf.fill"
        case "dairy": return "drop.fill"
        case "meat_fish": return "fork.knife"
        case "grains": return "laurel.leading"
        default: return "basket.fill"
        }
    }

    /// Wie viele der bald fälligen Dinge ein Rezept verbraucht (für „rettet am meisten“).
    /// Lauf 22 (AD1): eine Zählweise für „Rettet n“ überall (Start-Streifen, Rezeptliste, Rezeptseite, Ergebnis):
    /// Zutaten des Rezepts, die etwas verbrauchen, das in den nächsten zwei Tagen weg muss (`urgentNames`). Vorher zählte
    /// der Streifen auf dem Start nur die Sachen seines Tages („Rettet 2“), die Rezeptliste alles Dringende („Rettet 3“).
    static func rescueCount(_ idea: RecipeIdea, urgent: [String], language: String = AppLanguage.current) -> Int {
        rescuedUses(idea, urgent: urgent, language: language).count
    }

    /// Lauf 22 (AD1): „Rettet n“ eines gemerkten Rezepts gegen den offenen Vorrat, in der Sprache des Rezepts. Eine
    /// Funktion für Start-Streifen, Rezeptliste und Rezeptseite.
    static func rescueCount(_ recipe: SavedRecipe, pantry: [PantryItem]) -> Int {
        guard let idea = recipe.idea else { return 0 }
        return rescueCount(idea, urgent: urgentNames(pantry), language: recipe.recipeLanguage)
    }

    /// Die Zutaten hinter `rescueCount` (für VoiceOver „Rettet Reis vom Vortag, Spinat und Feta“).
    static func rescuedUses(_ idea: RecipeIdea, urgent: [String], language: String = AppLanguage.current) -> [String] {
        idea.uses.filter { use in urgent.contains { usesItem(use, $0, language: language) } }
    }

    /// Was genau heute fällig ist („Heute: Spinat“). Abgelaufenes zählt nicht dazu, es steht eigens da (`expiredNames`).
    static func todayNames(_ open: [PantryItem], now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [String] {
        open.filter { $0.isOpen && $0.daysLeft(now: now, calendar: calendar) == 0 }
            .sorted { $0.useBy < $1.useBy }
            .map(\.name)
    }

    /// Was schon über dem Datum ist („abgelaufen: Reis“): erst ansehen, bevor man es isst.
    static func expiredNames(_ open: [PantryItem], now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [String] {
        open.filter { $0.isOpen && $0.daysLeft(now: now, calendar: calendar) < 0 }
            .sorted { $0.useBy < $1.useBy }
            .map(\.name)
    }

    /// Titel der Startseite: zuerst, was heute weg muss, Abgelaufenes eigens benannt, sonst was bald fällig ist.
    static func homeTitle(_ open: [PantryItem], now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> String {
        let items = open.filter(\.isOpen)
        if items.isEmpty { return T("home.title.empty") }
        let today = todayNames(items, now: now, calendar: calendar)
        let expired = expiredNames(items, now: now, calendar: calendar)
        if !today.isEmpty && !expired.isEmpty {
            return T("home.title.todayExpired", NameList.joined(today), NameList.joined(expired))
        }
        if !today.isEmpty { return T("home.title.today", NameList.joined(today)) }
        if !expired.isEmpty { return T("home.title.expired", NameList.joined(expired)) }
        let soon = urgentNames(items, now: now, calendar: calendar)
        if !soon.isEmpty { return T("home.title.soon", NameList.joined(soon)) }
        return T("home.title.fine")
    }

    /// Untertitel passend zum Titel: Bald Fälliges → „drei Rezepte, die das zuerst verbrauchen“; nur Abgelaufenes →
    /// erst ansehen (nicht „nichts muss weg“, das widerspräche „Abgelaufen: Reis“ darüber).
    static func homeSubtitle(_ open: [PantryItem], now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> String {
        let items = open.filter(\.isOpen)
        if items.isEmpty { return T("home.sub.empty") }
        if !urgentNames(items, now: now, calendar: calendar).isEmpty { return T("home.sub.cook") }
        if !expiredNames(items, now: now, calendar: calendar).isEmpty { return T("home.sub.expired") }
        return T("home.sub.fine")
    }

    /// Was in den nächsten zwei Tagen weg muss (heute bis übermorgen): geht als Hinweis an die KI und zählt für
    /// „rettet“. Abgelaufenes nicht: Erst ansehen, ob es noch gut ist, statt es der KI als Zutat zu empfehlen.
    static func urgentNames(_ open: [PantryItem], now: Date = .now, calendar: Calendar = TextLanguage.calendar, limit: Int = 6) -> [String] {
        Array(open.filter { $0.isOpen && (0...2).contains($0.daysLeft(now: now, calendar: calendar)) }
            .sorted { $0.useBy < $1.useBy }
            .prefix(limit)
            .map(\.name))
    }
}

extension Array where Element == RecipeIdea {
    /// Zuerst Rezepte, für die alles da ist; danach nach Anzahl fehlender Zutaten. Innerhalb der Gruppen steht oben,
    /// was am meisten bald Fälliges rettet (Soll: „rettet am meisten“ zuerst).
    func groupedByMissing(rescues: (RecipeIdea) -> Int = { _ in 0 }) -> (complete: [RecipeIdea], needsShopping: [RecipeIdea]) {
        let complete = filter { $0.missing.isEmpty }.sorted { rescues($0) > rescues($1) }
        let shopping = filter { !$0.missing.isEmpty }.sorted { a, b in
            let ra = rescues(a), rb = rescues(b)
            return ra != rb ? ra > rb : a.missing.count < b.missing.count
        }
        return (complete, shopping)
    }
}

enum LocalMoney {
    /// Betrag in der Währung des iPhones, ohne Nachkommastellen ("ca. 12 €").
    static func local(_ value: Double) -> String {
        value.formatted(.currency(code: Locale.current.currency?.identifier ?? "EUR").precision(.fractionLength(0))
            .locale(TextLanguage.numbers))
    }
}

extension Staples {
    /// Fehlende Zutaten ohne den Grundvorrat: Was man immer da hat, kommt nie auf die Einkaufsliste.
    /// „Salz und Pfeffer“ fällt nur weg, wenn beides zum Grundvorrat gehört.
    /// Lauf 7 (S6): Grundvorrat ohne Zustand deckt auch „gemahlener Pfeffer“, „ground black pepper“, „gemahlener Zimt“.
    /// Lauf 8 (U9): nur in diese Richtung: „Dosentomaten“, „Paprika geräuchert“, „Ingwer gemahlen“, „Räucherlachs“ im
    /// Grundvorrat streichen keine frischen Tomaten, roten Paprika, frischen Ingwer oder Lachs.
    /// Lauf 9 (W9): Gewürz-Namen sind in beide Richtungen gleich, gemahlen oder nicht: „Zimt gemahlen“ im Grundvorrat
    /// deckt „Zimt“, „Paprika“ deckt „Paprikapulver“ und umgekehrt. Frisches bleibt getrennt („rote Paprika“,
    /// „Paprikaschoten“, „Ingwer“), ebenso Geräuchertes („Paprika geräuchert“).
    /// Lauf 10 (X7): Fehlt bloßes „Paprika“ oder „2 Paprika“ (de, nl: das Gemüse), streicht es kein „Paprikapulver“ und kein
    /// „Paprika edelsüß“, nur derselbe bloße Name im Grundvorrat.
    static func toBuy(_ missing: [String], staples: [String], language: String = AppLanguage.current) -> [String] {
        missing.filter { name in
            !Pantry.parts(name).allSatisfy { part in
                let kind: String? = missingSpiceKind(part, language: language)
                let fresh: Bool = kind == nil && Pantry.keyWords(part).contains { word in
                    Pantry.freshAndSpiceWords.contains { word.hasPrefix($0) }
                }
                return staples.contains { staple in
                    let stapleKind: String? = spiceKind(staple, language: language)
                    // Gewürz im Grundvorrat („Paprika“) streicht nichts Frisches („rote Paprika“, „Paprikaschoten“).
                    // Lauf 11 (AA7): auch kein bloßes „Paprika“ / „2 Paprika“ (de, nl das Gemüse), selbst wenn der
                    // Grundvorrat genauso heißt; gleich ist es nur mit Gewürz-Hinweis („1 TL Paprika“, dann `kind`).
                    if fresh && stapleKind != nil { return false }
                    if Pantry.matches(part, staple, language: language, looseState: true, oneWay: true) { return true }
                    guard let kind else { return false }
                    return stapleKind == kind
                }
            }
        }
    }

    /// Lauf 9 (W9): Reine Gewürze (normalisiert); Nebenformen zeigen auf denselben Namen („muskatnuss“ → „muskat“).
    static let spiceNames: [String: String] = [
        "zimt": "zimt", "muskat": "muskat", "muskatnuss": "muskat", "kreuzkummel": "kreuzkummel", "kummel": "kummel",
        "kurkuma": "kurkuma", "kardamom": "kardamom", "nelken": "nelken", "gewurznelken": "nelken", "piment": "piment",
        "pfeffer": "pfeffer", "paprika": "paprika", "cinnamon": "cinnamon", "nutmeg": "nutmeg", "cumin": "cumin",
        "turmeric": "turmeric", "cardamom": "cardamom", "cloves": "cloves", "allspice": "allspice", "caraway": "caraway",
        "paprikapulver": "paprika", "zimtpulver": "zimt", "kurkumapulver": "kurkuma", "cannelle": "cannelle",
        "muscade": "muscade", "curcuma": "curcuma", "canela": "canela", "comino": "comino", "cannella": "cannella",
        "cumino": "cumino", "cominho": "cominho", "kaneel": "kaneel", "komijn": "komijn", "nootmuskaat": "nootmuskaat",
        "cynamon": "cynamon", "kmin": "kmin", "kardamon": "kardamon", "pimenton": "paprika", "pepper": "pepper",
        // Lauf 11 (AA7): nl „paprikapoeder“ deckt „1 tl paprika“.
        "paprikapoeder": "paprika", "kaneelpoeder": "kaneel", "kurkumapoeder": "kurkuma"
    ]

    /// Lauf 9 (W9): Wörter, die beim Gewürz nur Menge oder Form nennen („1 TL Zimt“, „Paprika edelsüß“, „paprika powder“).
    static let spiceExtraWords: Set<String> = ["el", "tl", "msp", "prise", "etwas", "pulver", "powder", "edelsuss", "rosenscharf",
                                               "tsp", "tbsp", "pinch", "of", "a", "some", "poeder"]

    /// Lauf 9 (W9): Welches Gewürz nennt der Name? Nur ein Gewürzwort, sonst höchstens Menge, Sorte („black“) und gemahlen;
    /// „rote Paprika“, „Paprikaschoten“ und „Paprika geräuchert“ sind kein Gewürz-Name (nil).
    static func spiceKind(_ name: String, language: String) -> String? {
        let states: Set<String> = Pantry.states(name, language: language)
        let allowed: Set<String> = ["ground"]
        guard states.isSubset(of: allowed) else { return nil }
        var rest: [String] = []
        for word: String in Pantry.words(name) {
            if Pantry.stateWord(word) != nil || spiceExtraWords.contains(word) || Pantry.spiceWords.contains(word) { continue }
            rest.append(word)
        }
        guard rest.count == 1 else { return nil }
        return spiceNames[rest[0]]
    }

    /// Lauf 10 (X7): Gewürz-Namen, die allein auch Gemüse heißen (de, nl „Paprika“, „2 Paprika“ = Schoten).
    static let ambiguousSpices: Set<String> = ["paprika"]

    /// Lauf 10 (X7): Wörter, die ein mehrdeutiges Gewürz als Gewürz ausweisen („1 TL Paprika“, „Paprika edelsüß“).
    static let spiceHintWords: Set<String> = ["el", "tl", "msp", "prise", "pulver", "edelsuss", "rosenscharf", "powder", "tsp",
                                              "tbsp", "pinch", "poeder"]

    /// Lauf 10 (X7): Gewürz einer fehlenden Zutat. Auf Deutsch und Niederländisch ist bloßes „Paprika“ das Gemüse: Nur mit
    /// Menge, „Pulver“, „edelsüß“ oder „gemahlen“ streicht es ein Gewürz im Grundvorrat („Paprikapulver“). Im Grundvorrat
    /// selbst bleibt „Paprika“ das Gewürz (`spiceKind`).
    static func missingSpiceKind(_ name: String, language: String) -> String? {
        guard let kind: String = spiceKind(name, language: language) else { return nil }
        guard language == "de" || language == "nl" else { return kind }
        var rest: [String] = []
        for word: String in Pantry.words(name) {
            if Pantry.stateWord(word) != nil || spiceExtraWords.contains(word) || Pantry.spiceWords.contains(word) { continue }
            rest.append(word)
        }
        guard let first: String = rest.first, ambiguousSpices.contains(first) else { return kind }
        if Pantry.states(name, language: language).contains("ground") { return kind }
        if Pantry.words(name).contains(where: { spiceHintWords.contains($0) }) { return kind }
        return nil
    }
}

/// Schlüssel der eigenen Einstellungen (ohne Bindung an den Hauptfaden, damit auch Tests sie lesen können).
enum RestlosKeys {
    /// Erinnerungen an (Abendessen und bald Fälliges).
    static let reminder = "restlos.reminder"
    /// FM3: Reste-Ziel pro Woche (Profil). 0 = nicht gewählt.
    static let weeklyGoal = "restlos.goal.weekly"
}

/// Der Speicher der App: dieselben Modelle in der App (`RestlosApp`) und in den Tests.
enum RestlosStore {
    static var models: [any PersistentModel.Type] { RestlosSchemaV1.models }

    /// Lauf 13: Speicher mit Fassungsnummer (`RestlosSchemaV1`) und Umzugsplan (`RestlosMigrationPlan`), damit künftige
    /// Updates die Daten Schritt für Schritt umziehen statt sie nicht mehr zu öffnen.
    static var schema: Schema { Schema(versionedSchema: RestlosSchemaV1.self) }

    /// Speicher der App. Ein Speicher mit einem älteren Modell (etwa ohne `language`, `openedAt`, `rescuedCount`) passt zu
    /// keiner Fassung im Plan: Dann öffnet er wie bisher ohne Plan (leichter Umzug durch SwiftData), und nur wenn auch das
    /// scheitert, startet die App mit einem leeren Speicher im Arbeitsspeicher (die Datei bleibt unberührt liegen).
    static func makeContainer() -> ModelContainer {
        open().container
    }

    /// Lauf 16 (F8): Speicher und ob er nur im Arbeitsspeicher liegt. Dann zeigt die App oben einen Hinweis
    /// (`StoreWarning`): Neues wird nicht gespeichert und ist nach dem Schließen weg. Vorher lief sie still weiter.
    struct Opening {
        let container: ModelContainer
        let temporary: Bool
    }

    static func open() -> Opening {
        let current: Schema = RestlosStore.schema
        return open(attempts: [
            { try ModelContainer(for: current, migrationPlan: RestlosMigrationPlan.self, configurations: ModelConfiguration(schema: current)) },
            { try ModelContainer(for: current, configurations: ModelConfiguration(schema: current)) }
        ], fallback: {
            try ModelContainer(for: current, configurations: ModelConfiguration(schema: current, isStoredInMemoryOnly: true))
        })
    }

    /// Der erste Versuch, der klappt; klappt keiner, der Ersatz im Arbeitsspeicher mit `temporary == true`. Getestet.
    static func open(attempts: [() throws -> ModelContainer], fallback: () throws -> ModelContainer) -> Opening {
        for attempt in attempts {
            if let container = try? attempt() { return Opening(container: container, temporary: false) }
        }
        do {
            return Opening(container: try fallback(), temporary: true)
        } catch {
            fatalError("Speicher nicht verfügbar: \(error)")
        }
    }
}

/// Lauf 13: Fassung 1 des Speichers, genau die Modelle von heute (Namen unverändert). Ändert ein Update die Modelle,
/// kommt eine `RestlosSchemaV2` mit eigenen Modelltypen dazu und in `RestlosMigrationPlan` eine Umzugsstufe von 1 auf 2.
enum RestlosSchemaV1: VersionedSchema {
    static var versionIdentifier: Schema.Version { Schema.Version(1, 0, 0) }
    static var models: [any PersistentModel.Type] { [SavedRecipe.self, PantryItem.self, ShoppingItem.self] }
}

/// Lauf 13: Umzugsplan. Heute nur Fassung 1, noch keine Stufe.
enum RestlosMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] { [RestlosSchemaV1.self] }
    static var stages: [MigrationStage] { [] }
}

/// Rezepte einer Auswertung behalten, ohne sie doppelt anzulegen.
enum RecipeStore {
    /// Legt die Rezepte an, die noch nicht offen (ungekocht) gespeichert sind. Gibt jedes Rezept mit seinem Eintrag zurück.
    /// Lauf 5, L6: je ganzem Rezept, nicht je Titel. Zwei Vorschläge „Gemüsepfanne“ mit anderen Zutaten bekommen zwei
    /// Einträge; früher bekam der zweite den Eintrag des ersten und ging verloren.
    /// Leer, wenn sich nichts sichern ließ: Dann ist nichts angelegt. `write` nur für Tests.
    @discardableResult
    static func keep(_ ideas: [RecipeIdea], photo: Data?, in context: ModelContext,
                     by write: ((ModelContext) throws -> Void)? = nil) -> [RecipeIdea: SavedRecipe] {
        var result: [RecipeIdea: SavedRecipe] = [:]
        let open: [SavedRecipe] = ((try? context.fetch(FetchDescriptor<SavedRecipe>())) ?? []).filter { $0.cookedAt == nil }
        for idea in ideas where result[idea] == nil {
            if let stored = open.first(where: { isSame($0, as: idea) }) {
                result[idea] = stored
                continue
            }
            let recipe = SavedRecipe(idea: idea, photo: photo)
            context.insert(recipe)
            result[idea] = recipe
        }
        do {
            if let write { try write(context) } else { try context.save() }
        } catch {
            context.rollback()
            return [:]
        }
        return result
    }

    /// Eintrag zum Öffnen eines Vorschlags (Lauf 5, L3): erst beim Antippen, nicht schon beim Anzeigen. Dasselbe Rezept
    /// offen in der Liste wird wiederverwendet. Beispiel-Rezepte (`isDemo`) werden nie gespeichert: Sie bekommen einen
    /// Eintrag nur für die Ansicht, außerhalb des Speichers. Ebenso, wenn das Sichern scheitert: `modelContext` ist dann leer.
    static func entry(for idea: RecipeIdea, photo: Data?, isDemo: Bool, in context: ModelContext,
                      by write: ((ModelContext) throws -> Void)? = nil) -> SavedRecipe {
        if isDemo { return SavedRecipe(idea: idea, photo: nil) }
        if let stored = openEntry(for: idea, in: context) { return stored }
        let recipe = SavedRecipe(idea: idea, photo: photo)
        context.insert(recipe)
        do {
            if let write { try write(context) } else { try context.save() }
        } catch {
            context.rollback()
            return SavedRecipe(idea: idea, photo: photo)
        }
        return recipe
    }

    /// Dasselbe Rezept, nicht nur derselbe Titel: Die KI nennt ein neues Gericht oft wieder „Gemüsepfanne“, mit anderen
    /// Zutaten und Schritten. Das neue darf dann nicht das alte öffnen (Lauf 4, J1).
    static func isSame(_ stored: SavedRecipe, as idea: RecipeIdea) -> Bool {
        stored.title == idea.title && stored.idea == idea
    }

    /// Das offene (ungekochte) gespeicherte Rezept zu genau diesem Vorschlag, falls es eines gibt.
    static func openEntry(for idea: RecipeIdea, in context: ModelContext) -> SavedRecipe? {
        let title: String = idea.title
        let descriptor = FetchDescriptor<SavedRecipe>(predicate: #Predicate { $0.title == title && $0.cookedAt == nil })
        let candidates: [SavedRecipe] = (try? context.fetch(descriptor)) ?? []
        return candidates.first { isSame($0, as: idea) }
    }
}

/// „Alle Daten löschen“: alles, was die App selbst in den Einstellungen ablegt.
enum RestlosData {
    static let defaultsKeys = [Staples.key, RestlosKeys.reminder, UseByPlan.catchUpKey, UseByPlan.plannedKey, UseByPlan.sentKey,
                               RestlosKeys.weeklyGoal, CookingSession.key, LookVariant.storageKey]

    static func wipeDefaults(_ defaults: UserDefaults = .standard) {
        for key in defaultsKeys { defaults.removeObject(forKey: key) }
    }

    /// Rezepte (mit Fotos), Vorrat und Einkaufsliste. Einzeln löschen: `delete(model:)` kann bei extern gespeicherten
    /// Fotos abstürzen (Lehre aus Lichtprobe).
    /// `false`: Es ließ sich nicht löschen, alles ist noch da. `write` nur für Tests.
    @discardableResult
    static func deleteModels(in context: ModelContext, by write: ((ModelContext) throws -> Void)? = nil) -> Bool {
        do {
            for recipe in try context.fetch(FetchDescriptor<SavedRecipe>()) { context.delete(recipe) }
            for item in try context.fetch(FetchDescriptor<PantryItem>()) { context.delete(item) }
            for item in try context.fetch(FetchDescriptor<ShoppingItem>()) { context.delete(item) }
            if let write { try write(context) } else { try context.save() }
            return true
        } catch {
            context.rollback()
            return false
        }
    }
}

/// Mitteilungen in iOS abgelehnt? Dann fragt iOS nie wieder: nur der Weg in die iPhone-Einstellungen hilft.
enum NotificationHint {
    static func needsSettings(_ status: UNAuthorizationStatus) -> Bool { status == .denied }
}

/// Timer ohne Mitteilungs-Erlaubnis: Er klingelt nur, solange Restlos offen ist. Das wird gesagt.
enum TimerNote {
    static func text(notificationsAllowed: Bool) -> String? {
        notificationsAllowed ? nil : T("recipe.timer.noPermission")
    }
}

/// Planung der Erinnerungen „bald verbrauchen“, ohne iOS: je Ding am Vortag („morgen fällig“) und am Tag selbst
/// („heute verbrauchen“) um 17 Uhr, alles vom selben Zeitpunkt in einer Mitteilung.
/// Eigene Planung statt `DueReminders.plan` im Kern: Der Kern holt verpasste Zeiten bei jedem Öffnen zur nächsten
/// vollen Stunde nach, auch nachts und nach Ablauf. Hier wird nur nachgeholt, was nach 17 Uhr neu dazukam, einmal,
/// am selben Tag und nie zwischen 21 und 8 Uhr; Abgelaufenes bekommt kein „heute“ mehr.
enum UseByPlan {
    static let group = "restlos.useby"
    static let hour = 17
    /// Nachholen nur zwischen 8 und 21 Uhr.
    static let awakeHours = 8..<21
    /// Zeitpunkt der zuletzt geplanten Nachhol-Mitteilung (in den Einstellungen, wird beim Löschen mit entfernt).
    static let catchUpKey = "restlos.reminder.catchup"
    private static let todayPrefix = "today|"
    private static let tomorrowPrefix = "tomorrow|"

    /// Ein Zeitpunkt mit seinen Dingen. Die Kennung beginnt wie im Kern, damit `DueReminders.cancelAll` sie findet.
    struct Batch: Equatable {
        let id: String
        let date: Date
        let items: [DueItem]
        /// Nachgeholt: Das Ding kam erst nach 17 Uhr dazu.
        let isCatchUp: Bool
    }

    /// Zeitpunkte der zuletzt geplanten Mitteilungen (Sekunden seit 1970). Was davon vorbei ist, gilt als zugestellt.
    static let plannedKey = "restlos.reminder.planned"
    /// Letzte zugestellte Mitteilung von Restlos (aus `plannedKey` übernommen): An diesem Tag wird nichts nachgeholt.
    static let sentKey = "restlos.reminder.sent"

    /// - Parameter lastCatchUp: zuletzt geplante Nachhol-Mitteilung. Liegt sie zurück, ist sie zugestellt: Was bis
    ///   dahin im Vorrat war, wird nicht noch einmal nachgeholt (sonst käme bei jedem Öffnen eine neue Mitteilung).
    /// - Parameter lastSent: letzte zugestellte Mitteilung (Abendfrage oder „bald verbrauchen“). Kam heute schon eine,
    ///   entfällt das Nachholen (Lauf 5, L8: 17:30 Abendfrage, 18:10 Neues, sonst 19:00 eine zweite Mitteilung).
    static func plan(_ open: [PantryItem], now: Date = .now, calendar: Calendar = TextLanguage.calendar, lastCatchUp: Date? = nil,
                     lastSent: Date? = nil) -> [Batch] {
        let delivered: Date? = lastCatchUp.flatMap { $0 <= now ? $0 : nil }
        let sentToday: Bool = lastSent.map { $0 <= now && calendar.isDate($0, inSameDayAs: now) } ?? false
        let nextHour = calendar.nextDate(after: now, matching: DateComponents(minute: 0, second: 0), matchingPolicy: .nextTime)
        var regular: [Date: [DueItem]] = [:]
        var catchUp: [DueItem] = []
        for (index, item) in open.enumerated() where item.isOpen {
            let day = calendar.startOfDay(for: item.useBy)
            guard let dayBefore = calendar.date(byAdding: .day, value: -1, to: day) else { continue }
            for (prefix, slotDay) in [(tomorrowPrefix, dayBefore), (todayPrefix, day)] {
                guard let slot = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: slotDay) else { continue }
                let due = DueItem(id: "\(prefix)\(index)", date: slot, text: item.name)
                if slot > now {
                    regular[slot, default: []].append(due)
                    continue
                }
                // Verpasst: nur nachholen, wenn das Ding erst danach dazukam, noch nicht nachgeholt wurde und die
                // nächste volle Stunde am selben Tag tagsüber liegt.
                guard !sentToday, item.addedAt > slot, delivered.map({ item.addedAt > $0 }) ?? true,
                      let nextHour, calendar.isDate(nextHour, inSameDayAs: slot),
                      awakeHours.contains(calendar.component(.hour, from: nextHour)) else { continue }
                catchUp.append(due)
            }
        }
        var batches = regular.keys.sorted().map { date in
            Batch(id: batchID(date), date: date, items: regular[date] ?? [], isCatchUp: false)
        }
        if let nextHour, !catchUp.isEmpty {
            batches.append(Batch(id: batchID(nextHour), date: nextHour, items: catchUp, isCatchUp: true))
        }
        return Array(batches.sorted { $0.date < $1.date }.prefix(DueReminders.maxBatches))
    }

    /// Wie `plan`, liest und merkt dazu den Nachhol-Zeitpunkt in den Einstellungen: So wird höchstens einmal nachgeholt,
    /// auch wenn die App danach oft geöffnet wird (PantryReminder.refresh).
    static func planAndRemember(_ open: [PantryItem], now: Date = .now, calendar: Calendar = TextLanguage.calendar,
                                defaults: UserDefaults = .standard) -> [Batch] {
        let batches = plan(open, now: now, calendar: calendar, lastCatchUp: defaults.object(forKey: catchUpKey) as? Date,
                           lastSent: defaults.object(forKey: sentKey) as? Date)
        if let catchUp = batches.first(where: { $0.isCatchUp }) { defaults.set(catchUp.date, forKey: catchUpKey) }
        return batches
    }

    /// Vor dem Neuplanen: Was zuletzt geplant war und jetzt vorbei ist, wurde zugestellt. Merkt die späteste davon
    /// (`sentKey`) und gibt sie zurück.
    @discardableResult
    static func noteDelivered(now: Date = .now, defaults: UserDefaults = .standard) -> Date? {
        let planned: [Double] = (defaults.array(forKey: plannedKey) as? [Double]) ?? []
        var sent: Date? = defaults.object(forKey: sentKey) as? Date
        for value in planned {
            let date = Date(timeIntervalSince1970: value)
            if date <= now, sent.map({ date > $0 }) ?? true { sent = date }
        }
        if let sent { defaults.set(sent, forKey: sentKey) }
        return sent
    }

    /// Nach dem Neuplanen: alle jetzt geplanten Zeitpunkte merken (leer, wenn nichts geplant ist).
    static func remember(planned dates: [Date], defaults: UserDefaults = .standard) {
        let values: [Double] = dates.map { $0.timeIntervalSince1970 }
        defaults.set(values, forKey: plannedKey)
    }

    private static func batchID(_ date: Date) -> String {
        "\(group).due.\(Int(date.timeIntervalSince1970))"
    }

    /// Abendfrage „Was ist noch im Kühlschrank?“ um 17:30.
    static let eveningHour = 17
    static let eveningMinute = 30
    /// So viele Tage im Voraus; bei jedem Öffnen neu geplant. Wer die App länger nicht öffnet, wird nicht weiter gefragt.
    static let eveningDays = 7

    /// Tage mit Abendfrage: nie an einem Tag, an dem schon „bald verbrauchen“ kommt (früher 17:00 und 17:30, zwei
    /// Mitteilungen in einer halben Stunde). Höchstens eine Mitteilung von Restlos am Tag.
    /// - Parameter lastSent: letzte zugestellte Mitteilung (`noteDelivered`). Lauf 6 (Q1): Kam heute schon eine (17:00
    ///   „bald verbrauchen“), entfällt die Abendfrage heute, auch wenn danach neu geplant wird (App-Start um 17:10).
    static func eveningDates(after batches: [Batch], now: Date = .now, calendar: Calendar = TextLanguage.calendar, days: Int = eveningDays,
                             lastSent: Date? = nil) -> [Date] {
        var result: [Date] = []
        let start: Date = calendar.startOfDay(for: now)
        let sentDay: Date? = lastSent.flatMap { $0 <= now ? $0 : nil }
        for offset in 0..<max(days, 0) {
            guard let day = calendar.date(byAdding: .day, value: offset, to: start),
                  let slot = calendar.date(bySettingHour: eveningHour, minute: eveningMinute, second: 0, of: day),
                  slot > now else { continue }
            if batches.contains(where: { calendar.isDate($0.date, inSameDayAs: day) }) { continue }
            if let sentDay, calendar.isDate(sentDay, inSameDayAs: day) { continue }
            result.append(slot)
        }
        return result
    }

    /// Kennung wie die anderen Erinnerungen (`restlos.useby.due.…`): Neu planen und „Alle Daten löschen“ finden sie mit.
    static func eveningID(_ date: Date) -> String {
        "\(group).due.evening.\(Int(date.timeIntervalSince1970))"
    }

    /// Text einer Mitteilung: „Heute verbrauchen: Reis, Spinat · Morgen fällig: Feta“.
    static func body(for batch: Batch, calendar: Calendar = TextLanguage.calendar) -> String {
        let today = batch.items.filter { $0.id.hasPrefix(todayPrefix) }.map(\.text)
        let tomorrow = batch.items.filter { $0.id.hasPrefix(tomorrowPrefix) }.map(\.text)
        var parts: [String] = []
        if !today.isEmpty { parts.append(T("rem.useby.today", list(today))) }
        if !tomorrow.isEmpty { parts.append(T("rem.useby.tomorrow", list(tomorrow))) }
        return parts.joined(separator: " · ")
    }

    private static func list(_ names: [String]) -> String {
        let shown = names.prefix(4).joined(separator: ", ")
        return names.count > 4 ? shown + " …" : shown
    }
}
