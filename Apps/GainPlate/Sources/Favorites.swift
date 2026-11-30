import Foundation
import SwiftData
import PhotoCore

/// Gemerkte Mahlzeit („Als Favorit merken“): die Portion wird mit allen Werten gespeichert und mit einem Tipp
/// wieder eingetragen, ohne KI. Liegt nur auf dem iPhone. Eine Schätzung bleibt dabei eine Schätzung (Spanne, Herkunft).
@Model
final class FavoriteMeal {
    /// Name klein und ohne Leerzeichen am Rand: ein Gericht ist nur einmal Favorit.
    var key: String = ""
    var name: String = ""
    var created: Date = Date()
    var kcal: Double = 0
    var protein: Double = 0
    var carbs: Double = 0
    var fat: Double = 0
    var confidence: String = "manual"
    /// Herkunft wie bei `Meal.source` (`Meal.Origin`).
    var source: String = ""
    var kcalLow: Double = 0
    var kcalHigh: Double = 0
    var proteinLow: Double = 0
    var proteinHigh: Double = 0
    var confirmed: Bool = false
    @Attribute(.externalStorage) var photo: Data?
    var itemsData: Data?

    init(from meal: Meal, created: Date = .now) {
        self.key = Favorites.key(meal.name)
        self.name = meal.name
        self.created = created
        self.kcal = meal.kcal
        self.protein = meal.protein
        self.carbs = meal.carbs
        self.fat = meal.fat
        self.confidence = meal.confidence
        self.source = meal.origin.rawValue
        self.kcalLow = meal.kcalLow
        self.kcalHigh = meal.kcalHigh
        self.proteinLow = meal.proteinLow
        self.proteinHigh = meal.proteinHigh
        self.confirmed = meal.confirmed
        self.photo = meal.photo
        self.itemsData = meal.itemsData
    }

    var items: [MealItem] {
        guard let itemsData else { return [] }
        return (try? JSONDecoder().decode([MealItem].self, from: itemsData)) ?? []
    }

    /// Die gemerkte Portion als neuer Tagebuch-Eintrag mit der jetzigen Uhrzeit.
    func booking(date: Date = .now) -> Meal {
        let meal = Meal(date: date, name: name, kcal: kcal, protein: protein, carbs: carbs, fat: fat,
                        confidence: confidence, photo: photo, items: items,
                        origin: Meal.Origin(rawValue: source), kcalLow: kcalLow, kcalHigh: kcalHigh,
                        proteinLow: proteinLow, proteinHigh: proteinHigh)
        meal.confirmed = confirmed
        return meal
    }

    /// Gleiche Regel wie `Meal.proteinCompact`: geschätztes Eiweiß mit „ca.“.
    var proteinCompact: String {
        let origin = Meal.Origin(rawValue: source)
        let isEstimate = (origin == .photo || origin == .text) && !confirmed
        return isEstimate ? T("protein.approx", protein.whole) : "\(protein.whole) g"
    }

    /// Gleiche Regel wie `Meal.kcalText`: eine unbestätigte KI-Schätzung mit Spanne, sonst eine Zahl.
    var kcalText: String {
        let origin = Meal.Origin(rawValue: source)
        let isEstimate = (origin == .photo || origin == .text) && !confirmed
        guard isEstimate else { return "\(kcal.whole) kcal" }
        let span = kcalHigh > kcalLow && kcalLow > 0
            ? (low: kcalLow, high: kcalHigh)
            : MealEstimate.range(kcal: kcal, confidence: Confidence(confidence), mixedDish: false)
        return T("kcal.span", span.low.whole, span.high.whole)
    }
}

enum Favorites {
    static func key(_ name: String) -> String {
        name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    static func isFavorite(_ meal: Meal, in favorites: [FavoriteMeal]) -> Bool {
        let k = key(meal.name)
        return favorites.contains { $0.key == k }
    }

    /// Merkt die Portion dieser Mahlzeit oder nimmt den Favoriten wieder heraus.
    static func toggle(_ meal: Meal, favorites: [FavoriteMeal], in context: ModelContext) {
        let k = key(meal.name)
        let existing = favorites.filter { $0.key == k }
        if existing.isEmpty {
            context.insert(FavoriteMeal(from: meal))
        } else {
            for favorite in existing { context.delete(favorite) }
        }
        try? context.save()
    }
}

extension Meal {
    /// Dieselbe Mahlzeit noch einmal, mit neuer Uhrzeit. Herkunft, Spanne und Bestätigung wandern mit:
    /// eine wiederholte Schätzung bleibt eine Schätzung.
    func repeated(at date: Date = .now) -> Meal {
        let copy = Meal(date: date, name: name, kcal: kcal, protein: protein, carbs: carbs, fat: fat,
                        confidence: confidence, photo: photo, items: items,
                        origin: origin, kcalLow: kcalLow, kcalHigh: kcalHigh,
                        proteinLow: proteinLow, proteinHigh: proteinHigh)
        copy.confirmed = confirmed
        return copy
    }
}

/// Gerade eingetragen, für einige Sekunden rückgängig zu machen. Hält nur die Kennung, nicht das Objekt,
/// damit ein inzwischen gelöschter Eintrag nichts kaputt macht.
struct BookedEntry: Equatable {
    let token = UUID()
    let mealID: UUID
    let name: String

    init(_ meal: Meal) {
        mealID = meal.id
        name = meal.name
    }

    /// Löscht den eben eingetragenen Eintrag wieder (falls es ihn noch gibt).
    func undo(in context: ModelContext) {
        let id = mealID
        let found = (try? context.fetch(FetchDescriptor<Meal>(predicate: #Predicate<Meal> { $0.id == id }))) ?? []
        for meal in found { context.delete(meal) }
        try? context.save()
    }
}

/// Zustand der ersten Karte auf „Heute“. Gleiche Regel wie das Tagebuch (`DayVerdict`): „erreicht“ nur, wenn auch
/// das untere Ende der Spanne reicht; liegt nur die Mitte drüber, heißt es „wahrscheinlich erreicht“.
/// In beiden Fällen schlägt die Karte kein weiteres Essen vor.
enum NextStepState: Equatable {
    /// Noch offen, Mitte der Schätzungen, auf 10 kcal gerundet.
    case open(remaining: Double)
    case likely
    case reached

    /// Drei Zustände (Astra-Nachtrag G-11): ganze Spanne unter dem Ziel = offen, Ergänzung anbieten; Ziel liegt in der
    /// Spanne = „kann schon erreicht sein“, ohne Aufforderung und ohne Restzahl; untere Grenze am Ziel = erreicht.
    static func make(total: Double, low: Double, high: Double, target: Double) -> NextStepState {
        if low >= target { return .reached }
        if max(high, total) >= target { return .likely }
        return .open(remaining: MealEstimate.rounded(target - total))
    }

    /// Idee an Stelle `index`; „Andere Idee“ zählt weiter und fängt am Ende wieder vorn an.
    static func idea(_ ideas: [FillUpFood], index: Int) -> FillUpFood? {
        guard !ideas.isEmpty else { return nil }
        return ideas[((index % ideas.count) + ideas.count) % ideas.count]
    }
}
