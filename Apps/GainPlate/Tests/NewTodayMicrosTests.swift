import XCTest
@testable import GainPlate

/// D22: zweite Wisch-Karte auf „Heute“. Unbekannt bleibt unbekannt, nie 0.
final class NewTodayMicrosTests: XCTestCase {
    private func meal(_ micros: [String: Double]) -> Meal {
        let m = Meal(date: .now, name: "Essen", kcal: 100, protein: 5, carbs: 10, fat: 3)
        m.micros = micros
        return m
    }

    func testSumsKnownValuesAndCountsMissing() {
        let s = NewTodayMicros.make(meals: [meal(["fiber": 4, "sodium": 300]), meal(["fiber": 2.4]), meal([:])])
        let fiber = s.values[0], sugar = s.values[1], sodium = s.values[2]
        XCTAssertEqual(fiber.amount ?? 0, 6.4, accuracy: 0.001)
        XCTAssertEqual(fiber.missing, 1)
        XCTAssertNil(sugar.amount)
        XCTAssertEqual(NewTodayMicros.text(sugar), "–")
        XCTAssertEqual(NewTodayMicros.text(sodium), "300 mg")
        XCTAssertEqual(NewTodayMicros.text(fiber), "6 g")
    }

    func testEmptyDayIsUnknown() {
        XCTAssertTrue(NewTodayMicros.make(meals: []).values.allSatisfy { $0.amount == nil })
    }
}

/// D24: Wasser-Schnellknöpfe in ganzen Gläsern.
final class NewWaterAmountsTests: XCTestCase {
    func testQuickAmountsInGlasses() {
        XCTAssertEqual(NewWaterAmounts.glasses(ml: 250, glassMl: 250), 1)
        XCTAssertEqual(NewWaterAmounts.glasses(ml: 500, glassMl: 250), 2)
        XCTAssertEqual(NewWaterAmounts.glasses(ml: 750, glassMl: 250), 3)
        XCTAssertEqual(NewWaterAmounts.glasses(ml: 250, glassMl: 400), 1)
        XCTAssertEqual(NewWaterAmounts.glasses(ml: 750, glassMl: 0), 750)
    }
}
