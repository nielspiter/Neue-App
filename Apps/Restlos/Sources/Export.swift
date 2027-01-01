import Foundation
import PhotoCore
import SwiftData
import SwiftUI
import UniformTypeIdentifiers

/// Lauf 16 (F11): ein Feld der CSV-Datei: immer in Anführungszeichen, innere " verdoppelt, Zeilenumbrüche als Leerzeichen.
/// Beginnt der Text (nach Leerzeichen) mit = + - @ oder Tab, kommt ein ' davor, damit Excel und Numbers ihn nicht als
/// Formel lesen (Namen kommen auch von der KI). Getestet.
enum CSVField {
    static let formulaStarts: Set<Character> = ["=", "+", "-", "@", "\t"]

    static func escape(_ value: String) -> String {
        var text: String = value
        let first: Character? = text.first(where: { $0 != " " })
        if let first, formulaStarts.contains(first) { text = "'" + text }
        text = text.replacingOccurrences(of: "\r\n", with: " ")
            .replacingOccurrences(of: "\n", with: " ")
            .replacingOccurrences(of: "\r", with: " ")
        return "\"" + text.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }
}

/// Vorrat und gekochte Rezepte als Tabelle (CSV), immer frei (Messlatte A17, Daten nie einsperren).
struct KitchenExport: Transferable {
    let csv: String

    /// Mit UTF-8-Kennung am Anfang: Ohne sie zeigt Excel Umlaute als „Ã¤“.
    var fileData: Data { Data(("\u{FEFF}" + TableRegion.adapted(csv)).utf8) }

    static func make(pantry: [PantryItem], recipes: [SavedRecipe], shopping: [ShoppingItem] = [],
                     numbers: Locale = TextLanguage.numbers) -> KitchenExport {
        let day = DateFormatter()
        day.dateFormat = "yyyy-MM-dd"
        day.locale = Locale(identifier: "en_US_POSIX")
        // Lauf 16 (F11): jedes Feld über `CSVField.escape` (Anführungszeichen, Formel-Schutz) statt nur „;“ zu ersetzen.
        func row(_ fields: [String]) -> String { fields.map(CSVField.escape).joined(separator: ";") }
        var lines = [row([T("export.col.type"), T("export.col.name"), T("export.col.amount"), T("export.col.date"), T("export.col.status"), T("export.col.value")])]
        for item in pantry.sorted(by: { $0.addedAt < $1.addedAt }) {
            let status = item.usedAt != nil ? T("export.used") : item.discardedAt != nil ? T("export.discarded") : T("export.open")
            lines.append(row([T("export.pantry"), item.name, item.amount, day.string(from: item.useBy), status,
                              item.estValue > 0 ? String(format: "%.2f", locale: numbers, item.estValue) : ""]))
        }
        for recipe in recipes.sorted(by: { $0.savedAt < $1.savedAt }) {
            lines.append(row([T("export.recipe"), recipe.title, "", day.string(from: recipe.cookedAt ?? recipe.savedAt),
                              recipe.cookedAt != nil ? T("export.cooked") : T("export.saved"), ""]))
        }
        for item in shopping.sorted(by: { $0.addedAt < $1.addedAt }) {
            lines.append(row([T("export.shopping"), item.name, "", day.string(from: item.addedAt),
                              item.done ? T("export.bought") : T("export.toBuy"), ""]))
        }
        return KitchenExport(csv: lines.joined(separator: "\n") + "\n")
    }

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(exportedContentType: .commaSeparatedText) { export in
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("Restlos.csv")
            try export.fileData.write(to: url, options: .atomic)
            return SentTransferredFile(url)
        }
    }
}

/// Sicherung als Datei (JSON): Vorrat, Rezepte mit Fotos und Einkaufsliste, wieder einlesbar. Der Nutzer legt sie selbst
/// ab; nichts wird gesendet. Küchenprofil und Grundvorrat gehören nicht dazu, damit ein altes Backup keine Angaben zu
/// Allergien überschreibt.
struct KitchenBackup: Codable, Equatable {
    struct Pantry: Codable, Equatable {
        var name: String
        var amount: String
        var category: String
        var addedAt: Date
        var useBy: Date
        var estValue: Double
        var usedAt: Date?
        var discardedAt: Date?
    }

    struct Recipe: Codable, Equatable {
        var title: String
        var savedAt: Date
        var cookedAt: Date?
        var ideaData: Data?
        var photo: Data?
        var language: String?
        var openedAt: Date?
        var rescuedCount: Int?
    }

    struct Shopping: Codable, Equatable {
        var name: String
        var addedAt: Date
        var done: Bool
        var fromRecipe: String?
    }

    enum ReadError: Error { case newerVersion, tooLarge }

