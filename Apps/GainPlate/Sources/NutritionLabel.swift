import Foundation

/// Liest Nährwerte je 100 g aus dem Text eines Nährwert-Etiketts (Texterkennung auf dem iPhone, ohne KI-Dienst).
/// Deutsch und Englisch: „Brennwert 1554 kJ / 368 kcal“, „Eiweiß 12,5 g“, „Kohlenhydrate 60 g“, „Fett 6,1 g“.
/// „davon gesättigte Fettsäuren“ und „davon Zucker“ werden übersprungen, damit sie Fett und Kohlenhydrate nicht ersetzen.
enum NutritionLabel {
    struct Values: Equatable {
        var kcal: Double
        var protein: Double?
        var carbs: Double?
        var fat: Double?
        /// Paket P1 (`LabelReader`): Ballaststoffe, Zucker und Salz je 100 g, Portion laut Etikett in g bzw. ml.
        var fiber: Double? = nil
        var sugar: Double? = nil
        var salt: Double? = nil
        var servingGrams: Double? = nil
    }

    static func parse(_ lines: [String]) -> Values? {
        let rows = lines.map { $0.lowercased().replacingOccurrences(of: ",", with: ".") }
        var kcal: Double?
        var protein: Double?
        var carbs: Double?
        var fat: Double?
        // Erst in Zeilen mit „Brennwert/Energie“ suchen, damit Werbetext („nur 99 kcal“) über der Tabelle nicht gewinnt.
        for (index, row) in rows.enumerated() where isEnergy(row) {
            let next = index + 1 < rows.count ? rows[index + 1] : ""
            if let v = kcalValue(row) ?? kcalValue(row + " " + next) { kcal = v; break }
        }
        for (index, row) in rows.enumerated() {
            let next = index + 1 < rows.count ? rows[index + 1] : ""
            if kcal == nil, let v = kcalValue(row) { kcal = v }
            if isSubRow(row) { continue }
            // „eiwei“ deckt Eiweiß, Eiweiss und die häufige Fehllesung „Eiweib“ ab.
            if protein == nil, matches(row, ["eiwei", "protein"]) { protein = grams(row) ?? grams(next) }
            if carbs == nil, matches(row, ["kohlenhydrat", "carbohydrate", "glucides"]) { carbs = grams(row) ?? grams(next) }
            if fat == nil, matches(row, ["fett", "fat ", "fat:"]) || row == "fat" { fat = grams(row) ?? grams(next) }
        }
        guard let kcal, (0...950).contains(kcal) else { return nil }
        return Values(kcal: kcal, protein: protein.flatMap(plausible), carbs: carbs.flatMap(plausible), fat: fat.flatMap(plausible))
    }

    private static func isEnergy(_ row: String) -> Bool { matches(row, ["brennwert", "energie", "energy"]) }

    /// „davon …“, „of which …“, „gesättigt“, „saturates“, „zucker“, „sugars“.
    private static func isSubRow(_ row: String) -> Bool {
        matches(row, ["davon", "of which", "gesättigt", "saturate", "zucker", "sugar", "fettsäure", "fatty"])
    }

    private static func matches(_ row: String, _ words: [String]) -> Bool { words.contains { row.contains($0) } }

    /// kcal-Wert einer Zeile: „368 kcal“, „1554/368“ in einer kJ/kcal-Zeile, „Energie (kcal) 368“.
    private static func kcalValue(_ row: String) -> Double? {
        func number(_ text: Substring) -> Double? { Double(text.filter { "0123456789.".contains($0) }) }
        if let range = row.range(of: #"\d+(?:\.\d+)?\s*kcal"#, options: .regularExpression) { return number(row[range]) }
        guard row.contains("kcal") else { return nil }
        if let range = row.range(of: #"\d+(?:\.\d+)?\s*/\s*\d+(?:\.\d+)?"#, options: .regularExpression) {
            let parts = row[range].split(separator: "/")
            // Reihenfolge der Kopfzeile: „kJ/kcal“ → zweite Zahl, „kcal/kJ“ → erste.
            let kcalFirst = (row.range(of: "kcal")?.lowerBound ?? row.endIndex) < (row.range(of: "kj")?.lowerBound ?? row.endIndex)
            return number(kcalFirst ? parts[0] : parts[parts.count - 1])
        }
        if let range = row.range(of: #"kcal\)?\s*:?\s*\d+(?:\.\d+)?"#, options: .regularExpression) { return number(row[range]) }
        return nil
    }

    /// Erste Zahl mit „g“ dahinter (nicht „mg“, nicht „kg“).
    private static func grams(_ row: String) -> Double? {
        guard let range = row.range(of: #"(?<![\d.mk])(\d+(?:\.\d+)?)\s*g\b"#, options: .regularExpression) else {
            // „< 0.5 g“ oder nur eine Zahl in der Zeile („12.5“), wenn die Einheit in der Kopfzeile steht.
            if let r = row.range(of: #"^\D*?(\d+(?:\.\d+)?)\s*$"#, options: .regularExpression) {
                return Double(row[r].filter { "0123456789.".contains($0) })
            }
            return nil
        }
        return Double(row[range].filter { "0123456789.".contains($0) })
    }

    private static func plausible(_ grams: Double) -> Double? { (0...100).contains(grams) ? grams : nil }
}
