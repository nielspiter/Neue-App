import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// Schreibzugriffe über `EntryService`: Eintragen, Löschen und die Abläufe, die vorher in den Ansichten standen.
@MainActor
final class EntryServiceTests: XCTestCase {
    private var containers: [ModelContainer] = []

    private func context() throws -> ModelContext {
        let schema = Schema(GainPlateStore.modelTypes)
        let made = try ModelContainer(for: schema, configurations: [ModelConfiguration(UUID().uuidString, isStoredInMemoryOnly: true)])
        containers.append(made)
        return made.mainContext
    }

    private func all<T: PersistentModel>(_ type: T.Type, _ context: ModelContext) throws -> [T] {
        try context.fetch(FetchDescriptor<T>())
    }

    private func meal(_ name: String = "Skyr") -> Meal {
        Meal(name: name, kcal: 200, protein: 20, carbs: 10, fat: 5)
    }

    // MARK: Grundbausteine

    func testAddAndRemove() throws {
        let ctx = try context()
        let service = EntryService(context: ctx)
        let entry = WeightEntry(date: .now, kg: 70)
        service.add(entry)
        service.save()
        XCTAssertEqual(try all(WeightEntry.self, ctx).count, 1)
        service.remove(entry)
        service.save()
        XCTAssertEqual(try all(WeightEntry.self, ctx).count, 0)
    }

    func testAddAndSaveAndRemoveAndSave() throws {
        let ctx = try context()
        let service = EntryService(context: ctx)
        let entry = WeightEntry(date: .now, kg: 71)
        service.addAndSave(entry)
        XCTAssertEqual(try all(WeightEntry.self, ctx).count, 1)
        service.removeAndSave(entry)
        XCTAssertEqual(try all(WeightEntry.self, ctx).count, 0)
    }

    func testRemoveAllAndSave() throws {
        let ctx = try context()
        let service = EntryService(context: ctx)
        let a = WeightEntry(date: .now, kg: 70)
        let b = WeightEntry(date: .now.addingTimeInterval(-86_400), kg: 71)
        let c = WeightEntry(date: .now.addingTimeInterval(-172_800), kg: 72)
        [a, b, c].forEach { service.add($0) }
        service.save()
        service.removeAllAndSave([a, c])
        let left = try all(WeightEntry.self, ctx)
        XCTAssertEqual(left.count, 1)
        XCTAssertEqual(left.first?.kg, 71)
    }

    // MARK: Mahlzeiten

    func testLogMealAndRepeat() throws {
        let ctx = try context()
        let service = EntryService(context: ctx)
        let original = meal()
        service.logMeal(original)
        XCTAssertEqual(try all(Meal.self, ctx).count, 1)
        service.repeatMeal(original)
        let meals = try all(Meal.self, ctx)
        XCTAssertEqual(meals.count, 2)
        XCTAssertTrue(meals.allSatisfy { $0.name == "Skyr" })
    }

    /// Berichtigt, gespeichert, neu geladen und wiederholt: Werte, Menge und Zutaten sind dieselben.
    func testRepeatKeepsCorrectedAmount() throws {
        let ctx = try context()
        let original = meal()
        original.amount = 150
        original.unit = "g"
        original.servedShare = 1
        EntryService(context: ctx).logMeal(original)
        original.scaleAmount(by: 1.2)
        EntryService(context: ctx).save()

        let fresh = ModelContext(ctx.container)
        let stored = try XCTUnwrap(try all(Meal.self, fresh).first)
        EntryService(context: fresh).repeatMeal(stored)
        let meals = try all(Meal.self, fresh)
        XCTAssertEqual(meals.count, 2)
        for copy in meals {
            XCTAssertEqual(copy.kcal, 240, accuracy: 0.001)
            XCTAssertEqual(copy.protein, 24, accuracy: 0.001)
            XCTAssertEqual(copy.amount, 180, accuracy: 0.001)
            XCTAssertEqual(copy.unit, "g")
            XCTAssertEqual(copy.servedShare, 1)
        }
        // Halbe Portion (Uhr): die Menge geht mit.
        XCTAssertEqual(stored.repeated().scaled(by: 0.5).amount, 90, accuracy: 0.001)
    }

    func testRemoveMealWithoutSave() throws {
        let ctx = try context()
        let service = EntryService(context: ctx)
        let m = meal()
        service.logMeal(m)
        service.removeMealWithoutSave(m)
        XCTAssertEqual(try all(Meal.self, ctx).count, 0)
    }

