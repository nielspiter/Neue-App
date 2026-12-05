import XCTest
import SwiftData
@testable import GainPlate

/// D107 (GP-0007): Die Vorschau im Profil nennt genau die Bereiche, die in der Export-Datei stehen.
/// Die Bereiche werden aus der erzeugten Datei gelesen, nicht fest geschrieben.
final class ExportPreviewTests: XCTestCase {
    private var container: ModelContainer?

    @MainActor
    private func context() throws -> ModelContext {
        let made = try ModelContainer(for: Meal.self, WeightEntry.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        container = made
        return made.mainContext
    }

    /// Bereiche, die tatsächlich in der Datei stehen: Art jeder Datenzeile (erste Spalte), unabhängig von `ExportPreview`.
    private func typesInFile(_ csv: String) -> Set<String> {
        Set(csv.split(separator: "\n").dropFirst().map { String($0.split(separator: ";", omittingEmptySubsequences: false)[0]) })
    }

    @MainActor
    func testPreviewAreasEqualWhatTheExportReallyContains() throws {
        let ctx = try context()
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let meals = [
            Meal(date: now, name: "Nudeln; mit Soße", kcal: 500, protein: 20, origin: .own),
            Meal(date: now.addingTimeInterval(-3_600), name: "Riegel", kcal: 200, protein: 10, origin: .package),
            Meal(date: now.addingTimeInterval(-86_400), name: "Foto", kcal: 750, protein: 40, confidence: "medium",
                 origin: .photo, kcalLow: 560, kcalHigh: 940)
        ]
        let weights = [WeightEntry(date: now, kg: 66.2), WeightEntry(date: now.addingTimeInterval(-86_400), kg: 66.0)]
        for meal in meals { ctx.insert(meal) }
        for weight in weights { ctx.insert(weight) }

        let csv: String = DiaryExport.make(meals: meals, weights: weights).csv
        let preview = ExportPreview.make(meals: meals, weights: weights)

        // Vorschau-Bereiche == Bereiche in der Datei, und jede Datenzeile ist einem Bereich zugeordnet.
        XCTAssertEqual(Set(preview.areas.map(\.rowType)), typesInFile(csv))
        XCTAssertEqual(preview.unknownRows, 0, "Neue Zeilenart im Export: Vorschau ergänzen")
        XCTAssertEqual(preview.counts.values.reduce(0, +), csv.split(separator: "\n").count - 1)
        XCTAssertEqual(preview.counts[.meals], meals.count)
        XCTAssertEqual(preview.counts[.weights], weights.count)
    }

    @MainActor
    func testOnlyAreasWithDataAreNamed() throws {
        let ctx = try context()
        let weights = [WeightEntry(date: Date(timeIntervalSince1970: 1_800_000_000), kg: 70)]
        for weight in weights { ctx.insert(weight) }

        let csv: String = DiaryExport.make(meals: [], weights: weights).csv
        let preview = ExportPreview.make(meals: [], weights: weights)
        XCTAssertEqual(Set(preview.areas.map(\.rowType)), typesInFile(csv))
        XCTAssertEqual(preview.areas, [.weights])
        XCTAssertFalse(preview.text(showCounts: true).contains(ExportPreview.Area.meals.title))

        let empty = ExportPreview.make(meals: [], weights: [])
        XCTAssertTrue(empty.areas.isEmpty)
        XCTAssertEqual(empty.text(showCounts: true), T("gp7.preview.empty"))
    }

    func testTextNamesEveryAreaAndHidesCountsWhenAsked() {
        let preview = ExportPreview(counts: [.meals: 214, .weights: 38], unknownRows: 0)
        let withCounts = preview.text(showCounts: true)
        let without = preview.text(showCounts: false)
        for area in ExportPreview.Area.allCases {
            XCTAssertTrue(withCounts.contains(area.title), area.rawValue)
            XCTAssertTrue(without.contains(area.title), area.rawValue)
        }
        XCTAssertTrue(withCounts.contains("214"))
        XCTAssertFalse(without.contains("214"))
        XCTAssertFalse(without.contains("38"))
    }

    func testTextsExistInGermanAndEnglish() throws {
        for language in ["de", "en"] {
            let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                    subdirectory: nil, localization: language), language)
            let strings = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
            for key in ["gp7.preview", "gp7.preview.count", "gp7.preview.empty", "gp7.area.meals", "gp7.area.weights"] {
                XCTAssertFalse((strings[key] ?? "").isEmpty, "\(language) fehlt: \(key)")
            }
        }
    }
}
