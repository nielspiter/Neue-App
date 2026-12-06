import Foundation

/// Etikett-Leser, Paket P1 Nr. 6: baut auf `NutritionLabel.parse` (je 100 g, DE/EN) auf und ergänzt
/// - Etiketten, die nur Werte je Portion zeigen („pro Portion (30 g)“): umgerechnet auf 100 g,
/// - die Portion laut Etikett (für den Knopf „Portion“ in der Mengen-Auswahl),
/// - das US-Format „Nutrition Facts“ (Werte je Portion, „Serving size 1 cup (228g)“, Natrium in mg),
/// - Ballaststoffe, Zucker und Salz.
/// Läuft nur auf dem iPhone (Texterkennung von Apple); Kamerabild und Text werden nicht gesendet.
enum LabelReader {
    /// Werte je 100 g (bzw. ml) mit Portion und Zusatzwerten, oder nil, wenn kein Etikett erkannt ist.
    static func read(_ lines: [String]) -> NutritionLabel.Values? {
        let lower = lines.map { $0.lowercased() }
        if isUSLabel(lower), let us = readUS(lower) { return us }
        return readEU(lines)
    }

    // MARK: Europäisches Etikett

    static func readEU(_ lines: [String]) -> NutritionLabel.Values? {
        guard var values = NutritionLabel.parse(lines) else { return nil }
        let rows = lines.map { $0.lowercased().replacingOccurrences(of: ",", with: ".") }
        values.fiber = firstValue(rows, include: ["ballaststoff", "fibre", "fiber"], exclude: [])
        values.sugar = firstValue(rows, include: ["zucker", "sugar"],
                                  exclude: ["zuckeralkohol", "zugesetzt", "added", "alkohole"])
        values.salt = firstValue(rows, include: ["salz", "salt"], exclude: [])
        let serving = servingGrams(rows, keywords: ["portion", "serving", "pro stück", "je stück", "per piece"])
        values.servingGrams = serving
        // Nur Werte je Portion (keine Spalte „100 g“): auf 100 g umrechnen.
        if let serving, !mentionsPer100(rows) {
            guard let scaled = per100(values, serving: serving) else { return nil }
            values = scaled
        }
        return values
    }

