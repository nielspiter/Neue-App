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
        /// Was gelöscht wurde, z. B. „Linsen-Bowl“ gelöscht.
        let text: String
        let restore: @MainActor () -> Bool
    }

    private(set) var offer: Offer?

    func propose(_ text: String, restore: @escaping @MainActor () -> Bool) {
        offer = Offer(text: text, restore: restore)
    }

    /// Klappt das Zurückholen nicht, bleibt das Angebot stehen.
    func undo() {
        guard let current = offer, current.restore() else { return }
        clear()
    }

    func clear() { offer = nil }
}

/// Alles, was einen gelöschten Teller ausmachte. So kommt er mit Foto, Zeit und Menge an genau seinen alten Platz zurück.
@MainActor
struct PlateBackup {
    let id: UUID
    let date: Date
    let name: String
    let amounts: NutrientAmounts
    let confidence: String
    let veganStatus: String
    let photo: Data?
    let swapsData: Data?
    let plantNames: [String]
    let source: String
    let b12Confirmed: Bool
    let seaweed: Bool
    let portionFactor: Double

    init(_ plate: Plate) {
        id = plate.id
        date = plate.date
        name = plate.name
        // Die gespeicherten Rohwerte, nicht `plate.amounts`: Sonst zählte die Menge doppelt.
        amounts = NutrientAmounts(kcal: plate.kcal, protein: plate.protein, iron: plate.iron, calcium: plate.calcium, iodine: plate.iodine,
                                  b12: plate.b12, omega3: plate.omega3)
        confidence = plate.confidence
        veganStatus = plate.veganStatus
        photo = plate.photo
        swapsData = plate.swapsData
        plantNames = plate.plantNames
        source = plate.source
        b12Confirmed = plate.b12Confirmed
        seaweed = plate.seaweed
        portionFactor = plate.portionFactor
    }

    func plate() -> Plate {
        let copy = Plate(date: date, name: name, amounts: amounts, confidence: confidence, veganStatus: veganStatus, photo: photo,
                         plantNames: plantNames, source: source, b12Confirmed: b12Confirmed, seaweed: seaweed)
        copy.id = id
        copy.swapsData = swapsData
        copy.portionFactor = portionFactor
        return copy
    }
}

/// Alles, was einen Eintrag der Einkaufsliste ausmachte.
@MainActor
struct ShoppingBackup {
    let id: UUID
    let title: String
    let detail: String
    let nutrientRaw: String
    let source: String
    let foodID: String
    let done: Bool
    let doneAt: Date?
    let createdAt: Date

    init(_ item: ShoppingItem) {
        id = item.id
        title = item.title
        detail = item.detail
        nutrientRaw = item.nutrientRaw
        source = item.source
        foodID = item.foodID
        done = item.done
        doneAt = item.doneAt
        createdAt = item.createdAt
    }

    func item() -> ShoppingItem {
        let copy = ShoppingItem(title: title, detail: detail, nutrient: nil, source: source, foodID: foodID)
        copy.id = id
        copy.nutrientRaw = nutrientRaw
        copy.done = done
        copy.doneAt = doneAt
        copy.createdAt = createdAt
        return copy
    }
}

extension ModelContext {
    /// Löscht einen Teller und bietet „Rückgängig“ an.
    @MainActor
    @discardableResult
    func remove(_ plate: Plate, undo: UndoCenter? = nil) -> Bool {
        // Erst hier: Als Vorgabewert darf der Hauptstrang-Wert nicht stehen.
        let undo = undo ?? .shared
        // Zweiter Tipp, während sich die Seite schließt: Der Teller ist schon weg, seine Felder liest niemand mehr.
        guard !plate.isDeleted, plate.modelContext != nil else { return false }
        let backup = PlateBackup(plate)
        delete(plate)
        guard keep() else { return false }
        undo.propose(T("undo.plate", backup.name)) { [self] in
            insert(backup.plate())
            return keep()
        }
        return true
    }

    /// Nimmt Einträge von der Einkaufsliste und bietet „Rückgängig“ an.
    @MainActor
    @discardableResult
    func remove(_ items: [ShoppingItem], undo: UndoCenter? = nil) -> Bool {
        // Erst hier: Als Vorgabewert darf der Hauptstrang-Wert nicht stehen.
        let undo = undo ?? .shared
        let items = items.filter { !$0.isDeleted && $0.modelContext != nil }
        guard !items.isEmpty else { return true }
        let backups = items.map { ShoppingBackup($0) }
        items.forEach { delete($0) }
        guard keep() else { return false }
        let text = backups.count == 1 ? T("undo.item", backups[0].title) : T("undo.items")
        undo.propose(text) { [self] in
            backups.forEach { insert($0.item()) }
            return keep()
        }
        return true
    }
}
