import Foundation
import PhotoCore

// Entscheidung des Inhabers vom 30.11.2026 (Streich-Kandidaten C): drei weitere Foto-Arten über denselben Foto-Ablauf
// (Kamera, Zustimmung, Auswertung) wie der Teller. Der Vermittler bekommt dazu nur die Art (`scan_kind`).
// - 48 Speisekarte fotografieren (Ebene 2, `EI` › Foto/KI): Ergebnis ist nur ein Vorschlag; gebucht wird erst, was die
//   Person als gegessen bestätigt.
// - 49 Mehrere Markenprodukte auf einem Foto (Ebene 2, `EI` › Foto/KI): jeder Treffer einzeln bestätigbar.
// - 80 Gericht aus Foto oder Text (Ebene 2, `PL-EIG` „Neu › Aus Foto oder Text“): Zutaten und Mengen vor dem Speichern
//   prüfbar; gespeichert wird ein eigenes Gericht (`OwnDish`), gebucht wird nichts.

/// Art einer Foto-Auswertung außer dem Teller.
enum PhotoMode: String, CaseIterable, Identifiable {
    case menu, products, recipe

    var id: String { rawValue }

    /// Schlüssel im Zusammenhang an den Vermittler (Datenblatt in APP.md, `DataSheetTests`).
    static let contextKey = "scan_kind"

    var symbol: String {
        switch self {
        case .menu: return "menucard"
        case .products: return "shippingbox"
        case .recipe: return "book.pages"
        }
    }

    var title: String { T("dec5.mode.\(rawValue)") }

    /// Premium-Funktion dieser Foto-Art (zentrale Prüfung `PremiumGate.estimateStart`): Speisekarte und Rezept haben
    /// eine eigene Erklärung, Packungen sind eine Foto-Schätzung.
    var premiumFeature: PremiumFeature {
        switch self {
        case .menu: return .menuPhoto
        case .products: return .photoEstimate
        case .recipe: return .recipeFromPhoto
        }
    }
    var purpose: String { T("dec5.mode.\(rawValue).d") }
}

extension Recipe {
    /// Zusammenhang für eine weitere Foto-Art: nur die Art und beim Text `input = text`. Keine Tageswerte, kein Gewicht,
    /// kein Ziel, kein Tagebuch.
    static func analysisContext(mode: PhotoMode, isText: Bool = false) -> [String: String] {
        var context: [String: String] = [PhotoMode.contextKey: mode.rawValue]
        if isText { context["input"] = "text" }
        return context
    }

    /// Foto-Ablauf des Kerns für eine weitere Foto-Art (gleicher Ablauf wie beim Teller, eigene Texte).
    static func scanConfig(mode: PhotoMode) -> ScanFlowConfig {
        ScanFlowConfig(
            title: mode.title,
            tips: [T("dec5.mode.\(mode.rawValue).tip")],
            analyzingSteps: [T("dec5.mode.step.1"), T("dec5.mode.step.2")],
            descriptionPrompt: mode == .recipe ? T("dec5.mode.recipe.describe") : nil,
            // GP-0388: Den Zugang prüft die App vor der Kamera (`PremiumGate.estimateStart`). Ohne diese Angabe zeigte der Kern
            // im Ablauf seine eigene Bezahlseite.
            isFreeOfCharge: true,
            // Speisekarte, Packungen und Rezeptseiten haben kleine Schrift.
            sendsFineDetail: true,
            context: { analysisContext(mode: mode) },
            capturePrivacyLine: Z2CapturePrivacy.line(fineDetail: true),
            captureStyle: .framed(circle: false),
            capturePrivacyShort: Z2CapturePrivacy.short(fineDetail: true),
            consentGuide: Z2ConsentGuide.guide()
        )
    }
}

/// Ein Treffer zum Bestätigen (Speisekarte, Packungen). Ab Werk nicht bestätigt: nichts wird ungefragt gebucht.
struct PhotoPick: Identifiable, Equatable {
    let id: Int
    var item: MealItem
    var confirmed: Bool = false
}

enum PhotoPicks {
    /// Treffer aus der Auswertung, alle unbestätigt. Ohne Essen oder ohne Posten: keine Treffer.
    static func make(from analysis: MealAnalysis) -> [PhotoPick] {
        guard analysis.isFood else { return [] }
        return analysis.items.enumerated().map { PhotoPick(id: $0.offset, item: $0.element) }
    }

