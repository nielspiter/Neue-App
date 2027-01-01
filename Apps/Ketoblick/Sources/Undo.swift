import Foundation
import Observation
import SwiftData

/// Nach dem Löschen steht „Rückgängig“ da, statt vorher zu fragen. Das Angebot bleibt, bis es jemand nutzt oder schließt, den Reiter
/// wechselt oder alle Daten löscht; es läuft nicht von selbst ab. Nur im Arbeitsspeicher.
@MainActor
@Observable
final class UndoCenter {
    static let shared = UndoCenter()

    struct Offer: Identifiable {
        let id = UUID()
        /// Was gelöscht wurde, z. B. „Omelett“ gelöscht.
        let text: String
        let restore: @MainActor () -> Bool
    }

    private(set) var offer: Offer?

    func propose(_ text: String, restore: @escaping @MainActor () -> Bool) {
        offer = Offer(text: text, restore: restore)
    }

    /// `false`: Das Zurückholen ließ sich nicht speichern. Dann bleibt das Angebot stehen, und die Leiste sagt es.
    @discardableResult
    func undo() -> Bool {
        guard let current = offer else { return true }
        guard current.restore() else { return false }
        clear()
        return true
    }

    func clear() { offer = nil }
}

/// Alles, was eine gelöschte Mahlzeit ausmachte. So kommt sie mit Foto, Uhrzeit und Tag an genau ihren alten Platz zurück.
@MainActor
struct MealBackup {
    let id: UUID
    let date: Date
    let day: String
    let name: String
    let macros: KetoMacros
    let confidence: String
    let swapsUsed: Int
    let carbsSaved: Double
    let photo: Data?
    let photoIsOutdated: Bool
    let photoShowsSwap: Bool
    let itemsData: Data?

    init(_ meal: KetoMeal) {
        id = meal.id
        date = meal.date
        day = meal.day
        name = meal.name
        macros = meal.macros
        confidence = meal.confidence
        swapsUsed = meal.swapsUsed
        carbsSaved = meal.carbsSaved
        photo = meal.photo
        photoIsOutdated = meal.photoIsOutdated
        photoShowsSwap = meal.photoShowsSwap
        itemsData = meal.itemsData
    }

    func meal() -> KetoMeal {
        let copy = KetoMeal(date: date, name: name, macros: macros, confidence: confidence, swapsUsed: swapsUsed, carbsSaved: carbsSaved,
                            photo: photo, photoIsOutdated: photoIsOutdated, photoShowsSwap: photoShowsSwap)
        copy.id = id
        // Der gespeicherte Tag zählt, nicht der aus der heutigen Zeitzone.
        copy.day = day
        copy.itemsData = itemsData
        return copy
    }
}

extension ModelContext {
    /// Löscht eine Mahlzeit und bietet „Rückgängig“ an. `false`, wenn das Sichern nicht ging.
    @MainActor
    @discardableResult
    func remove(_ meal: KetoMeal, undo: UndoCenter? = nil) -> Bool {
        // Erst hier: Als Vorgabewert darf der Hauptstrang-Wert nicht stehen.
        let undo = undo ?? .shared
        // Schon gelöscht (zweiter Tipp): nichts mehr zu lesen.
        guard !meal.isDeleted, meal.modelContext != nil else { return true }
        let backup = MealBackup(meal)
        delete(meal)
        guard commit() else { return false }
        undo.propose(T("undo.meal", backup.name)) { [self] in
            insert(backup.meal())
            return commit()
        }
        return true
    }
}
