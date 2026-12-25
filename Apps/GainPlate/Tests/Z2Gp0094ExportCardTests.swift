import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0094 (D264): Die Liste auf der Export-Karte nennt genau die Spalten, die der Export-Code wirklich schreibt.
/// Verglichen wird gegen die Kopfzeilen der tatsächlich erzeugten Dateien (nicht gegen eine zweite feste Liste).
final class Z2Gp0094ExportCardTests: XCTestCase {
    private var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .current
        c.firstWeekday = 2
        return c
    }

    private func day(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 12) -> Date {
        calendar.date(from: DateComponents(year: y, month: m, day: d, hour: h)) ?? .now
    }

    private func header(_ csv: String) -> [String] {
        let first: Substring = csv.split(separator: "\n", omittingEmptySubsequences: true).first ?? ""
        return first.split(separator: ";", omittingEmptySubsequences: false).map(String.init)
    }

    private func flat(_ items: [Z2ExportCard.Item]) -> [String] { items.flatMap(\.columns) }

    private var sampleMeals: [Meal] {
        [Meal(date: day(2026, 11, 3, 8), name: "Skyr", kcal: 300, protein: 30),
         Meal(date: day(2026, 11, 3, 13), name: "Foto", kcal: 750, protein: 40, confidence: "medium",
              origin: .photo, kcalLow: 560, kcalHigh: 940)]
    }

    private var sampleWeights: [WeightEntry] { [WeightEntry(date: day(2026, 11, 3, 7), kg: 70.0)] }

    @MainActor
    func testDetailedListEqualsColumnsOfTheDetailedFile() {
        let file = DiaryExport.make(meals: sampleMeals, weights: sampleWeights, period: .all, style: .detailed,
                                    now: day(2026, 11, 4), calendar: calendar)
        XCTAssertEqual(flat(Z2ExportCard.detailed), header(file.csv))
        // Auch die Voreinstellung der Seite (ausführlich, alles) ist dieselbe Datei.
        XCTAssertEqual(flat(Z2ExportCard.detailed), header(DiaryExport.make(meals: sampleMeals, weights: sampleWeights).csv))
    }

    @MainActor
    func testQuickListEqualsColumnsOfTheQuickFile() {
        let file = DiaryExport.make(meals: sampleMeals, weights: sampleWeights, period: .all, style: .quick,
                                    now: day(2026, 11, 4), calendar: calendar)
        XCTAssertEqual(flat(Z2ExportCard.quick), header(file.csv))
    }

    @MainActor
    func testEveryDataRowHasExactlyTheListedNumberOfColumns() {
        for (style, items) in [(DiaryExport.Style.detailed, Z2ExportCard.detailed), (.quick, Z2ExportCard.quick)] {
            let file = DiaryExport.make(meals: sampleMeals, weights: sampleWeights, period: .all, style: style,
                                        now: day(2026, 11, 4), calendar: calendar)
            let rows = file.csv.split(separator: "\n").map { $0.split(separator: ";", omittingEmptySubsequences: false).count }
            XCTAssertGreaterThan(rows.count, 1)
            XCTAssertTrue(rows.allSatisfy { $0 == flat(items).count }, "\(style)")
        }
    }

    func testFullTableListCoversEveryPartInOrder() {
        XCTAssertEqual(Z2ExportCard.full.map(\.id), ExportPart.allCases.map(\.rawValue))
    }

    func testFullTableFixedPartsEqualTheirColumns() {
        var input = FullExportInput()
        input.meals = sampleMeals
        input.weights = [(date: day(2026, 11, 3, 7), kg: 70.0)]
        let range = ExportRange.make(day(2026, 11, 1), day(2026, 11, 30), calendar: calendar)
        for part in ExportPart.allCases {
            guard let entry = Z2ExportCard.full.first(where: { $0.id == part.rawValue }), !entry.columns.isEmpty else { continue }
            let rows = FullExport.rows(input, range: range, parts: [part], now: day(2026, 12, 1), calendar: calendar)
            XCTAssertEqual(rows[0].first, T("export.col.date"), "\(part): erste Spalte ist das Datum")
            XCTAssertEqual(Array(rows[0].dropFirst()), entry.columns, "\(part)")
        }
        // Alle festen Teile zusammen: Datum, dann die Spalten der Karte in der Reihenfolge der Karte.
        let fixed: Set<ExportPart> = [.food, .weight, .expenditure, .targets, .bodyFat]
        let all = FullExport.rows(input, range: range, parts: fixed, now: day(2026, 12, 1), calendar: calendar)
        let listed = Z2ExportCard.full.filter { !$0.columns.isEmpty }.flatMap(\.columns)
        XCTAssertEqual(Array(all[0].dropFirst()), listed)
    }

    func testFullTableDataDependentPartsAddColumnsOnlyWithValues() {
        let range = ExportRange.make(day(2026, 11, 3), day(2026, 11, 3), calendar: calendar)
        // Ohne Werte: nur das Datum, nie leere Spalten.
        var empty = FullExportInput()
        empty.meals = [Meal(date: day(2026, 11, 3, 8), name: "Skyr", kcal: 300, protein: 30)]
        let none = FullExport.rows(empty, range: range, parts: [.measures, .nutrients], now: day(2026, 11, 4), calendar: calendar)
        XCTAssertEqual(none[0], [T("export.col.date")])

        // Mit Werten: je gemessener Stelle eine Spalte in cm, je bekanntem Nährwert eine Spalte plus „Nährwerte bekannt aus“.
        var input = FullExportInput()
        let meal = Meal(date: day(2026, 11, 3, 8), name: "Haferflocken", kcal: 150, protein: 5)
        meal.micros = ["fiber": 4.0]
        input.meals = [meal]
        input.measures = [(date: day(2026, 11, 3, 7), values: [.waist: 82.0])]
        let measures = FullExport.rows(input, range: range, parts: [.measures], now: day(2026, 11, 4), calendar: calendar)
        XCTAssertEqual(measures[0].count, 2)
        XCTAssertTrue(measures[0][1].hasSuffix(" cm"))
        let nutrients = FullExport.rows(input, range: range, parts: [.nutrients], now: day(2026, 11, 4), calendar: calendar)
        XCTAssertEqual(nutrients[0].count, 3)
        XCTAssertEqual(nutrients[0].last, T("p5.export.col.nutrientBasis"))
        // Die Karte nennt diese beiden Teile ohne feste Spaltenliste, mit dem Namen des Teils.
        XCTAssertEqual(Z2ExportCard.full.first { $0.id == "measures" }?.headline, ExportPart.measures.title)
        XCTAssertEqual(Z2ExportCard.full.first { $0.id == "nutrients" }?.headline, ExportPart.nutrients.title)
    }

    func testAllNotesExistAndAreShort() {
        let all = Z2ExportCard.detailed + Z2ExportCard.quick + Z2ExportCard.full
        for entry in all {
            let text = T(entry.noteKey)
            XCTAssertNotEqual(text, entry.noteKey, "Text fehlt: \(entry.noteKey)")
            XCTAssertLessThanOrEqual(text.count, 90, entry.noteKey)
        }
        for key in ["z2.export.title", "z2.export.device", "z2.export.share",
                    "z2.export.detailed.title", "z2.export.quick.title", "z2.export.full.title"] {
            XCTAssertNotEqual(T(key), key, "Text fehlt: \(key)")
        }
    }

    func testOnlyInStage2OnNewSurface() throws {
        let d = try XCTUnwrap(UserDefaults(suiteName: "test.z2Export.\(UUID().uuidString)"))
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(Z2ExportCard.isOn(defaults: d, fallback: false), "Stufe 1: aus")
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertTrue(Z2ExportCard.isOn(defaults: d, fallback: false), "Stufe 2: an")
        d.set(false, forKey: NewSurface.defaultsKey)
        XCTAssertFalse(Z2ExportCard.isOn(defaults: d, fallback: false), "alte Oberfläche: aus")
    }
}
