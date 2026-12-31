import Foundation
import Observation
import SwiftData

/// D199 (Stufe 2, D155 Nr. 1): eine Rückgängig-Leiste für alles. Löschen und Ändern zeigen unten dieselbe Leiste,
/// 8 Sekunden lang, mit einem Knopf „Rückgängig“. Gilt nur auf der neuen Oberfläche mit Schalter `surfaceStage2`
/// (`isActive`); Stufe 1 behält ihre Zeilen in der Liste (5 Sekunden) und die alte Leiste (`MealUndoOverlay`).
///
/// Zwei Arten, etwas zurückzunehmen:
/// - Löschen mit Aufschub: der Eintrag ist nur ausgeblendet (`hidden`), gelöscht wird erst nach Ablauf (`commit`).
///   Rückgängig blendet ihn wieder ein.
/// - Sofort ausgeführt (Ändern, Löschen über `MealUndo`): Rückgängig stellt den vorigen Stand her (`undo`).
///
/// Ohne Oberfläche und ohne Uhr: Die Zeit kommt als Parameter herein, damit Tests Ablauf und Frist prüfen können.
/// Die Leiste (`UndoBarView`) ruft `expire(now:)` zur Frist auf.
@Observable
final class UndoBar {
    static let shared = UndoBar()

    /// Sekunden, die die Leiste steht (eine Frist für alles, wie die alte Leiste `MealUndo.seconds`).
    static let seconds: Double = 8

    enum Kind: Equatable {
        /// Eingetragen (Rückgängig löscht wieder).
        case added
        case deleted
        /// Geändert, z. B. Menge einer Mahlzeit, oder „Entfällt“ an einer Planposition.
        case changed
    }

    struct Action {
        let token: UUID
        let kind: Kind
        let text: String
        let startedAt: Date
        let deadline: Date
        /// Schlüssel der ausgeblendeten Einträge (Löschen mit Aufschub).
        let hidden: [AnyHashable]
        /// Gleicher Schlüssel bei mehreren Änderungen hintereinander (z. B. dieselbe Mahlzeit): Rückgängig führt
        /// zum Stand vor der ersten Änderung zurück.
        let mergeKey: AnyHashable?
        /// Zweiter Knopf, z. B. „Ansehen“ nach dem Eintragen.
        let secondaryTitle: String?
        let secondary: (@MainActor () -> Void)?
        let undo: (ModelContext) -> Void
        let commit: () -> Void
    }

    private(set) var pending: Action?
    /// Orte, die die Leiste zeigen können (Reiter-Ansicht, Blätter). Gezeigt wird sie nur am obersten, damit sie nie
    /// doppelt erscheint und auch über einem Blatt sichtbar ist.
    private(set) var hosts: [UUID] = []