    static let currentVersion = 1
    static let maxBytes = 200_000_000
    static let fileName = "Restlos-Backup.json"

    var version: Int
    var pantry: [Pantry]
    var recipes: [Recipe]
    var shopping: [Shopping]

    static func make(pantry: [PantryItem], recipes: [SavedRecipe], shopping: [ShoppingItem]) -> KitchenBackup {
        KitchenBackup(
            version: currentVersion,
            pantry: pantry.map {
                Pantry(name: $0.name, amount: $0.amount, category: $0.category, addedAt: $0.addedAt, useBy: $0.useBy,
                       estValue: $0.estValue, usedAt: $0.usedAt, discardedAt: $0.discardedAt)
            },
            recipes: recipes.map { Recipe($0) },
            shopping: shopping.map { Shopping($0) }
        )
    }

    func data() throws -> Data { try JSONEncoder().encode(self) }

    static func read(_ data: Data) throws -> KitchenBackup {
        guard data.count <= maxBytes else { throw ReadError.tooLarge }
        let backup = try JSONDecoder().decode(KitchenBackup.self, from: data)
        guard backup.version <= currentVersion else { throw ReadError.newerVersion }
        return backup
    }

    /// Fügt nur hinzu, was noch fehlt (gleicher Name und Zeitpunkt = schon da). Gibt die Zahl der neuen Einträge zurück.
    func restore(into context: ModelContext) throws -> Int {
        var added: Int = 0
        func key(_ name: String, _ date: Date) -> String { "\(name)|\(Int(date.timeIntervalSinceReferenceDate))" }

        var knownPantry = Set<String>()
        for item in try context.fetch(FetchDescriptor<PantryItem>()) { knownPantry.insert(key(item.name, item.addedAt)) }
        for entry in pantry where !knownPantry.contains(key(entry.name, entry.addedAt)) {
            let item = PantryItem(name: entry.name, amount: entry.amount, category: entry.category, useBy: entry.useBy,
                                  estValue: entry.estValue, addedAt: entry.addedAt)
            item.usedAt = entry.usedAt
            item.discardedAt = entry.discardedAt
            context.insert(item)
            added += 1
        }

        var knownRecipes = Set<String>()
        for item in try context.fetch(FetchDescriptor<SavedRecipe>()) { knownRecipes.insert(key(item.title, item.savedAt)) }
        for entry in recipes where !knownRecipes.contains(key(entry.title, entry.savedAt)) {
            context.insert(entry.model())
            added += 1
        }

        var knownShopping = Set<String>()
        for item in try context.fetch(FetchDescriptor<ShoppingItem>()) { knownShopping.insert(key(item.name, item.addedAt)) }
        for entry in shopping where !knownShopping.contains(key(entry.name, entry.addedAt)) {
            context.insert(entry.model())
            added += 1
        }

        try context.save()
        return added
    }
}

/// Dieselbe Abschrift dient der Sicherung und „Rückgängig“ nach dem Löschen: Nichts fehlt danach, auch nicht das Foto.
extension KitchenBackup.Recipe {
    init(_ recipe: SavedRecipe) {
        self.init(title: recipe.title, savedAt: recipe.savedAt, cookedAt: recipe.cookedAt, ideaData: recipe.ideaData,
                  photo: recipe.photo, language: recipe.language, openedAt: recipe.openedAt, rescuedCount: recipe.rescuedCount)
    }

    func model() -> SavedRecipe {
        let empty = RecipeIdea(title: title, minutes: 0, difficulty: "easy", servings: 2, uses: [], missing: [], steps: [],
                               kcalPerServing: 0)
        let recipe = SavedRecipe(idea: empty, photo: photo)
        // Das gespeicherte Rezept unverändert übernehmen, damit „nicht gemeldet“ bei Allergenen erhalten bleibt.
        recipe.ideaData = ideaData
        recipe.savedAt = savedAt
        recipe.cookedAt = cookedAt
        recipe.language = language
        recipe.openedAt = openedAt
        recipe.rescuedCount = rescuedCount
        return recipe
    }
}

extension KitchenBackup.Shopping {
    init(_ item: ShoppingItem) {
        self.init(name: item.name, addedAt: item.addedAt, done: item.done, fromRecipe: item.fromRecipe)
    }

    func model() -> ShoppingItem {
        let item = ShoppingItem(name: name, fromRecipe: fromRecipe)
        item.addedAt = addedAt
        item.done = done
        return item
    }
}

/// Die Sicherung für den Speichern-Dialog von iOS. Erst beim Antippen gebaut (mit allen Fotos).
struct BackupDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    var data: Data

    init(data: Data) { self.data = data }

    init(configuration: ReadConfiguration) throws {
        data = configuration.file.regularFileContents ?? Data()
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}
