import Foundation
import SwiftData

/// Eine erfasste Mahlzeit. Liegt nur auf dem iPhone.
@Model
final class Meal {
    var id: UUID = UUID()
    var date: Date = Date()
    var name: String = ""
    var kcal: Double = 0
    var protein: Double = 0
    var carbs: Double = 0
    var fat: Double = 0
    /// "low", "medium", "high" oder "manual"
    var confidence: String = "manual"
    @Attribute(.externalStorage) var photo: Data?
    var itemsData: Data?

    init(date: Date = .now, name: String, kcal: Double, protein: Double, carbs: Double = 0, fat: Double = 0, confidence: String = "manual", photo: Data? = nil, items: [MealItem] = []) {
        self.date = date
        self.name = name
        self.kcal = kcal
        self.protein = protein
        self.carbs = carbs
        self.fat = fat
        self.confidence = confidence
        self.photo = photo
        self.itemsData = try? JSONEncoder().encode(items)
    }

    var items: [MealItem] {
        guard let itemsData else { return [] }
        return (try? JSONDecoder().decode([MealItem].self, from: itemsData)) ?? []
    }
}

/// Ein Gewichtseintrag.
@Model
final class WeightEntry {
    var date: Date = Date()
    var kg: Double = 0

    init(date: Date = .now, kg: Double) {
        self.date = date
        self.kg = kg
    }
}

/// Antwort der KI (Format ist im Proxy unter recipes/gainplate.ts festgelegt).
struct MealAnalysis: Codable, Equatable {
    var isFood: Bool
    var mealName: String
    var items: [MealItem]
    var total: Nutrients
    var confidence: String
    var gainTip: String
    var note: String

    enum CodingKeys: String, CodingKey {
        case isFood = "is_food", mealName = "meal_name", items, total, confidence, gainTip = "gain_tip", note
    }
}

struct MealItem: Codable, Equatable, Identifiable {
    var id: String { name + String(grams) }
    var name: String
    var grams: Double
    var kcal: Double
    var protein: Double
    var carbs: Double
    var fat: Double

    enum CodingKeys: String, CodingKey {
        case name, grams, kcal, protein = "protein_g", carbs = "carbs_g", fat = "fat_g"
    }
}

struct Nutrients: Codable, Equatable {
    var kcal: Double
    var protein: Double
    var carbs: Double
    var fat: Double

    enum CodingKeys: String, CodingKey {
        case kcal, protein = "protein_g", carbs = "carbs_g", fat = "fat_g"
    }

    static let zero = Nutrients(kcal: 0, protein: 0, carbs: 0, fat: 0)
}

extension Array where Element == Meal {
    var totals: Nutrients {
        reduce(into: Nutrients.zero) { sum, meal in
            sum.kcal += meal.kcal
            sum.protein += meal.protein
            sum.carbs += meal.carbs
            sum.fat += meal.fat
        }
    }

    func on(_ day: Date, calendar: Calendar = .current) -> [Meal] {
        filter { calendar.isDate($0.date, inSameDayAs: day) }
    }
}
