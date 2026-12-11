import Foundation

// GP-0355 Stufe 2 (Video des Inhabers 10.12.2026, F18): eingebaute Gerichte für die Suche, ohne Netz.
// Die Liste liegt als `Resources/Dishes.json` in der App, erzeugt von `tools/dish_values.py --dishes` aus den
// Wochenplan-Gerichten (`PlanDish.all`, `PlanDish.leanMore`): Mengen aus dem Rezept der App, Werte nur aus
// `Resources/BasicFoods.json` (USDA FoodData Central, SR Legacy 2018-04), Zutat für Zutat über die FDC-Nummer.
// Fehlt eine Zutat in BasicFoods, fehlt das ganze Gericht (keine Schätzung). `Z2Gp0355bDishValuesTests` rechnet nach.
// Kein Gericht wird als Angebot zum Abnehmen gezeigt: keine Kennzeichnung „leicht“, die Liste ist für alle gleich.

/// Ein eingebautes Gericht; eine Portion = das ganze Rezept, die Menge lässt sich beim Eintragen ändern.
struct BuiltInDish: Decodable, Identifiable, Hashable {
    struct Part: Decodable, Hashable {
        /// Kennung in `BasicFoods.json`.
        let id: String
        let grams: Double
    }

    let id: String
    /// Tageszeit aus dem Wochenplan („breakfast“, „lunch“, „dinner“, „snack“); nur für die Reihenfolge.
    let slot: String
    let de: String
    let en: String
    /// Weitere Suchwörter („spaghetti“), klein geschrieben, mit Leerzeichen getrennt.
    let keywords: String?
    let ingredients: [Part]
    /// Gramm aller Zutaten zusammen.
    let grams: Double
    let kcal: Double
    let protein: Double
    let carbs: Double
    let fat: Double

    func name(language: String = BasicFoods.appLanguage) -> String { language == "en" ? en : de }

    /// Eintrag wie ein eigenes Gericht (`OwnDish.portionMeal`): Zutaten mit Namen und Werten aus BasicFoods, Summe aus der
    /// Datei (dieselbe Rechnung, gerundet). Fehlt eine Zutat in `foods`, steht sie nicht in der Liste der Zutaten.
    func meal(date: Date = .now, foods: [BasicFood] = BasicFoods.all, language: String = BasicFoods.appLanguage) -> Meal {
        let byID: [String: BasicFood] = Dictionary(foods.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let parts: [MealItem] = ingredients.compactMap { part in
            guard let food = byID[part.id] else { return nil }
            let share: Double = part.grams / 100
            return MealItem(name: food.name(language: language), grams: part.grams, kcal: food.kcal * share,
                            protein: food.protein * share, carbs: food.carbs * share, fat: food.fat * share)
        }
        return Meal(date: date, name: name(language: language), kcal: kcal.rounded(), protein: protein.rounded(),
                    carbs: carbs, fat: fat, confidence: "high", items: parts, origin: .recipe)
    }

    /// Zutaten als kurze Zeile („Haferflocken, Vollmilch, Banane“), z. B. wenn keine Zahlen gezeigt werden.
    func ingredientLine(foods: [BasicFood] = BasicFoods.all, language: String = BasicFoods.appLanguage) -> String {
        let byID: [String: BasicFood] = Dictionary(foods.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        return ingredients.compactMap { byID[$0.id]?.name(language: language) }.joined(separator: ", ")
    }
}

enum Z2Dishes {
    static let resourceName = "Dishes"

    /// Nur neue Oberfläche mit Stufe 2 (Stufe 2 nie über den rohen Schlüssel, Test D237).
    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Der eine Hinweis unter der Liste (nicht in jeder Zeile): „Mengen: unser Rezept, Werte: USDA“.
    static let noteKey = "gp355b.dishes.note"

    private struct File: Decodable {
        let source: String
        let dishes: [BuiltInDish]
    }

    private final class Token {}

    static func decode(_ data: Data) -> [BuiltInDish] {
        (try? JSONDecoder().decode(File.self, from: data))?.dishes ?? []
    }

    static func load(bundle: Bundle? = nil) -> [BuiltInDish] {
        let url = (bundle ?? .main).url(forResource: resourceName, withExtension: "json")
            ?? Bundle(for: Token.self).url(forResource: resourceName, withExtension: "json")
        guard let url, let data = try? Data(contentsOf: url) else { return [] }
        return decode(data)
    }

    /// Einmal geladen, dann im Speicher (etwa 30 KB).
    static let all: [BuiltInDish] = load()

    /// Suche ohne Netz in deutschem und englischem Namen und den Suchwörtern; jedes Wort der Suche muss vorkommen.
    /// Gerichte, deren Name mit der Suche beginnt, zuerst; sonst Reihenfolge der Liste. Ab 2 Zeichen (wie die Suche).
    static func search(_ query: String, in dishes: [BuiltInDish] = Z2Dishes.all) -> [BuiltInDish] {
        let words: [String] = BasicFoods.searchWords(query)
        guard NewSearchLogic.canSearchOnline(query), !words.isEmpty else { return [] }
        let first: String = BasicFoods.searchKey(NewSearchLogic.trimmed(query))
        var front: [BuiltInDish] = []
        var rest: [BuiltInDish] = []
        for dish in dishes {
            let de: String = BasicFoods.searchKey(dish.de)
            let en: String = BasicFoods.searchKey(dish.en)
            let haystack: String = de + " " + en + " " + BasicFoods.searchKey(dish.keywords ?? "")
            guard words.allSatisfy({ haystack.contains($0) }) else { continue }
            if de.hasPrefix(first) || en.hasPrefix(first) { front.append(dish) } else { rest.append(dish) }
        }
        return front + rest
    }

    /// Ohne Gerichte, deren Name schon unter den eigenen Mahlzeiten steht (F19: nichts doppelt).
    static func withoutOwn(_ dishes: [BuiltInDish], ownNames: [String], language: String = BasicFoods.appLanguage) -> [BuiltInDish] {
        let own: Set<String> = Set(ownNames.map { NewSearchLogic.key($0) })
        return dishes.filter { !own.contains(NewSearchLogic.key($0.name(language: language))) }
    }
}
