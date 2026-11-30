import Foundation
import SwiftUI
import UniformTypeIdentifiers

/// Tagebuch und Gewicht als Tabelle (CSV) zum Mitnehmen, immer frei, auch ohne Abo (Messlatte A17).
struct DiaryExport: Transferable {
    let csv: String

    static func make(meals: [Meal], weights: [WeightEntry]) -> DiaryExport {
        var lines = ["\(T("export.col.type"));\(T("export.col.date"));\(T("export.col.name"));kcal;\(T("export.col.low"));\(T("export.col.high"));\(T("export.col.origin"));\(T("macro.protein")) g;\(T("export.col.proteinLow"));\(T("export.col.proteinHigh"));\(T("macro.carbs")) g;\(T("macro.fat")) g;kg"]
        let iso = ISO8601DateFormatter()
        iso.formatOptions = [.withFullDate, .withTime, .withColonSeparatorInTime]
        for meal in meals.sorted(by: { $0.date < $1.date }) {
            // Gleiche Spanne und Herkunft wie in der App: eine Schätzung wird in der Tabelle nicht zur festen Zahl.
            let span = meal.kcalSpan
            let protein = meal.proteinSpan
            lines.append([T("export.meal"), iso.string(from: meal.date), clean(meal.name), num(meal.kcal), num(span.low), num(span.high),
                          clean(meal.originText), num(meal.protein), num(protein.low), num(protein.high), num(meal.carbs), num(meal.fat), ""].joined(separator: ";"))
        }
        for entry in weights.sorted(by: { $0.date < $1.date }) {
            lines.append([T("export.weight"), iso.string(from: entry.date), "", "", "", "", "", "", "", "", "", "", String(format: "%.1f", entry.kg)].joined(separator: ";"))
        }
        return DiaryExport(csv: lines.joined(separator: "\n") + "\n")
    }

    private static func num(_ value: Double) -> String { String(Int(value.rounded())) }
    private static func clean(_ text: String) -> String { text.replacingOccurrences(of: ";", with: ",").replacingOccurrences(of: "\n", with: " ") }

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(exportedContentType: .commaSeparatedText) { export in
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("GainPlate.csv")
            try Data(export.csv.utf8).write(to: url, options: .atomic)
            return SentTransferredFile(url)
        }
    }
}
