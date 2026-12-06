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
    /// Nur neue Oberfläche und Stufe 2.
    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.current(defaults: defaults) == SurfaceStyle.stage2
    }

    /// Werte einer Mahlzeit wurden geändert; `before` ist der Stand davor.
    static func valuesChanged(_ meal: Meal, before: MealSnapshot, defaults: UserDefaults = .standard,
                              bar: UndoBar = .shared, now: Date = Date()) {
        guard isOn(defaults: defaults) else { return }
        bar.show(.changed, text: T("ns.undo.valuesChanged"), mergeKey: AnyHashable(meal.id), now: now, undo: { context in
            before.restoreValues(into: meal)
            try? context.save()
        })
    }

    /// Eintrag löschen: sofort weg, „Rückgängig“ in der einen Leiste (Stufe 2) bzw. der alten Leiste (Stufe 1).
    static func delete(_ meal: Meal, in context: ModelContext, defaults: UserDefaults = .standard,
                       bar: UndoBar = .shared, undo: MealUndo = .shared) {
        undo.delete([meal], in: context, defaults: defaults, bar: bar)
    }
}

extension MealSnapshot {
    /// Rückgängig nach dem Ändern der Werte: wie `restoreAmount`, dazu „bestätigt“ und die Stufen.
    func restoreValues(into meal: Meal) {
        restoreAmount(into: meal)
        meal.confirmed = confirmed
        meal.confidence = confidence
        meal.proteinConfidence = proteinConfidence
    }
}
