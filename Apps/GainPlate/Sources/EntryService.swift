import Foundation
import SwiftData

/// Einzige Stelle für Schreibzugriffe auf die lokale Ablage (SwiftData) aus den Ansichten: Eintragen, Löschen, Sichern.
/// Ohne SwiftUI, damit sie ohne Bildschirm getestet werden kann. Die Abläufe sind aus den Ansichten übernommen, Reihenfolge
/// und Speichern unverändert; Rückmeldungen (Haptik), Schließen und Rückgängig bleiben in der Ansicht.
/// Bewusst ohne `@MainActor`: wird auch aus statischen Hilfen (Bildschirmfoto-Beispieldaten, Plan) aufgerufen.
struct EntryService {
    let context: ModelContext

    // MARK: Grundbausteine

    func add<T: PersistentModel>(_ model: T) {
        context.insert(model)
    }

    func remove<T: PersistentModel>(_ model: T) {
        context.delete(model)
    }

    func save() {
        SaveTrouble.save(context)
    }

    /// Einfügen und sofort sichern.
    func addAndSave<T: PersistentModel>(_ model: T) {
        add(model)
        save()
    }

    /// Löschen und sofort sichern.
    func removeAndSave<T: PersistentModel>(_ model: T) {
        remove(model)
        save()
    }

    /// Mehrere löschen (Wischen in Listen), danach einmal sichern.
    func removeAllAndSave<T: PersistentModel>(_ models: [T]) {
        for model in models { remove(model) }
        save()
    }

    // MARK: Mahlzeiten

    /// Mahlzeit ohne Rückfrage einfügen und sichern. Ansichten buchen nie hierüber, sondern mit `DayAsk` (fragt, wenn der Tag
    /// schon eine Summe hat); ein Test hält das fest.
    func logMeal(_ meal: Meal) {
        addAndSave(meal)
    }

    /// Dieselbe Mahlzeit noch einmal (Herkunft, Spanne und Bestätigung wandern mit, `Meal.repeated`).
    func repeatMeal(_ meal: Meal) {
        addAndSave(meal.repeated())
    }

    /// Mahlzeit löschen, ohne zu sichern (Kontextmenü Heute, wie bisher).
    func removeMealWithoutSave(_ meal: Meal) {
        remove(meal)
    }

    /// Favorit aus einer Mahlzeit anlegen.
    func addFavorite(from meal: Meal) {
        addAndSave(FavoriteMeal(from: meal))
    }

    // MARK: Gewicht

    /// Neue Wiegung eintragen.
    func addWeight(date: Date, kg: Double) {
        addAndSave(WeightEntry(date: date, kg: kg))
    }

    /// Wiegung speichern: bestehende ändern, sonst neu anlegen.
    func saveWeight(existing: WeightEntry?, date: Date, kg: Double) {
        if let existing {
            existing.kg = kg
            existing.date = date
        } else {
            add(WeightEntry(date: date, kg: kg))
        }
        save()
    }

    // MARK: Körper

    /// Körperfett eintragen (auf eine Nachkommastelle gerundet).
    func addBodyFat(date: Date, percent: Double, method: BodyFatMethod) {
        addAndSave(BodyFatEntry(date: date, percent: (percent * 10).rounded() / 10, method: method))
    }

    /// Tag mit Periode an- oder abwählen: vorhandenen Tag löschen, sonst neuen anlegen.
    func toggleCycleDay(start: Date, existing: CycleDay?) {
        if let existing {
            remove(existing)
        } else {
            add(CycleDay(day: start))
        }
        save()
    }

    /// Neue Messung eintragen.
    func addMeasure(_ entry: BodyMeasure) {
        addAndSave(entry)
    }

    /// Wert einer Stelle an einem Tag löschen (die übrigen Stellen bleiben); leere Messungen werden entfernt.
    /// Sichert nicht: Wer mehrere Tage löscht, ruft danach einmal `save()` auf.
    func clearMeasure(part: MeasureChange.Part, on date: Date, in measures: [BodyMeasure]) {
        for measure in measures where measure.date == date {
            measure.set(part, 0)
            if measure.allValues.isEmpty { remove(measure) }
        }
    }

