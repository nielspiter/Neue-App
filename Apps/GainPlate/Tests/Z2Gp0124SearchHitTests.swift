import XCTest
import SwiftData
@testable import GainPlate

/// GP-0124 (D286): Suchtreffer in Stufe 2 als Zeile mit Portion und kcal; Plus trägt die übliche Portion ein.
@MainActor
final class Z2Gp0124SearchHitTests: XCTestCase {
    private func defaults(stage2: Bool) -> UserDefaults {
        let d = UserDefaults(suiteName: "z2gp0124-" + UUID().uuidString)!
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey)
        return d
    }

    private func product(brand: String = "Hof", serving: Double? = 50) -> FoodProduct {
        FoodProduct(id: "4006381333931", name: "Müsli", brand: brand, kcal100: 400, protein100: 9, carbs100: 60, fat100: 7,
                    servingGrams: serving)
    }

    func testOnlyInStage2() {
        XCTAssertTrue(Z2SearchHit.isOn(defaults: defaults(stage2: true)))
        XCTAssertFalse(Z2SearchHit.isOn(defaults: defaults(stage2: false)))
    }

    func testDetailShowsPortionAndKcal() {
        let text = Z2SearchHit.detail(product(), showsKcal: true)
        XCTAssertTrue(text.hasPrefix("Hof · "), text)
        XCTAssertTrue(text.contains("200"), text)
        XCTAssertTrue(text.contains("kcal"), text)
    }

    func testDetailWithoutKcalInProtection() {
        let text = Z2SearchHit.detail(product(brand: ""), showsKcal: false)
        XCTAssertFalse(text.contains("kcal"), text)
        XCTAssertFalse(text.isEmpty)
    }

    func testKcalFollowsProtectionGate() {
        XCTAssertTrue(Z2SearchHit.showsKcal(GateState()))
        XCTAssertFalse(Z2SearchHit.showsKcal(GateState(protection: true)))
        XCTAssertFalse(Z2SearchHit.showsKcal(GateState(fewNumbersChosen: true)))
    }

    func testQuickMealUsesUsualPortionAndBooksOnce() throws {
        let schema = Schema(GainPlateStore.modelTypes)
        let container = try ModelContainer(for: schema, configurations: [ModelConfiguration(UUID().uuidString, isStoredInMemoryOnly: true)])
        let item = product()
        XCTAssertEqual(Z2SearchHit.quickGrams(item), 50)
        let date = Date(timeIntervalSince1970: 1_800_000_000)
        let meal = Z2SearchHit.quickMeal(item, date: date)
        XCTAssertEqual(meal.kcal, 200, accuracy: 0.5)
        let draft = BookingDraft()
        let booked = Booking.commit([meal], day: draft.day, slotID: draft.slotID, date: draft.date, context: container.mainContext,
                                    registerUndo: false)
        XCTAssertEqual(booked.count, 1)
        XCTAssertEqual(try container.mainContext.fetch(FetchDescriptor<Meal>()).count, 1)
    }

    func testRowTypeExists() {
        _ = Z2SearchHitRow.self
    }
}
