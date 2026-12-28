import Foundation
import SwiftData

/// Eigenes Gericht aus Zutaten (Vorbild Yazio, MyFitnessPal): einmal anlegen, dann mit einem Tipp als Portion eintragen.
/// Nur auf dem iPhone; Zutaten mit Packungswerten oder eigenen Zahlen, gerechnet ohne KI.
@Model
final class OwnDish {
    var name: String = ""
    var portions: Int = 1
    var created: Date = Date()
    /// Zutaten als JSON (`[MealItem]`), damit das Modell schlicht bleibt.
    var itemsData: Data = Data()
    /// Gewicht des fertigen Gerichts nach dem Kochen in g (0 = nicht gewogen, dann zählt das Rohgewicht der Zutaten).
    var cookedGrams: Double = 0
    /// Symbol des Gerichts (SF Symbol, leer = Besteck).
    var symbol: String = ""
    /// Quelle, z. B. Link zum Rezept (frei, optional).
    var link: String = ""
    /// „Verträglich“ (E-08): bei wenig Appetit zeigen Ideen dieses Gericht zuerst. Gepflegt in `PL-EIG`.
    var tolerable: Bool = false
    /// Zubereitungsschritte als JSON (`[String]`, Reihenfolge = Reihenfolge der Schritte). Restliste Nr. 16 (Paket P3).
    var stepsData: Data = Data()

    init(name: String, portions: Int, items: [MealItem], created: Date = .now) {
        self.name = name
        self.portions = max(portions, 1)
        self.created = created
        self.itemsData = (try? JSONEncoder().encode(items)) ?? Data()
    }

    var items: [MealItem] {
        get { (try? JSONDecoder().decode([MealItem].self, from: itemsData)) ?? [] }
        set { itemsData = (try? JSONEncoder().encode(newValue)) ?? Data() }
    }

    /// Zubereitungsschritte in ihrer Reihenfolge (leer = keine). Beim Setzen werden leere Schritte entfernt.
    var steps: [String] {
        get { OwnDishSteps.decode(stepsData) }
        set { stepsData = OwnDishSteps.encode(newValue) }
    }

    var total: Nutrients { OwnDishMath.total(items) }
    var perPortion: Nutrients { OwnDishMath.portion(items, portions: portions) }

    /// Eine Portion als Tagebuch-Eintrag. Zutaten werden anteilig mitgegeben, damit man später sieht, woraus es bestand.
    func portionMeal(date: Date = .now) -> Meal {
        let p = perPortion
        let share = 1 / Double(max(portions, 1))
        let parts = items.map { MealItem(name: $0.name, grams: ($0.grams * share).rounded(), kcal: $0.kcal * share,
                                          protein: $0.protein * share, carbs: $0.carbs * share, fat: $0.fat * share,
                                          micros: $0.micros.map { NutrientStorage.scale($0, share) }, missing: $0.missing) }
        let meal = Meal(date: date, name: name, kcal: p.kcal.rounded(), protein: p.protein.rounded(), carbs: p.carbs, fat: p.fat,
                        confidence: "high", items: parts, origin: .recipe)
        // Weitere Nährwerte nur, wenn jede Zutat sie kennt (sonst wäre die Summe zu niedrig).
        meal.micros = NutrientStorage.combine(parts.map(\.micros))
        return meal
    }
}

enum OwnDishMath {
    static func total(_ items: [MealItem]) -> Nutrients {
        items.reduce(into: Nutrients.zero) { sum, item in
            sum.kcal += item.kcal
            sum.protein += item.protein
            sum.carbs += item.carbs
            sum.fat += item.fat
        }
    }

    static func portion(_ items: [MealItem], portions: Int) -> Nutrients {
        let t = total(items)
        let n = Double(max(portions, 1))
        return Nutrients(kcal: t.kcal / n, protein: t.protein / n, carbs: t.carbs / n, fat: t.fat / n)
    }

    /// Zutat mit eigenen Werten je 100 g.
    static func item(name: String, grams: Double, kcal100: Double, protein100: Double,
                     carbs100: Double = 0, fat100: Double = 0) -> MealItem {
        let f = grams / 100
        return MealItem(name: name, grams: grams, kcal: kcal100 * f, protein: protein100 * f, carbs: carbs100 * f, fat: fat100 * f)
    }
}

/// Zubereitungsschritte eigener Gerichte (Restliste Nr. 16, Vorbild MacroFactor): frei geschrieben, sortierbar.
/// Reine Regeln ohne Ansicht, damit Tests sie festhalten. Nur auf dem iPhone, kommt mit der Sicherung mit.
enum OwnDishSteps {
    static let maxCount = 30
    static let maxLength = 500

    /// Leerzeichen am Rand weg, leere Schritte weg, höchstens `maxCount` Schritte mit je höchstens `maxLength` Zeichen.
    static func clean(_ steps: [String]) -> [String] {
        let trimmed: [String] = steps.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        return Array(trimmed.prefix(maxCount)).map { String($0.prefix(maxLength)) }
    }

    static func encode(_ steps: [String]) -> Data {
        let list: [String] = clean(steps)
        guard !list.isEmpty else { return Data() }
        return (try? JSONEncoder().encode(list)) ?? Data()
    }

    static func decode(_ data: Data) -> [String] {
        guard !data.isEmpty, let list = try? JSONDecoder().decode([String].self, from: data) else { return [] }
        return clean(list)
    }

    /// Verschiebt Schritte wie `List.onMove` (gedrückt halten und ziehen).
    static func moved(_ steps: [String], from source: IndexSet, to destination: Int) -> [String] {
        FavoriteOrder.reordered(steps, from: source, to: destination)
    }

    /// Ein Schritt eine Stelle nach oben (-1) oder unten (+1); am Rand bleibt alles, wie es ist.
    static func moving(_ steps: [String], at index: Int, by offset: Int) -> [String] {
        let target: Int = index + offset
        guard steps.indices.contains(index), steps.indices.contains(target) else { return steps }
        var list: [String] = steps
        list.swapAt(index, target)
        return list
    }
}