    static func confirmed(_ picks: [PhotoPick]) -> [MealItem] { picks.filter(\.confirmed).map(\.item) }

    /// Ein bestätigter Posten als eigene Auswertung (für Spanne und Stufe wie nach einem Foto).
    static func single(_ item: MealItem, from analysis: MealAnalysis) -> MealAnalysis {
        let total = Nutrients(kcal: item.kcal, protein: item.protein, carbs: item.carbs, fat: item.fat)
        return MealAnalysis(isFood: true, mealName: item.name, items: [item], total: total,
                            confidence: analysis.confidence, gainTip: "", note: analysis.note,
                            mixedDish: analysis.mixedDish, hiddenFat: analysis.hiddenFat,
                            confidenceReason: analysis.confidenceReason,
                            proteinConfidence: analysis.proteinConfidence)
    }

    /// Einträge nur für die bestätigten Treffer, je Treffer einer, mit ehrlicher Spanne. Leer, wenn nichts bestätigt ist.
    static func meals(_ picks: [PhotoPick], from analysis: MealAnalysis, date: Date) -> [Meal] {
        confirmed(picks).map { (item: MealItem) -> Meal in
            let one: MealAnalysis = single(item, from: analysis)
            let span: PlateSpan = MealEstimate.plateSpan(for: one)
            let meal = Meal(date: date, name: item.name, kcal: MealEstimate.rounded(item.kcal), protein: item.protein,
                            carbs: item.carbs, fat: item.fat, confidence: span.shown.rawValue, items: [item],
                            origin: .photo, kcalLow: span.low, kcalHigh: span.high,
                            proteinLow: span.proteinLow, proteinHigh: span.proteinHigh)
            meal.proteinConfidence = span.proteinShown.rawValue
            return meal
        }
    }
}

/// Entwurf eines eigenen Gerichts aus Foto oder Text (80). Wird erst nach dem Prüfen gespeichert.
struct RecipeDraft: Equatable {
    var name: String
    var portions: Int
    var items: [MealItem]
}

enum RecipeImport {
    static let maxPortions = 20

    /// Entwurf aus der Auswertung; `nil`, wenn kein Rezept erkannt wurde.
    static func draft(from analysis: MealAnalysis) -> RecipeDraft? {
        guard analysis.isFood, !analysis.items.isEmpty else { return nil }
        let raw: Double = analysis.servings ?? 1
        let portions: Int = min(max(Int(raw.rounded()), 1), maxPortions)
        let name: String = analysis.mealName.trimmingCharacters(in: .whitespacesAndNewlines)
        return RecipeDraft(name: name, portions: portions, items: analysis.items)
    }

    /// Menge einer Zutat ändern; Nährwerte gehen anteilig mit (ohne neue Auswertung).
    static func setting(grams: Double, of index: Int, in draft: RecipeDraft) -> RecipeDraft {
        guard draft.items.indices.contains(index) else { return draft }
        var out = draft
        let old: MealItem = draft.items[index]
        let new: Double = max(grams, 0)
        let factor: Double = old.grams > 0 ? new / old.grams : 0
        var item: MealItem = old
        item.grams = new
        item.kcal = old.kcal * factor
        item.protein = old.protein * factor
        item.carbs = old.carbs * factor
        item.fat = old.fat * factor
        out.items[index] = item
        return out
    }

    /// Speichern geht nur mit Namen und mindestens einer Zutat mit Menge.
    static func canSave(_ draft: RecipeDraft) -> Bool {
        let named: Bool = !draft.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        return named && draft.items.contains { $0.grams > 0 }
    }

    /// Eigenes Gericht aus dem geprüften Entwurf (Zutaten ohne Menge fallen weg).
    static func dish(from draft: RecipeDraft, now: Date = .now) -> OwnDish {
        let items: [MealItem] = draft.items.filter { $0.grams > 0 }
        let name: String = draft.name.trimmingCharacters(in: .whitespacesAndNewlines)
        return OwnDish(name: name, portions: min(max(draft.portions, 1), maxPortions), items: items, created: now)
    }
}
