import Foundation
import SwiftData
import PhotoCore

/// GP-0046 (D216, Inventar Nr. 74): Eintrag-Detail auf Heute in Stufe 2. Ändern und Löschen laufen über die EINE
/// Rückgängig-Leiste (`UndoBar`, GP-0024); es gibt hier keinen zweiten Mechanismus.
/// - Löschen: `MealUndo.delete` meldet seine Aktion in der Leiste an (Stufe 2), Rückgängig legt den Eintrag wieder an.
/// - Ändern der Werte (Kalorien, Eiweiß, Kohlenhydrate, Fett): „Werte geändert · Rückgängig“; mehrere Änderungen
///   derselben Mahlzeit innerhalb der Frist nimmt ein Rückgängig zusammen zurück (wie bei der Menge).
/// Stufe 1 und alte Oberfläche bleiben unverändert (keine Leiste, Werte wie bisher).
enum Z2EntryDetail {
    /// Nur neue Oberfläche und Stufe 2. Ohne gespeicherte Wahl gilt `fallback` (D246: Test mit `true`).
    static func isOn(defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults, fallback: fallback)
    }

    /// Werte einer Mahlzeit wurden geändert; `before` ist der Stand davor.
    static func valuesChanged(_ meal: Meal, before: MealSnapshot, defaults: UserDefaults = .standard,
                              bar: UndoBar = .shared, now: Date = Date(), fallback: Bool = SurfaceStyle.stage2Default) {
        guard isOn(defaults: defaults, fallback: fallback) else { return }
        rememberOrigin(meal, before: before)
        bar.show(.changed, text: T("ns.undo.valuesChanged"), mergeKey: AnyHashable(meal.id), now: now, undo: { context in
            before.restoreValues(into: meal)
            SaveTrouble.save(context)
        })
    }

    /// Eintrag löschen: sofort weg, „Rückgängig“ in der einen Leiste (Stufe 2) bzw. der alten Leiste (Stufe 1).
    static func delete(_ meal: Meal, in context: ModelContext, defaults: UserDefaults = .standard,
                       bar: UndoBar = .shared, undo: MealUndo = .shared, fallback: Bool = SurfaceStyle.stage2Default) {
        undo.delete([meal], in: context, defaults: defaults, bar: bar, fallback: fallback)
    }
}

extension MealSnapshot {
    /// Rückgängig nach dem Ändern der Werte: wie `restoreAmount`, dazu „bestätigt“ und die Stufen.
    func restoreValues(into meal: Meal) {
        restoreAmount(into: meal)
        meal.confirmed = confirmed
        meal.confidence = confidence
        meal.proteinConfidence = proteinConfidence
        meal.originValuesData = originValuesData
    }
}
