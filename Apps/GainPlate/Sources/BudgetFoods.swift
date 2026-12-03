import Foundation

/// „Was passt heute noch?“ (Soll Fassung 4, eigenes Merkmal 3): beim Halten, Definieren und Abnehmen das Gegenstück zu
/// den Auffüll-Ideen fürs Aufbauen. Leichte, eiweißreiche, sättigende Kleinigkeiten, die noch ganz ins Tagesziel passen.
/// Nie eine Aufforderung, mehr zu essen. Werte je Portion aus üblichen Nährwerten (BLS/USDA, gerundet).
extension FillUpFood {
    static let light: [FillUpFood] = [
        FillUpFood(id: "light.skyr", name: T("light.skyr"), kcal: 95, protein: 17, easy: true),
        FillUpFood(id: "light.quark", name: T("light.quark"), kcal: 175, protein: 25, easy: true),
        FillUpFood(id: "light.cottage", name: T("light.cottage"), kcal: 200, protein: 24, easy: true),
        FillUpFood(id: "light.eggs", name: T("light.eggs"), kcal: 150, protein: 14, easy: false),
        FillUpFood(id: "light.tuna", name: T("light.tuna"), kcal: 160, protein: 33, easy: false),
        FillUpFood(id: "light.chicken", name: T("light.chicken"), kcal: 105, protein: 21, easy: false),
        FillUpFood(id: "light.edamame", name: T("light.edamame"), kcal: 180, protein: 17, easy: false),
        FillUpFood(id: "light.soyyoghurt", name: T("light.soyyoghurt"), kcal: 160, protein: 11, easy: true)
    ]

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
