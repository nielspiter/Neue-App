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
    /// B12 von der Packung bestätigt. Ohne diese Angabe zählt B12 aus einem Foto nicht.
    var b12Confirmed: Bool = false
    /// Algen dabei: Das Jod darin ist nicht schätzbar.
    var seaweed: Bool = false
    /// Nachträglich geänderte Menge, bezogen auf den Eintrag.
    var portionFactor: Double = 1

    init(date: Date = AppClock.now, name: String, amounts: NutrientAmounts, confidence: String = "medium", veganStatus: String = "vegan",
         photo: Data? = nil, swaps: [Swap] = [], plantNames: [String] = [], source: String = "photo",
         b12Confirmed: Bool = false, seaweed: Bool = false) {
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
        self.b12Confirmed = b12Confirmed
        self.seaweed = seaweed
    }

    var amounts: NutrientAmounts {
        let isKnown = source == "table" || b12Confirmed
        return NutrientAmounts(kcal: kcal, protein: protein, iron: iron, calcium: calcium, iodine: iodine, b12: isKnown ? b12 : 0, omega3: omega3)
            .scaled(portionFactor)
    }

    /// Derselbe Teller noch einmal, zu einer anderen Zeit.
    func copy(date: Date = AppClock.now) -> Plate {
        Plate(date: date, name: name, amounts: amounts, confidence: confidence, veganStatus: veganStatus, photo: photo, swaps: swaps,
              plantNames: plantNames, source: source, b12Confirmed: b12Confirmed, seaweed: seaweed)
    }

    /// Tierisches oder Unklares: Die App weist darauf hin.
    var needsVeganCheck: Bool { VeganStatus.needsCheck(veganStatus) }

    var swaps: [Swap] {
        guard let swapsData else { return [] }
        return (try? JSONDecoder().decode([Swap].self, from: swapsData)) ?? []
    }
}

/// Vegan-Einschätzung eines Tellers. "own" = selbst eingetragen, von niemandem geprüft.
enum VeganStatus {
    static func needsCheck(_ status: String) -> Bool { status != "vegan" && status != "own" }

    /// Frühere Einträge ohne Foto tragen noch "vegan", obwohl nichts geprüft wurde.
    static func label(_ status: String, source: String) -> String {
        switch status {
        case "vegan": return T(source == "table" ? "vegan.own" : "vegan.ok")
        case "own": return T("vegan.own")
        case "not_vegan": return T("vegan.not")
        default: return T("vegan.unsure")
        }
    }
}

/// Eine abgehakte Ergänzung (z. B. B12-Tablette) an einem Tag.
@Model
final class SupplementLog {
    var date: Date = Date()
    var kind: String = Supplement.b12.rawValue
    /// Galt beim Abhaken die B12-Wochendosis? Haken aus früheren Fassungen bekommen die Angabe beim ersten Start (`stampOld`).
    var weekly: Bool?

    init(date: Date = AppClock.now, supplement: Supplement, targets: NutrientTargets) {
        self.date = date
        self.kind = supplement.rawValue
        self.weekly = SupplementCover.isWeekly(supplement, targets: targets)
    }

    var supplement: Supplement? { Supplement(rawValue: kind) }
    var taken: WeekStatus.SupplementTaken? {
        supplement.map { WeekStatus.SupplementTaken(date: date, supplement: $0, weekly: weekly) }
    }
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
    /// Enthält Algen; fehlt bei älteren Antworten, dann entscheidet der Name.
    var seaweed: Bool?

    enum CodingKeys: String, CodingKey { case name, grams, box, seaweed }

    init(name: String, grams: Double, amounts: NutrientAmounts, box: ItemBox? = nil, seaweed: Bool? = nil) {
        self.box = box
        self.seaweed = seaweed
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
        seaweed = try? c.decodeIfPresent(Bool.self, forKey: .seaweed)
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(name, forKey: .name)
        try c.encode(grams, forKey: .grams)
        try c.encodeIfPresent(box, forKey: .box)
        try c.encodeIfPresent(seaweed, forKey: .seaweed)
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

    var entries: [WeekStatus.Entry] { map { WeekStatus.Entry(date: $0.date, amounts: $0.amounts, uncertain: $0.confidence == "low", seaweed: $0.seaweed) } }
}

extension Array where Element == SupplementLog {
    var taken: [WeekStatus.SupplementTaken] {
        compactMap(\.taken)
    }

    /// Haken ohne Angabe behalten die Dosis, die jetzt eingestellt ist. Danach ändert kein Umschalten mehr etwas an ihnen.
    func stampOld(targets: NutrientTargets) {
        for log in self where log.weekly == nil {
            if let supplement = log.supplement { log.weekly = SupplementCover.isWeekly(supplement, targets: targets) }
        }
    }
}
