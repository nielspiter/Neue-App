import Foundation

/// Messlatte Nr. 38 (keine erfundenen Zahlen): feste Vorschläge und Haushaltsmaße aus `Resources/Ingredients.json`.
/// Die Datei erzeugt `tools/basic_foods.py` aus der USDA-Quelldatei (FoodData Central, SR Legacy 2018-04): kcal und
/// Eiweiß je Vorschlag sind aus den Gramm der Zutaten gerechnet (Gramm von Hand gewählt, Werte von USDA), die
/// Haushaltsmaße (`portions`, z. B. „milk.tbsp“ 15 g) stehen so in der USDA-Tabelle food_portion. Wird nur gelesen;
/// nichts davon verlässt das iPhone.
enum USDATables {
    static let resourceName = "Ingredients"

    struct Part: Decodable, Equatable {
        let usda: String
        let fdcId: Int?
        let grams: Double
    }

    /// Ein fester Vorschlag, z. B. „light.skyr“ (Liste `FillUpFood.light`) oder „quick.milk“ (`QuickAddView`).
    struct Suggestion: Decodable, Equatable {
        let id: String
        /// Wo der Vorschlag in der App steht („FillUpFood.all“, „FillUpFood.light“, „PlateBoost.all“, …).
        let list: String
        let label: String
        let kcal: Double
        let protein: Double
        let parts: [Part]

        /// Gramm aller Zutaten zusammen.
        var grams: Double { parts.reduce(0) { $0 + $1.grams } }
    }

    /// Ein Haushaltsmaß aus USDA food_portion, z. B. „egg.large“: 1 large = 50 g.
    struct Portion: Decodable, Equatable {
        let id: String
        let measure: String
        let grams: Double
        let fdcId: Int?
    }

    struct File: Decodable {
        let source: String
        let portions: [Portion]
        let suggestions: [Suggestion]
    }

    static func decode(_ data: Data) -> File? {
        try? JSONDecoder().decode(File.self, from: data)
    }

    static func load(bundle: Bundle? = nil) -> File? {
        let url = (bundle ?? .main).url(forResource: resourceName, withExtension: "json")
            ?? Bundle(for: BundleToken.self).url(forResource: resourceName, withExtension: "json")
        guard let url, let data = try? Data(contentsOf: url) else { return nil }
        return decode(data)
    }

    /// Einmal geladen, dann im Speicher (etwa 30 KB).
    static let file: File? = load()

    /// Quellenangabe im Kopf der Datei („USDA FoodData Central, SR Legacy 2018-04“), nil wenn nicht lesbar.
    static var source: String? { file?.source }

    /// Vorschlag nach Kennung; nil, wenn die Datei ihn nicht enthält (dann zeigt die App ihn nicht, statt zu schätzen).
    static func suggestion(_ id: String) -> Suggestion? {
        file?.suggestions.first { $0.id == id }
    }

    /// Gramm eines Haushaltsmaßes nach Kennung („milk.tbsp“, „water.cup“, „egg.large“), nil wenn nicht in der Datei.
    static func portionGrams(_ id: String) -> Double? {
        file?.portions.first { $0.id == id }?.grams
    }

    private final class BundleToken {}
}

/// „Häufige Extras“ in Schnell eintragen (`QuickAddView`). Die Zahlen sind dieselben wie bei den Ideen auf „Heute“
/// (`FillUpFood.all`): ein Shake ist überall 600 kcal, nicht einmal 600 und einmal 591 (Durchklick 4.12.).
/// Nur was dort fehlt, kommt aus `Resources/Ingredients.json` (Vorschläge mit `list` „QuickAddView.presets“).
/// Fehlt beides, fehlt der Knopf (nie geschätzt).
enum QuickPresets {
    /// Kennung in Ingredients.json, Text-Schlüssel des Namens und Kennung in `FillUpFood.all`.
    static let ids: [(id: String, textKey: String, fillID: String)] = [
        ("quick.shake", "quick.preset.shake", "shake"), ("quick.milk", "quick.preset.milk", "milk"),
        ("quick.nuts", "quick.preset.nuts", "nuts"), ("quick.pbtoast", "quick.preset.pbtoast", "pbtoast")
    ]

    /// Name, kcal, Eiweiß in g.
    static var all: [(String, Double, Double)] {
        ids.compactMap { (entry) -> (String, Double, Double)? in
            if let food = FillUpFood.all.first(where: { $0.id == entry.fillID }) {
                return (T(entry.textKey), food.kcal, food.protein)
            }
            guard let usda = USDATables.suggestion(entry.id) else { return nil }
            return (T(entry.textKey), usda.kcal, usda.protein)
        }
    }
}
