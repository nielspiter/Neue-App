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

    var total: Nutrients { OwnDishMath.total(items) }
    var perPortion: Nutrients { OwnDishMath.portion(items, portions: portions) }

    /// Eine Portion als Tagebuch-Eintrag. Zutaten werden anteilig mitgegeben, damit man später sieht, woraus es bestand.
    func portionMeal(date: Date = .now) -> Meal {
        let p = perPortion
        let share = 1 / Double(max(portions, 1))
        let parts = items.map { MealItem(name: $0.name, grams: ($0.grams * share).rounded(), kcal: $0.kcal * share,
                                          protein: $0.protein * share, carbs: $0.carbs * share, fat: $0.fat * share,
                                          micros: $0.micros.map { NutrientStorage.scale($0, share) }) }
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
