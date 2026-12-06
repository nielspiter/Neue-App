import Foundation

/// „Was passt heute noch?“ (Soll Fassung 4, eigenes Merkmal 3): beim Halten, Definieren und Abnehmen das Gegenstück zu
/// den Auffüll-Ideen fürs Aufbauen. Leichte, eiweißreiche, sättigende Kleinigkeiten, die noch ganz ins Tagesziel passen.
/// Nie eine Aufforderung, mehr zu essen. kcal und Eiweiß je Portion kommen aus `Resources/Ingredients.json` (Vorschläge
/// mit `list` „FillUpFood.light“, USDA FoodData Central, aus den Gramm der Zutaten gerechnet; Messlatte Nr. 38).
/// Fehlt ein Vorschlag in der Datei, fehlt die Idee in der App (nie geschätzt).
extension FillUpFood {
    /// Kennung, Text-Schlüssel (gleich der Kennung) und „leicht zu essen“; die Zahlen liefert `USDATables`.
    /// „light.soyyoghurt“ ist entfallen: Sojajoghurt hat in der USDA-Quelldatei (SR Legacy) keinen Eintrag.
    static let lightIDs: [(id: String, easy: Bool)] = [
        ("light.skyr", true), ("light.quark", true), ("light.cottage", true), ("light.eggs", false),
        ("light.tuna", false), ("light.chicken", false), ("light.edamame", false)
    ]

    static let light: [FillUpFood] = lightIDs.compactMap { (entry) -> FillUpFood? in
        guard let usda = USDATables.suggestion(entry.id) else { return nil }
        return FillUpFood(id: entry.id, name: T(entry.id), kcal: usda.kcal, protein: usda.protein, easy: entry.easy)
    }

    /// Was in den leichten Ideen steckt (für „Das esse ich nicht“).
    static let lightExclusions: [String: Set<FoodExclusion>] = [
        "light.skyr": [.dairy], "light.quark": [.dairy], "light.cottage": [.dairy], "light.eggs": [.eggs],
        "light.tuna": [.fish], "light.chicken": [.meat]
    ]

    /// Leichte Ideen, die ganz in den Rest passen und nicht ausgeschlossen sind; eiweißreichste zuerst.
    static func budgetRanked(remainingKcal: Double, excluding: Set<FoodExclusion> = []) -> [FillUpFood] {
        guard remainingKcal >= 80 else { return [] }
        return light
            .filter { $0.kcal <= remainingKcal && (lightExclusions[$0.id] ?? []).isDisjoint(with: excluding) }
            .sorted { a, b in
                let da = a.protein / a.kcal, db = b.protein / b.kcal
                return da == db ? a.id < b.id : da > db
            }
    }

    /// Eine Idee nach Kennung, aus den Auffüll-Ideen oder den leichten Ideen.
    static func find(_ id: String) -> FillUpFood? {
        all.first { $0.id == id } ?? light.first { $0.id == id }
    }
}