    /// Steht irgendwo „100 g“ oder „100 ml“, sind die ersten Zahlen je 100.
    static func mentionsPer100(_ rows: [String]) -> Bool {
        rows.contains { $0.range(of: #"100\s*(g|ml)\b"#, options: .regularExpression) != nil }
    }

    // MARK: US-Etikett „Nutrition Facts“

    static func isUSLabel(_ rows: [String]) -> Bool {
        if rows.contains(where: { $0.contains("nutrition facts") }) { return true }
        let hasServing = rows.contains { $0.contains("serving size") }
        let hasCalories = rows.contains { $0.contains("calories") }
        let hasKcal = rows.contains { $0.contains("kcal") }
        return hasServing && hasCalories && !hasKcal
    }

    /// US-Werte stehen je Portion; Dezimalpunkt, Komma nur als Tausendertrenner („2,000 calories“).
    static func readUS(_ lowerRows: [String]) -> NutritionLabel.Values? {
        let rows = lowerRows.map { $0.replacingOccurrences(of: ",", with: "") }
        guard let serving = servingGrams(rows, keywords: ["serving size"]) else { return nil }
        guard let calories = usCalories(rows) else { return nil }
        let fat = firstValue(rows, include: ["total fat"], exclude: [])
        let carbs = firstValue(rows, include: ["total carbohydrate", "total carb", "carbohydrate"], exclude: [])
        let protein = firstValue(rows, include: ["protein"], exclude: [])
        let fiber = firstValue(rows, include: ["dietary fiber", "fiber"], exclude: [])
        let sugar = firstValue(rows, include: ["total sugars", "sugars"], exclude: ["added", "includes"])
        let sodiumMg = firstMilligrams(rows, include: ["sodium"])
        let salt = sodiumMg.map { saltGrams(sodiumMg: $0) }
        let perServing = NutritionLabel.Values(kcal: calories, protein: protein, carbs: carbs, fat: fat,
                                               fiber: fiber, sugar: sugar, salt: salt, servingGrams: serving)
        return per100(perServing, serving: serving)
    }

    /// Salz = Natrium × 2,5 (Regel der EU-Lebensmittelinformation).
    static func saltGrams(sodiumMg: Double) -> Double { sodiumMg * 2.5 / 1000 }

    /// „Calories 230“ oder „Calories“ mit der Zahl in der nächsten Zeile; nicht „Calories from Fat“, nicht die Fußnote
    /// („2000 calories a day“).
    static func usCalories(_ rows: [String]) -> Double? {
        for (index, row) in rows.enumerated() where row.contains("calories") {
            if ["from fat", "a day", "diet", "per gram"].contains(where: { row.contains($0) }) { continue }
            if let range = row.range(of: #"calories\D{0,12}(\d+(?:\.\d+)?)"#, options: .regularExpression) {
                return number(row[range])
            }
            let next = index + 1 < rows.count ? rows[index + 1] : ""
            if let range = next.range(of: #"^\s*(\d+(?:\.\d+)?)\s*$"#, options: .regularExpression) {
                return number(next[range])
            }
        }
        return nil
    }

    // MARK: Gemeinsame Bausteine

    /// Portion in g oder ml hinter einem Stichwort: „Serving size 1 cup (228g)“, „pro Portion (30 g)“,
    /// „1 Portion = 30 g“; steht die Menge in der nächsten Zeile, wird sie dort gesucht.
    static func servingGrams(_ rows: [String], keywords: [String]) -> Double? {
        for (index, row) in rows.enumerated() {
            guard let key = keywords.first(where: { row.contains($0) }), let keyRange = row.range(of: key) else { continue }
            let after = String(row[keyRange.upperBound...])
            if let grams = parenthesisGrams(after) ?? firstAmount(after), grams > 0, grams <= 2000 { return grams }
            // Nächste Zeile nur, wenn dort allein eine Menge steht („1 cup (228g)“), nicht ein Nährwert („Fett 6 g“).
            let next = index + 1 < rows.count ? rows[index + 1] : ""
            let onlyAmount = next.range(of: #"^[^a-z]*(\d+(?:\.\d+)?\s*(g|ml)|\d+(?:\.\d+)?\s*[a-z ]{0,12}\(\s*\d+(?:\.\d+)?\s*(g|ml)\s*\))[^a-z]*$"#,
                                        options: .regularExpression) != nil
            if onlyAmount, let grams = parenthesisGrams(next) ?? firstAmount(next), grams > 0, grams <= 2000 { return grams }
        }
        return nil
    }

    /// „(228g)“ oder „(240 ml)“.
    private static func parenthesisGrams(_ text: String) -> Double? {
        guard let range = text.range(of: #"\(\s*\d+(?:\.\d+)?\s*(g|ml)\s*\)"#, options: .regularExpression) else { return nil }
        return number(text[range])
    }

    /// Erste Menge mit „g“ oder „ml“ (nicht „mg“, nicht „kg“).
    private static func firstAmount(_ text: String) -> Double? {
        guard let range = text.range(of: #"(?<![\d.mk])\d+(?:\.\d+)?\s*(g|ml)\b"#, options: .regularExpression) else {
            return nil
        }
        return number(text[range])
    }

    /// Erster Grammwert in einer Zeile mit einem der Wörter (oder in der Zeile darunter, wenn dort nur die Zahl steht).
    static func firstValue(_ rows: [String], include: [String], exclude: [String]) -> Double? {
        for (index, row) in rows.enumerated() {
            guard include.contains(where: { row.contains($0) }), !exclude.contains(where: { row.contains($0) }) else { continue }
            if let v = grams(row) { return plausible(v) }
            let next = index + 1 < rows.count ? rows[index + 1] : ""
            if let v = grams(next) { return plausible(v) }
            return nil
        }
        return nil
    }

    /// Erster mg-Wert in einer Zeile mit einem der Wörter (Natrium).
    static func firstMilligrams(_ rows: [String], include: [String]) -> Double? {
        for (index, row) in rows.enumerated() where include.contains(where: { row.contains($0) }) {
            let next = index + 1 < rows.count ? rows[index + 1] : ""
            for text in [row, next] {
                if let range = text.range(of: #"\d+(?:\.\d+)?\s*mg\b"#, options: .regularExpression) {
                    if let v = number(text[range]), v <= 10_000 { return v }
                }
            }
            return nil
        }
        return nil
    }

    /// „8g“, „< 0.5 g“; nicht „mg“ und nicht „%“.
    private static func grams(_ row: String) -> Double? {
        guard let range = row.range(of: #"(?<![\d.mk])\d+(?:\.\d+)?\s*g\b"#, options: .regularExpression) else { return nil }
        return number(row[range])
    }

    private static func number(_ text: Substring) -> Double? {
        let digits = text.drop { !"0123456789".contains($0) }.prefix { "0123456789.".contains($0) }
        return Double(digits)
    }

    private static func plausible(_ grams: Double) -> Double? { (0...100).contains(grams) ? grams : nil }

    /// Werte je Portion auf 100 g umrechnen; kcal über 950 je 100 g gilt als Lesefehler.
    static func per100(_ v: NutritionLabel.Values, serving: Double) -> NutritionLabel.Values? {
        guard serving > 0 else { return nil }
        let f = 100 / serving
        func scale(_ x: Double?) -> Double? { x.flatMap { plausible(($0 * f * 10).rounded() / 10) } }
        let kcal = (v.kcal * f).rounded()
        guard (0...950).contains(kcal) else { return nil }
        return NutritionLabel.Values(kcal: kcal, protein: scale(v.protein), carbs: scale(v.carbs), fat: scale(v.fat),
                                     fiber: scale(v.fiber), sugar: scale(v.sugar),
                                     salt: v.salt.map { ($0 * f * 100).rounded() / 100 }.flatMap(plausible),
                                     servingGrams: serving)
    }

    /// Ballaststoffe, Zucker und Salz als weitere Nährwerte des Produkts (gleiche Liste wie bei Open Food Facts).
    static func extras(_ v: NutritionLabel.Values) -> [FoodNutrient] {
        let pairs: [(String, Double?)] = [("sugars", v.sugar), ("fiber", v.fiber), ("salt", v.salt)]
        return pairs.compactMap { key, value in
            guard let value, let spec = OpenFoodFacts.nutrientSpecs.first(where: { $0.key == key }) else { return nil }
            return FoodNutrient(spec: spec, per100: value * spec.unit.factorFromGrams)
        }
    }
}
