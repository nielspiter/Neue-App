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

/// D24, D189: Wasser-Schnellknöpfe buchen genau die Menge, die auf ihnen steht; Karte nur mit Schalter.
final class NewWaterAmountsTests: XCTestCase {
    func testButtonTextEqualsLoggedAmountForEveryGlassSize() {
        for glassMl in [100, 200, 250, 300, 400, 500] {
            for count in NewWaterAmounts.quickGlasses {
                let printed: Int = NewWaterAmounts.milliliters(glasses: count, glassMl: glassMl)
                XCTAssertEqual(printed, EverydayRules.milliliters(glasses: count, glassMl: glassMl))
                XCTAssertEqual(printed, count * glassMl)
            }
        }
    }

    func testDefaultGlassKeepsFamiliarAmounts() {
        let amounts = NewWaterAmounts.quickGlasses.map {
            NewWaterAmounts.milliliters(glasses: $0, glassMl: EverydaySettings.glassMl)
        }
        XCTAssertEqual(amounts, [250, 500, 750])
    }

    func testBookedGlassesMatchPrintedAmount() throws {
        let suite = "GP0015-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let log = EverydayLog(defaults: defaults)
        let day = Date(timeIntervalSince1970: 1_800_000_000)
        for count in NewWaterAmounts.quickGlasses {
            log.setGlasses(0, on: day)
            log.addGlass(count, on: day)
            XCTAssertEqual(EverydayRules.milliliters(glasses: log.glasses(on: day), glassMl: 300),
                           NewWaterAmounts.milliliters(glasses: count, glassMl: 300))
        }
    }

    func testCardOnlyWithSwitchAndProtection() {
        XCTAssertTrue(NewWaterAmounts.showsCard(protectionShows: true, waterOn: true))
        XCTAssertFalse(NewWaterAmounts.showsCard(protectionShows: true, waterOn: false))
        XCTAssertFalse(NewWaterAmounts.showsCard(protectionShows: false, waterOn: true))
        XCTAssertFalse(NewWaterAmounts.showsCard(protectionShows: false, waterOn: false))
        XCTAssertFalse(NewWaterAmounts.showsCard(protectionShows: true, waterOn: EverydaySettings.waterOn))
    }
}
