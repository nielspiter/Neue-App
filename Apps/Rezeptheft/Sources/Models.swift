import Foundation
import SwiftData

/// Ein gespeichertes Rezept (nur auf diesem iPhone).
@Model
final class SavedRecipe {
    var id: UUID = UUID()
    var title: String = ""
    var sourceURL: String?
    var sourceName: String?
    /// web, social, text, photo, screenshot, manual
    var origin: String = "manual"
    var servings: Int = 2
    var minutes: Int?
    var ingredients: [String] = []
    var steps: [String] = []
    var notes: String = ""
    @Attribute(.externalStorage) var imageData: Data?
    var cookbookIDs: [UUID] = []
    var createdAt: Date = Date()
    var lastCookedAt: Date?
    var favorite: Bool = false
    /// Festgelegtes Zeichnungs-Motiv (`DishMotif.rawValue`), beim Prüfen einmal gewählt; leer = aus Titel und Zutaten.
    /// Neues Feld mit Standardwert: bestehende Speicher werden ohne Zutun übernommen.
    var dishMotif: String = ""

    /// `id`: Kennung aus dem Entwurf (damit die Zeichnung beim Prüfen und nach dem Speichern dieselbe ist).
    init(draft: RecipeDraft, cookbookIDs: [UUID] = [], now: Date = .now, id: UUID? = nil) {
        if let id { self.id = id }
        title = draft.title.trimmingCharacters(in: .whitespacesAndNewlines)
        sourceURL = draft.sourceURL
        sourceName = draft.sourceName
        origin = draft.origin
        servings = max(1, draft.servings)
        minutes = draft.minutes
        ingredients = draft.ingredients
        steps = draft.steps
        imageData = draft.imageData
        dishMotif = draft.dishMotif
        self.cookbookIDs = cookbookIDs
        createdAt = now
    }

    var parsedIngredients: [IngredientLine] { ingredients.map(IngredientParser.parse) }

    var draft: RecipeDraft {
        RecipeDraft(title: title, sourceURL: sourceURL, sourceName: sourceName, servings: servings, minutes: minutes,
                    ingredients: ingredients, steps: steps, imageURL: nil, imageData: imageData, origin: origin,
                    dishMotif: dishMotif)
    }

    func apply(_ d: RecipeDraft) {
        title = d.title.trimmingCharacters(in: .whitespacesAndNewlines)
        servings = max(1, d.servings)
        minutes = d.minutes
        ingredients = d.ingredients.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        steps = d.steps.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        if d.imageData != nil { imageData = d.imageData }
        if !d.dishMotif.isEmpty { dishMotif = d.dishMotif }
    }

    /// Kurzer Herkunftstext („von instagram.com“, „aus dem Kochbuch fotografiert“).
    var originLabel: String {
        switch origin {
        case "social", "web": return T("origin.from", sourceName ?? T("origin.web"))
        case "photo": return T("origin.photo")
        case "screenshot": return T("origin.screenshot")
        case "text": return T("origin.text")
        default: return T("origin.manual")
        }
    }
}

/// Eigener Ordner für Rezepte. Ein Rezept kann in mehreren Kochbüchern stehen.
@Model
final class Cookbook {
    var id: UUID = UUID()
    var name: String = ""
    var symbol: String = "book.closed"
    var sortIndex: Int = 0
    var createdAt: Date = Date()

    init(name: String, symbol: String = "book.closed", sortIndex: Int = 0) {
        self.name = name
        self.symbol = symbol
        self.sortIndex = sortIndex
    }
}

/// Mahlzeit im Wochenplan.
enum Meal: String, CaseIterable, Codable, Identifiable, Sendable {
    case breakfast, lunch, dinner, snack
    var id: String { rawValue }
    var title: String { T("meal.\(rawValue)") }
    var symbol: String {
        switch self {
        case .breakfast: return "sunrise"
        case .lunch: return "sun.max"
        case .dinner: return "moon.stars"
        case .snack: return "cup.and.saucer"
        }
    }
}

/// Ein Eintrag im Wochenplan: Tag × Mahlzeit → Rezept (oder freier Text wie „Reste“).
@Model
final class PlanEntry {
    var id: UUID = UUID()
    /// Tagesbeginn (Kalender des Geräts).
    var day: Date = Date()
    var meal: String = Meal.dinner.rawValue
    var recipeID: UUID?
    var text: String = ""
    var servings: Int = 2
    var createdAt: Date = Date()

    init(day: Date, meal: Meal, recipeID: UUID?, servings: Int, text: String = "", calendar: Calendar = .current) {
        self.day = calendar.startOfDay(for: day)
        self.meal = meal.rawValue
        self.recipeID = recipeID
        self.servings = max(1, servings)
        self.text = text
    }

    var mealKind: Meal { Meal(rawValue: meal) ?? .dinner }
}

/// Eigener Eintrag auf der Einkaufsliste (nicht aus dem Plan).
@Model
final class ShoppingExtra {
    var id: UUID = UUID()
    var text: String = ""
    var aisle: String = Aisle.other.rawValue
    var checked: Bool = false
    var createdAt: Date = Date()

    init(text: String) {
        self.text = text
        self.aisle = Aisle.classify(text).rawValue
    }
}

