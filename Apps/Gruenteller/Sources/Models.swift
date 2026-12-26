import Foundation
import SwiftData

/// Ein fotografierter Teller. Liegt nur auf dem iPhone.
@Model
final class Plate {
    var id: UUID = UUID()
    var date: Date = Date()
    var name: String = ""
    var kcal: Double = 0
    var protein: Double = 0
    var iron: Double = 0
    var calcium: Double = 0
    var iodine: Double = 0
    var b12: Double = 0
    var omega3: Double = 0
    /// "low", "medium", "high"
    var confidence: String = "medium"
    /// "vegan", "unsure", "not_vegan"
    var veganStatus: String = "vegan"
    @Attribute(.externalStorage) var photo: Data?
    var swapsData: Data?
    /// Erkannte Pflanzen auf dem Teller (für die Pflanzen-Vielfalt der Woche).
    var plantNames: [String] = []
    /// "photo" (KI-Schätzung) oder "table" (ohne Foto, aus der Tabelle in der App).
    var source: String = "photo"

    init(date: Date = AppClock.now, name: String, amounts: NutrientAmounts, confidence: String = "medium", veganStatus: String = "vegan",
         photo: Data? = nil, swaps: [Swap] = [], plantNames: [String] = [], source: String = "photo") {
        self.date = date
        self.name = name
        self.kcal = amounts.kcal
        self.protein = amounts.protein
        self.iron = amounts.iron
        self.calcium = amounts.calcium
        self.iodine = amounts.iodine
        self.b12 = amounts.b12
        self.omega3 = amounts.omega3
        self.confidence = confidence
        self.veganStatus = veganStatus
        self.photo = photo
        self.swapsData = try? JSONEncoder().encode(swaps)
        self.plantNames = plantNames
        self.source = source
    }

    var amounts: NutrientAmounts {
        NutrientAmounts(kcal: kcal, protein: protein, iron: iron, calcium: calcium, iodine: iodine, b12: b12, omega3: omega3)
    }

    var swaps: [Swap] {
        guard let swapsData else { return [] }
        return (try? JSONDecoder().decode([Swap].self, from: swapsData)) ?? []
    }
}

/// Eine abgehakte Ergänzung (z. B. B12-Tablette) an einem Tag.
@Model
final class SupplementLog {
    var date: Date = Date()
    var kind: String = Supplement.b12.rawValue

    init(date: Date = AppClock.now, supplement: Supplement) {
        self.date = date
        self.kind = supplement.rawValue
    }

    var supplement: Supplement? { Supplement(rawValue: kind) }
}

/// Eintrag der Einkaufsliste: aus einer Lücke der Woche oder aus einem Tausch-Vorschlag.
@Model
final class ShoppingItem {
    var id: UUID = UUID()
    var title: String = ""
    var detail: String = ""
    var nutrientRaw: String = Nutrient.protein.rawValue
    /// "gap" (Wochen-Lücke), "swap" (aus einem Foto) oder "own" (selbst eingetragen)
    var source: String = "gap"
    /// Kennung des Lebensmittels aus `GapFoods` (damit nichts doppelt auf die Liste kommt).
    var foodID: String = ""
    var done: Bool = false
    var doneAt: Date?
    var createdAt: Date = Date()

    init(title: String, detail: String = "", nutrient: Nutrient?, source: String, foodID: String = "") {
        self.title = title
        self.detail = detail
        self.nutrientRaw = nutrient?.rawValue ?? ""
        self.source = source
        self.foodID = foodID
    }

    var nutrient: Nutrient? { Nutrient(rawValue: nutrientRaw) }
}

/// Antwort der KI (Format im Proxy unter recipes/vegan.ts).
struct PlateAnalysis: Codable, Equatable {
    var isFood: Bool
    var mealName: String
    var veganStatus: String
    var veganFlags: [VeganFlag]
    var items: [PlateItem]
    var total: NutrientAmounts
    var confidence: String
    var swaps: [Swap]
    var absorptionTip: String
    var note: String

    enum CodingKeys: String, CodingKey {
        case isFood = "is_food", mealName = "meal_name", veganStatus = "vegan_status", veganFlags = "vegan_flags"
        case items, total, confidence, swaps, absorptionTip = "absorption_tip", note
    }
}

struct VeganFlag: Codable, Equatable, Hashable {
    var item: String
    var reason: String
}

struct PlateItem: Codable, Equatable, Identifiable {
    var id: String { name + String(grams) }
    var name: String
    var grams: Double
    var amounts: NutrientAmounts
    /// Wo die Zutat im Foto liegt; fehlt bei älteren Antworten.
    var box: ItemBox?

    enum CodingKeys: String, CodingKey { case name, grams, box }

    init(name: String, grams: Double, amounts: NutrientAmounts, box: ItemBox? = nil) {
        self.box = box
        self.name = name
        self.grams = grams
        self.amounts = amounts
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name = try c.decode(String.self, forKey: .name)
        grams = try c.decode(Double.self, forKey: .grams)
        amounts = try NutrientAmounts(from: decoder)
        box = try? c.decodeIfPresent(ItemBox.self, forKey: .box)
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(name, forKey: .name)
        try c.encode(grams, forKey: .grams)
        try c.encodeIfPresent(box, forKey: .box)
        try amounts.encode(to: encoder)
    }
}

/// Rechteck um eine Zutat in Anteilen des Fotos (0 bis 1), Ursprung oben links.
struct ItemBox: Codable, Equatable {
    var x: Double
    var y: Double
    var w: Double
    var h: Double

    /// Nur eine Lage, die im Foto liegt und groß genug für einen scharfen Ausschnitt ist.
    var isUsable: Bool {
        x >= 0 && y >= 0 && w >= 0.12 && h >= 0.12 && x + w <= 1.01 && y + h <= 1.01
    }
}

struct Swap: Codable, Equatable, Hashable, Identifiable {
    var id: String { from + to }
    var from: String
    var to: String
    var nutrient: String
    var gain: String

    var nutrientValue: Nutrient? { Nutrient(rawValue: nutrient) }
}

extension Array where Element == Plate {
    func on(_ day: Date, calendar: Calendar = .current) -> [Plate] {
        filter { calendar.isDate($0.date, inSameDayAs: day) }
    }

    /// Für die Felder des Tellers.
    var meals: [PlateFill.Meal] {
        map { PlateFill.Meal(id: $0.id, name: $0.name, date: $0.date, amounts: $0.amounts, hasPhoto: $0.source != "table" && $0.photo != nil) }
    }

    var entries: [WeekStatus.Entry] { map { WeekStatus.Entry(date: $0.date, amounts: $0.amounts, uncertain: $0.confidence == "low") } }
}

extension Array where Element == SupplementLog {
    var taken: [WeekStatus.SupplementTaken] {
        compactMap { log in log.supplement.map { WeekStatus.SupplementTaken(date: log.date, supplement: $0) } }
    }
}
