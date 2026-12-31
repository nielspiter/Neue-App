import Foundation
import SwiftData
import PhotoCore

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
    /// Von wem das Rezept ist („Oma“). Neues Feld mit Standardwert.
    var person: String = ""
    /// Stand die Portionenzahl im Original? Neues Feld mit Standardwert; sonst rechnet der Plan nicht um.
    var servingsKnown: Bool = true
    /// Wurde beim Speichern festgehalten, ob die Portionenzahl im Original stand? Rezepte von früher: nein (neues Feld mit Standardwert).
    var servingsChecked: Bool = false

    /// `id`: Kennung aus dem Entwurf (damit die Zeichnung beim Prüfen und nach dem Speichern dieselbe ist).
    init(draft: RecipeDraft, cookbookIDs: [UUID] = [], now: Date = .now, id: UUID? = nil) {
        if let id { self.id = id }
        title = draft.title.trimmingCharacters(in: .whitespacesAndNewlines)
        sourceURL = draft.sourceURL
        sourceName = draft.sourceName
        origin = draft.origin
        servings = max(1, draft.servings)
        servingsKnown = draft.servingsKnown
        servingsChecked = true
        minutes = draft.minutes
        ingredients = draft.ingredients
        steps = draft.steps
        imageData = draft.imageData
        dishMotif = draft.dishMotif
        person = draft.person.trimmingCharacters(in: .whitespacesAndNewlines)
        self.cookbookIDs = cookbookIDs
        createdAt = now
    }

    /// Älteres, eingelesenes Rezept mit 1 oder 2 Portionen: Die Zahl war damals oft nur eine Annahme. Die App ändert nichts, sie weist
    /// darauf hin, bis das Rezept einmal unter „Bearbeiten“ gesichert wurde.
    var servingsMaybeGuessed: Bool { !servingsChecked && servingsKnown && servings <= 2 && origin != "manual" }

    /// Zutaten ohne Zwischenüberschriften, Temperaturen und Allergiehinweise (zum Rechnen, Einkaufen und Zuordnen).
    var parsedIngredients: [IngredientLine] { ingredientRows.filter(\.isFood) }

    /// Alle Zeilen wie im Rezept, mit Zwischenüberschriften („Für den Teig“), Stelle für Stelle wie `ingredients`.
    var ingredientRows: [IngredientLine] { IngredientParser.parseAll(ingredients) }

    /// Portionen beim Einplanen: der Haushalt. Ist die Portionenzahl des Rezepts unbekannt, die ganze Menge wie im Rezept.
    func plannedServings(household: Int) -> Int { servingsKnown ? max(1, household) : max(1, servings) }

    var draft: RecipeDraft {
        RecipeDraft(title: title, sourceURL: sourceURL, sourceName: sourceName, servings: servings, servingsKnown: servingsKnown, minutes: minutes,
                    ingredients: ingredients, steps: steps, imageURL: nil, imageData: imageData, origin: origin,
                    dishMotif: dishMotif, person: person)
    }

    func apply(_ d: RecipeDraft) {
        title = d.title.trimmingCharacters(in: .whitespacesAndNewlines)
        servings = max(1, d.servings)
        servingsKnown = d.servingsKnown
        servingsChecked = true
        minutes = d.minutes
        ingredients = d.ingredients.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        steps = d.steps.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        if d.imageData != nil { imageData = d.imageData }
        if !d.dishMotif.isEmpty { dishMotif = d.dishMotif }
        person = d.person.trimmingCharacters(in: .whitespacesAndNewlines)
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

/// Kalendertag als Text „2026-12-24“. Anders als ein Zeitpunkt verschiebt er sich auf Reisen und bei der Zeitumstellung nicht.
enum DayKey {
    static func calendar(_ base: Calendar = .current) -> Calendar {
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = base.timeZone
        return gregorian
    }

    static func string(_ date: Date, calendar base: Calendar = .current) -> String {
        let parts = calendar(base).dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }

    static func date(_ key: String, calendar base: Calendar = .current) -> Date? {
        let parts = key.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        let gregorian = calendar(base)
        return gregorian.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2]))
            .map { gregorian.startOfDay(for: $0) }
    }

    /// Die sieben Tage einer Woche.
    static func week(from start: Date, calendar: Calendar = TextLanguage.calendar) -> Set<String> {
        Set(Week.days(from: start, calendar: calendar).map { string($0, calendar: calendar) })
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
    /// Tagesbeginn beim Eintragen (nur für ältere Einträge ohne `dayKey`).
    var day: Date = Date()
    /// Kalendertag „2026-12-24“, unabhängig von der Zeitzone. Neues Feld mit Standardwert.
    var dayKey: String = ""
    var meal: String = Meal.dinner.rawValue
    var recipeID: UUID?
    var text: String = ""
    var servings: Int = 2
    var createdAt: Date = Date()

    init(day: Date, meal: Meal, recipeID: UUID?, servings: Int, text: String = "", calendar: Calendar = TextLanguage.calendar) {
        self.day = calendar.startOfDay(for: day)
        self.dayKey = DayKey.string(day, calendar: calendar)
        self.meal = meal.rawValue
        self.recipeID = recipeID
        self.servings = max(1, servings)
        self.text = text
    }

    var mealKind: Meal { Meal(rawValue: meal) ?? .dinner }

    /// Tag des Eintrags als Schlüssel.
    var key: String { dayKey.isEmpty ? DayKey.string(day) : dayKey }

    func isOn(_ date: Date) -> Bool { key == DayKey.string(date) }

    /// Auf einen anderen Tag legen.
    func move(to date: Date, calendar: Calendar = TextLanguage.calendar) {
        day = calendar.startOfDay(for: date)
        dayKey = DayKey.string(date, calendar: calendar)
    }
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

    /// Alles, was den Eintrag ausmacht, für „Rückgängig“ nach dem Löschen.
    struct Copy: Equatable {
        let id: UUID
        let text: String
        let aisle: String
        let checked: Bool
        let createdAt: Date
    }

    var copy: Copy { Copy(id: id, text: text, aisle: aisle, checked: checked, createdAt: createdAt) }

    init(_ copy: Copy) {
        id = copy.id
        text = copy.text
        aisle = copy.aisle
        checked = copy.checked
        createdAt = copy.createdAt
    }
}

