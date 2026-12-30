import Foundation
import SwiftData

/// Sicherung aller Rezepte mit Fotos und Kochbüchern als eine Datei, die sich wieder einlesen lässt (auch ohne Abo).
/// Einlesen fügt nur hinzu: Vorhandene Rezepte werden nie überschrieben.
struct RecipeArchive: Codable, Sendable {
    static let marker = "cooktab"

    struct Recipe: Codable, Sendable {
        var id: UUID
        var title: String
        var sourceURL: String?
        var sourceName: String?
        var origin: String?
        var servings: Int?
        var minutes: Int?
        var ingredients: [String]?
        var steps: [String]?
        var notes: String?
        var image: Data?
        var cookbookIDs: [UUID]?
        var createdAt: Date?
        var lastCookedAt: Date?
        var favorite: Bool?
        var dishMotif: String?
        var person: String?
        var servingsKnown: Bool?
        var servingsChecked: Bool?
    }

    struct Book: Codable, Sendable {
        var id: UUID
        var name: String
        var symbol: String?
        var sortIndex: Int?
        var createdAt: Date?
    }

    var app: String
    var version: Int
    var recipes: [Recipe]
    var books: [Book]
}

enum RecipeArchiveFile {
    static let version = 1

    enum Failure: Error { case notOurs }

    struct Outcome: Equatable, Sendable {
        var added: Int
        /// Schon vorhanden, unverändert gelassen.
        var kept: Int
    }

    @MainActor
    static func snapshot(recipes: [SavedRecipe], books: [Cookbook]) -> RecipeArchive {
        let items = recipes.map { r -> RecipeArchive.Recipe in
            RecipeArchive.Recipe(id: r.id, title: r.title, sourceURL: r.sourceURL, sourceName: r.sourceName, origin: r.origin,
                                 servings: r.servings, minutes: r.minutes, ingredients: r.ingredients, steps: r.steps, notes: r.notes,
                                 image: r.imageData, cookbookIDs: r.cookbookIDs, createdAt: r.createdAt, lastCookedAt: r.lastCookedAt,
                                 favorite: r.favorite, dishMotif: r.dishMotif, person: r.person, servingsKnown: r.servingsKnown,
                                 servingsChecked: r.servingsChecked)
        }
        let shelves = books.map { b -> RecipeArchive.Book in
            RecipeArchive.Book(id: b.id, name: b.name, symbol: b.symbol, sortIndex: b.sortIndex, createdAt: b.createdAt)
        }
        return RecipeArchive(app: RecipeArchive.marker, version: version, recipes: items, books: shelves)
    }

    /// Schreibt die Datei zum Teilen („CookTab 2027-01-15.json“) in den Zwischenspeicher der App.
    static func write(_ archive: RecipeArchive, now: Date) throws -> URL {
        RecipeBackup.removeFiles()
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("CookTab \(DayKey.string(now)).json")
        try JSONEncoder().encode(archive).write(to: url, options: .atomic)
        return url
    }

    static func read(_ data: Data) throws -> RecipeArchive {
        let archive = try JSONDecoder().decode(RecipeArchive.self, from: data)
        guard archive.app == RecipeArchive.marker else { throw Failure.notOurs }
        return archive
    }

    /// Alles oder nichts: ein einziges Speichern, bei einem Fehler wird zurückgenommen.
    @MainActor
    static func merge(_ archive: RecipeArchive, into context: ModelContext) throws -> Outcome {
        let existing = try context.fetch(FetchDescriptor<SavedRecipe>())
        var known = Set(existing.map(\.id))
        let shelves = try context.fetch(FetchDescriptor<Cookbook>())
        var bookIDs: [UUID: UUID] = [:]
        var nextIndex: Int = (shelves.map(\.sortIndex).max() ?? -1) + 1
        for book in archive.books.sorted(by: { ($0.sortIndex ?? 0) < ($1.sortIndex ?? 0) }) {
            let sameID = shelves.first { $0.id == book.id }
            let sameName = shelves.first { $0.name.localizedCaseInsensitiveCompare(book.name) == .orderedSame }
            if let match = sameID ?? sameName {
                bookIDs[book.id] = match.id
                continue
            }
            let made = Cookbook(name: book.name, symbol: book.symbol ?? "book.closed", sortIndex: nextIndex)
            made.id = book.id
            if let created = book.createdAt { made.createdAt = created }
            context.insert(made)
            bookIDs[book.id] = book.id
            nextIndex += 1
        }
        var outcome = Outcome(added: 0, kept: 0)
        for item in archive.recipes {
            guard !known.contains(item.id) else {
                outcome.kept += 1
                continue
            }
            known.insert(item.id)
            context.insert(recipe(item, bookIDs: bookIDs))
            outcome.added += 1
        }
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
        return outcome
    }

    @MainActor
    private static func recipe(_ item: RecipeArchive.Recipe, bookIDs: [UUID: UUID]) -> SavedRecipe {
        let made = SavedRecipe(draft: RecipeDraft(), id: item.id)
        made.title = item.title
        made.sourceURL = item.sourceURL
        made.sourceName = item.sourceName
        made.origin = item.origin ?? "manual"
        made.servings = max(1, item.servings ?? 2)
        made.minutes = item.minutes
        made.ingredients = item.ingredients ?? []
        made.steps = item.steps ?? []
        made.notes = item.notes ?? ""
        made.imageData = item.image
        made.cookbookIDs = (item.cookbookIDs ?? []).compactMap { bookIDs[$0] }
        made.createdAt = item.createdAt ?? Date()
        made.lastCookedAt = item.lastCookedAt
        made.favorite = item.favorite ?? false
        made.dishMotif = item.dishMotif ?? ""
        made.person = item.person ?? ""
        made.servingsKnown = item.servingsKnown ?? true
        made.servingsChecked = item.servingsChecked ?? false
        return made
    }
}
