import Foundation
import PhotoCore

/// GP-0158 (D310, Inventar „Teilen“): Eintrag teilen im Eintrag-Detail der neuen Oberfläche, nur Stufe 2. Das Teilen läuft
/// über das iOS-Teilen-Blatt (`ShareLink`); die App sendet nichts von selbst. Der Text enthält Name, Kalorien und Makros.
/// Im Schutzfall und in der zahlenarmen Ansicht steht nur der Name (keine Kalorien, keine Makros).
/// Das „ca.“ steht höchstens einmal, an der Kalorienzahl einer Schätzung; Eiweiß, Kohlenhydrate und Fett stehen gerundet ohne „ca.“.
/// Stufe 1 und alte Oberfläche bleiben unverändert (kein Teilen-Knopf).
enum Z2EntryShare {
    /// Nur neue Oberfläche und Stufe 2 (Stufe 2 nur über `SurfaceStyle.isStage2`, nie den Schlüssel roh lesen).
    static func isOn(defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults, fallback: fallback)
    }

    /// Sichtbar im Detail: Stufe 2 und ein Eintrag mit Namen.
    static func isOffered(for meal: Meal, defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        isOn(defaults: defaults, fallback: fallback) && !meal.name.trimmingCharacters(in: .whitespaces).isEmpty
    }

    /// Dürfen Zahlen in den Text? Nicht im Schutzfall und nicht zahlenarm.
    static func includesNumbers(_ gate: GateState) -> Bool { !gate.numberFree }

    /// Der Text zum Teilen. Ohne Zahlen nur der Name.
    static func text(for meal: Meal, gate: GateState) -> String {
        let name: String = meal.name.trimmingCharacters(in: .whitespaces)
        guard includesNumbers(gate) else { return name }
        let kcal: String
        let protein: String
        let carbs: String
        let fat: String
        if meal.isEstimate {
            kcal = ApproxDisplay.kcalText(meal.kcal)
            protein = grams(ApproxDisplay.protein(meal.protein))
            carbs = grams(meal.carbs.rounded())
            fat = grams(meal.fat.rounded())
        } else {
            kcal = Units.energyText(meal.kcal)
            protein = grams(meal.protein.rounded())
            carbs = grams(meal.carbs.rounded())
            fat = grams(meal.fat.rounded())
        }
        return name + "\n" + T("z2.share.line", kcal, protein, carbs, fat)
    }

    private static func grams(_ value: Double) -> String { "\(value.whole) g" }
}