/// Rezept, das ohne Plan für eine Woche auf die Einkaufsliste gelegt wurde („Zur Einkaufsliste“ auf der Rezeptseite).
/// Neues Modell mit Standardwerten: bestehende Speicher bekommen nur eine leere neue Tabelle.
@Model
final class ShoppingRecipe {
    var id: UUID = UUID()
    /// Wochenbeginn der Liste, auf der das Rezept steht.
    var weekStart: Date = Date()
    /// Wochenbeginn als Kalendertag. Neues Feld mit Standardwert.
    var weekKey: String = ""
    var recipeID: UUID = UUID()
    var servings: Int = 2
    /// Zutatenzeilen des Rezepts (unverändert), die abgewählt wurden („habe ich schon“).
    var skipped: [String] = []
    var createdAt: Date = Date()

    init(recipeID: UUID, weekStart: Date, servings: Int, skipped: [String]) {
        self.recipeID = recipeID
        self.weekStart = weekStart
        self.weekKey = DayKey.string(weekStart)
        self.servings = max(1, servings)
        self.skipped = skipped
    }

    /// Gehört zur Woche mit diesen Tagen.
    func isIn(_ week: Set<String>) -> Bool { week.contains(weekKey.isEmpty ? DayKey.string(weekStart) : weekKey) }
}

/// Abgehakte Zeile der berechneten Liste (Schlüssel aus `ShoppingLine.id` und Wochenbeginn).
@Model
final class ShoppingCheck {
    var key: String = ""
    var weekStart: Date = Date()
    var checkedAt: Date = Date()
    /// Wochenbeginn als Kalendertag. Neue Felder mit Standardwerten.
    var weekKey: String = ""
    /// Menge und Einheit beim Abhaken: Kommt später mehr dazu, ist nur der Rest wieder offen.
    var quantity: Double?
    var unit: String = ""
    /// Mit „Erledigte leeren“ ausgeblendet.
    var cleared: Bool = false

    init(line: ShoppingLine, weekStart: Date) {
        self.key = line.id
        self.weekStart = weekStart
        self.weekKey = DayKey.string(weekStart)
        note(line)
    }

    /// Merkt die ganze Menge der Zeile als besorgt.
    func note(_ line: ShoppingLine) {
        quantity = line.quantity
        unit = line.unit?.rawValue ?? ""
        cleared = false
        checkedAt = Date()
    }

    func isIn(_ week: Set<String>) -> Bool { week.contains(weekKey.isEmpty ? DayKey.string(weekStart) : weekKey) }

    var record: ShoppingProgress.Check {
        ShoppingProgress.Check(key: key, quantity: quantity, unit: MeasureUnit(rawValue: unit), cleared: cleared)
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

    /// Schlüssel aus dem Namen: Früher war „Mehl, glutenfrei“ als „mehl“ gemerkt und blendete jedes Mehl aus.
    var currentKey: String { name.isEmpty ? key : IngredientParser.key(for: name) }
}

/// Alle Modelle für den Speicher.
enum Store {
    static let models: [any PersistentModel.Type] = [SavedRecipe.self, Cookbook.self, PlanEntry.self, ShoppingExtra.self, ShoppingCheck.self, PantryStaple.self, ShoppingRecipe.self]
}

/// Gratis-Grenze: 5 gelungene Importe je Kalenderwoche (wie das Leitbild). Von Hand schreiben zählt nicht.
enum ImportAllowance {
    static let freePerWeek = 5
    static let key = "import.timestamps"

    static func used(now: Date = .now, calendar: Calendar = TextLanguage.calendar, defaults: UserDefaults = .standard) -> Int {
        let stamps = defaults.array(forKey: key) as? [Double] ?? []
        guard let week = calendar.dateInterval(of: .weekOfYear, for: now) else { return 0 }
        return stamps.map { Date(timeIntervalSince1970: $0) }.filter { week.contains($0) }.count
    }

