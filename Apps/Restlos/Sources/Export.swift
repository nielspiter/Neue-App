import Foundation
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

    static func make(pantry: [PantryItem], recipes: [SavedRecipe], shopping: [ShoppingItem] = []) -> KitchenExport {
        let day = DateFormatter()
        day.dateFormat = "yyyy-MM-dd"
        day.locale = Locale(identifier: "en_US_POSIX")
        // Lauf 16 (F11): jedes Feld über `CSVField.escape` (Anführungszeichen, Formel-Schutz) statt nur „;“ zu ersetzen.
        func row(_ fields: [String]) -> String { fields.map(CSVField.escape).joined(separator: ";") }
        var lines = [row([T("export.col.type"), T("export.col.name"), T("export.col.amount"), T("export.col.date"), T("export.col.status"), T("export.col.value")])]
        for item in pantry.sorted(by: { $0.addedAt < $1.addedAt }) {
            let status = item.usedAt != nil ? T("export.used") : item.discardedAt != nil ? T("export.discarded") : T("export.open")
            lines.append(row([T("export.pantry"), item.name, item.amount, day.string(from: item.useBy), status,
                              item.estValue > 0 ? String(format: "%.2f", item.estValue) : ""]))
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
            try Data(export.csv.utf8).write(to: url, options: .atomic)
            return SentTransferredFile(url)
        }
    }
}
