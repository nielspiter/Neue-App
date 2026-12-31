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
    /// Weitere Nährwerte wie bei `Meal.microsData`.
    var microsData: Data? = nil
    /// Eigene Reihenfolge in der Bibliothek (0 zuerst); gleiche Zahl: neuester zuerst (`FavoriteOrder`).
    var sortOrder: Int = 0
    /// „Verträglich“ (E-08): bei wenig Appetit zeigen Ideen diesen Favoriten zuerst. Gepflegt in `PL-EIG`.
    var tolerable: Bool = false
    /// Eigene Eiweiß-Stufe wie bei `Meal.proteinConfidence`; leer = die der Kalorien.
    var proteinConfidence: String = ""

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
        self.microsData = meal.microsData
        self.proteinConfidence = meal.proteinConfidence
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
        meal.microsData = microsData
        meal.proteinConfidence = proteinConfidence
        return meal
    }

    /// Gleiche Regel wie `Meal.proteinCompact`: geschätztes Eiweiß mit „ca.“, wie die Kalorien daneben.
    var proteinCompact: String {
        let origin = Meal.Origin(rawValue: source)
        let isEstimate = (origin == .photo || origin == .text) && !confirmed
        guard isEstimate else {
            let missing = MissingMacros.ofEntry(items: items, protein: protein, carbs: carbs, fat: fat)
            return missing.contains(.protein) ? T("gp408.na.short") : "\(protein.whole) g"
        }
        let span = proteinHigh > 0 && proteinHigh >= proteinLow
            ? (low: proteinLow, high: proteinHigh)
            : MealEstimate.proteinRange(protein: protein, confidence: Confidence(confidence), mixedDish: false)
        guard span.high > span.low else { return "\(protein.whole) g" }
        return ApproxDisplay.gramsText(protein)
    }

    /// Gleiche Regel wie `Meal.kcalText`: eine unbestätigte KI-Schätzung mit „ca.“, sonst eine Zahl.
    var kcalText: String {
        let origin = Meal.Origin(rawValue: source)
        let isEstimate = (origin == .photo || origin == .text) && !confirmed
        return ApproxDisplay.kcalText(kcal, estimate: isEstimate)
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
    /// GP-0153: In Stufe 2 (neue Oberfläche) läuft jeder Weg über `Z2EntrySave.toggle`, das Herausnehmen zeigt dann
    /// „Rückgängig“ in der einen Leiste. Stufe 1 und alte Oberfläche bleiben wie bisher (ohne Leiste).
    static func toggle(_ meal: Meal, favorites: [FavoriteMeal], in context: ModelContext,
                       defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default,
                       bar: UndoBar = .shared) {
        if Z2EntrySave.isOn(defaults: defaults, fallback: fallback) {
            Z2EntrySave.toggle(meal, favorites: favorites, in: context, defaults: defaults, fallback: fallback, bar: bar)
            return
        }
        let k = key(meal.name)
        let existing = favorites.filter { $0.key == k }
        if existing.isEmpty {
            context.insert(FavoriteMeal(from: meal))
        } else {
            for favorite in existing { context.delete(favorite) }
        }
        SaveTrouble.save(context)
    }
}

extension Meal {
    /// Dieselbe Mahlzeit noch einmal, mit neuer Uhrzeit. Herkunft, Spanne und Bestätigung wandern mit:
    /// eine wiederholte Schätzung bleibt eine Schätzung. Auch eine berichtigte Menge („180 g“) bleibt stehen.
    func repeated(at date: Date = .now) -> Meal {
        let copy = Meal(date: date, name: name, kcal: kcal, protein: protein, carbs: carbs, fat: fat,
                        confidence: confidence, photo: photo, items: items,
                        origin: origin, kcalLow: kcalLow, kcalHigh: kcalHigh,
                        proteinLow: proteinLow, proteinHigh: proteinHigh)
        copy.confirmed = confirmed
        copy.microsData = microsData
        copy.proteinConfidence = proteinConfidence
        copy.amount = amount
        copy.unit = unit
        copy.servedShare = servedShare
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
        SaveTrouble.save(context)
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

    /// Was oben auf der Karte steht, wenn noch etwas offen ist: genau eine Zeile, nie genauer als die Schätzung
    /// (Prüfung 30.11., Messlatte: keine Schein-Genauigkeit). Mit Schätzungen die Spanne auf 100 kcal gerundet
    /// („Noch etwa 1.300 bis 1.900 kcal“), sonst eine Zahl auf 50 kcal gerundet („Noch etwa 1.600 kcal“).
    enum Remaining: Equatable {
        case about(Double)
        case range(low: Double, high: Double)
    }

    static func remaining(target: Double, total: Double, low: Double, high: Double, hasEstimates: Bool) -> Remaining {
        guard hasEstimates else { return .about(roundedRemaining(target - total, step: 50)) }
        let from = roundedRemaining(target - high, step: 100)
        let to = roundedRemaining(target - low, step: 100)
        return from >= to ? .about(to) : .range(low: from, high: to)
    }

    /// Auf `step` kcal gerundet. Ein Rest unter einem Schritt wird auf 10 kcal gerundet (mindestens 10),
    /// damit nie „etwa 0 kcal“ dasteht, solange noch etwas offen ist.
    static func roundedRemaining(_ kcal: Double, step: Double) -> Double {
        guard kcal > 0 else { return 0 }
        guard kcal >= step else { return max(MealEstimate.rounded(kcal), 10) }
        return (kcal / step).rounded() * step
    }

    /// Idee an Stelle `index`; „Andere Idee“ zählt weiter und fängt am Ende wieder vorn an.
    static func idea(_ ideas: [FillUpFood], index: Int) -> FillUpFood? {
        guard !ideas.isEmpty else { return nil }
        return ideas[((index % ideas.count) + ideas.count) % ideas.count]
    }
}
