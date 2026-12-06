import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// Paket P3 (Durchstich): Foto-Ergebnis mit Korrektur → Speichern → Tageswert → Neustart.
/// Geprüft wird die Rechnung hinter der schlanken „Heute“-Seite (`NewTodaySummary`), nicht das Aussehen.
@MainActor
final class NewTodayTests: XCTestCase {
    private var containers: [ModelContainer] = []
    private var tempFolders: [URL] = []

    override func tearDown() {
        containers.removeAll()
        for folder in tempFolders { try? FileManager.default.removeItem(at: folder) }
        tempFolders.removeAll()
        super.tearDown()
    }

    private var today: Date { Calendar.current.startOfDay(for: .now) }

    private func memoryContext() throws -> ModelContext {
        let schema = Schema(GainPlateStore.modelTypes)
        let made = try ModelContainer(for: schema, configurations: [ModelConfiguration(UUID().uuidString, isStoredInMemoryOnly: true)])
        containers.append(made)
        return made.mainContext
    }

    private func diskContainer(at url: URL) throws -> ModelContainer {
        let schema = Schema(GainPlateStore.modelTypes)
        return try ModelContainer(for: schema, configurations: [ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)])
    }

    /// Eine Mahlzeit mit 200 g, bei der ein Posten mit denselben Werten steht (wie nach dem Foto-Ergebnis).
    private func meal(name: String = "Reisgericht") -> Meal {
        let item = MealItem(name: name, grams: 200, kcal: 400, protein: 20, carbs: 60, fat: 8)
        return Meal(date: Date(), name: name, kcal: 400, protein: 20, carbs: 60, fat: 8, confidence: "high",
                    items: [item], origin: .own)
    }

    private func summary(_ ctx: ModelContext) throws -> NewTodaySummary {
        let meals = try ctx.fetch(FetchDescriptor<Meal>())
        return NewTodaySummary.make(plan: nil, meals: meals, day: today)
    }

    // MARK: (a) Korrektur wirkt auf Gegessen und Rest

    func testEmptyDayShowsFullTarget() throws {
        let s = try summary(try memoryContext())
        XCTAssertEqual(s.eaten, Nutrients.zero)
        XCTAssertEqual(s.mealCount, 0)
        XCTAssertEqual(s.left, RemainingValue.open(DayTargets.fallbackKcal))
    }

    func testCorrectedPortionScalesEatenAndLeft() throws {
        let ctx = try memoryContext()
        let m = meal()
        // 300 g statt 200 g: Faktor 1,5 (wie die Berichtigung im Ergebnis, `Meal.scaleAmount`).
        m.scaleAmount(by: 1.5)
        EntryService(context: ctx).logMeal(m)

        let s = try summary(ctx)
        XCTAssertEqual(s.mealCount, 1)
        XCTAssertEqual(s.eaten.kcal, 600, accuracy: 0.001)
        XCTAssertEqual(s.eaten.protein, 30, accuracy: 0.001)
        XCTAssertEqual(s.eaten.carbs, 90, accuracy: 0.001)
        XCTAssertEqual(s.eaten.fat, 12, accuracy: 0.001)
        XCTAssertEqual(s.left, RemainingValue.open(DayTargets.fallbackKcal - 600))
        XCTAssertEqual(s.eatenAmount(.protein), 30, accuracy: 0.001)
    }

    func testOverTargetNeverShowsNegativeLeft() throws {
        let ctx = try memoryContext()
        let big = Meal(date: Date(), name: "Großes Essen", kcal: 3000, protein: 100, carbs: 300, fat: 100, origin: .own)
        EntryService(context: ctx).logMeal(big)
        XCTAssertEqual(try summary(ctx).left, RemainingValue.reached)
    }

    func testOtherDaysDoNotCount() throws {
        let ctx = try memoryContext()
        let old = Meal(date: Date().addingTimeInterval(-3 * 86_400), name: "Vorgestern", kcal: 500, protein: 10, origin: .own)
        EntryService(context: ctx).logMeal(old)
        XCTAssertEqual(try summary(ctx).eaten.kcal, 0, accuracy: 0.001)
    }

    // MARK: (b) Neustart: zweiter Behälter auf derselben Datei

    func testSummaryIsIdenticalAfterRestart() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("newtoday-" + UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        tempFolders.append(folder)
        let url = folder.appendingPathComponent("store.sqlite")

        let before: NewTodaySummary
        do {
            let first = try diskContainer(at: url)
            let m = meal()
            m.scaleAmount(by: 1.5)
            EntryService(context: first.mainContext).logMeal(m)
            before = try summary(first.mainContext)
            XCTAssertEqual(before.eaten.kcal, 600, accuracy: 0.001)
        }

        let second = try diskContainer(at: url)
        containers.append(second)
        let after = try summary(second.mainContext)
        XCTAssertEqual(after, before)
        XCTAssertEqual(after.mealCount, 1)
    }

    // MARK: (c) Löschen senkt „gegessen“

    func testDeleteLowersEaten() throws {
        let ctx = try memoryContext()
        let service = EntryService(context: ctx)
        let a = meal(name: "Frühstück")
        let b = meal(name: "Mittag")
        service.logMeal(a)
        service.logMeal(b)
        XCTAssertEqual(try summary(ctx).eaten.kcal, 800, accuracy: 0.001)

        service.removeAndSave(a)
        let s = try summary(ctx)
        XCTAssertEqual(s.eaten.kcal, 400, accuracy: 0.001)
        XCTAssertEqual(s.mealCount, 1)
        XCTAssertEqual(s.left, RemainingValue.open(DayTargets.fallbackKcal - 400))
    }

    // MARK: Prüfer 5.12.2026: Rest passt zur angezeigten Gegessen-Zahl

    func testRestEqualsTargetMinusShownEaten() throws {
        let ctx = try memoryContext()
        let photo = Meal(name: "Hähnchen", kcal: 1610, protein: 90, carbs: 120, fat: 70, confidence: "medium",
                         origin: .photo, kcalLow: 1450, kcalHigh: 1800, proteinLow: 80, proteinHigh: 100)
        ctx.insert(photo)
        try ctx.save()
        let s = try summary(ctx)
        XCTAssertTrue(s.hasEstimates)
        let shownEaten = ApproxDisplay.kcal(1610)
        XCTAssertEqual(shownEaten, 1600)
        XCTAssertEqual(s.left, RemainingValue.open(DayTargets.fallbackKcal - shownEaten))
    }

    // MARK: Tagesring in der Wochenleiste

    func testWeekProgressZeroWithoutEntriesAndCapped() throws {
        let ctx = try memoryContext()
        XCTAssertEqual(NewTodayWeek.progress(today, plan: nil, meals: []), 0)
        let big = Meal(date: Date(), name: "Viel", kcal: DayTargets.fallbackKcal * 2, protein: 10, carbs: 10, fat: 5)
        ctx.insert(big)
        try ctx.save()
        let meals = try ctx.fetch(FetchDescriptor<Meal>())
        XCTAssertEqual(NewTodayWeek.progress(today, plan: nil, meals: meals), 1, accuracy: 0.0001)
    }

    // Zeile „Heute eingetragen“: Nährwerte unter dem Namen (Branchenstandard), feste Werte ungerundet.
    func testRowMacrosForFixedValues() {
        let m = Meal(date: Date(), name: "Skyr", kcal: 130, protein: 22, carbs: 8, fat: 0.4, origin: .own)
        let macros = NewTodayRows.macros(m)
        XCTAssertEqual(macros.map(\.key), ["protein", "carbs", "fat"])
        XCTAssertEqual(macros.map(\.text), ["22 g", "8 g", "0 g"])
    }

    /// D58: Ohne Namen gilt die Mahlzeit nach Tageszeit; ein Name bleibt, wie er ist.
    func testDisplayNameFallsBackToSlot() {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC")!
        let noon = Date(timeIntervalSince1970: 1_796_428_800 + 12 * 3600)
        XCTAssertEqual(NewTodayRows.displayName("  ", date: noon, slots: MealSlots.standard, calendar: cal), T("slot.lunch"))
        XCTAssertEqual(NewTodayRows.displayName("Skyr", date: noon, slots: MealSlots.standard, calendar: cal), "Skyr")
    }
}
