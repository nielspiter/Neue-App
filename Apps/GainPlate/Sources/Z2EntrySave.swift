import Foundation
import SwiftData
import PhotoCore

/// GP-0105 (D275): „Merken“ (Stufe 1: Lesezeichen oben im Eintrag-Detail, `Favorites.toggle`) ist in Stufe 2 zusätzlich als
/// Zeile im Detail zu sehen, gleich sichtbar wie Löschen, und „Rückgängig“ steht in der einen Leiste (`UndoBar`).
/// „Als Mahlzeit speichern“ gibt es in Stufe 1 im Eintrag-Detail nicht (nur „Als eigenes Lebensmittel/Gericht speichern“ in
/// anderen Blättern); es wird nichts Neues gebaut. Das Merken selbst ist dieselbe Rechnung wie in Stufe 1.
/// Stufe 1 und alte Oberfläche bleiben unverändert (keine Zeile, keine Leiste).
enum Z2EntrySave {
    /// Nur neue Oberfläche und Stufe 2 (nie den Schlüssel selbst lesen). Ohne gespeicherte Wahl gilt `fallback`.
    static func isOn(defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults, fallback: fallback)
    }

    /// Sichtbar im Detail: Stufe 2, nicht bei Tagessummen.
    static func isOffered(for meal: Meal, defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        isOn(defaults: defaults, fallback: fallback) && !meal.isDaySummary
    }

    /// Schlüssel der Beschriftung (Stufe-2-Fassung „Merken“ / „Nicht mehr merken“).
    static func labelKey(saved: Bool) -> String {
        Stage2Wording.key(saved ? "ns.detail.unsave" : "ns.detail.save", on: true)
    }

    /// Merkt die Mahlzeit oder nimmt sie wieder heraus (wie `Favorites.toggle`). In Stufe 2 steht danach „Rückgängig“ in der
    /// einen Leiste. Zurück kommt, ob die Mahlzeit jetzt gemerkt ist.
    @discardableResult
    static func toggle(_ meal: Meal, favorites: [FavoriteMeal], in context: ModelContext, defaults: UserDefaults = .standard,
                       fallback: Bool = SurfaceStyle.stage2Default, bar: UndoBar = .shared, now: Date = Date()) -> Bool {
        let existing = favorites.filter { $0.key == Favorites.key(meal.name) }
        let active = isOn(defaults: defaults, fallback: fallback)
        if existing.isEmpty {
            let saved = FavoriteMeal(from: meal, created: now)
            context.insert(saved)
            // Rundgang 8.12. (B2): Nur bei geglücktem Speichern „Gemerkt“ melden.
            guard Z2SaveGuard.attempt({ try context.save() }, cleanUp: { context.rollback() }) == .saved else { return false }
            if active {
                bar.show(.added, text: T("z2.save.done"), now: now, undo: { ctx in
                    if saved.modelContext != nil { ctx.delete(saved) }
                    SaveTrouble.save(ctx)
                })
            }
            return true
        }
        let copies: [FavoriteMeal] = existing.map(clone)
        for favorite in existing { context.delete(favorite) }
        guard Z2SaveGuard.attempt({ try context.save() }, cleanUp: { context.rollback() }) == .saved else { return true }
        if active {
            bar.show(.changed, text: T("z2.save.removed"), now: now, undo: { ctx in
                for copy in copies { ctx.insert(copy) }
                SaveTrouble.save(ctx)
            })
        }
        return false
    }

    /// Unverankerte Kopie eines Favoriten, damit „Rückgängig“ ihn mit allen Werten zurückholen kann.
    private static func clone(_ f: FavoriteMeal) -> FavoriteMeal {
        let c = FavoriteMeal(from: Meal(name: f.name, kcal: f.kcal, protein: f.protein), created: f.created)
        c.key = f.key
        c.carbs = f.carbs
        c.fat = f.fat
        c.confidence = f.confidence
        c.source = f.source
        c.kcalLow = f.kcalLow
        c.kcalHigh = f.kcalHigh
        c.proteinLow = f.proteinLow
        c.proteinHigh = f.proteinHigh
        c.confirmed = f.confirmed
        c.photo = f.photo
        c.itemsData = f.itemsData
        c.microsData = f.microsData
        c.sortOrder = f.sortOrder
        c.tolerable = f.tolerable
        c.proteinConfidence = f.proteinConfidence
        return c
    }
}
