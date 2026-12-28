import Foundation

/// GP-0088 (D258, Stufe 2): Ziel-Zahlen im Profil als Karten (Kalorien, Eiweiß, Kohlenhydrate, Fett) mit Einheit und
/// dem einen Hinweis „ca.“, einem „Speichern“ unten und der einen Rückgängig-Leiste (`UndoBar`, D199). Abnehmen und
/// Definieren sind hier nicht dabei (bleiben aus). Stufe 1 behält ihre Zeilen (`NewNutritionGoalsSection`).
/// Die Rechnung steckt weiter in `NutritionGoalEdit` (Werte gehen immer auf); hier nur Schalter, Entwurf und Rückgängig.
/// Reine Regeln ohne Ansicht, damit sie ohne Bildschirm prüfbar sind.
enum Z2GoalCards {
    /// Nur neue Oberfläche und Stufe 2; Stufe 2 kommt aus `SurfaceStyle.isStage2`, nie aus dem rohen Schalter.
    static func isOn(defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults, fallback: fallback)
    }

    /// Die vier Karten, in fester Reihenfolge. Keine Karte für Abnehmen oder Definieren.
    static let fields: [NutritionGoalField] = NutritionGoalField.allCases

    /// Einheit auf der Karte (Eingabe immer in kcal bzw. g).
    static func unit(_ field: NutritionGoalField) -> String { field == .kcal ? "kcal" : "g" }

    /// Der eine „ca.“-Hinweis des Bildschirms (steht einmal unter den Karten, nicht auf jeder Karte).
    static let approxHintKey = "z2.goals.approx"

    /// Text unter den Karten: Schlüssel in fester Reihenfolge (Hinweis „ca.“, Rechnung geht auf).
    static let footerKeys: [String] = [approxHintKey, "ns.goals.balance"]

    /// Entwurf: ein Wert ändert die anderen so, dass die Rechnung aufgeht; gesichert wird erst mit „Speichern“.
    static func edit(_ field: NutritionGoalField, _ raw: Double, in draft: NutritionGoalEdit.Values) -> NutritionGoalEdit.Values {
        NutritionGoalEdit.applying(field, raw, to: draft)
    }

    /// Wert für die ± Knöpfe: Schrittweite je Feld (Kalorien 50, sonst 5).
    static func step(_ field: NutritionGoalField) -> Double { field == .kcal ? 50 : 5 }

    /// „Speichern“ ist nur offen, wenn sich etwas gegenüber dem gespeicherten Plan geändert hat.
    static func hasChanges(draft: NutritionGoalEdit.Values?, plan: GainPlan) -> Bool {
        guard let draft else { return false }
        return draft != NutritionGoalEdit.values(plan)
    }

    /// Text einer Eingabe als Zahl (nur Ziffern), sonst nichts.
    static func parse(_ text: String) -> Double? {
        Int(text.filter(\.isNumber)).map(Double.init)
    }

    /// „Speichern“: schreibt den Entwurf in den Plan (über `apply`) und zeigt die eine Leiste mit „Rückgängig“.
    /// Rückgängig stellt den Plan von vorher wieder her. Ohne Stufe 2 passiert nichts an der Leiste (Plan wird trotzdem
    /// geschrieben). Gibt den neuen Plan zurück.
    @discardableResult
    static func save(_ draft: NutritionGoalEdit.Values, old: GainPlan, carbsTyped: Bool = false, apply: @escaping (GainPlan) -> Void,
                     defaults: UserDefaults = .standard, bar: UndoBar = .shared, now: Date = Date(),
                     fallback: Bool = SurfaceStyle.stage2Default) -> GainPlan {
        let next: GainPlan = NutritionGoalEdit.apply(draft, to: old, carbsTyped: carbsTyped)
        apply(next)
        if isOn(defaults: defaults, fallback: fallback) {
            bar.show(.changed, text: T("z2.goals.saved"), now: now, undo: { _ in apply(old) })
        }
        return next
    }
}
