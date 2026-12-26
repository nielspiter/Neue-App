import Foundation
import SwiftData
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

    enum CodingKeys: String, CodingKey {
        case title, minutes, difficulty, servings, uses, missing, steps, kcalPerServing = "kcal_per_serving"
        case animalProducts = "animal_products"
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
    /// Ältere gespeicherte Rezepte ohne `animal_products` bleiben lesbar.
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
        animalProducts = (try? c.decode([String].self, forKey: .animalProducts)) ?? []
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
        "of", "the", "and", "with", "fresh", "cooked", "leftover", "leftovers", "red", "green", "yellow", "white", "small",
        "large", "big", "half", "pack", "can", "jar", "bunch", "slice", "slices", "cup", "cups", "opened", "chopped", "grated",
        "diced", "frozen", "raw", "some"
    ].map(FoodWords.normalized))

    /// Wörter, die einen Namen ausmachen (ohne Füllwörter, Bindestriche zusammengezogen).
    static func keyWords(_ name: String) -> [String] {
        FoodWords.segments(name).flatMap { $0 }
            .map { $0.replacingOccurrences(of: "-", with: "") }
            .filter { $0.count >= 2 && !fillerWords.contains($0) }
    }

    /// Gleiches Wort, auch in der Mehrzahl („Ei“/„Eier“, „Tomate“/„Tomaten“), aber nie ein anderes Wort („Ei“/„Eis“).
    static func sameWord(_ a: String, _ b: String) -> Bool {
        if a == b { return true }
        let (short, long) = a.count <= b.count ? (a, b) : (b, a)
        guard long.hasPrefix(short) else { return false }
        let rest = String(long.dropFirst(short.count))
        let endings = short.count <= 2 ? ["er", "ern"] : ["n", "en", "e", "s", "es", "er", "ern", "nen"]
        return endings.contains(rest)
    }

    /// Passt ein Rezept-Eintrag ("Eier") zu einem Vorrat ("Eier, Größe M")? Nur ganze Wörter: „Ei“ trifft weder
    /// „Reis“ noch „Weißwein“, „Milch“ nicht „Hafermilch“. Jedes Wort des kürzeren Namens muss im längeren stehen.
    static func matches(_ use: String, _ item: String) -> Bool {
        let a = keyWords(use), b = keyWords(item)
        guard !a.isEmpty, !b.isEmpty else { return false }
        let (short, long) = a.count <= b.count ? (a, b) : (b, a)
        return short.allSatisfy { word in long.contains { sameWord(word, $0) } }
    }

    /// Was ein gekochtes Rezept aus dem Vorrat verbraucht: offene Dinge, die zu einer Zutat des Rezepts passen.
    static func usedBy(_ idea: RecipeIdea, in open: [PantryItem]) -> [PantryItem] {
        open.filter { item in item.isOpen && idea.uses.contains { matches($0, item.name) } }
    }

    /// Gruppe für von Hand ergänzte Dinge, damit z. B. Hähnchen die Warnung „zu verbrauchen bis“ bekommt.
    static func guessCategory(_ name: String, language: String = AppLanguage.current) -> String {
        let lexicon = FoodLexicon.forLanguage(language)
        func has(_ group: String) -> Bool { lexicon.scan(name, group: group, allergy: false).contains { !$0.exempted } }
        if has("meat") || has("fish") { return "meat_fish" }
        if has("lactose") { return "dairy" }
        if has("gluten") { return "grains" }
        return "other"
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

    /// Feines Linien-Symbol je Gruppe (ohne Kästchen), so stehen die Dinge im Kühlschrank.
    static func symbol(for category: String) -> String {
        switch category {
        case "produce": return "carrot"
        case "dairy": return "cup.and.saucer"
        case "meat_fish": return "fish"
        case "grains": return "bag"
        default: return "basket"
        }
    }

    /// Wie viele der bald fälligen Dinge ein Rezept verbraucht (für „rettet am meisten“).
    static func rescueCount(_ idea: RecipeIdea, urgent: [String]) -> Int {
        idea.uses.filter { use in urgent.contains { matches(use, $0) } }.count
    }

    /// Titel der Startseite: die Dinge, die heute weg müssen („Heute: Reis und Spinat“).
    static func todayNames(_ open: [PantryItem], now: Date = .now, calendar: Calendar = .current) -> [String] {
        open.filter { $0.isOpen && $0.daysLeft(now: now, calendar: calendar) <= 0 }
            .sorted { $0.useBy < $1.useBy }
            .map(\.name)
    }

    /// Was in den nächsten zwei Tagen weg muss: geht als Hinweis an die KI.
    static func urgentNames(_ open: [PantryItem], now: Date = .now, calendar: Calendar = .current, limit: Int = 6) -> [String] {
        Array(open.filter { $0.isOpen && $0.daysLeft(now: now, calendar: calendar) <= 2 }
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
        value.formatted(.currency(code: Locale.current.currency?.identifier ?? "EUR").precision(.fractionLength(0)))
    }
}

extension Staples {
    /// Fehlende Zutaten ohne den Grundvorrat: Was man immer da hat, kommt nie auf die Einkaufsliste.
    static func toBuy(_ missing: [String], staples: [String]) -> [String] {
        missing.filter { name in !staples.contains { Pantry.matches(name, $0) } }
    }
}

/// Schlüssel der eigenen Einstellungen (ohne Bindung an den Hauptfaden, damit auch Tests sie lesen können).
enum RestlosKeys {
    /// Erinnerungen an (Abendessen und bald Fälliges).
    static let reminder = "restlos.reminder"
}

/// „Alle Daten löschen“: alles, was die App selbst in den Einstellungen ablegt.
enum RestlosData {
    static let defaultsKeys = [Staples.key, RestlosKeys.reminder]

    static func wipeDefaults(_ defaults: UserDefaults = .standard) {
        for key in defaultsKeys { defaults.removeObject(forKey: key) }
    }
}

/// Planung der Erinnerungen „bald verbrauchen“, ohne iOS: je Ding am Vortag und am Tag selbst um 17 Uhr,
/// alles vom selben Zeitpunkt in einer Mitteilung (`DueReminders.plan` im Kern).
enum UseByPlan {
    static let group = "restlos.useby"
    static let hour = 17
    private static let todayPrefix = "today|"
    private static let tomorrowPrefix = "tomorrow|"

    /// Zwei Fristen je Ding: „morgen fällig“ (Ende des Vortags) und „heute fällig“ (Ende des Tages).
    static func dueItems(_ open: [PantryItem], calendar: Calendar = .current) -> [DueItem] {
        var items: [DueItem] = []
        for (index, item) in open.enumerated() where item.isOpen {
            let day = calendar.startOfDay(for: item.useBy)
            guard let endOfDay = calendar.date(byAdding: .second, value: -1, to: calendar.date(byAdding: .day, value: 1, to: day) ?? day),
                  let endOfNextDay = calendar.date(byAdding: .day, value: 1, to: endOfDay) else { continue }
            // Mit Vorlauf 1 Tag: „morgen“ kommt am Vortag, „heute“ am Tag selbst.
            items.append(DueItem(id: "\(tomorrowPrefix)\(index)", date: endOfDay, text: item.name))
            items.append(DueItem(id: "\(todayPrefix)\(index)", date: endOfNextDay, text: item.name))
        }
        return items
    }

    static func plan(_ open: [PantryItem], now: Date = .now, calendar: Calendar = .current) -> [DueReminders.Batch] {
        DueReminders.plan(dueItems(open, calendar: calendar), group: group, leadDays: 1, hour: hour, now: now, calendar: calendar)
    }

    /// Text einer Mitteilung: „Heute verbrauchen: Reis, Spinat · Morgen fällig: Feta“.
    /// Leer, wenn nichts mehr stimmt (nach Mitternacht nachgeplant: „morgen“ wäre dann schon heute).
    static func body(for batch: DueReminders.Batch, calendar: Calendar = .current) -> String {
        let today = batch.items.filter { $0.id.hasPrefix(todayPrefix) }.map(\.text)
        let tomorrow = batch.items
            .filter { $0.id.hasPrefix(tomorrowPrefix) && !calendar.isDate(batch.date, inSameDayAs: $0.date) }
            .map(\.text)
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