    func testAddFavoriteFromMeal() throws {
        let ctx = try context()
        EntryService(context: ctx).addFavorite(from: meal("Haferflocken"))
        let favorites = try all(FavoriteMeal.self, ctx)
        XCTAssertEqual(favorites.count, 1)
        XCTAssertEqual(favorites.first?.name, "Haferflocken")
    }

    // MARK: Gewicht

    func testAddWeight() throws {
        let ctx = try context()
        EntryService(context: ctx).addWeight(date: .now, kg: 68.4)
        XCTAssertEqual(try all(WeightEntry.self, ctx).first?.kg, 68.4)
    }

    func testSaveWeightCreatesThenUpdates() throws {
        let ctx = try context()
        let service = EntryService(context: ctx)
        let day = Date(timeIntervalSince1970: 1_700_000_000)
        service.saveWeight(existing: nil, date: day, kg: 70)
        let created = try XCTUnwrap(try all(WeightEntry.self, ctx).first)
        let later = day.addingTimeInterval(86_400)
        service.saveWeight(existing: created, date: later, kg: 70.5)
        let entries = try all(WeightEntry.self, ctx)
        XCTAssertEqual(entries.count, 1)
        XCTAssertEqual(entries.first?.kg, 70.5)
        XCTAssertEqual(entries.first?.date, later)
    }

    // MARK: Körper

    func testAddBodyFatRoundsToOneDecimal() throws {
        let ctx = try context()
        EntryService(context: ctx).addBodyFat(date: .now, percent: 15.26, method: .caliper)
        let entry = try XCTUnwrap(try all(BodyFatEntry.self, ctx).first)
        XCTAssertEqual(entry.percent, 15.3, accuracy: 0.0001)
        XCTAssertEqual(entry.method, BodyFatMethod.caliper.rawValue)
    }

    func testToggleCycleDay() throws {
        let ctx = try context()
        let service = EntryService(context: ctx)
        let start = Calendar.current.startOfDay(for: .now)
        service.toggleCycleDay(start: start, existing: nil)
        let created = try XCTUnwrap(try all(CycleDay.self, ctx).first)
        XCTAssertEqual(created.day, start)
        service.toggleCycleDay(start: start, existing: created)
        XCTAssertEqual(try all(CycleDay.self, ctx).count, 0)
    }

    func testAddMeasure() throws {
        let ctx = try context()
        let entry = BodyMeasure(date: .now, arm: 35)
        EntryService(context: ctx).addMeasure(entry)
        XCTAssertEqual(try all(BodyMeasure.self, ctx).first?.arm, 35)
    }

    func testClearMeasureKeepsOtherPartsAndDropsEmptyOnes() throws {
        let ctx = try context()
        let service = EntryService(context: ctx)
        let day = Date(timeIntervalSince1970: 1_700_000_000)
        let both = BodyMeasure(date: day, arm: 35, chest: 100)
        let onlyArm = BodyMeasure(date: day.addingTimeInterval(86_400), arm: 36)
        service.addMeasure(both)
        service.addMeasure(onlyArm)
        service.clearMeasure(part: .arm, on: day, in: [both, onlyArm])
        service.clearMeasure(part: .arm, on: onlyArm.date, in: [both, onlyArm])
        service.save()
        let left = try all(BodyMeasure.self, ctx)
        XCTAssertEqual(left.count, 1)
        XCTAssertEqual(left.first?.arm, 0)
        XCTAssertEqual(left.first?.chest, 100)
    }

    // MARK: Bewegung und Fotos

    func testAddExercise() throws {
        let ctx = try context()
        EntryService(context: ctx).addExercise(date: .now, kind: .walking, minutes: 30, intensity: .moderate, kcal: 120)
        let entry = try XCTUnwrap(try all(ExerciseEntry.self, ctx).first)
        XCTAssertEqual(entry.minutes, 30)
        XCTAssertEqual(entry.kcal, 120)
    }

    func testSeedExercisesAddsTwo() throws {
        let ctx = try context()
        EntryService(context: ctx).seedExercises(morning: .now, evening: .now)
        XCTAssertEqual(try all(ExerciseEntry.self, ctx).count, 2)
    }

