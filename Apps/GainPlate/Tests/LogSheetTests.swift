import XCTest
import SwiftData
@testable import GainPlate

/// Etappe 1D: weitere Nährwerte nur aus Open Food Facts, Verlauf im Blatt „Eintragen“, Export mit Zeitraum und Art.
final class LogSheetTests: XCTestCase {
    private var container: ModelContainer?

    @MainActor
    private func context() throws -> ModelContext {
        let made = try ModelContainer(for: Meal.self, WeightEntry.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        container = made
        return made.mainContext
    }

    // MARK: Nährwerte

    private let sample = #"""
    {"code":"4000000000001","status":1,"product":{"product_name":"Haferflocken","brands":"Kölln","serving_size":"40 g",
     "nutriments":{"energy-kcal_100g":372,"proteins_100g":13.5,"carbohydrates_100g":58.7,"fat_100g":7,
      "fiber_100g":10,"sugars_100g":"1,2","saturated-fat_100g":1.3,"salt_100g":0.02,"sodium_100g":0.008,
      "iron_100g":0.0042,"vitamin-d_100g":0.0000025,"magnesium_100g":"","zinc_100g":-1,"starch_100g":140,
      "nova-group_100g":1,"fruits-vegetables-nuts-estimate-from-ingredients_100g":0}}}
    """#

    func testParsesExtraNutrientsOnlyFromDatabase() throws {
        let p = try XCTUnwrap(OpenFoodFacts.parseProductResponse(Data(sample.utf8), language: "de"))
        let byKey = Dictionary(uniqueKeysWithValues: p.extras.map { ($0.spec.key, $0) })
        XCTAssertEqual(byKey["fiber"]?.per100, 10)
        XCTAssertEqual(byKey["sugars"]?.per100, 1.2)                       // Text mit Komma
        XCTAssertEqual(byKey["saturated-fat"]?.per100, 1.3)
        XCTAssertEqual(byKey["salt"]?.per100, 0.02)
        XCTAssertEqual(byKey["sodium"]?.per100 ?? 0, 8, accuracy: 0.0001)  // Gramm → mg
        XCTAssertEqual(byKey["sodium"]?.spec.unit, .mg)
        XCTAssertEqual(byKey["iron"]?.per100 ?? 0, 4.2, accuracy: 0.0001)
        XCTAssertEqual(byKey["vitamin-d"]?.per100 ?? 0, 2.5, accuracy: 0.0001) // Gramm → µg
        XCTAssertEqual(byKey["vitamin-d"]?.spec.unit, .ug)
        // Leer, negativ oder unmöglich (mehr als 100 g je 100 g): weg, nicht ergänzt.
        XCTAssertNil(byKey["magnesium"])
        XCTAssertNil(byKey["zinc"])
        XCTAssertNil(byKey["starch"])
        // Was die Datenbank nicht hat, erscheint nicht (nie geschätzt), und fremde Kennzahlen sind keine Nährwerte.
        XCTAssertNil(byKey["vitamin-c"])
        XCTAssertEqual(Set(byKey.keys), ["fiber", "sugars", "saturated-fat", "salt", "sodium", "iron", "vitamin-d"])
        // Reihenfolge wie in der Liste: Zucker vor gesättigten Fetten vor Ballaststoffen vor Eisen.
        XCTAssertEqual(p.extras.map(\.spec.key), ["sugars", "saturated-fat", "fiber", "salt", "sodium", "iron", "vitamin-d"])
        XCTAssertEqual(p.nutrients(in: .carbs).map(\.spec.key), ["sugars"])
        XCTAssertEqual(p.nutrients(in: .micro).map(\.spec.key), ["iron", "vitamin-d"])
    }

    func testExtraNutrientScalesWithAmountLikeTheMainValues() throws {
        let p = try XCTUnwrap(OpenFoodFacts.parseProductResponse(Data(sample.utf8), language: "de"))
        let fiber = try XCTUnwrap(p.extras.first { $0.spec.key == "fiber" })
        XCTAssertEqual(fiber.value(amount: 40), 4, accuracy: 0.0001)
        XCTAssertEqual(fiber.value(amount: -5), 0)
        XCTAssertEqual(p.servingGrams, 40)
    }

    func testProductWithoutExtrasHasNone() throws {
        let json = #"{"code":"1","status":1,"product":{"product_name":"Skyr","nutriments":{"energy-kcal_100g":63,"proteins_100g":11}}}"#
        let p = try XCTUnwrap(OpenFoodFacts.parseProductResponse(Data(json.utf8)))
        XCTAssertTrue(p.extras.isEmpty)
        let label = FoodProduct.fromLabel(NutritionLabel.Values(kcal: 100, protein: 5, carbs: nil, fat: nil))
        XCTAssertTrue(label.extras.isEmpty)
    }

    // MARK: Verlauf

    func testSearchHistoryNewestFirstOncePerNameAndFiltered() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let names = ["Skyr Natur", "Brot", "skyr natur ", "Reis", "Haferflocken", ""]
        let dates = [now.addingTimeInterval(-3_600), now.addingTimeInterval(-7_200), now.addingTimeInterval(-60),
                     now.addingTimeInterval(-86_400), now.addingTimeInterval(-600), now]
        // Jüngster Skyr (Index 2) zuerst, dann Haferflocken, Brot, Reis; leerer Name fällt weg.
        XCTAssertEqual(LogHistory.recent(names: names, dates: dates), [2, 4, 1, 3])
        XCTAssertEqual(LogHistory.recent(names: names, dates: dates, query: "SKYR"), [2])
        XCTAssertEqual(LogHistory.recent(names: names, dates: dates, query: "re"), [3])
        XCTAssertEqual(LogHistory.recent(names: names, dates: dates, limit: 2), [2, 4])
        XCTAssertEqual(LogHistory.recent(names: [], dates: []), [])
    }

    // MARK: Export

    @MainActor
    func testExportQuickHasOneRowPerDayWithTotals() throws {
        let ctx = try context()
        let calendar = Calendar(identifier: .gregorian)
        let now = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 11, day: 30, hour: 18)))
        let yesterday = try XCTUnwrap(calendar.date(byAdding: .day, value: -1, to: now))
        let meals = [
            Meal(date: now, name: "A", kcal: 500, protein: 30, carbs: 50, fat: 10, origin: .own),
            Meal(date: now.addingTimeInterval(-3_600), name: "B", kcal: 300, protein: 20, carbs: 20, fat: 5, origin: .package),
            Meal(date: yesterday, name: "C", kcal: 750, protein: 72, confidence: "medium", origin: .photo, kcalLow: 560, kcalHigh: 940)
        ]
        for meal in meals { ctx.insert(meal) }
        let weights = [WeightEntry(date: yesterday, kg: 66.2)]
        for weight in weights { ctx.insert(weight) }
        let csv = DiaryExport.make(meals: meals, weights: weights, period: .all, style: .quick, now: now, calendar: calendar).csv
        let rows = csv.split(separator: "\n").map { $0.split(separator: ";", omittingEmptySubsequences: false).map(String.init) }
        XCTAssertEqual(rows.count, 3)
        XCTAssertTrue(rows.allSatisfy { $0.count == rows[0].count })
        XCTAssertEqual(rows[1][0], "2026-11-29")
        XCTAssertEqual(Array(rows[1][1...3]), [T("one.ca", "750"), "560", "940"])   // Schätzwert mit „ca.“
        XCTAssertEqual(rows[1].last, DiaryExport.decimal(66.2))
        XCTAssertEqual(rows[2][0], "2026-11-30")
        XCTAssertEqual(Array(rows[2][1...3]), ["800", "800", "800"])
        XCTAssertEqual(rows[2][9], "2")                                  // zwei Mahlzeiten
    }

    @MainActor
    func testExportPeriodLimitsRowsAndDetailedKeepsEveryMeal() throws {
        let ctx = try context()
        let calendar = Calendar(identifier: .gregorian)
        let now = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 11, day: 30, hour: 9)))
        func day(_ offset: Int) -> Date { calendar.date(byAdding: .day, value: -offset, to: now) ?? now }
        let meals = [0, 6, 7, 29, 30, 100].map { Meal(date: day($0), name: "M\($0)", kcal: 100, protein: 5, origin: .own) }
        for meal in meals { ctx.insert(meal) }
        func count(_ period: DiaryExport.Period, _ style: DiaryExport.Style) -> Int {
            DiaryExport.make(meals: meals, weights: [], period: period, style: style, now: now, calendar: calendar)
                .csv.split(separator: "\n").count - 1
        }
        XCTAssertEqual(count(.week, .detailed), 2)    // heute und vor 6 Tagen
        XCTAssertEqual(count(.month, .detailed), 4)   // bis vor 29 Tagen
        XCTAssertEqual(count(.all, .detailed), 6)
        XCTAssertEqual(count(.week, .quick), 2)
        let detailed = DiaryExport.make(meals: meals, weights: [], period: .all, style: .detailed, now: now, calendar: calendar)
        XCTAssertEqual(detailed.csv, DiaryExport.make(meals: meals, weights: []).csv)
        // GP-0355 (A1): Anzeigename „Kalorama“ (Dateiname folgt `AppName.display`).
        XCTAssertEqual(detailed.fileName, "\(AppName.display)-detailed-all.csv")
        XCTAssertEqual(AppName.display, "Kalorama")
    }
}