    // MARK: Bewegung

    func addExercise(date: Date, kind: ExerciseKind, minutes: Double, intensity: ExerciseIntensity, kcal: Double) {
        addAndSave(ExerciseEntry(date: date, kind: kind, minutes: minutes, intensity: intensity, kcal: kcal))
    }

    /// Nur Bildschirmfotos: zwei Beispiel-Bewegungen für heute.
    func seedExercises(morning: Date, evening: Date) {
        add(ExerciseEntry(date: morning, kind: .walking, minutes: 30, intensity: .moderate,
                          kcal: ExerciseMET.kcal(kind: .walking, intensity: .moderate, minutes: 30, weightKg: 70)))
        add(ExerciseEntry(date: evening, kind: .strength, minutes: 45, intensity: .vigorous,
                          kcal: 290, source: ExerciseEntry.healthSource, healthID: "shot"))
        save()
    }

    // MARK: Fortschrittsfotos

    func addProgressPhoto(fileName: String, angle: ProgressPhotoAngle) {
        addAndSave(ProgressPhoto(date: .now, fileName: fileName, angle: angle))
    }

    // MARK: Eigene Lebensmittel und Gerichte

    /// Eigenes Lebensmittel speichern: bestehendes ändern, sonst neu anlegen; danach „verträglich“ setzen und sichern.
    @discardableResult
    func saveOwnFood(existing: OwnFood?, draft d: OwnFoodDraft, tolerable: Bool) -> OwnFood {
        let saved: OwnFood
        if let existing {
            existing.apply(d)
            saved = existing
        } else {
            saved = OwnFood(name: d.name, brand: d.brand, per100: d.per100, servingGrams: d.servingGrams,
                            servingName: d.servingName, isLiquid: d.isLiquid, source: d.source, barcode: d.barcode)
            add(saved)
        }
        saved.tolerable = tolerable
        save()
        return saved
    }

    /// Kopie eines eigenen Lebensmittels aus der Bibliothek (übernimmt „verträglich“).
    func duplicateOwnFood(_ food: OwnFood, copyName: String) {
        let d = food.draft
        let copy = OwnFood(name: copyName, brand: d.brand, per100: d.per100,
                           servingGrams: d.servingGrams, servingName: d.servingName, isLiquid: d.isLiquid, source: d.source)
        copy.tolerable = food.tolerable
        addAndSave(copy)
    }

    /// Kopie aus dem Bearbeitungsblatt (ohne Strichcode und ohne „verträglich“, wie bisher).
    func duplicateOwnFoodFromEditor(_ food: OwnFood, copyName: String) {
        var d = food.draft
        d.name = copyName
        addAndSave(OwnFood(name: d.name, brand: d.brand, per100: d.per100, servingGrams: d.servingGrams,
                           servingName: d.servingName, isLiquid: d.isLiquid, source: d.source))
    }

    /// Eigenes Gericht speichern: bestehendes ändern, sonst neu anlegen; `configure` setzt die übrigen Felder vor dem Sichern.
    func saveOwnDish(existing: OwnDish?, name: String, portions: Int, items: [MealItem],
                     configure: (OwnDish) -> Void) {
        let target: OwnDish
        if let existing {
            existing.name = name
            existing.portions = max(portions, 1)
            existing.items = items
            target = existing
        } else {
            target = OwnDish(name: name, portions: portions, items: items)
            add(target)
        }
        configure(target)
        save()
    }

    func duplicateOwnDish(_ dish: OwnDish, copyName: String) {
        addAndSave(dish.duplicate(name: copyName))
    }

    /// Nur Bildschirmfotos: zwei Beispiel-Lebensmittel, eines davon als Favorit (ohne Sichern, wie bisher).
    func seedOwnFoods(bar: OwnFood, granola: OwnFood) {
        add(bar)
        add(granola)
        add(FavoriteMeal(from: bar.meal(grams: bar.defaultGrams)))
    }
}