    static func remaining(now: Date = .now, calendar: Calendar = TextLanguage.calendar, defaults: UserDefaults = .standard) -> Int {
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
    static func start(of date: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
        calendar.dateInterval(of: .weekOfYear, for: date)?.start ?? calendar.startOfDay(for: date)
    }

    static func days(from start: Date, calendar: Calendar = TextLanguage.calendar) -> [Date] {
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
        for entry in entries.sorted(by: { ($0.key, $0.meal) < ($1.key, $1.meal) }) {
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
            for (text, line) in zip(recipe.ingredients, recipe.ingredientRows) where !skipped.contains(text) {
                guard line.isFood, !staples.contains(line.key) else { continue }
                items.append(.init(line: line.scaled(by: factor), recipe: recipe.title))
            }
        }
        return ShoppingMerger.merge(items)
    }

    /// Rezepte ohne Plan, die in der Woche ab `weekStart` auf der Liste stehen.
    static func extras(_ all: [ShoppingRecipe], weekStart: Date, calendar: Calendar = TextLanguage.calendar) -> [ShoppingRecipe] {
        let week = DayKey.week(from: weekStart, calendar: calendar)
        return all.filter { $0.isIn(week) }
    }

    /// Zeilen einer Woche mit ihrem Stand (offen, abgehakt, ausgeblendet).
    static func week(_ weekStart: Date, entries: [PlanEntry], recipes: [SavedRecipe], staples: [PantryStaple],
                     listed: [ShoppingRecipe], checks: [ShoppingCheck]) -> [ShoppingProgress.Row] {
        let days = DayKey.week(from: weekStart)
        let merged = Self.lines(entries: entries.filter { days.contains($0.key) }, recipes: recipes, staples: Set(staples.map(\.currentKey)),
                          extras: listed.filter { $0.isIn(days) })
        return ShoppingProgress.rows(merged, checks: checks.filter { $0.isIn(days) }.map(\.record))
    }
}

/// Stand der berechneten Einkaufsliste: was abgehakt ist und was durch neue Pläne wieder dazukommt.
enum ShoppingProgress {
    struct Check: Equatable, Sendable {
        var key: String
        var quantity: Double?
        var unit: MeasureUnit?
        var cleared: Bool = false
    }

    struct Row: Equatable, Sendable {
        enum State: Equatable, Sendable { case open, checked, cleared }

        /// Zeile wie anzuzeigen (bei Nachkauf nur mit der fehlenden Menge).
        var line: ShoppingLine
        /// Zeile mit der ganzen Menge der Woche (wird beim Abhaken gemerkt).
        var full: ShoppingLine
        var state: State
        /// Schon besorgte Menge in der Einheit von `line`, wenn nur noch der Rest fehlt.
        var had: Double?
    }

    /// Zahl der Zutaten, die für ein Rezept noch fehlen. `before`: Rezepte, die bis dahin auch dran sind. Reicht das schon
    /// Besorgte für alle zusammen, fehlt nichts („2 Zwiebeln für morgen“ zählen heute nicht mit).
    static func missing(_ rows: [Row], for recipe: String, before: Set<String> = []) -> Int {
        missingRows(rows, for: recipe, before: before).count
    }

    /// Die Zeilen dazu, nach derselben Regel.
    static func missingRows(_ rows: [Row], for recipe: String, before: Set<String> = []) -> [Row] {
        let sooner = before.union([recipe])
        return rows.filter { row in
            guard row.state == .open, row.full.recipes.contains(recipe) else { return false }
            guard let had = row.had else { return true }
            let parts = row.full.parts.filter { sooner.contains($0.recipe) }
            guard !parts.isEmpty, parts.allSatisfy({ $0.quantity != nil }) else { return true }
            return parts.compactMap(\.quantity).reduce(0, +) > had * 1.01 + 0.001
        }
    }

    static func rows(_ lines: [ShoppingLine], checks: [Check]) -> [Row] {
        let byKey = Dictionary(checks.map { ($0.key, $0) }, uniquingKeysWith: { _, b in b })
        return lines.map { line in
            guard let check = byKey[line.id] else { return Row(line: line, full: line, state: .open, had: nil) }
            let state: Row.State = check.cleared ? .cleared : .checked
            guard let need = line.quantity, let bought = check.quantity else {
                return Row(line: line, full: line, state: state, had: nil)
            }
            let had = ShoppingMerger.convert(bought, from: check.unit, to: line.unit)
            // Kleine Rundungsreste zählen nicht als Nachkauf.
            guard need > had * 1.01 + 0.001 else { return Row(line: line, full: line, state: state, had: nil) }
            var rest = line
            rest.quantity = need - had
            // „2–3“, davon 2 besorgt: noch 1 (die Spanne sagt dann nichts mehr).
            rest.lower = line.lower.map { $0 - had }.flatMap { $0 > 0 ? $0 : nil }
            // Teilmengen je Rezept passen nicht mehr zum Rest: nur die Rezeptnamen zeigen.
            rest.parts = line.parts.map { ShoppingPart(recipe: $0.recipe, quantity: nil) }
            return Row(line: rest, full: line, state: .open, had: had)
        }
    }
}
