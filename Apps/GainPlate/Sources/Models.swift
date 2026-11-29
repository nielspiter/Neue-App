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
    /// Gemischtes Gericht (Eintopf, Auflauf, Soße darüber): Zutaten schwer zu trennen, Spanne wird breiter.
    var mixedDish: Bool
    /// Wie wahrscheinlich unsichtbares Fett (Öl, Butter, Soße) dabei ist: "unlikely", "possible", "likely".
    var hiddenFat: String
    /// Ein kurzer Grund für die Sicherheitsstufe ("Portion gut erkennbar, Soße verdeckt den Reis").
    var confidenceReason: String

    enum CodingKeys: String, CodingKey {
        case isFood = "is_food", mealName = "meal_name", items, total, confidence, gainTip = "gain_tip", note
        case mixedDish = "mixed_dish", hiddenFat = "hidden_fat", confidenceReason = "confidence_reason"
    }

    init(isFood: Bool, mealName: String, items: [MealItem], total: Nutrients, confidence: String,
         gainTip: String, note: String, mixedDish: Bool = false, hiddenFat: String = "possible", confidenceReason: String = "") {
        self.isFood = isFood
        self.mealName = mealName
        self.items = items
        self.total = total
        self.confidence = confidence
        self.gainTip = gainTip
        self.note = note
        self.mixedDish = mixedDish
        self.hiddenFat = hiddenFat
        self.confidenceReason = confidenceReason
    }

    /// Neue Felder sind optional, damit ältere gespeicherte Antworten und das Demo-Ergebnis weiter lesbar sind.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        isFood = try c.decode(Bool.self, forKey: .isFood)
        mealName = try c.decodeIfPresent(String.self, forKey: .mealName) ?? ""
        items = try c.decodeIfPresent([MealItem].self, forKey: .items) ?? []
        total = try c.decodeIfPresent(Nutrients.self, forKey: .total) ?? .zero
        confidence = try c.decodeIfPresent(String.self, forKey: .confidence) ?? "low"
        gainTip = try c.decodeIfPresent(String.self, forKey: .gainTip) ?? ""
        note = try c.decodeIfPresent(String.self, forKey: .note) ?? ""
        mixedDish = try c.decodeIfPresent(Bool.self, forKey: .mixedDish) ?? false
        hiddenFat = try c.decodeIfPresent(String.self, forKey: .hiddenFat) ?? "possible"
        confidenceReason = try c.decodeIfPresent(String.self, forKey: .confidenceReason) ?? ""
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

/// „Oft gegessen“: Mahlzeiten, die in den letzten 30 Tagen mindestens zweimal eingetragen wurden,
/// zum Eintragen mit einem Tipp (Vorlage MacroFactor/Yazio „Zuletzt und häufig“). Rechnet nur auf dem Gerät.
enum FrequentMeals {
    static let windowDays = 30
    static let minCount = 2

    /// Gibt je Gericht den Index des jüngsten Eintrags zurück, häufigste zuerst.
    static func pick(names: [String], dates: [Date], limit: Int = 6, now: Date = .now) -> [Int] {
        let start = now.addingTimeInterval(-Double(windowDays) * 86_400)
        var groups: [String: (count: Int, latest: Int)] = [:]
        for i in names.indices where dates[i] >= start && dates[i] <= now {
            let key = names[i].trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            guard !key.isEmpty else { continue }
            if let g = groups[key] {
                groups[key] = (g.count + 1, dates[i] > dates[g.latest] ? i : g.latest)
            } else {
                groups[key] = (1, i)
            }
        }
        return groups.values
            .filter { $0.count >= minCount }
            .sorted { $0.count != $1.count ? $0.count > $1.count : dates[$0.latest] > dates[$1.latest] }
            .prefix(limit)
            .map(\.latest)
    }
}

extension Array where Element == Meal {
    var frequent: [Meal] {
        FrequentMeals.pick(names: map(\.name), dates: map(\.date)).map { self[$0] }
    }
}

/// Körpermaße in cm (Vorlage BULKR „Measurements“, MacroFactor): zeigt, wo das Zunehmen ankommt. 0 = nicht gemessen.
/// Bleibt nur auf dem iPhone, geht nie an die KI.
@Model
final class BodyMeasure {
    var date: Date = Date()
    var arm: Double = 0
    var chest: Double = 0
    var waist: Double = 0
    var thigh: Double = 0

    init(date: Date = .now, arm: Double = 0, chest: Double = 0, waist: Double = 0, thigh: Double = 0) {
        self.date = date
        self.arm = arm
        self.chest = chest
        self.waist = waist
        self.thigh = thigh
    }
}

/// Veränderung eines Maßes zwischen erster und letzter Messung, auf 0,5 cm gerundet. Nil, wenn eines fehlt.
enum MeasureChange {
    enum Part: CaseIterable { case arm, chest, waist, thigh }

    static func value(_ m: BodyMeasure, _ part: Part) -> Double {
        switch part {
        case .arm: return m.arm
        case .chest: return m.chest
        case .waist: return m.waist
        case .thigh: return m.thigh
        }
    }

    static func diff(first: Double, last: Double) -> Double? {
        guard first > 0, last > 0 else { return nil }
        return ((last - first) * 2).rounded() / 2
    }
}
