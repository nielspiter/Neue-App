import Foundation

/// Export des Verlaufs (Text und CSV). Liest dieselben Teller wie Woche und Verlauf und trägt Unsicherheit und
/// Vegan-Einschätzung immer mit, damit nichts im Export sicherer wirkt als in der App (Messlatte Nr. 37).
enum HistoryExport {
    struct Row: Sendable {
        var date: Date
        var name: String
        var source: String
        var amounts: NutrientAmounts
        var confidence: String
        var veganStatus: String
        var plants: [String]
    }

    static func certaintyLabel(_ row: Row) -> String { Certainty.from(row.confidence).label }

    static func veganLabel(_ row: Row) -> String {
        switch row.veganStatus {
        case "vegan": return T("vegan.ok")
        case "not_vegan": return T("vegan.not")
        default: return T("vegan.unsure")
        }
    }

    static func level(_ nutrient: Nutrient, _ row: Row, targets: NutrientTargets) -> String {
        T("level.\(NutrientInsight.level(for: row.amounts[nutrient] / max(targets.daily[nutrient], 0.0001)).rawValue)")
    }

    /// Eine Zeile je Teller für den Text-Export: Zahlen nur für Eiweiß und Eisen, dazu Sicherheit und Vegan-Einschätzung.
    static func textLine(_ row: Row) -> String {
        let values = Nutrient.allCases.filter(\.photoEstimable).map { "\($0.title) \($0.estimate(row.amounts[$0]))" }
        let parts = values + [certaintyLabel(row), veganLabel(row)]
        return "\(row.date.formatted(date: .abbreviated, time: .shortened)) · \(row.name): \(parts.joined(separator: ", "))"
    }

    static func csv(_ rows: [Row], targets: NutrientTargets) -> String {
        func cell(_ text: String) -> String { "\"" + text.replacingOccurrences(of: "\"", with: "\"\"") + "\"" }
        let wordNutrients = Nutrient.allCases.filter { !$0.photoEstimable }
        let header = ["date", "meal", "source", "certainty", "vegan", "protein_g", "iron_mg"]
            + wordNutrients.map(\.rawValue) + ["plants"]
        var lines = [header.joined(separator: ",")]
        for row in rows {
            var fields = [row.date.formatted(.iso8601), cell(row.name), row.source, cell(certaintyLabel(row)), cell(veganLabel(row)),
                          String(Int(row.amounts.protein.rounded())), String(format: "%.1f", row.amounts.iron)]
            fields += wordNutrients.map { cell(level($0, row, targets: targets)) }
            fields.append(cell(row.plants.joined(separator: "; ")))
            lines.append(fields.joined(separator: ","))
        }
        return lines.joined(separator: "\n")
    }
}
