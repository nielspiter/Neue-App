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
        var seaweed: Bool = false
        /// Übrige Mahlzeiten und Haken dieses Tages.
        var day: DayCover = .none
    }

    static func certaintyLabel(_ row: Row) -> String { Certainty.from(row.confidence).label }

    static func veganLabel(_ row: Row) -> String { VeganStatus.label(row.veganStatus, source: row.source) }

    static func level(_ nutrient: Nutrient, _ row: Row, targets: NutrientTargets) -> String {
        T("level.\(row.day.level(nutrient, amounts: row.amounts, seaweed: row.seaweed, targets: targets).rawValue)")
    }

    /// Eine Zeile je Teller für den Text-Export: Zahlen nur für Eiweiß und Eisen, dazu Sicherheit und Vegan-Einschätzung.
    static func textLine(_ row: Row) -> String {
        let values = Nutrient.allCases.filter(\.photoEstimable).map {
            "\($0.title) \($0.shown(row.amounts[$0], source: row.source, confidence: row.confidence))"
        }
        let parts = values + [sourceLabel(row), certaintyLabel(row), veganLabel(row)]
        return "\(row.date.formatted(Date.FormatStyle(date: .abbreviated, time: .shortened).gregorian)) · \(row.name): \(parts.joined(separator: ", "))"
    }

    /// Herkunft der Zahlen (Nr. 38): aus einem Foto geschätzt oder aus der Tabelle gerechnet.
    static func sourceLabel(_ row: Row) -> String { T(row.source == "table" ? "export.source.table" : "export.source.photo") }

    /// Untere und obere Grenze: bei Foto-Tellern die Spanne, bei Tabellen-Tellern zweimal derselbe gerechnete Wert.
    static func bounds(_ nutrient: Nutrient, _ row: Row) -> (Double, Double) {
        let value = row.amounts[nutrient]
        guard row.source != "table" else { return (value, value) }
        let spread = Certainty.from(row.confidence).spread
        return ((value * (1 - spread)).rounded(.down), (value * (1 + spread)).rounded(.up))
    }

    /// Mit Dezimalkomma trennt das Semikolon, sonst das Komma: So öffnet Excel die Tabelle in der jeweiligen Region in Spalten.
    static func csv(_ rows: [Row], targets: NutrientTargets, locale: Locale = .current) -> String {
        let comma: Bool = locale.decimalSeparator == ","
        // Schweiz und Liechtenstein: Dezimalpunkt, aber Excel trennt dort mit Semikolon.
        let isSwiss: Bool = ["CH", "LI"].contains(locale.region?.identifier ?? "")
        let separator: String = comma || isSwiss ? ";" : ","
        func number(_ pattern: String, _ value: Double) -> String {
            let text = String(format: pattern, value)
            return comma ? text.replacingOccurrences(of: ".", with: ",") : text
        }
        func cell(_ text: String) -> String {
            // Ein Name wie „=Bowl“ oder „+ Salat“ wäre in Excel sonst eine Formel.
            let isFormula = text.first.map { "=+-@".contains($0) } ?? false
            return "\"" + (isFormula ? "'" : "") + text.replacingOccurrences(of: "\"", with: "\"\"") + "\""
        }
        let wordNutrients = Nutrient.allCases.filter { !$0.photoEstimable }
        let header = ["date", "meal", "source", "certainty", "vegan", "protein_g_from", "protein_g_to", "iron_mg_from", "iron_mg_to"]
            + wordNutrients.map(\.rawValue) + ["plants"]
        var lines = [header.joined(separator: separator)]
        for row in rows {
            var fields = [row.date.formatted(.iso8601), cell(row.name), row.source, cell(certaintyLabel(row)), cell(veganLabel(row))]
            for nutrient in [Nutrient.protein, .iron] {
                let (lo, hi) = bounds(nutrient, row)
                let pattern = nutrient == .iron && row.source == "table" ? "%.1f" : "%.0f"
                fields += [number(pattern, lo), number(pattern, hi)]
            }
            fields += wordNutrients.map { cell(level($0, row, targets: targets)) }
            fields.append(cell(row.plants.joined(separator: "; ")))
            lines.append(fields.joined(separator: separator))
        }
        // Mit BOM, damit Excel die Umlaute richtig liest.
        return "\u{FEFF}" + lines.joined(separator: "\n")
    }
}