    /// Stufe 2 und neue Oberfläche an: dann gilt diese Leiste. Ohne gespeicherte Wahl gilt `fallback` (D246: Test mit `true`).
    static func isActive(defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults, fallback: fallback)
    }

    /// Hilfe-Text D142: Stufe 2 nennt die eine Leiste mit 8 Sekunden, Stufe 1 bleibt beim alten Satz (5 Sekunden).
    static func helpExtraKey(active: Bool) -> String {
        active ? "ns.help.undoBar.extra" : "ns.help.ownFoods.extra"
    }

    // MARK: Zeigen

    /// Zeigt eine neue Aktion. Eine noch offene wird vorher abgeschlossen (Löschen mit Aufschub wird ausgeführt),
    /// außer sie hat denselben `mergeKey`: dann bleibt ihr Rückgängig (Stand vor der ersten Änderung).
    @discardableResult
    func show(_ kind: Kind, text: String, hiding: [AnyHashable] = [], mergeKey: AnyHashable? = nil,
              secondaryTitle: String? = nil, secondary: (@MainActor () -> Void)? = nil, now: Date = Date(),
              undo: @escaping (ModelContext) -> Void = { _ in }, commit: @escaping () -> Void = {}) -> UUID {
        var undoAction: (ModelContext) -> Void = undo
        var commitAction: () -> Void = commit
        var hidden: [AnyHashable] = hiding
        if let previous = pending {
            if let mergeKey, previous.mergeKey == mergeKey {
                undoAction = previous.undo
                let earlier: () -> Void = previous.commit
                commitAction = { earlier(); commit() }
                hidden = previous.hidden + hiding
            } else {
                pending = nil
                previous.commit()
            }
        }
        let token = UUID()
        pending = Action(token: token, kind: kind, text: text, startedAt: now,
                         deadline: now.addingTimeInterval(Self.seconds), hidden: hidden, mergeKey: mergeKey,
                         secondaryTitle: secondaryTitle, secondary: secondary, undo: undoAction, commit: commitAction)
        Z2Haptics.play(kind == .deleted ? .delete : .save)  // GP-0085 (D255): eine Zeile, Haptik bei Speichern/Löschen
        return token
    }

    // MARK: Abschließen

    /// „Rückgängig“: nimmt die Aktion zurück und schließt die Leiste. Ausgeblendetes erscheint wieder.
    func undo(in context: ModelContext) {
        guard let action = pending else { return }
        pending = nil
        action.undo(context)
    }

    /// Frist abgelaufen? Dann abschließen (Löschen ausführen) und Leiste zu. `true`, wenn geschlossen wurde.
    @discardableResult
    func expire(now: Date = Date()) -> Bool {
        guard let action = pending, now >= action.deadline else { return false }
        pending = nil
        action.commit()
        return true
    }

    /// Sofort abschließen, ohne Rückgängig: „Schließen“, App geht in den Hintergrund.
    func commitPending() {
        guard let action = pending else { return }
        pending = nil
        action.commit()
    }

    /// Schließt die Leiste nur, wenn noch diese Aktion offen ist (z. B. nach „Ansehen“).
    func close(_ token: UUID) {
        guard pending?.token == token else { return }
        commitPending()
    }

    /// Verbleibende Sekunden bis zur Frist (nie negativ).
    func remaining(now: Date = Date()) -> Double {
        guard let action = pending else { return 0 }
        return max(0, action.deadline.timeIntervalSince(now))
    }

    /// Ist dieser Eintrag gerade gelöscht, aber noch zurückholbar? Dann blendet die Liste ihn aus.
    func hidesKey(_ key: AnyHashable) -> Bool {
        pending?.hidden.contains(key) ?? false
    }

    // MARK: Orte

    func addHost(_ id: UUID) {
        hosts.removeAll { $0 == id }
        hosts.append(id)
    }

    func removeHost(_ id: UUID) {
        hosts.removeAll { $0 == id }
    }

    func isTopHost(_ id: UUID) -> Bool { hosts.last == id }
}

// MARK: - Anbindung

extension UndoBar {
    /// Stufe 2: Menge einer Mahlzeit wurde geändert (Anteil, Gramm, ½ × … 2 ×). `before` ist der Stand davor.
    /// Mehrere Änderungen an derselben Mahlzeit innerhalb der Frist nimmt ein Rückgängig zusammen zurück.
    static func mealAmountChanged(_ meal: Meal, before: MealSnapshot, defaults: UserDefaults = .standard,
                                  bar: UndoBar = .shared, now: Date = Date()) {
        guard isActive(defaults: defaults) else { return }
        bar.show(.changed, text: T("ns.undo.amountChanged"), mergeKey: AnyHashable(meal.id), now: now, undo: { context in
            before.restoreAmount(into: meal)
            SaveTrouble.save(context)
        })
    }

    /// Stufe 2: Löschen mit Aufschub. Der Eintrag verschwindet sofort aus der Liste, gelöscht wird nach der Frist.
    static func deleteLater<T: PersistentModel>(_ models: [T], text: String, in context: ModelContext,
                                                bar: UndoBar = .shared, now: Date = Date()) {
        guard !models.isEmpty else { return }
        bar.show(.deleted, text: text, hiding: models.map { AnyHashable($0.persistentModelID) }, now: now, commit: {
            EntryService(context: context).removeAllAndSave(models)
        })
    }

    /// Ist dieser Eintrag gerade gelöscht, aber noch zurückholbar?
    func hides<T: PersistentModel>(_ model: T) -> Bool {
        hidesKey(AnyHashable(model.persistentModelID))
    }
}

extension MealSnapshot {
    /// Rückgängig nach dem Ändern der Menge: Werte, Spannen, Menge, Anteil, Posten und Name wie vorher.
    /// Kennung, Zeit, Foto und Herkunft bleiben, wie sie sind.
    func restoreAmount(into meal: Meal) {
        meal.name = name
        meal.kcal = kcal
        meal.protein = protein
        meal.carbs = carbs
        meal.fat = fat
        meal.kcalLow = kcalLow
        meal.kcalHigh = kcalHigh
        meal.proteinLow = proteinLow
        meal.proteinHigh = proteinHigh
        meal.itemsData = itemsData
        meal.microsData = microsData
        meal.amount = amount
        meal.unit = unit
        meal.servedShare = servedShare
    }
}
