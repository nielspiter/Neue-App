import Foundation
import SwiftUI
import UniformTypeIdentifiers

/// Vorrat und gekochte Rezepte als Tabelle (CSV), immer frei (Messlatte A17, Daten nie einsperren).
struct KitchenExport: Transferable {
    let csv: String

    static func make(pantry: [PantryItem], recipes: [SavedRecipe], shopping: [ShoppingItem] = []) -> KitchenExport {
        let day = DateFormatter()
        day.dateFormat = "yyyy-MM-dd"
        day.locale = Locale(identifier: "en_US_POSIX")
        func clean(_ s: String) -> String { s.replacingOccurrences(of: ";", with: ",").replacingOccurrences(of: "\n", with: " ") }
        var lines = [[T("export.col.type"), T("export.col.name"), T("export.col.amount"), T("export.col.date"), T("export.col.status"), T("export.col.value")].joined(separator: ";")]
        for item in pantry.sorted(by: { $0.addedAt < $1.addedAt }) {
            let status = item.usedAt != nil ? T("export.used") : item.discardedAt != nil ? T("export.discarded") : T("export.open")
            lines.append([T("export.pantry"), clean(item.name), clean(item.amount), day.string(from: item.useBy), status,
                          item.estValue > 0 ? String(format: "%.2f", item.estValue) : ""].joined(separator: ";"))
        }
        for recipe in recipes.sorted(by: { $0.savedAt < $1.savedAt }) {
            lines.append([T("export.recipe"), clean(recipe.title), "", day.string(from: recipe.cookedAt ?? recipe.savedAt),
                          recipe.cookedAt != nil ? T("export.cooked") : T("export.saved"), ""].joined(separator: ";"))
        }
        for item in shopping.sorted(by: { $0.addedAt < $1.addedAt }) {
            lines.append([T("export.shopping"), clean(item.name), "", day.string(from: item.addedAt),
                          item.done ? T("export.bought") : T("export.toBuy"), ""].joined(separator: ";"))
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
