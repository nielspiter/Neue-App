import Foundation

/// GP-0159 (D311): Einträge auf „Heute“ (neue Oberfläche) in Stufe 2: Wischen nach links zeigt „Löschen“ und „Bearbeiten“,
/// Wischen nach rechts „Merken“ und „Noch einmal eintragen“. Löschen und Merken laufen über die eine Leiste (`UndoBar`,
/// `UndoBar.deleteLater` bzw. `Favorites.toggle` über `Z2EntrySave`); es gibt keinen zweiten Rückgängig-Weg.
/// „Bearbeiten“ öffnet das Detail, dort laufen Änderungen über `Z2EntryDetail.valuesChanged` (Rückgängig in der Leiste).
/// Stufe 1 und alte Oberfläche bleiben unverändert (kein „Bearbeiten“ in der Wischleiste).
enum Z2TodaySwipe {
    /// Schlüssel der Beschriftung (DE + EN).
    static let editKey = "ns.today.edit"

    /// „Bearbeiten“ nur in Stufe 2 (vom Aufrufer über `SurfaceStyle.isStage2` ermittelt) und nicht bei Tagessummen.
    static func offersEdit(isStage2: Bool, meal: Meal) -> Bool {
        isStage2 && !meal.isDaySummary
    }
}