    func testAddProgressPhoto() throws {
        let ctx = try context()
        EntryService(context: ctx).addProgressPhoto(fileName: "a.jpg", angle: .side)
        let photo = try XCTUnwrap(try all(ProgressPhoto.self, ctx).first)
        XCTAssertEqual(photo.fileName, "a.jpg")
        XCTAssertEqual(photo.angle, ProgressPhotoAngle.side.rawValue)
    }

    // MARK: Eigene Lebensmittel und Gerichte

    func testSaveOwnFoodCreatesThenUpdates() throws {
        let ctx = try context()
        let service = EntryService(context: ctx)
        var draft = OwnFoodDraft(name: "Riegel", per100: Nutrients(kcal: 400, protein: 30, carbs: 40, fat: 12))
        let created = service.saveOwnFood(existing: nil, draft: draft, tolerable: true)
        XCTAssertEqual(try all(OwnFood.self, ctx).count, 1)
        XCTAssertTrue(created.tolerable)
        draft.name = "Riegel 2"
        let updated = service.saveOwnFood(existing: created, draft: draft, tolerable: false)
        XCTAssertEqual(try all(OwnFood.self, ctx).count, 1)
        XCTAssertEqual(updated.name, "Riegel 2")
        XCTAssertFalse(updated.tolerable)
    }

    func testDuplicateOwnFoodKeepsTolerable() throws {
        let ctx = try context()
        let service = EntryService(context: ctx)
        let food = OwnFood(name: "Granola", per100: Nutrients(kcal: 450, protein: 10, carbs: 58, fat: 19))
        food.tolerable = true
        service.addAndSave(food)
        service.duplicateOwnFood(food, copyName: "Granola (Kopie)")
        let foods = try all(OwnFood.self, ctx)
        XCTAssertEqual(foods.count, 2)
        let copy = try XCTUnwrap(foods.first { $0.name == "Granola (Kopie)" })
        XCTAssertTrue(copy.tolerable)
    }

    func testDuplicateOwnFoodFromEditorDoesNotCopyTolerable() throws {
        let ctx = try context()
        let service = EntryService(context: ctx)
        let food = OwnFood(name: "Granola", per100: Nutrients(kcal: 450, protein: 10, carbs: 58, fat: 19))
        food.tolerable = true
        service.addAndSave(food)
        service.duplicateOwnFoodFromEditor(food, copyName: "Granola 2")
        let copy = try XCTUnwrap(try all(OwnFood.self, ctx).first { $0.name == "Granola 2" })
        XCTAssertFalse(copy.tolerable)
    }

    func testSaveOwnDishCreatesThenUpdatesAndDuplicates() throws {
        let ctx = try context()
        let service = EntryService(context: ctx)
        let items = [MealItem(name: "Reis", grams: 150, kcal: 200, protein: 4, carbs: 44, fat: 1)]
        service.saveOwnDish(existing: nil, name: "Reispfanne", portions: 2, items: items) { $0.tolerable = true }
        let dish = try XCTUnwrap(try all(OwnDish.self, ctx).first)
        XCTAssertEqual(dish.name, "Reispfanne")
        XCTAssertTrue(dish.tolerable)
        XCTAssertEqual(dish.items.count, 1)

        service.saveOwnDish(existing: dish, name: "Reispfanne neu", portions: 0, items: items) { $0.tolerable = false }
        let dishes = try all(OwnDish.self, ctx)
        XCTAssertEqual(dishes.count, 1)
        XCTAssertEqual(dishes.first?.name, "Reispfanne neu")
        XCTAssertEqual(dishes.first?.portions, 1)
        XCTAssertEqual(dishes.first?.tolerable, false)

        service.duplicateOwnDish(dish, copyName: "Kopie")
        XCTAssertEqual(try all(OwnDish.self, ctx).count, 2)
        service.removeAndSave(dish)
        XCTAssertEqual(try all(OwnDish.self, ctx).count, 1)
    }

    func testSeedOwnFoodsAddsTwoFoodsAndOneFavorite() throws {
        let ctx = try context()
        let bar = OwnFood(name: "Riegel", per100: Nutrients(kcal: 410, protein: 30, carbs: 38, fat: 14), servingGrams: 60)
        let granola = OwnFood(name: "Granola", per100: Nutrients(kcal: 452, protein: 10, carbs: 58, fat: 19))
        EntryService(context: ctx).seedOwnFoods(bar: bar, granola: granola)
        XCTAssertEqual(try all(OwnFood.self, ctx).count, 2)
        XCTAssertEqual(try all(FavoriteMeal.self, ctx).count, 1)
    }
}
