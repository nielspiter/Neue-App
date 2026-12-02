import Foundation

/// Startargumente für die Bilder 15a–15k (Entscheidungen 30.11.2026). Im normalen Betrieb ohne Wirkung.
extension ScreenshotSupport {
    /// `-planPage goalFine -planAnchor floor`: diese Plan-Seite (Rohwert von `SettingsPage`) gleich offen.
    nonisolated static var planPageRoute: SettingsRoute? {
        let d = UserDefaults.standard
        guard let raw = d.string(forKey: "planPage"), let page = SettingsPage(rawValue: raw) else { return nil }
        return SettingsRoute(page: page, anchor: d.string(forKey: "planAnchor"))
    }
    /// `-adPage profileName|logSettings`: diese Seite unter „App und Daten“ gleich offen.
    nonisolated static var appDataPageArgument: SettingsPage? {
        SettingsPage(rawValue: UserDefaults.standard.string(forKey: "adPage") ?? "")
    }
    /// `-shotPhotoMode menu|products`: im Reiter „Foto/KI“ ist das Ergebnis mit Beispiel-Treffern offen (ohne KI-Lauf).
    nonisolated static var photoModeShot: PhotoMode? {
        PhotoMode(rawValue: UserDefaults.standard.string(forKey: "shotPhotoMode") ?? "")
    }
    /// `-shotRecipe YES`: „Gericht aus Foto oder Text“ ist mit einem Beispiel-Entwurf offen (ohne KI-Lauf).
    nonisolated static var showsRecipeDraft: Bool { UserDefaults.standard.bool(forKey: "shotRecipe") }
    /// `-shotBeforeAfter YES`: das Vorher-Nachher-Bild ist offen (nur wenn erlaubt und zwei Fotos da sind).
    nonisolated static var showsBeforeAfter: Bool { UserDefaults.standard.bool(forKey: "shotBeforeAfter") }
}

/// Beispiel-Auswertungen nur für Bildschirmfotos (keine echten Marken).
enum PhotoModeSamples {
    static func analysis(_ mode: PhotoMode) -> MealAnalysis {
        let items: [MealItem]
        let name: String
        var servings: Double? = nil
        switch mode {
        case .menu:
            name = T("dec5.mode.menu")
            items = [
                MealItem(name: "Spaghetti Bolognese", grams: 450, kcal: 690, protein: 32, carbs: 88, fat: 22),
                MealItem(name: "Chicken Caesar Salad", grams: 350, kcal: 520, protein: 38, carbs: 18, fat: 33),
                MealItem(name: "Risotto ai funghi", grams: 400, kcal: 610, protein: 14, carbs: 82, fat: 24),
                MealItem(name: "Tiramisu", grams: 120, kcal: 380, protein: 7, carbs: 36, fat: 23)
            ]
        case .products:
            name = T("dec5.mode.products")
            items = [
                MealItem(name: "Skyr Natur", grams: 150, kcal: 95, protein: 16, carbs: 6, fat: 0.3),
                MealItem(name: "Haferflocken", grams: 60, kcal: 225, protein: 8, carbs: 35, fat: 4),
                MealItem(name: "Erdnussbutter", grams: 30, kcal: 185, protein: 8, carbs: 4, fat: 15)
            ]
        case .recipe:
            name = "Chili sin Carne"
            servings = 4
            items = [
                MealItem(name: "Kidneybohnen", grams: 480, kcal: 400, protein: 26, carbs: 60, fat: 2),
                MealItem(name: "Reis", grams: 250, kcal: 890, protein: 17, carbs: 195, fat: 2),
                MealItem(name: "Mais", grams: 285, kcal: 245, protein: 8, carbs: 45, fat: 3),
                MealItem(name: "Tomaten, gehackt", grams: 800, kcal: 160, protein: 8, carbs: 28, fat: 2),
                MealItem(name: "Olivenöl", grams: 20, kcal: 180, protein: 0, carbs: 0, fat: 20)
            ]
        }
        let kcal: Double = items.reduce(0) { $0 + $1.kcal }
        let protein: Double = items.reduce(0) { $0 + $1.protein }
        let carbs: Double = items.reduce(0) { $0 + $1.carbs }
        let fat: Double = items.reduce(0) { $0 + $1.fat }
        return MealAnalysis(isFood: true, mealName: name, items: items,
                            total: Nutrients(kcal: kcal, protein: protein, carbs: carbs, fat: fat),
                            confidence: "medium", gainTip: "", note: "", servings: servings)
    }
}