/// Rezept, das ohne Plan für eine Woche auf die Einkaufsliste gelegt wurde („Zur Einkaufsliste“ auf der Rezeptseite).
/// Neues Modell mit Standardwerten: bestehende Speicher bekommen nur eine leere neue Tabelle.
@Model
final class ShoppingRecipe {
    var id: UUID = UUID()
    /// Wochenbeginn der Liste, auf der das Rezept steht.
    var weekStart: Date = Date()
    var recipeID: UUID = UUID()
    var servings: Int = 2
    /// Zutatenzeilen des Rezepts (unverändert), die abgewählt wurden („habe ich schon“).
    var skipped: [String] = []
    var createdAt: Date = Date()

    init(recipeID: UUID, weekStart: Date, servings: Int, skipped: [String]) {
        self.recipeID = recipeID
        self.weekStart = weekStart
        self.servings = max(1, servings)
        self.skipped = skipped
    }
}

/// Abgehakte Zeile der berechneten Liste (Schlüssel aus `ShoppingLine.id` und Wochenbeginn).
@Model
final class ShoppingCheck {
    var key: String = ""
    var weekStart: Date = Date()
    var checkedAt: Date = Date()

    init(key: String, weekStart: Date) {
        self.key = key
        self.weekStart = weekStart
    }
}

/// „Habe ich immer“: Grundzutat, die nie auf der Liste erscheint (Salz, Öl …).
@Model
final class PantryStaple {
    var key: String = ""
    var name: String = ""

    init(name: String) {
        self.name = name
        self.key = IngredientParser.key(for: name)
    }
}

/// Alle Modelle für den Speicher.
enum Store {
    static let models: [any PersistentModel.Type] = [SavedRecipe.self, Cookbook.self, PlanEntry.self, ShoppingExtra.self, ShoppingCheck.self, PantryStaple.self, ShoppingRecipe.self]
}

/// Gratis-Grenze: 5 gelungene Importe je Kalenderwoche (wie das Leitbild). Von Hand schreiben zählt nicht.
enum ImportAllowance {
    static let freePerWeek = 5
    static let key = "import.timestamps"

    static func used(now: Date = .now, calendar: Calendar = .current, defaults: UserDefaults = .standard) -> Int {
        let stamps = defaults.array(forKey: key) as? [Double] ?? []
        guard let week = calendar.dateInterval(of: .weekOfYear, for: now) else { return 0 }
        return stamps.map { Date(timeIntervalSince1970: $0) }.filter { week.contains($0) }.count
    }

    static func remaining(now: Date = .now, calendar: Calendar = .current, defaults: UserDefaults = .standard) -> Int {
        max(0, freePerWeek - used(now: now, calendar: calendar, defaults: defaults))
    }

    /// Nach einem gelungenen Import aufrufen (nur ohne Abo nötig, schadet mit Abo nicht).
    static func record(now: Date = .now, defaults: UserDefaults = .standard) {
        var stamps = defaults.array(forKey: key) as? [Double] ?? []
        stamps.append(now.timeIntervalSince1970)
        // Nur die letzten 8 Wochen aufbewahren.
        let cutoff = now.addingTimeInterval(-56 * 86_400).timeIntervalSince1970
        defaults.set(stamps.filter { $0 >= cutoff }, forKey: key)
    }
}

/// Wochen-Helfer (Montag als Wochenbeginn, wenn der Kalender es so will).
enum Week {
    static func start(of date: Date, calendar: Calendar = .current) -> Date {
        calendar.dateInterval(of: .weekOfYear, for: date)?.start ?? calendar.startOfDay(for: date)
    }

    static func days(from start: Date, calendar: Calendar = .current) -> [Date] {
        (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    }
}

/// Einkaufsliste aus dem Plan einer Woche: Mengen nach Portionen umgerechnet, zusammengezählt, ohne „Habe ich immer“.
enum ShoppingBuilder {
    /// `extras`: Rezepte, die ohne Plan auf die Liste gelegt wurden (je mit eigener Portionenzahl und abgewählten Zeilen).
    static func lines(entries: [PlanEntry], recipes: [SavedRecipe], staples: Set<String>,
                      extras: [ShoppingRecipe] = []) -> [ShoppingLine] {
        let byID = Dictionary(recipes.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        var items: [ShoppingMerger.Item] = []
        for entry in entries.sorted(by: { ($0.day, $0.meal) < ($1.day, $1.meal) }) {
            guard let id = entry.recipeID, let recipe = byID[id] else { continue }
            let factor = Double(entry.servings) / Double(max(1, recipe.servings))
            for line in recipe.parsedIngredients where !staples.contains(line.key) {
                items.append(.init(line: line.scaled(by: factor), recipe: recipe.title))
            }
        }
        for extra in extras.sorted(by: { $0.createdAt < $1.createdAt }) {
            guard let recipe = byID[extra.recipeID] else { continue }
            let factor = Double(extra.servings) / Double(max(1, recipe.servings))
            let skipped = Set(extra.skipped)
            for text in recipe.ingredients where !skipped.contains(text) {
                let line = IngredientParser.parse(text)
                guard !staples.contains(line.key) else { continue }
                items.append(.init(line: line.scaled(by: factor), recipe: recipe.title))
            }
        }
        return ShoppingMerger.merge(items)
    }

    /// Rezepte ohne Plan, die in der Woche ab `weekStart` auf der Liste stehen.
    static func extras(_ all: [ShoppingRecipe], weekStart: Date, calendar: Calendar = .current) -> [ShoppingRecipe] {
        all.filter { calendar.isDate($0.weekStart, inSameDayAs: weekStart) }
    }
}
